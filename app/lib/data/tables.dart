// Drift table definitions for Twoinone v0.1.
//
// Each class below becomes one SQLite table. Drift reads these classes and
// generates typed Dart code for them in database.g.dart (run build_runner).
//
// Every synced table mixes in [SyncColumns], so all of them follow the same
// sync rules from the engineering plan.

// Drift's check() constraints refer to the column itself, which this lint dislikes.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import 'ids.dart';

/// Columns every synced table must have (see "Offline sync design").
mixin SyncColumns on Table {
  /// UUIDv7 made on the phone, so records can be created offline.
  TextColumn get id => text().clientDefault(newId)();

  /// The farm this row belongs to. Drives access control on the server.
  TextColumn get farmId => text()();

  /// Stamped by the server on each write. Null until the row first syncs.
  IntColumn get serverVersion => integer().nullable()();

  /// The serverVersion the phone last saw when it edited this row.
  IntColumn get baseVersion => integer().nullable()();

  /// Phone clock times, for display only. Never used to order changes.
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();

  /// Soft delete (tombstone), so deletes sync too.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// Who changed it and on which phone, for audit.
  TextColumn get updatedBy => text().nullable()();
  TextColumn get deviceId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ---- Enums (stored as text, so the database stays readable) ----

enum MemberRole { owner, supervisor, worker }

/// Only broilers in v0.1. Layers or dairy later = a new value, not new tables.
enum EnterpriseType { broilers }

enum DocType { terms, privacy }

/// Buyers in Kenya usually quote live broilers per kg.
enum PriceUnit { perKg, perBird }

enum BatchStatus { active, sold, closed }

enum RoundType { morning, evening }

/// Missed is worked out from the due time and only saved once the day is over.
enum RoundStatus { done, paused, missed }

/// What kind of answer a checklist item takes.
enum AnswerType { tick, number, text }

enum EventType { death, sick, feedUsed, vaccineGiven, weight }

enum ExpenseCategory { feed, chicks, vaccine, medicine, transport, labour, equipment, other }

// ---- Tables ----

/// The farm. Location is county only, never GPS or ward (data minimisation).
/// For this table, farmId is the same value as id.
class Farms extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get county => text().withLength(max: 40).withDefault(const Constant('Nakuru'))();

  /// When the morning and evening rounds should be done by, as minutes after
  /// midnight in phone time (600 = 10:00 AM). After this, Home shows "Check"
  /// if the round is not done. Defaults live in data/round_times.dart.
  IntColumn get morningDueMinute =>
      integer().withDefault(const Constant(600)).check(morningDueMinute.isBetweenValues(0, 1439))();
  IntColumn get eveningDueMinute =>
      integer().withDefault(const Constant(1200)).check(eveningDueMinute.isBetweenValues(0, 1439))();

  /// Morning must come before evening, or "late" makes no sense.
  @override
  List<String> get customConstraints => ['CHECK (morning_due_minute < evening_due_minute)'];
}

