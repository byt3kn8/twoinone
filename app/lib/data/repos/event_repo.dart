import 'package:drift/drift.dart' hide Batch;

import '../database.dart';
import '../sync_writer.dart';
import '../tables.dart';

/// Events outside a round (weigh-ins), and corrections.
///
/// Events are APPEND-ONLY. This class has no update or delete method on
/// purpose: a mistake is fixed by [correct], which adds a new row.
class EventRepo {
  EventRepo(this.db, this.actor);

  final AppDatabase db;
  final Actor actor;

  /// Records a weigh-in, for example a 10 bird sample averaging 1450 g.
  Future<Event> recordWeight({
    required Batch batch,
    required double averageGrams,
    required DateTime weighedAt,
    String? note,
  }) {
    return SyncWriter(db, actor).insert(
      db.events,
      EventsCompanion.insert(
        farmId: batch.farmId,
        batchId: batch.id,
        type: EventType.weight,
        quantity: averageGrams,
        unit: 'g',
        recordedBy: actor.memberId,
        occurredAt: weighedAt,
        note: Value(note),
      ),
    );
  }

  /// Fixes [original] so that it counts as [newQuantity], by adding a new
  /// event with the difference. Example: 3 deaths entered, really 2, adds
  /// a row with -1. The old row is never changed.
  ///
  /// The difference is worked out from [original] alone, so correct an
  /// event once. If it is wrong again, correct the correction.
  Future<Event> correct(Event original, double newQuantity, {String? reason}) {
    final diff = newQuantity - original.quantity;
    if (diff == 0) {
      throw ArgumentError('Nothing to correct: the quantity is the same.');
    }
    final note = 'Correction of ${original.id}${reason == null ? '' : ': $reason'}';
    return SyncWriter(db, actor).insert(
      db.events,
      EventsCompanion.insert(
        farmId: original.farmId,
        batchId: original.batchId,
        type: original.type,
        quantity: diff,
        unit: original.unit,
        roundId: Value(original.roundId),
        recordedBy: actor.memberId,
        occurredAt: original.occurredAt,
        // Notes are max 280 characters; keep the reason short enough.
        note: Value(note.length > 280 ? note.substring(0, 280) : note),
      ),
    );
  }
}
