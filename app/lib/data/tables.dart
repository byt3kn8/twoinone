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

enum BirdType { broiler, layer, kienyeji }

enum FlockStatus { active, sold, closed }

/// One daily entry is one row. Totals are sums, so two people logging the
/// same day never conflict.
enum EntryKind { feed, water, deaths, eggs, weight }

enum HealthEventKind { vaccine, treatment, observation }

/// Status only moves forward: pending -> done, or pending -> missed.
enum ReminderStatus { pending, done, missed }

enum ExpenseCategory { feed, chicks, vaccine, medicine, transport, labour, equipment, other }

enum SaleItem { birds, eggs, manure, other }

// ---- Tables ----

/// The farm. Location is county and ward only, never GPS (data minimisation).
/// For this table, farmId is the same value as id.
class Farms extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get county => text().withLength(max: 40).nullable()();
  TextColumn get ward => text().withLength(max: 40).nullable()();
}

/// A batch of birds, for example 500 broilers placed on 1 April.
class Flocks extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get birdType => textEnum<BirdType>()();
  TextColumn get breed => text().withLength(max: 60).nullable()();
  TextColumn get hatchery => text().withLength(max: 80).nullable()();
  DateTimeColumn get startDate => dateTime()();
  IntColumn get chicksPlaced => integer().check(chicksPlaced.isBiggerThanValue(0))();
  TextColumn get status => textEnum<FlockStatus>().withDefault(Constant(FlockStatus.active.name))();
}

/// Feed, water, deaths, eggs or a weight sample. Append-only.
class DailyEntries extends Table with SyncColumns {
  TextColumn get flockId => text().references(Flocks, #id)();
  DateTimeColumn get entryDate => dateTime()();
  TextColumn get kind => textEnum<EntryKind>()();

  /// Feed in kg, water in litres, deaths and eggs as counts, weight in grams.
  RealColumn get quantity => real().check(quantity.isBiggerOrEqualValue(0))();
  TextColumn get note => text().withLength(max: 280).nullable()();
}

/// A vaccine, treatment or observation.
class HealthEvents extends Table with SyncColumns {
  TextColumn get flockId => text().references(Flocks, #id)();
  DateTimeColumn get eventDate => dateTime()();
  TextColumn get kind => textEnum<HealthEventKind>()();
  TextColumn get product => text().withLength(max: 80).nullable()();
  TextColumn get dose => text().withLength(max: 80).nullable()();
  TextColumn get reminderId => text().nullable().references(Reminders, #id)();
  TextColumn get note => text().withLength(max: 280).nullable()();
}

/// A dose or care reminder, made from the vet-approved template when a
/// flock is created.
class Reminders extends Table with SyncColumns {
  TextColumn get flockId => text().references(Flocks, #id)();
  TextColumn get title => text().withLength(min: 1, max: 120)();

  /// Which template step made this reminder, for example "newcastle_1".
  TextColumn get templateKey => text().withLength(max: 60).nullable()();
  DateTimeColumn get dueDate => dateTime()();
  TextColumn get status => textEnum<ReminderStatus>().withDefault(Constant(ReminderStatus.pending.name))();
  DateTimeColumn get doneAt => dateTime().nullable()();
}

/// Money out, in KES. Stored as whole cents to avoid rounding errors.
class Expenses extends Table with SyncColumns {
  TextColumn get flockId => text().nullable().references(Flocks, #id)();
  DateTimeColumn get spentOn => dateTime()();
  TextColumn get category => textEnum<ExpenseCategory>()();
  IntColumn get amountCents => integer().check(amountCents.isBiggerOrEqualValue(0))();
  TextColumn get description => text().withLength(max: 140).nullable()();
}

/// Money in, in KES cents.
class Sales extends Table with SyncColumns {
  TextColumn get flockId => text().nullable().references(Flocks, #id)();
  DateTimeColumn get soldOn => dateTime()();
  TextColumn get item => textEnum<SaleItem>()();
  RealColumn get quantity => real().check(quantity.isBiggerOrEqualValue(0))();
  IntColumn get amountCents => integer().check(amountCents.isBiggerOrEqualValue(0))();
  TextColumn get note => text().withLength(max: 140).nullable()();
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
