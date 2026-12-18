import 'package:drift/drift.dart' hide Batch, isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/data/repos/batch_repo.dart';
import 'package:twoinone/data/repos/farm_repo.dart';
import 'package:twoinone/data/seed.dart';
import 'package:twoinone/data/sync_writer.dart';
import 'package:twoinone/data/tables.dart';
import 'package:twoinone/l10n/checklist_labels.dart';

void main() {
  late AppDatabase db;
  late SyncWriter w;
  late Enterprise broilers;
  late String farmId;

  setUp(() async {
    // In-memory database: fast, and gone after each test.
    db = AppDatabase(NativeDatabase.memory());
    final f = await FarmRepo(db, deviceId: 'test-phone').createFarm(farmName: 'Shamba la Mama', ownerName: 'Mama');
    farmId = f.farm.id;
    broilers = f.enterprise;
    w = SyncWriter(db, Actor(memberId: f.owner.id, deviceId: 'test-phone'));
  });

  tearDown(() => db.close());

  Future<List<ChecklistItem>> items(String enterpriseId, RoundType round) =>
      (db.select(db.checklistTemplates)
            ..where((t) => t.enterpriseId.equals(enterpriseId) & t.roundType.equalsValue(round))
            ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
          .get();

  test('every seeded label is a key in the strings file', () {
    for (final item in [...morningChecklist, ...eveningChecklist]) {
      expect(checklistLabels.containsKey(item.key), isTrue, reason: '${item.key} has no string');
    }
  });

  test('a new farm\'s broilers enterprise gets the morning and evening checklists', () async {
    final e = broilers;

    final morning = await items(e.id, RoundType.morning);
    expect(morning.map((t) => t.label), morningChecklist.map((s) => s.key));
    expect(morning.first.label, 'checkGear');
    expect(morning.where((t) => t.answerType == AnswerType.number).map((t) => t.label), [
      'checkDeadCount',
      'checkSickCount',
    ]);

    final evening = await items(e.id, RoundType.evening);
    expect(evening, hasLength(7)); // deaths + 6 lock-up jobs
    expect(evening.first.answerType, AnswerType.number);
    expect(evening.every((t) => t.farmId == farmId && t.active), isTrue);
  });

  test('seeding twice does not duplicate checklist rows', () async {
    final e = broilers;
    await seedChecklists(w, e);
    await seedChecklists(w, e);

    final all = await db.select(db.checklistTemplates).get();
    expect(all, hasLength(morningChecklist.length + eveningChecklist.length));
  });

  test('an item the owner deleted is not added back', () async {
    final e = broilers;
    await (db.update(
      db.checklistTemplates,
    )..where((t) => t.label.equals('checkVents'))).write(ChecklistTemplatesCompanion(deletedAt: Value(DateTime.now())));

    await seedChecklists(w, e);

    final vents = await (db.select(db.checklistTemplates)..where((t) => t.label.equals('checkVents'))).get();
    expect(vents, hasLength(1));
  });

  test('a new batch gets the placeholder vaccine plan, not signed off', () async {
    final e = broilers;
    final batch = await BatchRepo(db, w.actor).createBatch(
      BatchesCompanion.insert(
        farmId: farmId,
        enterpriseId: e.id,
        name: 'Batch 1',
        startDate: DateTime(2027, 4, 1),
        chicksIn: 500,
      ),
    );

    final plan =
        await (db.select(db.vaccinePlans)
              ..where((v) => v.batchId.equals(batch.id))
              ..orderBy([(v) => OrderingTerm(expression: v.dayOfAge)]))
            .get();
    expect(plan.map((v) => v.dayOfAge), [0, 10, 18]);
    expect(plan.every((v) => !v.vetSignedOff), isTrue);
    expect(plan.every((v) => v.farmId == farmId), isTrue);

    // Running it again adds nothing.
    await seedVaccinePlan(w, batch);
    expect(await db.select(db.vaccinePlans).get(), hasLength(placeholderVaccinePlan.length));
  });
}
