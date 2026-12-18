import '../database.dart';
import '../seed.dart';
import '../sync_writer.dart';

class BatchRepo {
  BatchRepo(this.db, this.actor);

  final AppDatabase db;
  final Actor actor;

  /// Saves a new batch and copies the placeholder vaccine plan into it,
  /// in one transaction. Every vaccine row starts with vetSignedOff = false.
  Future<Batch> createBatch(BatchesCompanion entry) {
    final w = SyncWriter(db, actor);
    return db.transaction(() async {
      final batch = await w.insert(db.batches, entry);
      await seedVaccinePlan(w, batch);
      return batch;
    });
  }
}
