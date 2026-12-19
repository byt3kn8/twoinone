import 'package:drift/drift.dart' hide Batch;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/sync_writer.dart';
import '../data/tables.dart';

/// The open farm database. main() fills this in; tests swap in their own.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// This phone's id (see data/device_id.dart). main() fills this in.
final deviceIdProvider = Provider<String>((ref) => throw UnimplementedError('deviceIdProvider must be overridden'));

// The providers below WATCH the database: when a repo saves a row, Drift
// re-runs the query and the screen rebuilds by itself. No manual refresh.

/// Has the user accepted the terms? Until the consent screen exists (#26),
/// debug builds can skip this step.
final consentDoneProvider = StreamProvider<bool>((ref) {
  final db = ref.watch(databaseProvider);
  final skipped = ref.watch(debugConsentSkippedProvider);
  final accepted = (db.select(db.consents)..where((c) => c.withdrawnAt.isNull() & c.deletedAt.isNull())).watch();
  return accepted.map((rows) => rows.isNotEmpty || skipped);
});

/// The farm on this phone, or null on a fresh install. v0.1 has one farm.
final farmProvider = StreamProvider<Farm?>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.farms)
        ..where((f) => f.deletedAt.isNull())
        ..limit(1))
      .watchSingleOrNull();
});

/// The batch being raised now, or null if there is none yet.
final activeBatchProvider = StreamProvider<Batch?>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.batches)
        ..where((b) => b.status.equalsValue(BatchStatus.active) & b.deletedAt.isNull())
        ..orderBy([(b) => OrderingTerm.desc(b.startDate)])
        ..limit(1))
      .watchSingleOrNull();
});

/// Everyone active on the farm.
final membersProvider = StreamProvider<List<FarmMember>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.farmMembers)..where((m) => m.active & m.deletedAt.isNull())).watch();
});

/// Who is using the app. Until sign-in exists (Sprint 4) this is the owner,
/// unless the debug switch picked someone else.
final currentMemberProvider = Provider<AsyncValue<FarmMember?>>((ref) {
  final picked = ref.watch(debugMemberIdProvider);
  return ref.watch(membersProvider).whenData((members) {
    if (members.isEmpty) return null;
    return members.where((m) => m.id == picked).firstOrNull ??
        members.where((m) => m.role == MemberRole.owner).firstOrNull ??
        members.first;
  });
});

/// The actor the repos stamp on every save. Null before farm setup.
final actorProvider = Provider<Actor?>((ref) {
  final member = ref.watch(currentMemberProvider).value;
  if (member == null) return null;
  return Actor(memberId: member.id, deviceId: ref.watch(deviceIdProvider));
});

/// What the worker Home card shows: is the database encrypted, and how many
/// batches are stored.
final dbStatusProvider = FutureProvider<({String? cipher, int batches})>((ref) async {
  final db = ref.watch(databaseProvider);
  final cipher = await db.cipherVersion();
  final batches = await db.batches.count().getSingle();
  return (cipher: cipher, batches: batches);
});

// ---- Debug-only helpers. Removed when sign-in (Sprint 4) and the consent
// screen (#26) land. Release builds ignore them. ----

/// DEBUG ONLY: the member picked in the "switch person" menu.
final debugMemberIdProvider = NotifierProvider<_DebugMemberId, String?>(_DebugMemberId.new);

class _DebugMemberId extends Notifier<String?> {
  @override
  String? build() => null;

  void pick(String memberId) {
    if (kDebugMode) state = memberId;
  }
}

/// DEBUG ONLY: skip the consent step until #26 builds it. Kept in memory,
/// never saved, so no fake consent record is ever created.
final debugConsentSkippedProvider = NotifierProvider<_DebugConsentSkipped, bool>(_DebugConsentSkipped.new);

class _DebugConsentSkipped extends Notifier<bool> {
  @override
  bool build() => false;

  void skip() {
    if (kDebugMode) state = true;
  }
}
