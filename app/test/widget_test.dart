import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twoinone/data/database.dart';
import 'package:twoinone/main.dart';

void main() {
  testWidgets('home screen says hello and shows database status', (tester) async {
    // An in-memory database is enough to check the screen.
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const TwoinoneApp(),
      ),
    );
    expect(find.text('Hello, farm'), findsOneWidget);

    // Let the database query finish.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    expect(find.text('Batches saved: 0'), findsOneWidget);
  });
}
