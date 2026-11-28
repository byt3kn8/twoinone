import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/data/tables.dart';

const testKey = '000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f'; // gitleaks:allow (test-only key)
const otherKey = 'ffeeddccbbaa99887766554433221100ffeeddccbbaa99887766554433221100'; // gitleaks:allow (test-only key)

AppDatabase openEncrypted(File file, String key) => AppDatabase(
      NativeDatabase(file, setup: (db) => applyEncryptionKey(db, key)),
    );

void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('twoinone_test');
    file = File('${dir.path}/farm.db');
  });

  tearDown(() async => dir.delete(recursive: true));

  Future<(String farmId, String flockId)> seed(AppDatabase db) async {
    final farm = await db.into(db.farms).insertReturning(
          FarmsCompanion.insert(farmId: 'pending', name: 'Shamba la Mama', county: const Value('Nyeri')),
        );
    // For the farm row, farmId is its own id.
    await (db.update(db.farms)..where((f) => f.id.equals(farm.id))).write(FarmsCompanion(farmId: Value(farm.id)));
    final flock = await db.into(db.flocks).insertReturning(
          FlocksCompanion.insert(
            farmId: farm.id,
            name: 'Batch 1',
            birdType: BirdType.broiler,
            startDate: DateTime(2027, 4, 1),
            chicksPlaced: 500,
          ),
        );
    return (farm.id, flock.id);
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
    await expectLater(wrong.flocks.count().getSingle(), throwsA(anything));
    await wrong.close();

    // The right key opens it again.
    final again = openEncrypted(file, testKey);
    expect(await again.flocks.count().getSingle(), 1);
    await again.close();
  });

  test('a bad key format is rejected before use', () async {
    final db = openEncrypted(file, "abc'; DROP TABLE flocks; --");
    await expectLater(db.flocks.count().getSingle(), throwsA(anything));
    await db.close();
  });

  test('new rows get a UUIDv7 id and empty sync state', () async {
    final db = openEncrypted(file, testKey);
    final (farmId, flockId) = await seed(db);
    final flock = await (db.select(db.flocks)..where((f) => f.id.equals(flockId))).getSingle();

    expect(flock.id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    expect(flock.farmId, farmId);
    expect(flock.serverVersion, isNull);
    expect(flock.deletedAt, isNull);
    expect(flock.status, FlockStatus.active);
    await db.close();
  });

  test('every synced table has the sync columns', () async {
    final db = openEncrypted(file, testKey);
    const required = {
      'id', 'farm_id', 'server_version', 'base_version', 'created_at',
      'updated_at', 'deleted_at', 'updated_by', 'device_id',
    };
    final synced = db.allTables.where((t) => t.actualTableName != 'outbox');
    expect(synced.length, 7);
    for (final table in synced) {
      final names = table.$columns.map((c) => c.name).toSet();
      expect(names.containsAll(required), isTrue, reason: '${table.actualTableName} is missing sync columns');
    }
    await db.close();
  });

  test('daily entries add up and bad values are rejected', () async {
    final db = openEncrypted(file, testKey);
    final (farmId, flockId) = await seed(db);
    final today = DateTime(2027, 4, 8);

    // Mama logs 1 bag (50 kg) at 7 am, Baba logs another at 4 pm: both count.
    for (final kg in [50.0, 50.0]) {
      await db.into(db.dailyEntries).insert(DailyEntriesCompanion.insert(
            farmId: farmId, flockId: flockId, entryDate: today, kind: EntryKind.feed, quantity: kg,
          ));
    }
    final total = db.dailyEntries.quantity.sum();
    final row = await (db.selectOnly(db.dailyEntries)..addColumns([total])).getSingle();
    expect(row.read(total), 100.0);

    // Negative quantities and zero-chick flocks are refused by the database.
    await expectLater(
      db.into(db.dailyEntries).insert(DailyEntriesCompanion.insert(
            farmId: farmId, flockId: flockId, entryDate: today, kind: EntryKind.deaths, quantity: -1,
          )),
      throwsA(isA<SqliteException>()),
    );
    await expectLater(
      db.into(db.flocks).insert(FlocksCompanion.insert(
            farmId: farmId, name: 'Empty', birdType: BirdType.layer, startDate: today, chicksPlaced: 0,
          )),
      throwsA(isA<SqliteException>()),
    );
    await db.close();
  });

  test('foreign keys are enforced', () async {
    final db = openEncrypted(file, testKey);
    final (farmId, _) = await seed(db);
    await expectLater(
      db.into(db.dailyEntries).insert(DailyEntriesCompanion.insert(
            farmId: farmId, flockId: 'no-such-flock', entryDate: DateTime(2027), kind: EntryKind.eggs, quantity: 1,
          )),
      throwsA(isA<SqliteException>()),
    );
    await db.close();
  });
}