/// A person on a farm and their role. No email or phone here: the email
/// stays in Entra, and userId links to it once sign-in is built.
class FarmMembers extends Table with SyncColumns {
  /// Same farmId as SyncColumns, plus a foreign key to Farms.
  @override
  TextColumn get farmId => text().references(Farms, #id)();

  /// Entra user id. Null until the person signs in for the first time.
  TextColumn get userId => text().nullable()();

  /// The farmer's real name, as they want it shown.
  TextColumn get displayName => text().withLength(min: 1, max: 60)();
  TextColumn get role => textEnum<MemberRole>()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// What the farm produces, for example broilers. Batches hang off this.
class Enterprises extends Table with SyncColumns {
  @override
  TextColumn get farmId => text().references(Farms, #id)();

  TextColumn get type => textEnum<EnterpriseType>()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// A user accepting the terms or privacy notice. Never edited: withdrawing
/// sets withdrawnAt, and a new version is a new row.
///
/// The owner accepts on first run, before the farm or their member row
/// exists. Those rows are saved "pending" (farmId and userId null, not
/// queued for sync) and copied into proper rows once the farm is set up.
/// See ConsentRepo.
class Consents extends Table with SyncColumns {
  @override
  TextColumn get farmId => text().nullable()();

  /// The farm_member.id who accepted. Null while pending.
  TextColumn get userId => text().nullable()();
  TextColumn get docType => textEnum<DocType>()();
  TextColumn get docVersion => text().withLength(min: 1, max: 20)();
  DateTimeColumn get acceptedAt => dateTime()();
  DateTimeColumn get withdrawnAt => dateTime().nullable()();
}

/// A batch of birds, for example 500 broilers placed on 1 April.
/// Birds alive is not stored: it is chicksIn minus deaths minus sold.
@DataClassName('Batch')
class Batches extends Table with SyncColumns {
  TextColumn get enterpriseId => text().references(Enterprises, #id)();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  DateTimeColumn get startDate => dateTime()();
  IntColumn get chicksIn => integer().check(chicksIn.isBiggerThanValue(0))();
  TextColumn get breed => text().withLength(max: 60).nullable()();

  /// Money is whole cents plus a currency code. Never a float.
  IntColumn get chickCostCents => integer().nullable().check(chickCostCents.isBiggerOrEqualValue(0))();
  TextColumn get currency => text().withLength(min: 3, max: 3).withDefault(const Constant('KES'))();
  TextColumn get priceUnit => textEnum<PriceUnit>().withDefault(Constant(PriceUnit.perKg.name))();
  IntColumn get targetPriceCents => integer().nullable().check(targetPriceCents.isBiggerOrEqualValue(0))();

  /// Deaths in one day that trigger an alert. 3 is a PLACEHOLDER until the vet sets it.
  IntColumn get alertDeathsDay =>
      integer().withDefault(const Constant(3)).check(alertDeathsDay.isBiggerOrEqualValue(1))();
  TextColumn get status => textEnum<BatchStatus>().withDefault(Constant(BatchStatus.active.name))();
  DateTimeColumn get endedAt => dateTime().nullable()();
}

/// One item on the morning or evening checklist. Stored as data so the
/// owner can edit the list, and a milking round later is just new rows.
@DataClassName('ChecklistItem')
class ChecklistTemplates extends Table with SyncColumns {
  TextColumn get enterpriseId => text().references(Enterprises, #id)();
  TextColumn get roundType => textEnum<RoundType>()();
  TextColumn get label => text().withLength(min: 1, max: 120)();
  TextColumn get answerType => textEnum<AnswerType>()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

/// A morning or evening round done by one person.
@DataClassName('Round')
class Rounds extends Table with SyncColumns {
  TextColumn get batchId => text().references(Batches, #id)();
  TextColumn get type => textEnum<RoundType>()();
  TextColumn get doneBy => text().references(FarmMembers, #id)();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get finishedAt => dateTime().nullable()();
  TextColumn get status => textEnum<RoundStatus>()();

  /// Optional note from the worker to the owner, for example "Feed is low".
  TextColumn get note => text().withLength(max: 280).nullable()();
}

/// One answer to one checklist item in a round.
class RoundChecks extends Table with SyncColumns {
  TextColumn get roundId => text().references(Rounds, #id)();
  TextColumn get templateItemId => text().references(ChecklistTemplates, #id)();

  /// "yes", a number or short text, depending on the item's answerType.
  TextColumn get answer => text().withLength(max: 120).nullable()();
  TextColumn get note => text().withLength(max: 280).nullable()();
}

/// Something that happened to a batch: deaths, sick birds, feed used,
/// a vaccine given, a weigh-in. APPEND-ONLY: never update a row. A mistake
/// is fixed with a new row, for example quantity -1 on a death event.
@DataClassName('Event')
class Events extends Table with SyncColumns {
  TextColumn get batchId => text().references(Batches, #id)();
  TextColumn get type => textEnum<EventType>()();

  /// Can be negative, for corrections.
  RealColumn get quantity => real()();

  /// birds, kg or g.
  TextColumn get unit => text().withLength(min: 1, max: 10)();

  /// Null for things done outside a round, like a weekly weigh-in.
  TextColumn get roundId => text().nullable().references(Rounds, #id)();
  TextColumn get recordedBy => text().references(FarmMembers, #id)();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get note => text().withLength(max: 280).nullable()();
}

/// One vaccine on the batch's plan. Due date = batch startDate + dayOfAge.
/// Copied from the PLACEHOLDER plan until the vet signs it off.
class VaccinePlans extends Table with SyncColumns {
  TextColumn get batchId => text().references(Batches, #id)();
  IntColumn get dayOfAge => integer().check(dayOfAge.isBiggerOrEqualValue(0))();
  TextColumn get vaccine => text().withLength(min: 1, max: 80)();

  /// For example drinking water or eye drop.
  TextColumn get route => text().withLength(max: 40).nullable()();
  BoolColumn get vetSignedOff => boolean().withDefault(const Constant(false))();
}

/// Money out. Owner only: never synced to workers' phones.
class Expenses extends Table with SyncColumns {
  /// Null for farm-wide costs, like a new drinker.
  TextColumn get batchId => text().nullable().references(Batches, #id)();
  TextColumn get category => textEnum<ExpenseCategory>()();
  IntColumn get amountCents => integer().check(amountCents.isBiggerOrEqualValue(0))();
  TextColumn get currency => text().withLength(min: 3, max: 3).withDefault(const Constant('KES'))();
  DateTimeColumn get spentAt => dateTime()();
  TextColumn get recordedBy => text().references(FarmMembers, #id)();
}

/// Birds sold. priceCents is per kg or per bird, as priceUnit says.
class Sales extends Table with SyncColumns {
  TextColumn get batchId => text().references(Batches, #id)();
  IntColumn get birds => integer().check(birds.isBiggerThanValue(0))();

  /// Needed when the buyer pays per kg (checked below).
  RealColumn get totalKg => real().nullable().check(totalKg.isBiggerThanValue(0))();
  IntColumn get priceCents => integer().check(priceCents.isBiggerOrEqualValue(0))();
  TextColumn get priceUnit => textEnum<PriceUnit>()();
  TextColumn get currency => text().withLength(min: 3, max: 3).withDefault(const Constant('KES'))();
  TextColumn get buyerName => text().withLength(max: 80).nullable()();
  DateTimeColumn get soldAt => dateTime()();

  @override
  List<String> get customConstraints => ["CHECK (price_unit <> 'perKg' OR total_kg IS NOT NULL)"];
}

/// Changes waiting to be pushed to the server. Written in the same
/// transaction as the change itself (used from Sprint 2, sent from Sprint 4).
/// Not synced, so it does not use [SyncColumns].
@DataClassName('OutboxEntry')
class Outbox extends Table {
  /// Idempotency key: a retry with the same changeId is applied once.
  TextColumn get changeId => text().clientDefault(newId)();
  TextColumn get entityTable => text()();
  TextColumn get rowId => text()();

  /// 'upsert' or 'delete'.
  TextColumn get op => text()();

  /// The row as JSON at the time of the change.
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {changeId};
}
