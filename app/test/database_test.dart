import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/data/tables.dart';

const testKey = '000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f'; // gitleaks:allow (test-only key)
const otherKey = 'ffeeddccbbaa99887766554433221100ffeeddccbbaa99887766554433221100'; // gitleaks:allow (test-only key)

AppDatabase openEncrypted(File file, String key) =>
    AppDatabase(NativeDatabase(file, setup: (db) => applyEncryptionKey(db, key)));

void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('twoinone_test');
    file = File('${dir.path}/farm.db');
  });

  tearDown(() async => dir.delete(recursive: true));

  /// Farm -> enterprise -> batch, the shape every record hangs off.
  Future<(String farmId, String batchId)> seed(AppDatabase db) async {
    final farm = await db
        .into(db.farms)
        .insertReturning(FarmsCompanion.insert(farmId: 'pending', name: 'Shamba la Mama'));
    // For the farm row, farmId is its own id.
    await (db.update(db.farms)..where((f) => f.id.equals(farm.id))).write(FarmsCompanion(farmId: Value(farm.id)));
    final broilers = await db
        .into(db.enterprises)
        .insertReturning(
          EnterprisesCompanion.insert(farmId: farm.id, type: EnterpriseType.broilers, name: 'Kuku wa nyama'),
        );
    final batch = await db
        .into(db.batches)
        .insertReturning(
          BatchesCompanion.insert(
            farmId: farm.id,
            enterpriseId: broilers.id,
            name: 'Batch 1',
            startDate: DateTime(2027, 4, 1),
            chicksIn: 500,
          ),
        );
    return (farm.id, batch.id);
  }

  test('database uses SQLCipher', () async {
    final db = openEncrypted(file, testKey);
    expect(await db.cipherVersion(), isNotNull);
    await db.close();
  });

  test('file on disk is not readable without the key', () async {
    final db = openEncrypted(file, testKey);
    await seed(db);
    await db.close();

    // A plain SQLite file starts with "SQLite format 3". An encrypted one does not.
    final header = String.fromCharCodes((await file.readAsBytes()).take(15));
    expect(header, isNot('SQLite format 3'));

    // The wrong key fails closed.
    final wrong = openEncrypted(file, otherKey);
    await expectLater(wrong.batches.count().getSingle(), throwsA(anything));
    await wrong.close();

    // The right key opens it again.
    final again = openEncrypted(file, testKey);
    expect(await again.batches.count().getSingle(), 1);
    await again.close();
  });

  test('a bad key format is rejected before use', () async {
    final db = openEncrypted(file, "abc'; DROP TABLE batches; --");
    await expectLater(db.batches.count().getSingle(), throwsA(anything));
    await db.close();
  });

  test('new rows get a UUIDv7 id, empty sync state and safe defaults', () async {
    final db = openEncrypted(file, testKey);
    final (farmId, batchId) = await seed(db);
    final batch = await (db.select(db.batches)..where((b) => b.id.equals(batchId))).getSingle();

    expect(batch.id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    expect(batch.farmId, farmId);
    expect(batch.serverVersion, isNull);
    expect(batch.deletedAt, isNull);
    expect(batch.status, BatchStatus.active);
    expect(batch.currency, 'KES');
    expect(batch.priceUnit, PriceUnit.perKg);
    expect(batch.alertDeathsDay, 3); // placeholder until the vet sets it

    final farm = await db.select(db.farms).getSingle();
    expect(farm.county, 'Nakuru');
    await db.close();
  });

  test('every synced table has the sync columns', () async {
    final db = openEncrypted(file, testKey);
    const required = {
      'id',
      'farm_id',
      'server_version',
      'base_version',
      'created_at',
      'updated_at',
      'deleted_at',
      'updated_by',
      'device_id',
    };
    final synced = db.allTables.where((t) => t.actualTableName != 'outbox');
    expect(synced.length, 12);
    for (final table in synced) {
      final names = table.$columns.map((c) => c.name).toSet();
      expect(names.containsAll(required), isTrue, reason: '${table.actualTableName} is missing sync columns');
    }
    await db.close();
  });

  test('no location or identity columns anywhere', () async {
    final db = openEncrypted(file, testKey);
    const banned = {'lat', 'lng', 'latitude', 'longitude', 'gps', 'ward', 'email', 'phone', 'national_id'};
    for (final table in db.allTables) {
      final names = table.$columns.map((c) => c.name).toSet();
      expect(
        names.intersection(banned),
        isEmpty,
        reason: '${table.actualTableName} stores personal location or identity',
      );
    }
    await db.close();
  });

  test('bad batch values are rejected', () async {
    final db = openEncrypted(file, testKey);
    await seed(db);
    final farmId = (await db.select(db.farms).getSingle()).id;
    final enterpriseId = (await db.select(db.enterprises).getSingle()).id;

    BatchesCompanion batch({int chicks = 500, int? cost, int alert = 3}) => BatchesCompanion.insert(
      farmId: farmId,
      enterpriseId: enterpriseId,
      name: 'Bad',
      startDate: DateTime(2027, 4, 1),
      chicksIn: chicks,
      chickCostCents: Value(cost),
      alertDeathsDay: Value(alert),
    );

    for (final bad in [batch(chicks: 0), batch(cost: -1), batch(alert: 0)]) {
      await expectLater(db.into(db.batches).insert(bad), throwsA(isA<SqliteException>()));
    }
    await db.close();
  });

  test('foreign keys are enforced', () async {
    final db = openEncrypted(file, testKey);
    final (farmId, _) = await seed(db);
    await expectLater(
      db
          .into(db.batches)
          .insert(
            BatchesCompanion.insert(
              farmId: farmId,
              enterpriseId: 'no-such-enterprise',
              name: 'Orphan',
              startDate: DateTime(2027),
              chicksIn: 10,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      db
          .into(db.farmMembers)
          .insert(FarmMembersCompanion.insert(farmId: 'no-such-farm', displayName: 'Mama', role: MemberRole.owner)),
      throwsA(isA<SqliteException>()),
    );
    await db.close();
  });

  test('birds alive = chicks in - deaths - sold, and a -1 correction counts', () async {
    final db = openEncrypted(file, testKey);
    final (farmId, batchId) = await seed(db);
    final mama = await db
        .into(db.farmMembers)
        .insertReturning(FarmMembersCompanion.insert(farmId: farmId, displayName: 'Mama', role: MemberRole.owner));

    Future<void> deaths(double n, {String? note}) => db
        .into(db.events)
        .insert(
          EventsCompanion.insert(
            farmId: farmId,
            batchId: batchId,
            type: EventType.death,
            quantity: n,
            unit: 'birds',
            recordedBy: mama.id,
            occurredAt: DateTime(2027, 4, 5),
            note: Value(note),
          ),
        );

    expect(await db.birdsAlive(batchId), 500);
    await deaths(3);
    expect(await db.birdsAlive(batchId), 497);

    // Mama typed 3 but it was 2: a new row fixes it, the old row stays.
    await deaths(-1, note: 'Typo, was 2');
    expect(await db.birdsAlive(batchId), 498);
    expect(await db.events.count().getSingle(), 2);

    await db
        .into(db.sales)
        .insert(
          SalesCompanion.insert(
            farmId: farmId,
            batchId: batchId,
            birds: 100,
            totalKg: const Value(210),
            priceCents: 40000, // KES 400 per kg
            priceUnit: PriceUnit.perKg,
            soldAt: DateTime(2027, 5, 10),
          ),
        );
    expect(await db.birdsAlive(batchId), 398);
    await db.close();
  });

  test('a per-kg sale needs total kg', () async {
    final db = openEncrypted(file, testKey);
    final (farmId, batchId) = await seed(db);
    await expectLater(
      db
          .into(db.sales)
          .insert(
            SalesCompanion.insert(
              farmId: farmId,
              batchId: batchId,
              birds: 10,
              priceCents: 40000,
              priceUnit: PriceUnit.perKg,
              soldAt: DateTime(2027, 5, 10),
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
    // Per bird is fine without kg.
    await db
        .into(db.sales)
        .insert(
          SalesCompanion.insert(
            farmId: farmId,
            batchId: batchId,
            birds: 10,
            priceCents: 80000,
            priceUnit: PriceUnit.perBird,
            soldAt: DateTime(2027, 5, 10),
          ),
        );
    await db.close();
  });

  test('vaccine plan starts unsigned by the vet', () async {
    final db = openEncrypted(file, testKey);
    final (farmId, batchId) = await seed(db);
    final dose = await db
        .into(db.vaccinePlans)
        .insertReturning(
          VaccinePlansCompanion.insert(
            farmId: farmId,
            batchId: batchId,
            dayOfAge: 14,
            vaccine: 'NCD + IB booster',
            route: const Value('drinking water'),
          ),
        );
    expect(dose.vetSignedOff, isFalse);
    await db.close();
  });

  test('a round links its checks to the checklist template', () async {
    final db = openEncrypted(file, testKey);
    final (farmId, batchId) = await seed(db);
    final enterpriseId = (await db.select(db.enterprises).getSingle()).id;
    final baba = await db
        .into(db.farmMembers)
        .insertReturning(FarmMembersCompanion.insert(farmId: farmId, displayName: 'Baba', role: MemberRole.worker));
    final footbath = await db
        .into(db.checklistTemplates)
        .insertReturning(
          ChecklistTemplatesCompanion.insert(
            farmId: farmId,
            enterpriseId: enterpriseId,
            roundType: RoundType.morning,
            label: 'Footbath topped up',
            answerType: AnswerType.tick,
          ),
        );
    final round = await db
        .into(db.rounds)
        .insertReturning(
          RoundsCompanion.insert(
            farmId: farmId,
            batchId: batchId,
            type: RoundType.morning,
            doneBy: baba.id,
            startedAt: DateTime(2027, 4, 5, 6, 30),
            status: RoundStatus.done,
          ),
        );
    await db
        .into(db.roundChecks)
        .insert(
          RoundChecksCompanion.insert(
            farmId: farmId,
            roundId: round.id,
            templateItemId: footbath.id,
            answer: const Value('yes'),
          ),
        );

    // A check for an item that does not exist is refused.
    await expectLater(
      db
          .into(db.roundChecks)
          .insert(RoundChecksCompanion.insert(farmId: farmId, roundId: round.id, templateItemId: 'no-such-item')),
      throwsA(isA<SqliteException>()),
    );
    await db.close();
  });
}
