import 'package:drift/drift.dart' hide Batch;
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/repos/consent_repo.dart';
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

/// Has the person using the app accepted the current terms and privacy
/// notice? Before farm setup, that is whoever is holding the phone.
final consentDoneProvider = StreamProvider<bool>((ref) {
  final member = ref.watch(currentMemberProvider);
  // Wait for the member list to load, or a worker could briefly count as
  // "nobody yet".
  if (!member.hasValue) return const Stream<bool>.empty();
  return ConsentRepo(
    ref.watch(databaseProvider),
    deviceId: ref.watch(deviceIdProvider),
  ).watchAccepted(member.value?.id);
});

/// Links first-run (pending) consent rows to the owner once the farm is
/// saved. StartGate watches this so it runs by itself. Safe to re-run.
final consentClaimProvider = FutureProvider<void>((ref) async {
  final actor = ref.watch(actorProvider);
  final farm = ref.watch(farmProvider).value;
  if (actor == null || farm == null) return;
  await ConsentRepo(ref.watch(databaseProvider), deviceId: actor.deviceId).claimPending(actor, farmId: farm.id);
});

/// What the worker Home card shows: is the database encrypted, and how many
/// batches are stored.
final dbStatusProvider = FutureProvider<({String? cipher, int batches})>((ref) async {
  final db = ref.watch(databaseProvider);
  final cipher = await db.cipherVersion();
  final batches = await db.batches.count().getSingle();
  return (cipher: cipher, batches: batches);
});

// ---- Test-build helpers. Removed when sign-in (Sprint 4) lands. ----

/// Can the "switch person" menu change who is using the app?
///
/// On in debug builds. Off in release builds, unless the build passes
/// `--dart-define=PERSON_SWITCH=true`. CI does that for the test APK, so
/// test day (#19) can do worker rounds on a real phone. A farmer's release
/// build leaves it out, so it stays off there.
const kPersonSwitch = bool.fromEnvironment('PERSON_SWITCH', defaultValue: kDebugMode);

/// TEST BUILDS ONLY: the member picked in the "switch person" menu.
final debugMemberIdProvider = NotifierProvider<_DebugMemberId, String?>(_DebugMemberId.new);

class _DebugMemberId extends Notifier<String?> {
  @override
  String? build() => null;

  void pick(String memberId) {
    if (kPersonSwitch) state = memberId;
  }
}
