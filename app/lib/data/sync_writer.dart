import 'dart:convert';

import 'package:drift/drift.dart';

import 'database.dart';

/// Who is saving, and on which phone. The repos stamp this on every row,
/// so screens can never forget it or fake it.
class Actor {
  const Actor({required this.memberId, required this.deviceId});

  /// The farm_member.id of the person using the app.
  final String memberId;

  /// This phone's id (see device_id.dart).
  final String deviceId;
}

/// The only way repos write synced rows.
///
/// Each [insert] saves the row AND one outbox row in the same transaction,
/// so the sync worker (Sprint 4) never misses a change and never sends one
/// that was rolled back.
///
/// There is deliberately no update or delete here yet. Events are
/// insert-only, and the screens that edit settings come later.
class SyncWriter {
  SyncWriter(this.db, this.actor);

  final AppDatabase db;
  final Actor actor;

  /// Inserts [row] into [table], stamped with the actor, and queues it.
  /// Returns the saved row, with its new id and defaults filled in.
  Future<D> insert<T extends Table, D extends DataClass>(TableInfo<T, D> table, Insertable<D> row) {
    // A transaction inside a repo's transaction is a savepoint, so a single
    // insert is all or nothing too.
    return db.transaction(() async {
      final saved = await db
          .into(table)
          .insertReturning(
            RawValuesInsertable<D>({
              ...row.toColumns(true),
              // Set here, never by the screen. Overrides anything passed in.
              'updated_by': Variable<String>(actor.memberId),
              'device_id': Variable<String>(actor.deviceId),
            }),
          );
      final json = saved.toJson();
      await db
          .into(db.outbox)
          .insert(
            OutboxCompanion.insert(
              entityTable: table.actualTableName,
              rowId: json['id'] as String,
              op: 'upsert',
              payload: jsonEncode(json),
            ),
          );
      return saved;
    });
  }
}
