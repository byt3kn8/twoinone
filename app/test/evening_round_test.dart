import 'package:drift/drift.dart' hide Batch, isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:twoinone/app/rounds/evening_round_screen.dart';
import 'package:twoinone/app/providers.dart';
import 'package:twoinone/app/theme.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/data/repos/batch_repo.dart';
import 'package:twoinone/data/repos/farm_repo.dart';
import 'package:twoinone/data/repos/round_repo.dart';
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
  late AppDatabase db;
  late Actor owner;
  late Batch batch;

  /// A farm (which seeds the checklists) and a batch with alert level 3.
  Future<void> makeFarm(WidgetTester tester) => tester.runAsync(() async {
    db = AppDatabase(NativeDatabase.memory());
    final f = await FarmRepo(db, deviceId: 'test-phone').createFarm(farmName: 'Shamba', ownerName: 'Mama');
    owner = Actor(memberId: f.owner.id, deviceId: 'test-phone');
    batch = await BatchRepo(db, owner).createBatch(
      BatchesCompanion.insert(
        farmId: f.farm.id,
        enterpriseId: f.enterprise.id,
        name: 'Batch 1',
        startDate: DateTime.now().subtract(const Duration(days: 10)),
        chicksIn: 500,
        alertDeathsDay: const Value(3),
      ),
    );
  });

  /// The morning round found [n] dead birds.
  Future<void> morningDeaths(WidgetTester tester, int n) => tester.runAsync(
    () => RoundRepo(db, owner).saveRound(
      batch: batch,
      type: RoundType.morning,
      startedAt: DateTime.now(),
      events: [RoundEvent(EventType.death, n.toDouble())],
    ),
  );

  Future<void> openScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db), deviceIdProvider.overrideWithValue('test-phone')],
        child: MaterialApp(
          theme: farmTheme(),
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: EveningRoundScreen()),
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

  final alert = find.byKey(const Key('vetAlert'));
  Finder key(String k) => find.byKey(Key('pad-$k'));

  testWidgets('shows deaths count and the 6 lock-up jobs, no alert at 0', (tester) async {
    await makeFarm(tester);
    await openScreen(tester);

    // Chicks arrived 10 days ago. Arrival day is Day 1, so today is Day 11.
    expect(find.text('Batch 1 · Day 11'), findsOneWidget);
    expect(find.text('Dead birds since morning'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNWidgets(6));
    expect(find.text('Doors and windows locked'), findsOneWidget);
    expect(find.text('0 of 6 done'), findsOneWidget);
    expect(alert, findsNothing);
  });

  testWidgets('alert shows when today\'s deaths reach the alert level', (tester) async {
    await makeFarm(tester);
    await morningDeaths(tester, 1); // 1 this morning
    await openScreen(tester);
    expect(find.text('1 death today'), findsOneWidget);

    await tap(tester, key('1')); // 2 today: below 3
    expect(alert, findsNothing);

    await tap(tester, key('clear'));
    await tap(tester, key('2')); // 3 today: at the level
    expect(alert, findsOneWidget);
    expect(find.text('Call the vet and tell the owner'), findsOneWidget);
    expect(find.text('3 deaths today'), findsOneWidget);
  });

  testWidgets('saving writes the round, 7 checks and one death event', (tester) async {
    await makeFarm(tester);
    await openScreen(tester);

    await tap(tester, key('2'));
    await tap(tester, find.text('Doors and windows locked'));
    await tap(tester, find.text('Drinkers full'));
    expect(find.text('2 of 6 done'), findsOneWidget);
    await tap(tester, find.byKey(const Key('saveEvening')));

    expect(find.text('Lala salama'), findsOneWidget);
    expect(find.text('2 deaths today'), findsOneWidget); // not counted twice

    await tester.runAsync(() async {
      final round = await db.select(db.rounds).getSingle();
      expect(round.type, RoundType.evening);
      expect(round.status, RoundStatus.done);
      expect(round.doneBy, owner.memberId);

      final checks = await db.select(db.roundChecks).get();
      expect(checks, hasLength(7));
      expect(checks.where((c) => c.answer == 'yes'), hasLength(2));
      expect(checks.where((c) => c.answer == '2'), hasLength(1));

      final deaths = await db.select(db.events).get();
      expect(deaths, hasLength(1));
      expect(deaths.single.type, EventType.death);
      expect(deaths.single.quantity, 2);
      expect(deaths.single.roundId, round.id);
    });
  });

  testWidgets('0 deaths saves the round but no death event', (tester) async {
    await makeFarm(tester);
    await openScreen(tester);

    await tap(tester, find.byKey(const Key('saveEvening')));
    expect(find.text('No deaths today'), findsOneWidget);

    await tester.runAsync(() async {
      expect(await db.select(db.rounds).get(), hasLength(1));
      expect(await db.select(db.events).get(), isEmpty);
    });
  });
}
