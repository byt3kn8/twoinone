import 'package:drift/drift.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

import 'ids.dart'; // used by generated code for default ids
import 'tables.dart';

part 'database.g.dart';

/// The phone's farm database. This is the source of truth for the farm;
/// the server is a merge point and backup.
@DriftDatabase(
  tables: [
    Farms,
    FarmMembers,
    Enterprises,
    Consents,
    Batches,
    ChecklistTemplates,
    Rounds,
    RoundChecks,
    Events,
    VaccinePlans,
    Expenses,
    Sales,
    Outbox,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // Outbox is read oldest first by the sync worker.
          await customStatement('CREATE INDEX outbox_created_at ON outbox (created_at)');
        },
        beforeOpen: (details) async {
          // SQLite leaves foreign keys off unless asked.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Birds alive is worked out, never stored:
  /// chicks in - deaths (corrections included) - birds sold.
  Future<int> birdsAlive(String batchId) async {
    final row = await customSelect(
      '''
      SELECT b.chicks_in
        - COALESCE((SELECT SUM(quantity) FROM events
                    WHERE batch_id = b.id AND type = 'death' AND deleted_at IS NULL), 0)
        - COALESCE((SELECT SUM(birds) FROM sales
                    WHERE batch_id = b.id AND deleted_at IS NULL), 0) AS alive
      FROM batches b WHERE b.id = ?
      ''',
      variables: [Variable.withString(batchId)],
      readsFrom: {batches, events, sales},
    ).getSingle();
    return (row.data['alive'] as num).toInt();
  }

  /// The SQLCipher version, or null if the database is not encrypted.
  Future<String?> cipherVersion() async {
    final rows = await customSelect('PRAGMA cipher_version').get();
    return rows.isEmpty ? null : rows.first.data.values.first as String?;
  }
}

final _hexKey = RegExp(r'^[0-9a-f]{64}$');

/// Unlocks an SQLCipher database with a 256-bit raw key (64 hex characters).
///
/// Runs as the first thing on every new connection. It fails closed: if the
/// SQLite build has no SQLCipher, or the key is wrong, it throws instead of
/// opening an unencrypted or unreadable database.
void applyEncryptionKey(CommonDatabase db, String hexKey) {
  if (!_hexKey.hasMatch(hexKey)) {
    throw ArgumentError('Database key must be 64 lowercase hex characters.');
  }
  final cipher = db.select('PRAGMA cipher_version');
  if (cipher.isEmpty) {
    throw StateError('SQLCipher is not available. Refusing to open an unencrypted database.');
  }
  // Safe to interpolate: the key was checked to be hex only above.
  db.execute("PRAGMA key = \"x'$hexKey'\"");
  // Reading the schema fails here if the key is wrong.
  db.select('SELECT count(*) FROM sqlite_master');
}