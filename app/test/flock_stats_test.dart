import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/data/flock_stats.dart';
import 'package:twoinone/data/repos/batch_repo.dart';
import 'package:twoinone/data/repos/event_repo.dart';
import 'package:twoinone/data/repos/farm_repo.dart';
import 'package:twoinone/data/repos/round_repo.dart';
import 'package:twoinone/data/round_times.dart';
import 'package:twoinone/data/sync_writer.dart';
import 'package:twoinone/data/tables.dart';

void main() {
  group('birdsAlive', () {
    test('is chicks in minus deaths minus sold', () {
      expect(birdsAlive(chicksIn: 500, deaths: [2, 1], sold: [100]), 397);
    });

    test('a correction event (signed quantity) is counted', () {
      // 3 entered, really 2: the correction adds -1.
      expect(birdsAlive(chicksIn: 500, deaths: [3, -1], sold: []), 498);
    });

    test('never below zero', () {
      expect(birdsAlive(chicksIn: 10, deaths: [8], sold: [5]), 0);
    });
  });

  group('summarize with real repos', () {
    late AppDatabase db;
    late Actor owner;
    late Batch batch;
    final start = DateTime(2027, 4, 1, 8);

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      final f = await FarmRepo(db, deviceId: 'phone-1').createFarm(farmName: 'Shamba', ownerName: 'Mama');
      owner = Actor(memberId: f.owner.id, deviceId: 'phone-1');
      batch = await BatchRepo(db, owner).createBatch(
        BatchesCompanion.insert(
          farmId: f.farm.id,
          enterpriseId: f.enterprise.id,
          name: 'Batch 1',
          startDate: start,
          chicksIn: 500,
        ),
      );
    });

    tearDown(() => db.close());

    Future<FlockSummary> summary(DateTime now) async => summarize(
      batch: batch,
      deathEvents: await db.select(db.events).get(),
      soldBirds: const [],
      rounds: await db.select(db.rounds).get(),
      plan: await db.select(db.vaccinePlans).get(),
      now: now,
    );

    Future<Event> morningDeaths(DateTime at, double n) async {
      final round = await RoundRepo(db, owner).saveRound(
        batch: batch,
        type: RoundType.morning,
        startedAt: at,
        finishedAt: at,
        events: [RoundEvent(EventType.death, n)],
      );
      return (db.select(db.events)..where((e) => e.roundId.equals(round.id))).getSingle();
    }

    test('deaths today, yesterday, correction and status', () async {
      final day5 = DateTime(2027, 4, 5, 7);
      final day6 = DateTime(2027, 4, 6, 7);
      await morningDeaths(day5, 1);
      final today = await morningDeaths(day6, 3);

      var s = await summary(DateTime(2027, 4, 6, 9));
      expect(s.day, 6, reason: 'arrived 1 April, so 6 April is Day 6');
      expect(s.deathsToday, 3);
      expect(s.deathsYesterday, 1);
      expect(s.birdsAlive, 496);
      expect(s.status, FlockStatus.deaths, reason: '3 deaths meets the alert level of 3');
      expect(s.morningDone, isTrue);
      expect(s.eveningDone, isFalse);

      // The worker miscounted: really 2. The correction lands on the same day.
      await EventRepo(db, owner).correct(today, 2);
      s = await summary(DateTime(2027, 4, 6, 9));
      expect(s.deathsToday, 2);
      expect(s.birdsAlive, 497);
      expect(s.status, FlockStatus.ok);

      // After 8 PM with no evening round, the status turns to Check.
      s = await summary(DateTime(2027, 4, 6, 21));
      expect(s.status, FlockStatus.check);
    });

    test('morning round missing after 10 AM is Check', () async {
      final s = await summary(DateTime(2027, 4, 3, 11));
      expect(s.status, FlockStatus.check);
      expect((await summary(DateTime(2027, 4, 3, 9))).status, FlockStatus.ok);
    });

    test("the farm's own round times decide Check, to the minute", () async {
      const early = RoundTimes(morning: 7 * 60 + 30, evening: 18 * 60);
      Future<FlockStatus> at(int h, int m) async => summarize(
        batch: batch,
        deathEvents: const [],
        soldBirds: const [],
        rounds: const [],
        plan: const [],
        now: DateTime(2027, 4, 3, h, m),
        roundTimes: early,
      ).status;

      expect(await at(7, 29), FlockStatus.ok);
      expect(await at(7, 30), FlockStatus.check, reason: 'morning not done by 7:30 AM');
      // With the default 10 AM time the same moment is still fine.
      expect((await summary(DateTime(2027, 4, 3, 7, 30))).status, FlockStatus.ok);
    });

    test('next vaccine, placeholder flag and days to market', () async {
      var s = await summary(DateTime(2027, 4, 4)); // Day 4
      expect(s.nextVaccine?.dayOfAge, 10);
      expect(s.dayOf(s.nextVaccine!), 11);
      expect(s.placeholderPlan, isTrue, reason: 'seeded plan is not vet signed');
      expect(s.day, 4);
      expect(s.daysToMarket, 38);

      s = await summary(DateTime(2027, 4, 11)); // Day 11: booster (dayOfAge 10) due today
      expect(s.nextVaccine?.dayOfAge, 10);

      s = await summary(DateTime(2027, 4, 25)); // Day 25: plan done
      expect(s.nextVaccine, isNull);
      expect((await summary(DateTime(2027, 6, 1))).daysToMarket, 0);
    });
  });
}
