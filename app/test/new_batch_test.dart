import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:twoinone/app/providers.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/data/repos/batch_repo.dart';
import 'package:twoinone/data/repos/consent_repo.dart';
import 'package:twoinone/data/repos/farm_repo.dart';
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
  late NewFarm f;

  Future<List<Batch>> batches() => db.select(db.batches).get();

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
  });

  /// Terms accepted and a farm set up, so the app opens on New batch.
  Future<void> openNewBatch(WidgetTester tester) async {
    await tester.runAsync(() async {
      f = await FarmRepo(db, deviceId: 'test-phone').createFarm(farmName: 'Test farm', ownerName: 'Test owner');
      await ConsentRepo(db, deviceId: 'test-phone').acceptAll(
        by: Actor(memberId: f.owner.id, deviceId: 'test-phone'),
        farmId: f.farm.id,
      );
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db), deviceIdProvider.overrideWithValue('test-phone')],
        child: const TwoinoneApp(),
      ),
    );
    await settle(tester);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
    expect(find.text('Add your first batch'), findsOneWidget);
  }

  Future<void> tapSave(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('saveBatch')));
    await tester.tap(find.byKey(const Key('saveBatch')));
    await settle(tester);
  }

  testWidgets('0 chicks is rejected and nothing is saved', (tester) async {
    await openNewBatch(tester);
    await tester.enterText(find.byKey(const Key('batchChicks')), '0');
    await tapSave(tester);

    expect(find.text('Enter how many chicks came, more than 0'), findsOneWidget);
    expect(await tester.runAsync(() => batches()), isEmpty);
  });

  testWidgets('defaults: Batch 1, per kg, KES 400, alert 3, vaccine plan not vet-signed', (tester) async {
    await openNewBatch(tester);

    expect(find.widgetWithText(TextFormField, 'Batch 1'), findsOneWidget);
    final unit = tester.widget<SegmentedButton<PriceUnit>>(find.byKey(const Key('priceUnit')));
    expect(unit.selected, {PriceUnit.perKg});
    expect(find.widgetWithText(TextFormField, '400'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '3'), findsOneWidget);
    expect(find.text('Not vet-signed'), findsOneWidget);
  });

  testWidgets('switching to per bird swaps the default price, a typed price stays', (tester) async {
    await openNewBatch(tester);
    final target = find.byKey(const Key('batchTargetPrice'));

    await tester.tap(find.text('Per bird').first);
    await tester.pump();
    expect(find.descendant(of: target, matching: find.text('800')), findsOneWidget);

    await tester.enterText(target, '750');
    await tester.tap(find.text('Per kg').first);
    await tester.pump();
    expect(find.descendant(of: target, matching: find.text('750')), findsOneWidget);
  });

  testWidgets('saving stores money in cents with KES and opens the app', (tester) async {
    await openNewBatch(tester);
    await tester.enterText(find.byKey(const Key('batchChicks')), '500');
    await tester.enterText(find.byKey(const Key('batchBreed')), 'Cobb 500');
    await tester.enterText(find.byKey(const Key('batchChickCost')), '85');
    await tapSave(tester);

    final saved = (await tester.runAsync(() => batches()))!;
    expect(saved, hasLength(1));
    final b = saved.single;
    expect(b.name, 'Batch 1');
    expect(b.chicksIn, 500);
    expect(b.breed, 'Cobb 500');
    expect(b.chickCostCents, 8500);
    expect(b.currency, 'KES');
    expect(b.priceUnit, PriceUnit.perKg);
    expect(b.targetPriceCents, 40000);
    expect(b.alertDeathsDay, 3);
    expect(b.updatedBy, f.owner.id);

    final vaccines = (await tester.runAsync(
      () => (db.select(db.vaccinePlans)..where((v) => v.batchId.equals(b.id))).get(),
    ))!;
    expect(vaccines, isNotEmpty);
    expect(vaccines.every((v) => !v.vetSignedOff), isTrue);

    // StartGate moved on by itself: the owner app is showing.
    expect(find.text('Money'), findsWidgets);
  });

  test('only one active batch per enterprise', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final f = await FarmRepo(db, deviceId: 'p').createFarm(farmName: 'Test farm', ownerName: 'Test owner');
    final repo = BatchRepo(db, Actor(memberId: f.owner.id, deviceId: 'p'));
    BatchesCompanion entry(String name) => BatchesCompanion.insert(
      farmId: f.farm.id,
      enterpriseId: f.enterprise.id,
      name: name,
      startDate: DateTime(2027, 4, 1),
      chicksIn: 500,
    );

    await repo.createBatch(entry('Batch 1'));
    await expectLater(repo.createBatch(entry('Batch 2')), throwsA(isA<ActiveBatchExists>()));
    expect(await repo.batchCount(f.enterprise.id), 1);
  });
}
