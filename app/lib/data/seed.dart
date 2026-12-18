import 'package:drift/drift.dart' hide Batch;

import 'database.dart';
import 'tables.dart';

/// One default checklist item. [key] is a key from the strings file
/// (lib/l10n/checklist_labels.dart), never English words, so the screen
/// can show it in the phone's language.
class SeedItem {
  const SeedItem(this.key, this.answerType);

  final String key;
  final AnswerType answerType;
}

/// Morning round, in the order the worker walks it: gear, footbath,
/// dead and sick count, then the 7 comfort checks. Check-in is starting
/// the round itself, so it has no item.
const morningChecklist = [
  SeedItem('checkGear', AnswerType.tick),
  SeedItem('checkFootbath', AnswerType.tick),
  SeedItem('checkDeadCount', AnswerType.number),
  SeedItem('checkSickCount', AnswerType.number),
  SeedItem('checkFeeders', AnswerType.tick),
  SeedItem('checkDrinkers', AnswerType.tick),
  SeedItem('checkNoLeaks', AnswerType.tick),
  SeedItem('checkLitter', AnswerType.tick),
  SeedItem('checkVents', AnswerType.tick),
  SeedItem('checkBirdsSpread', AnswerType.tick),
  SeedItem('checkNoPests', AnswerType.tick),
];

/// Evening round: deaths since morning, then the 6 lock-up jobs.
const eveningChecklist = [
  SeedItem('eveningDeadCount', AnswerType.number),
  SeedItem('lockFeeders', AnswerType.tick),
  SeedItem('lockDrinkers', AnswerType.tick),
  SeedItem('lockCurtains', AnswerType.tick),
  SeedItem('lockHeat', AnswerType.tick),
  SeedItem('lockDoors', AnswerType.tick),
  SeedItem('lockFootbath', AnswerType.tick),
];

/// One vaccine on the default plan. [dayOfAge] counts from the day the
/// chicks arrive (day 0 = batch start date).
class PlannedVaccine {
  const PlannedVaccine(this.dayOfAge, this.vaccine, this.route);

  final int dayOfAge;
  final String vaccine;
  final String route;
}

// PLACEHOLDER. Vet must sign off before real users.
// Taken from public KALRO / Kenchic / MSD guidance (see the placeholder
// vaccine doc linked in #25). Sources disagree on the optional Gumboro dose.
// Every batch gets vetSignedOff = false until the vet approves the plan.
const placeholderVaccinePlan = [
  PlannedVaccine(0, "Marek's + Gumboro + NCD/IB (day 1)", 'At the hatchery'),
  PlannedVaccine(10, 'NCD + IB booster (day 10 to 14)', 'Drinking water or eye drop'),
  PlannedVaccine(18, 'Gumboro, optional (day 18 to 21)', 'Drinking water'),
];

/// Starting data for a new farm. Each method is safe to run twice.
extension SeedData on AppDatabase {
  /// Adds the default morning and evening checklists to a broilers
  /// enterprise. Items that already exist (even ones the owner deleted)
  /// are left alone, so running it again adds nothing.
  Future<void> seedChecklists(Enterprise enterprise) async {
    if (enterprise.type != EnterpriseType.broilers) return;

    await transaction(() async {
      final existing = await (select(checklistTemplates)..where((t) => t.enterpriseId.equals(enterprise.id))).get();
      final have = {for (final t in existing) '${t.roundType.name}/${t.label}'};

      Future<void> addAll(RoundType round, List<SeedItem> items) async {
        for (final (i, item) in items.indexed) {
          if (have.contains('${round.name}/${item.key}')) continue;
          await into(checklistTemplates).insert(
            ChecklistTemplatesCompanion.insert(
              farmId: enterprise.farmId,
              enterpriseId: enterprise.id,
              roundType: round,
              label: item.key,
              answerType: item.answerType,
              sortOrder: Value(i),
            ),
          );
        }
      }

      await addAll(RoundType.morning, morningChecklist);
      await addAll(RoundType.evening, eveningChecklist);
    });
  }

  /// Creates an enterprise and seeds its checklists in one transaction.
  Future<Enterprise> createEnterprise(EnterprisesCompanion entry) {
    return transaction(() async {
      final enterprise = await into(enterprises).insertReturning(entry);
      await seedChecklists(enterprise);
      return enterprise;
    });
  }

  /// Copies the placeholder vaccine plan into a batch, unsigned by the vet.
  /// Does nothing if the batch already has a plan.
  Future<void> seedVaccinePlan(Batch batch) async {
    await transaction(() async {
      final existing =
          await (select(vaccinePlans)
                ..where((v) => v.batchId.equals(batch.id))
                ..limit(1))
              .get();
      if (existing.isNotEmpty) return;

      for (final v in placeholderVaccinePlan) {
        await into(vaccinePlans).insert(
          VaccinePlansCompanion.insert(
            farmId: batch.farmId,
            batchId: batch.id,
            dayOfAge: v.dayOfAge,
            vaccine: v.vaccine,
            route: Value(v.route),
            vetSignedOff: const Value(false),
          ),
        );
      }
    });
  }

  /// Creates a batch and gives it the placeholder vaccine plan.
  Future<Batch> createBatch(BatchesCompanion entry) {
    return transaction(() async {
      final batch = await into(batches).insertReturning(entry);
      await seedVaccinePlan(batch);
      return batch;
    });
  }
}
