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
  Set<Column<Object>> get primaryKey => {id};
}

// ---- Enums (stored as text, so the database stays readable) ----

enum MemberRole { owner, supervisor, worker }

/// Only broilers in v0.1. Layers or dairy later = a new value, not new tables.
enum EnterpriseType { broilers }

enum DocType { terms, privacy }

/// Buyers in Kenya usually quote live broilers per kg.
enum PriceUnit { perKg, perBird }

enum BatchStatus { active, sold, closed }

// ---- Tables ----

/// The farm. Location is county only, never GPS or ward (data minimisation).
/// For this table, farmId is the same value as id.
class Farms extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get county => text().withLength(max: 40).withDefault(const Constant('Nakuru'))();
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
class Consents extends Table with SyncColumns {
  TextColumn get userId => text()();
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
  Set<Column<Object>> get primaryKey => {changeId};
}
