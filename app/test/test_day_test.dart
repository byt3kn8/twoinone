// The automated half of test day (#19). It walks the same path as the
// airplane-mode script in docs/manual-test.md, on an encrypted database
// file, then "restarts" the app by closing and reopening that file.
//
// It proves the data layer keeps everything across a restart. The manual
// script proves the screens and the real phone do too.
import 'dart:io';

import 'package:drift/drift.dart' hide Batch, isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/data/repos/batch_repo.dart';
import 'package:twoinone/data/repos/consent_repo.dart';
import 'package:twoinone/data/repos/event_repo.dart';
import 'package:twoinone/data/repos/farm_repo.dart';
import 'package:twoinone/data/repos/round_repo.dart';
import 'package:twoinone/data/sync_writer.dart';
import 'package:twoinone/data/tables.dart';

const testKey = '1f1e1d1c1b1a191817161514131211100f0e0d0c0b0a09080706050403020100'; // gitleaks:allow (test-only key)
const wrongKey = 'abababababababababababababababababababababababababababababababab'; // gitleaks:allow (test-only key)

AppDatabase openEncrypted(File file, String key) =>
    AppDatabase(NativeDatabase(file, setup: (db) => applyEncryptionKey(db, key)));

void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('twoinone_test_day');
    file = File('${dir.path}/twoinone.db');
  });

  tearDown(() => dir.delete(recursive: true));

  test('script steps 1 to 6 survive a restart, and birds alive is right', () async {
    const phone = 'test-phone';
    final arrived = DateTime(2027, 4, 1);
    final morning = DateTime(2027, 4, 3, 7, 0); // Day 3 (arrival day is Day 1)
    final evening = DateTime(2027, 4, 3, 19, 0);

    // ---- First run, no network involved anywhere ----
    final db = openEncrypted(file, testKey);
    final consents = ConsentRepo(db, deviceId: phone);

    // Step 1: accept terms and privacy before a farm exists.
    await consents.acceptAll();

    // Step 2: set up the farm with one worker, then claim the consent rows.
    final f = await FarmRepo(db, deviceId: phone).createFarm(
      farmName: 'Shamba la Mama',
      ownerName: 'Mama',
      county: 'Nyeri',
      workers: [(name: 'Baba', role: MemberRole.worker)],
    );
    final owner = Actor(memberId: f.owner.id, deviceId: phone);
    final worker = Actor(memberId: f.workers.single.id, deviceId: phone);
    await consents.claimPending(owner, farmId: f.farm.id);

    // Step 3: start a batch of 500 chicks.
    final batch = await BatchRepo(db, owner).createBatch(
      BatchesCompanion.insert(
        farmId: f.farm.id,
        enterpriseId: f.enterprise.id,
        name: 'Batch 1',
        startDate: arrived,
        chicksIn: 500,
      ),
    );

    // Step 4: morning round by the worker: 2 dead, 1 sick, 1 bag of feed.
    await RoundRepo(db, worker).saveRound(
      batch: batch,
      type: RoundType.morning,
      startedAt: morning,
      finishedAt: morning.add(const Duration(minutes: 4)),
      events: const [
        RoundEvent(EventType.death, 2),
        RoundEvent(EventType.sick, 1),
        RoundEvent(EventType.feedUsed, 50, unit: 'kg'),
      ],
    );

    // Step 5: evening round: 1 more dead.
    await RoundRepo(db, worker).saveRound(
      batch: batch,
      type: RoundType.evening,
      startedAt: evening,
      finishedAt: evening.add(const Duration(minutes: 3)),
      events: const [RoundEvent(EventType.death, 1)],
    );

    // Step 6: weigh a 10 bird sample.
    await EventRepo(db, owner).recordWeight(batch: batch, averageGrams: 180, weighedAt: evening);

    final queuedBefore = await db.outbox.count().getSingle();
    expect(await db.birdsAlive(batch.id), 497);
    await db.close();

    // ---- Step 7: restart (close the file, open it again with the same key) ----
    final again = openEncrypted(file, testKey);
    addTearDown(again.close);

    expect(await again.farms.count().getSingle(), 1);
    expect(await again.farmMembers.count().getSingle(), 2);
    expect(await again.batches.count().getSingle(), 1);
    expect(await again.rounds.count().getSingle(), 2);

    // Step 8: birds alive = 500 - 2 - 1. Sick birds are still alive.
    expect(await again.birdsAlive(batch.id), 497);

    final weights = await (again.select(again.events)..where((e) => e.type.equalsValue(EventType.weight))).get();
    expect(weights.single.quantity, 180);

    // Consent is still there for the owner, so the app won't ask again.
    expect(await ConsentRepo(again, deviceId: phone).watchAccepted(f.owner.id).first, isTrue);

    // Nothing was lost from the sync queue, and nothing was sent (no network).
    expect(await again.outbox.count().getSingle(), queuedBefore);
  });

  test('the same file will not open with another key', () async {
    final db = openEncrypted(file, testKey);
    await FarmRepo(db, deviceId: 'p').createFarm(farmName: 'Shamba', ownerName: 'Mama');
    await db.close();

    final header = String.fromCharCodes((await file.readAsBytes()).take(15));
    expect(header, isNot('SQLite format 3'));

    final wrong = openEncrypted(file, wrongKey);
    await expectLater(wrong.farms.count().getSingle(), throwsA(anything));
    await wrong.close();
  });
}
