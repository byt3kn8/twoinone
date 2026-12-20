import 'batch_day.dart';
import 'database.dart';
import 'tables.dart';

/// Broilers are usually sold around Day 42 (arrival = Day 1). PLACEHOLDER until the owner
/// sets a market day per batch (no column for it yet).
const kMarketDay = 42;

/// Until round times are stored (see #15 notes), a round counts as missed
/// after these hours of the day. PLACEHOLDER.
const kMorningDueHour = 10;
const kEveningDueHour = 20;

/// Weigh a sample of birds at least this often. Home nudges after that.
const kWeighEveryDays = 7;

/// Birds in a normal weigh-in sample (#28).
const kWeighSampleBirds = 10;

/// The word and colour on the Home batch card.
enum FlockStatus {
  /// Rounds done, deaths under the alert level.
  ok,

  /// A round is late (amber).
  check,

  /// Deaths today are at or above the alert level (red). Beats [check].
  deaths,
}

/// A date with the time cut off, in local time. Two DateTimes on the same
/// calendar day give the same value.
DateTime dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);

/// The batch day a vaccine is due. Due date = startDate + dayOfAge (see
/// tables.dart), turned into a batch day by [batchDay], so dayOfAge 0 is
/// Day 1.
int vaccineBatchDay(DateTime startDate, VaccinePlan v) =>
    batchDay(startDate, DateTime(startDate.year, startDate.month, startDate.day + v.dayOfAge));

/// Birds alive = chicks in - deaths - sold.
///
/// [deaths] are death event quantities. Corrections are extra events with a
/// signed quantity (3 entered, really 2, adds -1), so a plain sum is right.
/// Never below zero, even if someone over-counts.
int birdsAlive({required int chicksIn, required Iterable<double> deaths, required Iterable<int> sold}) {
  final dead = deaths.fold<double>(0, (a, b) => a + b).round();
  final out = sold.fold<int>(0, (a, b) => a + b);
  final alive = chicksIn - dead - out;
  return alive < 0 ? 0 : alive;
}

/// Death count on one calendar [day], corrections included.
int deathsOn(Iterable<Event> deathEvents, DateTime day) {
  final d = dateOnly(day);
  final total = deathEvents
      .where((e) => e.type == EventType.death && dateOnly(e.occurredAt) == d)
      .fold<double>(0, (a, e) => a + e.quantity);
  return total.round();
}

/// Was a round of [type] finished on [day]? Paused or missed rounds do not
/// count.
bool roundDoneOn(Iterable<Round> rounds, RoundType type, DateTime day) {
  final d = dateOnly(day);
  return rounds.any((r) => r.type == type && r.status == RoundStatus.done && dateOnly(r.startedAt) == d);
}

/// The newest weigh-in by [Event.occurredAt]. Saved at the same moment,
/// the one created last wins. Null when there are none.
Event? latestWeight(Iterable<Event> events) {
  Event? best;
  for (final e in events.where((e) => e.type == EventType.weight)) {
    if (best == null) {
      best = e;
      continue;
    }
    final c = e.occurredAt.compareTo(best.occurredAt);
    if (c > 0 || (c == 0 && e.createdAt.isAfter(best.createdAt))) best = e;
  }
  return best;
}

/// Everything the Home batch card and My Flock show, worked out once.
class FlockSummary {
  const FlockSummary({
    required this.batch,
    required this.day,
    required this.birdsAlive,
    required this.deathsTotal,
    required this.soldTotal,
    required this.deathsToday,
    required this.deathsYesterday,
    required this.morningDone,
    required this.eveningDone,
    required this.status,
    required this.nextVaccine,
    required this.plan,
    this.latestWeight,
  });

  final Batch batch;

  /// Batch day today, from [batchDay] (arrival day = Day 1).
  final int day;

  /// The batch day vaccine [v] is due. The plan stores days after arrival
  /// (0 = arrival), so its due date goes through [batchDay] too and the
  /// card and the plan always agree.
  int dayOf(VaccinePlan v) => vaccineBatchDay(batch.startDate, v);
  final int birdsAlive;
  final int deathsTotal;
  final int soldTotal;
  final int deathsToday;
  final int deathsYesterday;
  final bool morningDone;
  final bool eveningDone;
  final FlockStatus status;

  /// The vaccine due today, or the next one. Null when the plan is done.
  final VaccinePlan? nextVaccine;

  /// The whole plan, by day.
  final List<VaccinePlan> plan;

  /// The newest weigh-in (quantity = average grams), or null if the batch
  /// has never been weighed.
  final Event? latestWeight;

  /// True when nobody has weighed a sample for [kWeighEveryDays] days.
  /// Counts from arrival when there is no weigh-in yet, so a new batch is
  /// not nagged in its first week.
  bool weighDue(DateTime now) {
    final w = latestWeight;
    final daysSince = w == null ? day - 1 : batchDay(w.occurredAt, now) - 1;
    return daysSince >= kWeighEveryDays;
  }

  int get alertLevel => batch.alertDeathsDay;

  /// "About N days to market", counting to Day [kMarketDay]. Zero once
  /// the market day is reached.
  int get daysToMarket => day >= kMarketDay ? 0 : kMarketDay - day;

  /// True until the vet signs off every row of the plan. The 3/day alert
  /// level is a placeholder too, and has no sign-off column yet, so the
  /// screens tag both while this is true.
  bool get placeholderPlan => plan.isEmpty || plan.any((v) => !v.vetSignedOff);

  /// Deaths as a share of chicks in, 0 to 100.
  double get mortalityPercent => batch.chicksIn == 0 ? 0 : deathsTotal * 100 / batch.chicksIn;
}

/// Works out the [FlockSummary] from raw rows. Pure: no database, no clock,
/// so tests can pass any [now].
FlockSummary summarize({
  required Batch batch,
  required List<Event> deathEvents,
  required List<int> soldBirds,
  required List<Round> rounds,
  required List<VaccinePlan> plan,
  required DateTime now,
  List<Event> weightEvents = const [],
}) {
  final deaths = deathEvents.where((e) => e.type == EventType.death).toList();
  final today = dateOnly(now);
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  final day = batchDay(batch.startDate, now);

  final deathsToday = deathsOn(deaths, today);
  final morningDone = roundDoneOn(rounds, RoundType.morning, today);
  final eveningDone = roundDoneOn(rounds, RoundType.evening, today);

  final late = (now.hour >= kMorningDueHour && !morningDone) || (now.hour >= kEveningDueHour && !eveningDone);
  final status = deathsToday >= batch.alertDeathsDay
      ? FlockStatus.deaths
      : late
      ? FlockStatus.check
      : FlockStatus.ok;

  final sorted = [...plan]..sort((a, b) => a.dayOfAge.compareTo(b.dayOfAge));
  final next = sorted.where((v) => vaccineBatchDay(batch.startDate, v) >= day).firstOrNull;

  return FlockSummary(
    latestWeight: latestWeight(weightEvents),
    batch: batch,
    day: day,
    birdsAlive: birdsAlive(chicksIn: batch.chicksIn, deaths: deaths.map((e) => e.quantity), sold: soldBirds),
    deathsTotal: deaths.fold<double>(0, (a, e) => a + e.quantity).round(),
    soldTotal: soldBirds.fold<int>(0, (a, b) => a + b),
    deathsToday: deathsToday,
    deathsYesterday: deathsOn(deaths, yesterday),
    morningDone: morningDone,
    eveningDone: eveningDone,
    status: status,
    nextVaccine: next,
    plan: sorted,
  );
}
