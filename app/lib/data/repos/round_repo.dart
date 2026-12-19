import 'package:drift/drift.dart' hide Batch;

import '../database.dart';
import '../sync_writer.dart';
import '../tables.dart';

/// One answer from the round screen.
class CheckAnswer {
  const CheckAnswer(this.templateItemId, {this.answer, this.note});

  final String templateItemId;

  /// "yes", a number or short text, as the item's answerType says.
  final String? answer;
  final String? note;
}

/// Something counted during a round, for example 2 dead birds.
class RoundEvent {
  const RoundEvent(this.type, this.quantity, {this.unit = 'birds', this.note});

  final EventType type;
  final double quantity;
  final String unit;
  final String? note;
}

class RoundRepo {
  RoundRepo(this.db, this.actor);

  final AppDatabase db;
  final Actor actor;

  /// Saves a whole round: the round, each answer, and each event (deaths,
  /// sick birds) in one transaction. The round is done by the actor.
  ///
  /// Either everything is saved and queued for sync, or nothing is.
  Future<Round> saveRound({
    required Batch batch,
    required RoundType type,
    required DateTime startedAt,
    DateTime? finishedAt,
    RoundStatus status = RoundStatus.done,
    List<CheckAnswer> checks = const [],
    List<RoundEvent> events = const [],
    String? note,
  }) {
    final w = SyncWriter(db, actor);
    return db.transaction(() async {
      final round = await w.insert(
        db.rounds,
        RoundsCompanion.insert(
          farmId: batch.farmId,
          batchId: batch.id,
          type: type,
          doneBy: actor.memberId,
          startedAt: startedAt,
          finishedAt: Value(finishedAt),
          status: status,
          note: Value(note),
        ),
      );
      for (final c in checks) {
        await w.insert(
          db.roundChecks,
          RoundChecksCompanion.insert(
            farmId: batch.farmId,
            roundId: round.id,
            templateItemId: c.templateItemId,
            answer: Value(c.answer),
            note: Value(c.note),
          ),
        );
      }
      for (final e in events) {
        await w.insert(
          db.events,
          EventsCompanion.insert(
            farmId: batch.farmId,
            batchId: batch.id,
            type: e.type,
            quantity: e.quantity,
            unit: e.unit,
            roundId: Value(round.id),
            recordedBy: actor.memberId,
            occurredAt: finishedAt ?? startedAt,
            note: Value(e.note),
          ),
        );
      }
      return round;
    });
  }
}
