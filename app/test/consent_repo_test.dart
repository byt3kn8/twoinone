import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/data/repos/consent_repo.dart';
import 'package:twoinone/data/repos/farm_repo.dart';
import 'package:twoinone/data/sync_writer.dart';
import 'package:twoinone/data/tables.dart';

void main() {
  late AppDatabase db;
  late ConsentRepo repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ConsentRepo(db, deviceId: 'phone-1');
  });

  tearDown(() => db.close());

  Future<List<Consent>> allConsents() => db.select(db.consents).get();
  Future<int> outboxCount() => db.outbox.count().getSingle();

  test('first run saves two pending rows, not queued for sync', () async {
    expect(await repo.watchAccepted(null).first, isFalse);

    await repo.acceptAll(now: DateTime(2027, 1, 5, 7));

    final rows = await allConsents();
    expect(rows.map((r) => r.docType).toSet(), DocType.values.toSet());
    for (final r in rows) {
      expect(r.docVersion, currentConsentVersion);
      expect(r.acceptedAt, DateTime(2027, 1, 5, 7));
      expect(r.farmId, isNull);
      expect(r.userId, isNull);
    }
    expect(await outboxCount(), 0);
    expect(await repo.watchAccepted(null).first, isTrue);
  });

  test('after farm setup, pending rows move to the owner and get queued', () async {
    await repo.acceptAll(now: DateTime(2027, 1, 5, 7));
    final f = await FarmRepo(db, deviceId: 'phone-1').createFarm(farmName: 'Shamba la Mama', ownerName: 'Mama');
    final owner = Actor(memberId: f.owner.id, deviceId: 'phone-1');
    final outboxBefore = await outboxCount();

    await repo.claimPending(owner, farmId: f.farm.id);

    final rows = await allConsents();
    expect(rows, hasLength(2));
    for (final r in rows) {
      expect(r.farmId, f.farm.id);
      expect(r.userId, f.owner.id);
      expect(r.updatedBy, f.owner.id);
      // The original time is kept, not the claim time.
      expect(r.acceptedAt, DateTime(2027, 1, 5, 7));
    }
    expect(await outboxCount(), outboxBefore + 2);
    expect(await repo.watchAccepted(f.owner.id).first, isTrue);

    // Running it again does nothing.
    await repo.claimPending(owner, farmId: f.farm.id);
    expect(await allConsents(), hasLength(2));
  });

  test('consent is per person: the owner accepting does not cover a worker', () async {
    final f = await FarmRepo(db, deviceId: 'phone-1').createFarm(farmName: 'Shamba la Mama', ownerName: 'Mama');
    final owner = Actor(memberId: f.owner.id, deviceId: 'phone-1');
    final worker = await FarmRepo(
      db,
      deviceId: 'phone-1',
    ).addMember(owner, farmId: f.farm.id, name: 'Juma', role: MemberRole.worker);

    await repo.acceptAll(by: owner, farmId: f.farm.id);

    expect(await repo.watchAccepted(f.owner.id).first, isTrue);
    expect(await repo.watchAccepted(worker.id).first, isFalse);
  });

  test('an old version, a withdrawn one, or only one doc does not count', () async {
    Future<void> add(DocType type, String version, {DateTime? withdrawnAt}) => db
        .into(db.consents)
        .insert(
          ConsentsCompanion.insert(
            docType: type,
            docVersion: version,
            acceptedAt: DateTime(2027),
            withdrawnAt: Value(withdrawnAt),
          ),
        );

    // A new version means everyone is asked again.
    await add(DocType.terms, 'v-old');
    await add(DocType.privacy, 'v-old');
    expect(await repo.watchAccepted(null).first, isFalse);

    // Only the terms at the current version.
    await add(DocType.terms, currentConsentVersion);
    expect(await repo.watchAccepted(null).first, isFalse);

    // Privacy accepted but withdrawn.
    await add(DocType.privacy, currentConsentVersion, withdrawnAt: DateTime(2027, 2));
    expect(await repo.watchAccepted(null).first, isFalse);

    await add(DocType.privacy, currentConsentVersion);
    expect(await repo.watchAccepted(null).first, isTrue);
  });
}
