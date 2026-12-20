import 'package:drift/drift.dart';

import '../database.dart';
import '../sync_writer.dart';
import '../tables.dart';

/// The version of the terms and privacy text shown on the consent screen.
///
/// PLACEHOLDER: the wording is a draft until a Kenyan data protection lawyer
/// reviews it. When the text changes, change this version too: everyone is
/// then asked to accept again.
const currentConsentVersion = 'v0-draft';

/// Saves and checks terms + privacy consent.
///
/// Rows are never edited. A new version is a new row, so the history of
/// what each person agreed to, and when, is kept.
class ConsentRepo {
  ConsentRepo(this.db, {required this.deviceId});

  final AppDatabase db;
  final String deviceId;

  /// Saves one row for the terms and one for the privacy notice, together.
  ///
  /// [by] is the person accepting. On first run there is no farm or member
  /// yet, so [by] is null and the rows are saved pending: not linked to a
  /// farm and not queued for sync. [claimPending] links them later.
  Future<void> acceptAll({Actor? by, String? farmId, DateTime? now}) {
    final acceptedAt = now ?? DateTime.now();
    return db.transaction(() async {
      for (final type in DocType.values) {
        if (by != null && farmId != null) {
          await SyncWriter(db, by).insert(
            db.consents,
            ConsentsCompanion.insert(
              farmId: Value(farmId),
              userId: Value(by.memberId),
              docType: type,
              docVersion: currentConsentVersion,
              acceptedAt: acceptedAt,
            ),
          );
        } else {
          // Pending: plain insert, no outbox row. The server only takes rows
          // that belong to a farm.
          await db
              .into(db.consents)
              .insert(
                ConsentsCompanion.insert(
                  docType: type,
                  docVersion: currentConsentVersion,
                  acceptedAt: acceptedAt,
                  deviceId: Value(deviceId),
                ),
              );
        }
      }
    });
  }

  /// Once the farm exists, copies pending rows into proper rows for [by]
  /// (keeping the original acceptedAt) and removes the pending ones, in one
  /// transaction. Safe to call again: with nothing pending it does nothing.
  Future<void> claimPending(Actor by, {required String farmId}) {
    return db.transaction(() async {
      final pending = await (db.select(db.consents)..where((c) => c.userId.isNull())).get();
      if (pending.isEmpty) return;
      final w = SyncWriter(db, by);
      for (final row in pending) {
        await w.insert(
          db.consents,
          ConsentsCompanion.insert(
            farmId: Value(farmId),
            userId: Value(by.memberId),
            docType: row.docType,
            docVersion: row.docVersion,
            acceptedAt: row.acceptedAt,
            withdrawnAt: Value(row.withdrawnAt),
          ),
        );
      }
      // Hard delete is fine: pending rows never left this phone.
      await (db.delete(db.consents)..where((c) => c.userId.isNull())).go();
    });
  }

  /// True while the person has accepted the current version of BOTH docs.
  ///
  /// [memberId] is who is using the app, or null before farm setup. Pending
  /// rows count for whoever set up the farm, so there is no flash of the
  /// consent screen between saving the farm and claiming the rows.
  Stream<bool> watchAccepted(String? memberId) {
    final query = db.select(db.consents)
      ..where(
        (c) =>
            c.docVersion.equals(currentConsentVersion) &
            c.withdrawnAt.isNull() &
            c.deletedAt.isNull() &
            (memberId == null ? c.userId.isNull() : (c.userId.equals(memberId) | c.userId.isNull())),
      );
    return query.watch().map((rows) {
      final types = rows.map((r) => r.docType).toSet();
      return DocType.values.every(types.contains);
    });
  }
}
