import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twoinone/app/providers.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/data/repos/farm_repo.dart';
import 'package:twoinone/data/tables.dart';
import 'package:twoinone/main.dart';

/// Lets the database queries finish, then redraws. Real database work
/// needs runAsync because widget tests use a fake clock.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));

  /// Starts a fresh install and accepts consent, so Farm setup is showing.
  Future<void> openFarmSetup(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db), deviceIdProvider.overrideWithValue('test-phone')],
        child: const TwoinoneApp(),
      ),
    );
    await settle(tester);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
    for (final key in ['consentTerms', 'consentPrivacy', 'consentContinue']) {
      await tester.tap(find.byKey(Key(key)));
      await settle(tester);
    }
    expect(find.text('Set up your farm'), findsOneWidget);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await settle(tester);
  }

  testWidgets('an empty farm name shows a plain-English error and saves nothing', (tester) async {
    await openFarmSetup(tester);

    await tap(tester, find.byKey(const Key('saveFarm')));

    expect(find.text('Please type the farm name.'), findsOneWidget);
    expect(find.text('Please type your name.'), findsOneWidget);
    final farms = await tester.runAsync(() => db.select(db.farms).get());
    expect(farms, isEmpty);
  });

  testWidgets('other farm types are shown as coming later', (tester) async {
    await openFarmSetup(tester);
    expect(find.text('Broilers'), findsOneWidget);
    expect(find.text('Layers (coming later)'), findsOneWidget);
  });

  testWidgets('saving creates the farm, owner and people, then moves to New batch', (tester) async {
    await openFarmSetup(tester);

    await tester.enterText(find.byKey(const Key('farmName')), '  Shamba la Mama ');
    await tester.enterText(find.byKey(const Key('ownerName')), 'Mama');

    // Add a supervisor through the dialog. An empty name is refused first.
    await tap(tester, find.text('Add a worker'));
    await tap(tester, find.text('Add'));
    expect(find.text('Please type their name.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('workerName')), 'Baba');
    await tap(tester, find.text('Supervisor'));
    await tap(tester, find.text('Add'));
    expect(find.text('Baba'), findsOneWidget);

    await tap(tester, find.byKey(const Key('saveFarm')));

    expect(find.text('Add your first batch'), findsOneWidget);

    final saved = await tester.runAsync(() async {
      final farm = await db.select(db.farms).getSingle();
      final members = await db.select(db.farmMembers).get();
      final enterprise = await db.select(db.enterprises).getSingle();
      return (farm: farm, members: members, enterprise: enterprise);
    });
    expect(saved!.farm.name, 'Shamba la Mama'); // trimmed
    expect(saved.farm.county, 'Nakuru'); // the default
    expect(saved.enterprise.type, EnterpriseType.broilers);
    expect(
      {for (final m in saved.members) m.displayName: m.role},
      {'Mama': MemberRole.owner, 'Baba': MemberRole.supervisor},
    );
  });

  test('createFarm saves workers in the same transaction, stamped by the owner', () async {
    final f = await FarmRepo(db, deviceId: 'phone-1').createFarm(
      farmName: 'Shamba',
      ownerName: 'Mama',
      county: 'Kiambu',
      workers: [(name: 'Juma', role: MemberRole.worker)],
    );
    expect(f.farm.county, 'Kiambu');
    expect(f.workers.single.displayName, 'Juma');
    expect(f.workers.single.updatedBy, f.owner.id);
    expect(f.workers.single.farmId, f.farm.id);
    await db.close();
  });
}
