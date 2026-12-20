import 'package:drift/drift.dart' hide Batch;

import '../database.dart';
import '../ids.dart';
import '../round_times.dart';
import '../seed.dart';
import '../sync_writer.dart';
import '../tables.dart';

/// Everything Farm setup creates, returned together.
typedef NewFarm = ({Farm farm, FarmMember owner, Enterprise enterprise, List<FarmMember> workers});

/// A person the owner adds during Farm setup, before anything is saved.
typedef NewMember = ({String name, MemberRole role});

class FarmRepo {
  FarmRepo(this.db, {required this.deviceId});

  final AppDatabase db;
  final String deviceId;

  /// Creates a farm, its owner, any [workers] and a broilers enterprise with
  /// the default checklists, all in one transaction. If any part fails,
  /// nothing is saved. [roundTimes] are when the rounds should be done by.
  ///
  /// The owner does not exist yet, so the owner's new member id is used as
  /// the actor for these first rows.
  Future<NewFarm> createFarm({
    required String farmName,
    required String ownerName,
    String? county,
    List<NewMember> workers = const [],
    RoundTimes roundTimes = RoundTimes.defaults,
    String enterpriseName = 'Broilers',
  }) {
    assert(workers.every((m) => m.role != MemberRole.owner), 'a farm has one owner');
    final farmId = newId();
    final ownerId = newId();
    final w = SyncWriter(db, Actor(memberId: ownerId, deviceId: deviceId));

    return db.transaction(() async {
      final farm = await w.insert(
        db.farms,
        // For the farm itself, farmId is its own id.
        FarmsCompanion.insert(
          id: Value(farmId),
          farmId: farmId,
          name: farmName,
          county: Value.absentIfNull(county),
          morningDueMinute: Value(roundTimes.morning),
          eveningDueMinute: Value(roundTimes.evening),
        ),
      );
      final owner = await w.insert(
        db.farmMembers,
        FarmMembersCompanion.insert(id: Value(ownerId), farmId: farmId, displayName: ownerName, role: MemberRole.owner),
      );
      final enterprise = await w.insert(
        db.enterprises,
        EnterprisesCompanion.insert(farmId: farmId, type: EnterpriseType.broilers, name: enterpriseName),
      );
      await seedChecklists(w, enterprise);
      final added = <FarmMember>[
        for (final m in workers)
          await w.insert(
            db.farmMembers,
            FarmMembersCompanion.insert(farmId: farmId, displayName: m.name, role: m.role),
          ),
      ];
      return (farm: farm, owner: owner, enterprise: enterprise, workers: added);
    });
  }

  /// Adds a person to the farm, for example a worker. Done by [by], who
  /// should be the owner (the screen checks the role; the server checks
  /// it again once sync exists).
  Future<FarmMember> addMember(Actor by, {required String farmId, required String name, required MemberRole role}) {
    return SyncWriter(
      db,
      by,
    ).insert(db.farmMembers, FarmMembersCompanion.insert(farmId: farmId, displayName: name, role: role));
  }
}
