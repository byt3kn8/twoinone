import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twoinone/app/providers.dart';
import 'package:twoinone/data/database.dart';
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

  /// Starts the app on an empty, in-memory database (a fresh install).
  Future<void> startApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db), deviceIdProvider.overrideWithValue('test-phone')],
        child: const TwoinoneApp(),
      ),
    );
    await settle(tester);
    // Drift closes watched queries on a short timer. Remove the app and let
    // that timer run before the test ends, or the test framework complains.
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(db.close);
    });
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await settle(tester);
  }

  /// Fills the New batch form with the least it needs and saves.
  Future<void> saveNewBatch(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('batchChicks')), '500');
    await tester.ensureVisible(find.byKey(const Key('saveBatch')));
    await tapAndSettle(tester, find.byKey(const Key('saveBatch')));
  }

  /// Uses the debug buttons to get through first run with test data.
  Future<void> finishFirstRun(WidgetTester tester) async {
    await tapAndSettle(tester, find.text('Skip for now (debug)'));
    await tapAndSettle(tester, find.text('Fill with test data (debug)')); // farm
    await saveNewBatch(tester);
  }

  testWidgets('a fresh install opens on consent', (tester) async {
    await startApp(tester);
    expect(find.text('Before we start'), findsOneWidget);
    expect(find.text('Money'), findsNothing);
  });

  testWidgets('first run goes consent, farm setup, new batch, then the app', (tester) async {
    await startApp(tester);

    await tapAndSettle(tester, find.text('Skip for now (debug)'));
    expect(find.text('Set up your farm'), findsOneWidget);

    await tapAndSettle(tester, find.text('Fill with test data (debug)'));
    expect(find.text('Add your first batch'), findsOneWidget);

    await saveNewBatch(tester);
    // The person who set up the farm is the owner, so they get the owner app.
    for (final tab in ['Today', 'Dashboard', 'Rounds', 'Money']) {
      expect(find.text(tab), findsWidgets, reason: tab);
    }
  });

  testWidgets('a worker never sees the Money tab', (tester) async {
    await startApp(tester);
    await finishFirstRun(tester);

    await tapAndSettle(tester, find.byKey(const Key('debugMemberSwitch')));
    await tapAndSettle(tester, find.text('Test worker (Worker)'));

    for (final tab in ['Home', 'Flock', 'Round', 'Evening']) {
      expect(find.text(tab), findsWidgets, reason: tab);
    }
    expect(find.text('Money'), findsNothing);
    expect(find.text('Dashboard'), findsNothing);

    // Worker Home still shows the Sprint 1 database card.
    expect(find.text('Hello, farm'), findsOneWidget);
    expect(find.text('Batches saved: 1'), findsOneWidget);
  });
}
