import 'dart:convert';

import 'package:drift/drift.dart' hide Batch, isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/data/repos/batch_repo.dart';
import 'package:twoinone/data/repos/event_repo.dart';
import 'package:twoinone/data/repos/farm_repo.dart';
import 'package:twoinone/data/repos/round_repo.dart';
import 'package:twoinone/data/seed.dart';
import 'package:twoinone/data/sync_writer.dart';
import 'package:twoinone/data/tables.dart';

void main() {
  late AppDatabase db;
  late NewFarm f;
  late Actor owner;
  late Batch batch;

  Future<int> outboxCount() => db.outbox.count().getSingle();

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    f = await FarmRepo(db, deviceId: 'phone-1').createFarm(farmName: 'Shamba la Mama', ownerName: 'Mama');
    owner = Actor(memberId: f.owner.id, deviceId: 'phone-1');
    batch = await BatchRepo(db, owner).createBatch(
      BatchesCompanion.insert(
        farmId: f.farm.id,
        enterpriseId: f.enterprise.id,
        name: 'Batch 1',
        startDate: DateTime(2027, 4, 1),
        chicksIn: 500,
      ),
    );
  });

  tearDown(() => db.close());

  test('farm setup saves farm, owner, enterprise and checklists, each queued once', () async {
    final checklistRows = morningChecklist.length + eveningChecklist.length;
    final vaccineRows = placeholderVaccinePlan.length;
    // farm + owner + enterprise + checklists, then batch + vaccine plan.
    expect(await outboxCount(), 3 + checklistRows + 1 + vaccineRows);

    expect(f.farm.farmId, f.farm.id);
    expect(f.owner.role, MemberRole.owner);

    final queued = await db.select(db.outbox).get();
    expect(queued.map((o) => o.changeId).toSet(), hasLength(queued.length)); // unique keys
    final farmEntry = queued.firstWhere((o) => o.entityTable == 'farms');
    expect(farmEntry.rowId, f.farm.id);
    expect(farmEntry.op, 'upsert');
    expect((jsonDecode(farmEntry.payload) as Map)['name'], 'Shamba la Mama');
  });

  test('the repo stamps who and which phone, not the caller', () async {
    // v0.1 allows one active batch, so finish the first one.
    await (db.update(
      db.batches,
    )..where((b) => b.id.equals(batch.id))).write(const BatchesCompanion(status: Value(BatchStatus.sold)));
    // Even if a screen tries to set updatedBy, the repo wins.
    final b = await BatchRepo(db, owner).createBatch(
      BatchesCompanion.insert(
        farmId: f.farm.id,
        enterpriseId: f.enterprise.id,
        name: 'Batch 2',
        startDate: DateTime(2027, 6, 1),
        chicksIn: 100,
        updatedBy: const Value('someone-else'),
      ),
    );
    expect(b.updatedBy, f.owner.id);
    expect(b.deviceId, 'phone-1');
  });

  test('saving a round with 3 checks and 1 death adds 5 outbox rows', () async {
    final morning = await (db.select(
      db.checklistTemplates,
    )..where((t) => t.roundType.equalsValue(RoundType.morning))).get();
    final before = await outboxCount();

    final round = await RoundRepo(db, owner).saveRound(
      batch: batch,
      type: RoundType.morning,
      startedAt: DateTime(2027, 4, 2, 7),
      finishedAt: DateTime(2027, 4, 2, 7, 20),
      checks: [for (final t in morning.take(3)) CheckAnswer(t.id, answer: 'yes')],
      events: [const RoundEvent(EventType.death, 1)],
    );

    expect(await outboxCount(), before + 5);
    expect(round.doneBy, f.owner.id);
    final death = await (db.select(db.events)..where((e) => e.roundId.equals(round.id))).getSingle();
    expect(death.recordedBy, f.owner.id);
    expect(await db.birdsAlive(batch.id), 499);
  });

  test('a failed save adds nothing: no round, no checks, no outbox rows', () async {
    final before = await outboxCount();

    // The third answer points at a checklist item that does not exist,
    // so the foreign key fails half way through the save.
    await expectLater(
      RoundRepo(db, owner).saveRound(
        batch: batch,
        type: RoundType.evening,
        startedAt: DateTime(2027, 4, 2, 18),
        checks: const [CheckAnswer('no-such-item')],
        events: const [RoundEvent(EventType.death, 2)],
      ),
      throwsA(anything),
    );

    expect(await outboxCount(), before);
    expect(await db.select(db.rounds).get(), isEmpty);
    expect(await db.select(db.roundChecks).get(), isEmpty);
    expect(await db.select(db.events).get(), isEmpty);
  });

  test('a correction adds a new row and never changes the old one', () async {
    final round = await RoundRepo(db, owner).saveRound(
      batch: batch,
      type: RoundType.morning,
      startedAt: DateTime(2027, 4, 3, 7),
      events: [const RoundEvent(EventType.death, 3)],
    );
    final original = await (db.select(db.events)..where((e) => e.roundId.equals(round.id))).getSingle();
    final before = await outboxCount();

    final fix = await EventRepo(db, owner).correct(original, 2, reason: 'one was asleep');

    expect(fix.quantity, -1);
    expect(fix.note, contains(original.id));
    expect(fix.occurredAt, original.occurredAt); // counts on the same day
    expect(await outboxCount(), before + 1);

    final again = await (db.select(db.events)..where((e) => e.id.equals(original.id))).getSingle();
    expect(again, original); // untouched
    expect(await db.birdsAlive(batch.id), 498);
  });

  test('correcting to the same number is refused', () async {
    final w = await EventRepo(
      db,
      owner,
    ).recordWeight(batch: batch, averageGrams: 1450, weighedAt: DateTime(2027, 4, 15));
    expect(w.unit, 'g');
    expect(() => EventRepo(db, owner).correct(w, 1450), throwsArgumentError);
  });
}
