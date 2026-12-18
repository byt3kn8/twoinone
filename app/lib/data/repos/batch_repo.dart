import 'package:drift/drift.dart' hide Batch;

import '../database.dart';
import '../seed.dart';
import '../sync_writer.dart';
import '../tables.dart';

/// Thrown when an enterprise already has a batch being raised. v0.1 runs
/// one batch at a time.
class ActiveBatchExists implements Exception {
  const ActiveBatchExists(this.batch);

  final Batch batch;

  @override
  String toString() => 'ActiveBatchExists(${batch.name})';
}

class BatchRepo {
  BatchRepo(this.db, this.actor);

  final AppDatabase db;
  final Actor actor;

  /// The farm's broilers enterprise, made by farm setup.
  Future<Enterprise> broilers(String farmId) {
    return (db.select(db.enterprises)
          ..where((e) => e.farmId.equals(farmId) & e.type.equalsValue(EnterpriseType.broilers) & e.deletedAt.isNull()))
        .getSingle();
  }

  /// How many batches this enterprise has had, so the form can suggest
  /// "Batch N" with N = count + 1.
  Future<int> batchCount(String enterpriseId) {
    final count = db.batches.id.count();
    final q = db.selectOnly(db.batches)
      ..addColumns([count])
      ..where(db.batches.enterpriseId.equals(enterpriseId) & db.batches.deletedAt.isNull());
    return q.map((r) => r.read(count)!).getSingle();
  }

  /// Saves a new batch and copies the placeholder vaccine plan into it,
  /// in one transaction. Every vaccine row starts with vetSignedOff = false.
  ///
  /// Throws [ActiveBatchExists] if the enterprise already has an active
  /// batch. The check is inside the transaction, so two quick taps on
  /// Save can't make two batches.
  Future<Batch> createBatch(BatchesCompanion entry) {
    final w = SyncWriter(db, actor);
    return db.transaction(() async {
      final active =
          await (db.select(db.batches)
                ..where(
                  (b) =>
                      b.enterpriseId.equals(entry.enterpriseId.value) &
                      b.status.equalsValue(BatchStatus.active) &
                      b.deletedAt.isNull(),
                )
                ..limit(1))
              .getSingleOrNull();
      if (active != null) throw ActiveBatchExists(active);

      final batch = await w.insert(db.batches, entry);
      await seedVaccinePlan(w, batch);
      return batch;
    });
  }
}
