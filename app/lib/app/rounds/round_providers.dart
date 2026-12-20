import 'package:drift/drift.dart' hide Batch;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/tables.dart';
import '../providers.dart';

/// The morning checklist of one enterprise, in sortOrder. Items the owner
/// switched off or deleted are left out.
///
/// `.family` makes one provider per enterprise id: ref.watch(
/// morningItemsProvider(batch.enterpriseId)).
final morningItemsProvider = StreamProvider.family<List<ChecklistItem>, String>((ref, enterpriseId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.checklistTemplates)
        ..where(
          (t) =>
              t.enterpriseId.equals(enterpriseId) &
              t.roundType.equalsValue(RoundType.morning) &
              t.active &
              t.deletedAt.isNull(),
        )
        ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
      .watch();
});

/// The latest morning round of this batch started today (phone time), or
/// null if there is none yet. Rebuilds the Round tab as soon as one is saved.
final todayMorningRoundProvider = StreamProvider.family<Round?, String>((ref, batchId) {
  final db = ref.watch(databaseProvider);
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  return (db.select(db.rounds)
        ..where(
          (r) =>
              r.batchId.equals(batchId) &
              r.type.equalsValue(RoundType.morning) &
              r.startedAt.isBiggerOrEqualValue(startOfDay) &
              r.deletedAt.isNull(),
        )
        ..orderBy([(r) => OrderingTerm.desc(r.startedAt)])
        ..limit(1))
      .watchSingleOrNull();
});

/// The owner's name, for "Ask Orem for cover". Null if not known.
final ownerNameProvider = Provider<String?>((ref) {
  final members = ref.watch(membersProvider).value ?? const [];
  return members.where((m) => m.role == MemberRole.owner).firstOrNull?.displayName;
});
