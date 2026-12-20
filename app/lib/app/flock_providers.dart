import 'package:drift/drift.dart' hide Batch;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/flock_stats.dart';
import '../data/tables.dart';
import 'providers.dart';

/// The clock. Tests swap it for a fixed time so "today" never moves.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

// Each provider below watches one table for the active batch. When a round
// or a death is saved, only that query re-runs, and flockSummaryProvider
// recombines them.

final _deathEventsProvider = StreamProvider.family<List<Event>, String>((ref, batchId) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.events,
  )..where((e) => e.batchId.equals(batchId) & e.type.equalsValue(EventType.death) & e.deletedAt.isNull())).watch();
});

final _weightEventsProvider = StreamProvider.family<List<Event>, String>((ref, batchId) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.events,
  )..where((e) => e.batchId.equals(batchId) & e.type.equalsValue(EventType.weight) & e.deletedAt.isNull())).watch();
});

final _soldBirdsProvider = StreamProvider.family<List<int>, String>((ref, batchId) {
  final db = ref.watch(databaseProvider);
  final q = db.select(db.sales)..where((s) => s.batchId.equals(batchId) & s.deletedAt.isNull());
  return q.watch().map((rows) => [for (final s in rows) s.birds]);
});

final _roundsProvider = StreamProvider.family<List<Round>, String>((ref, batchId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.rounds)..where((r) => r.batchId.equals(batchId) & r.deletedAt.isNull())).watch();
});

final _vaccinePlanProvider = StreamProvider.family<List<VaccinePlan>, String>((ref, batchId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.vaccinePlans)
        ..where((v) => v.batchId.equals(batchId) & v.deletedAt.isNull())
        ..orderBy([(v) => OrderingTerm.asc(v.dayOfAge)]))
      .watch();
});

/// What Home and My Flock show for the active batch. Data is null when
/// there is no active batch.
///
/// Note: this re-runs when data changes, not at midnight. If the phone sits
/// on Home overnight, "today" updates on the next save or app restart.
final flockSummaryProvider = Provider<AsyncValue<FlockSummary?>>((ref) {
  final batch = ref.watch(activeBatchProvider);
  return switch (batch) {
    AsyncData(value: null) => const AsyncData(null),
    AsyncData(value: final Batch b) => _combine(ref, b),
    AsyncError(:final error, :final stackTrace) => AsyncError(error, stackTrace),
    _ => const AsyncLoading(),
  };
});

AsyncValue<FlockSummary?> _combine(Ref ref, Batch b) {
  final deaths = ref.watch(_deathEventsProvider(b.id));
  final sold = ref.watch(_soldBirdsProvider(b.id));
  final rounds = ref.watch(_roundsProvider(b.id));
  final plan = ref.watch(_vaccinePlanProvider(b.id));
  final weights = ref.watch(_weightEventsProvider(b.id));

  for (final part in [deaths, sold, rounds, plan, weights]) {
    if (part case AsyncError(:final error, :final stackTrace)) return AsyncError(error, stackTrace);
  }
  if (!deaths.hasValue || !sold.hasValue || !rounds.hasValue || !plan.hasValue || !weights.hasValue) {
    return const AsyncLoading();
  }

  return AsyncData(
    summarize(
      batch: b,
      deathEvents: deaths.requireValue,
      soldBirds: sold.requireValue,
      rounds: rounds.requireValue,
      plan: plan.requireValue,
      weightEvents: weights.requireValue,
      now: ref.watch(clockProvider)(),
    ),
  );
}
