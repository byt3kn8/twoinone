import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twoinone/app/flock_providers.dart';
import 'package:twoinone/app/providers.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/data/repos/batch_repo.dart';
import 'package:twoinone/data/repos/consent_repo.dart';
import 'package:twoinone/data/repos/farm_repo.dart';
import 'package:twoinone/data/repos/round_repo.dart';
import 'package:twoinone/data/sync_writer.dart';
import 'package:twoinone/data/tables.dart';
import 'package:twoinone/main.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late AppDatabase db;
  late DateTime now;

  // Farm, owner, worker, both consents and a batch that arrived today,
  // saved straight through the repos. The first-run screens have their
  // own tests; here we only care about Home and My Flock.
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final f = await FarmRepo(db, deviceId: 'test-phone').createFarm(
      farmName: 'Test farm',
      ownerName: 'Test owner',
      workers: [(name: 'Test worker', role: MemberRole.worker)],
    );
    for (final m in [f.owner, ...f.workers]) {
      await ConsentRepo(db, deviceId: 'test-phone').acceptAll(
        by: Actor(memberId: m.id, deviceId: 'test-phone'),
        farmId: f.farm.id,
      );
    }
    await BatchRepo(db, Actor(memberId: f.owner.id, deviceId: 'test-phone')).createBatch(
      BatchesCompanion.insert(
        farmId: f.farm.id,
        enterpriseId: f.enterprise.id,
        name: 'Test batch',
        startDate: DateTime.now(),
        chicksIn: 500,
      ),
    );
  });

  Future<void> startApp(WidgetTester tester) async {
    // A tall phone so the whole Home list is built.
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          deviceIdProvider.overrideWithValue('test-phone'),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const TwoinoneApp(),
      ),
    );
    await settle(tester);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await settle(tester);
  }

  /// Switch from the owner app to the worker app.
  Future<void> toWorkerHome(WidgetTester tester) async {
    await tapAndSettle(tester, find.byKey(const Key('debugMemberSwitch')));
    await tapAndSettle(tester, find.text('Test worker (Worker)'));
  }

  testWidgets('Home shows the batch card, then reacts to a morning round with deaths', (tester) async {
    // The batch arrived today, so today is Day 1. 9 AM: nothing late yet.
    final t = DateTime.now();
    now = DateTime(t.year, t.month, t.day, 9);
    await startApp(tester);
    await toWorkerHome(tester);

    expect(find.text('Day 1 of 42'), findsOneWidget);
    expect(find.text('500'), findsOneWidget);
    expect(find.byKey(const Key('flockStatus-ok')), findsOneWidget);
    expect(find.text('Deaths today: 0 (alert at 3)'), findsOneWidget);
    expect(find.text('Placeholder, vet to confirm'), findsOneWidget);
    expect(find.textContaining('Vaccine today:'), findsOneWidget);
    expect(find.text('About 41 days to market'), findsOneWidget);
    expect(find.byKey(const Key('roundTick-morning-open')), findsOneWidget);

    // Save a morning round with 3 deaths, as the round screen (#17) will.
    await tester.runAsync(() async {
      final batch = await db.select(db.batches).getSingle();
      final worker = await (db.select(db.farmMembers)..where((m) => m.role.equalsValue(MemberRole.worker))).getSingle();
      await RoundRepo(db, Actor(memberId: worker.id, deviceId: 'test-phone')).saveRound(
        batch: batch,
        type: RoundType.morning,
        startedAt: now,
        finishedAt: now,
        events: const [RoundEvent(EventType.death, 3)],
      );
    });
    await settle(tester);

    expect(find.text('497'), findsOneWidget);
    expect(find.byKey(const Key('flockStatus-deaths')), findsOneWidget);
    expect(find.byKey(const Key('roundTick-morning-done')), findsOneWidget);
    expect(find.byKey(const Key('roundTick-evening-open')), findsOneWidget);

    // The round button opens the Round tab (#17), which says it is done.
    await tapAndSettle(tester, find.byKey(const Key('roundButton-morning')));
    expect(find.textContaining('Morning round done at'), findsOneWidget);
  });

  testWidgets('My Flock shows stats, the vaccine plan tag and greyed tabs', (tester) async {
    final t = DateTime.now();
    now = DateTime(t.year, t.month, t.day, 9);
    await startApp(tester);
    await toWorkerHome(tester);
    await tapAndSettle(tester, find.text('Flock'));

    expect(find.text('Broilers'), findsOneWidget);
    expect(find.text('Layers · coming later'), findsOneWidget);
    expect(find.text('Kienyeji · coming later'), findsOneWidget);
    expect(find.text('Vaccine plan'), findsOneWidget);
    expect(find.text('Placeholder, vet to confirm'), findsWidgets);
    expect(find.text('0.0%'), findsOneWidget);
    expect(find.textContaining('NCD + IB booster'), findsOneWidget);
  });

  group('weigh birds (#28)', () {
    Future<List<Event>> weights() => (db.select(db.events)..where((e) => e.type.equalsValue(EventType.weight))).get();

    testWidgets('0 g is rejected; a good weigh-in is saved and shown on My Flock', (tester) async {
      final t = DateTime.now();
      now = DateTime(t.year, t.month, t.day, 9);
      await startApp(tester);
      await toWorkerHome(tester);
      await tapAndSettle(tester, find.text('Flock'));
      expect(find.text('Not weighed yet'), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('weighBirdsButton')));
      // The sample size starts at 10.
      expect(find.descendant(of: find.byKey(const Key('weighBirdsCount')), matching: find.text('10')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('weighAverageGrams')), '0');
      await tapAndSettle(tester, find.byKey(const Key('saveWeighIn')));
      expect(find.text('Enter the average weight in grams (more than 0).'), findsOneWidget);
      expect(await tester.runAsync(weights), isEmpty, reason: '0 g must not be saved');

      await tester.enterText(find.byKey(const Key('weighAverageGrams')), '1450');
      await tapAndSettle(tester, find.byKey(const Key('saveWeighIn')));

      final saved = (await tester.runAsync(weights))!;
      expect(saved, hasLength(1));
      expect(saved.single.quantity, 1450);
      expect(saved.single.unit, 'g');
      expect(saved.single.note, '10 birds weighed');
      expect(saved.single.roundId, isNull);

      // Back on My Flock, the Avg weight row shows the sample.
      expect(find.byKey(const Key('weighBirdsButton')), findsOneWidget);
      expect(find.textContaining('1450 g ·'), findsOneWidget);
    });

    testWidgets('Home nudges after a week with no weigh-in, and stops once weighed', (tester) async {
      // The batch arrived today; jump to Day 8.
      final t = DateTime.now();
      now = DateTime(t.year, t.month, t.day + 7, 9);
      await startApp(tester);
      await toWorkerHome(tester);
      expect(find.text('Day 8 of 42'), findsOneWidget);
      expect(find.text('Time to weigh a few birds. No weigh-in yet this batch.'), findsOneWidget);

      await tapAndSettle(
        tester,
        find.descendant(of: find.byKey(const Key('weighPrompt')), matching: find.text('Weigh birds')),
      );
      await tester.enterText(find.byKey(const Key('weighAverageGrams')), '190');
      await tapAndSettle(tester, find.byKey(const Key('saveWeighIn')));

      expect(find.byKey(const Key('weighPrompt')), findsNothing);
    });

    testWidgets('no nudge in the first week', (tester) async {
      final t = DateTime.now();
      now = DateTime(t.year, t.month, t.day + 6, 9); // Day 7
      await startApp(tester);
      await toWorkerHome(tester);
      expect(find.text('Day 7 of 42'), findsOneWidget);
      expect(find.byKey(const Key('weighPrompt')), findsNothing);
    });
  });
}
