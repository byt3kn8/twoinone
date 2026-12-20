import 'package:drift/drift.dart' hide Batch, isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:twoinone/app/providers.dart';
import 'package:twoinone/app/rounds/morning_draft.dart';
import 'package:twoinone/app/rounds/morning_round_screen.dart';
import 'package:twoinone/app/rounds/number_pad.dart';
import 'package:twoinone/data/batch_day.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/data/repos/batch_repo.dart';
import 'package:twoinone/data/repos/farm_repo.dart';
import 'package:twoinone/data/sync_writer.dart';
import 'package:twoinone/data/tables.dart';
import 'package:twoinone/l10n/app_localizations.dart';

/// Lets the database queries finish, then redraws (see widget_test.dart).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('helpers', () {
    test('arrival day is Day 1', () {
      final arrived = DateTime(2027, 4, 1, 16, 30); // chicks came in the afternoon
      expect(batchDay(arrived, DateTime(2027, 4, 1, 6)), 1);
      expect(batchDay(arrived, DateTime(2027, 4, 2, 6)), 2);
      expect(batchDay(arrived, DateTime(2027, 5, 5)), 35);
    });

    test('bags read the way people say them', () {
      expect([0.5, 1.0, 1.5, 2.0].map(bagsLabel), ['½', '1', '1½', '2']);
    });

    test('number pad types, deletes, clears and stops at the max', () {
      var v = applyKey(0, '1');
      v = applyKey(v, '2');
      expect(v, 12);
      expect(applyKey(v, 'back'), 1);
      expect(applyKey(v, 'clear'), 0);
      expect(applyKey(50, '0', max: 500), 500);
      expect(applyKey(500, '1', max: 500), 500); // 5001 is refused
    });
  });

  group('morning round screen', () {
    late AppDatabase db;
    late Batch batch;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      final f = await FarmRepo(db, deviceId: 'phone-1').createFarm(farmName: 'Shamba la Mama', ownerName: 'Mama');
      batch = await BatchRepo(db, Actor(memberId: f.owner.id, deviceId: 'phone-1')).createBatch(
        BatchesCompanion.insert(
          farmId: f.farm.id,
          enterpriseId: f.enterprise.id,
          name: 'Batch 1',
          startDate: DateTime(2027, 4, 1),
          chicksIn: 500,
        ),
      );
    });

    Future<void> openRound(WidgetTester tester) async {
      // A tall phone, so every step fits without scrolling in the test.
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db), deviceIdProvider.overrideWithValue('phone-1')],
          child: MaterialApp(
            localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
            supportedLocales: AppLocalizations.supportedLocales,
            home: MorningRoundScreen(batch: batch),
          ),
        ),
      );
      await settle(tester);
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
        await tester.runAsync(db.close);
      });
    }

    Future<void> tap(WidgetTester tester, Finder f) async {
      await tester.ensureVisible(f);
      await tester.tap(f);
      await settle(tester);
    }

    Future<void> next(WidgetTester tester) => tap(tester, find.byKey(const Key('roundNext')));

    testWidgets('a full round saves every answer, the events and the note', (tester) async {
      await openRound(tester);
      final outboxBefore = await tester.runAsync(() => db.outbox.count().getSingle());

      // 1 Check-in + gear
      expect(find.text('Step 1 of 5'), findsOneWidget);
      await tap(tester, find.text("Yes, I'm well"));
      expect(tester.widget<FilledButton>(find.byKey(const Key('roundNext'))).onPressed, isNull); // gear first
      await tap(tester, find.byKey(const Key('tick-checkGear')));
      await next(tester);

      // 2 Footbath
      await tap(tester, find.byKey(const Key('tick-checkFootbath')));
      await next(tester);

      // 3 Count: 3 dead (the placeholder alert level), 1 sick, 1½ bags
      await tap(tester, find.byKey(const Key('pad-3')));
      expect(find.text('3 dead is a lot. Tell the owner today.'), findsOneWidget);
      await tap(tester, find.byKey(const Key('countSick')));
      await tap(tester, find.byKey(const Key('pad-1')));
      await tap(tester, find.byKey(const Key('feed-1.5')));
      await next(tester);

      // 4 Comfort: tick one, leave the rest
      await tap(tester, find.byKey(const Key('tick-checkFeeders')));
      await next(tester);

      // 5 Summary lists every answer
      expect(find.text('Check and save'), findsOneWidget);
      for (final label in [
        'Boots and overalls on',
        'Stepped through the footbath',
        'Dead birds',
        'Sick birds',
        'Feeders topped up',
        'Drinkers washed and refilled',
        'No water leaks',
        'Wet litter turned or replaced',
        'Curtains and vents set',
        'Birds spread out, not huddling or panting',
        'Doors shut, no rodent or predator signs',
      ]) {
        expect(find.widgetWithText(ListTile, label), findsOneWidget, reason: label);
      }
      expect(find.text('1½ bags (75 kg)'), findsOneWidget);
      expect(find.text('Yes'), findsNWidgets(3)); // gear, footbath, feeders
      expect(find.text('No'), findsNWidgets(6));

      await tester.enterText(find.byKey(const Key('roundNote')), 'Feed is running low');
      await tap(tester, find.byKey(const Key('roundNext')));
      expect(find.text('Round saved. Asante!'), findsOneWidget);

      final saved = await tester.runAsync(() async {
        final round = await db.select(db.rounds).getSingle();
        final checks = await db.select(db.roundChecks).get();
        final events = await db.select(db.events).get();
        final outbox = await db.outbox.count().getSingle();
        return (round: round, checks: checks, events: events, outbox: outbox);
      });
      expect(saved!.round.status, RoundStatus.done);
      expect(saved.round.note, 'Feed is running low');
      expect(saved.round.finishedAt, isNotNull);
      expect(saved.checks, hasLength(11)); // one per morning item
      expect(saved.checks.map((c) => c.answer), containsAll(['yes', 'no', '3', '1']));
      final byType = {for (final e in saved.events) e.type: e};
      expect(byType[EventType.death]!.quantity, 3);
      expect(byType[EventType.sick]!.quantity, 1);
      expect(byType[EventType.feedUsed]!.quantity, 75);
      expect(byType[EventType.feedUsed]!.unit, 'kg');
      // round + 11 checks + 3 events, all queued for sync
      expect(saved.outbox - outboxBefore!, 1 + 11 + 3);
    });

    testWidgets('"Not well" pauses the round and never saves the answer', (tester) async {
      await openRound(tester);
      final outboxBefore = await tester.runAsync(() => db.select(db.outbox).get());

      await tap(tester, find.text('Not well'));
      expect(find.text('Rest today'), findsOneWidget);
      expect(find.text('Ask Mama for cover. Someone else can do the round today.'), findsOneWidget);

      final after = await tester.runAsync(() async {
        return (
          rounds: await db.select(db.rounds).get(),
          checks: await db.select(db.roundChecks).get(),
          events: await db.select(db.events).get(),
          outbox: await db.select(db.outbox).get(),
        );
      });
      // Only a paused round, with no answers, events or note.
      expect(after!.rounds.single.status, RoundStatus.paused);
      expect(after.rounds.single.note, isNull);
      expect(after.checks, isEmpty);
      expect(after.events, isEmpty);

      // Nothing about how the worker feels is in any row that will sync.
      final newRows = after.outbox.skip(outboxBefore!.length).toList();
      expect(newRows.map((o) => o.entityTable), ['rounds']);
      for (final o in newRows) {
        expect(o.payload.toLowerCase(), isNot(contains('well')));
      }
    });
  });
}
