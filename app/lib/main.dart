import 'package:drift/drift.dart' show TableOrViewStatements;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'data/database.dart';
import 'data/open_database.dart';
import 'l10n/app_localizations.dart';

/// The open farm database. main() fills this in; tests swap in their own.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

/// What the home screen shows: is the database encrypted, and how many
/// batches are stored.
final dbStatusProvider = FutureProvider<({String? cipher, int batches})>((ref) async {
  final db = ref.watch(databaseProvider);
  final cipher = await db.cipherVersion();
  final batches = await db.batches.count().getSingle();
  return (cipher: cipher, batches: batches);
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await openAppDatabase();
  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const TwoinoneApp(),
    ),
  );
}

class TwoinoneApp extends StatelessWidget {
  const TwoinoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // The task switcher title. Uses the strings file like every screen.
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      // Our own strings, plus Flutter's built-in ones (date pickers, back
      // button tooltips). The built-in ones come from material_ui, not the
      // older flutter_localizations classes. English only in v0.1: adding
      // lib/l10n/app_sw.arb later adds Kiswahili to supportedLocales.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32))),
      home: const HomeScreen(),
    );
  }
}

/// Sprint 1 "hello farm" screen. Real screens arrive in Sprint 2.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(dbStatusProvider);
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l.appTitle)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.homeGreeting, style: text.headlineMedium),
            const SizedBox(height: 4),
            Text(l.homeTagline, style: text.bodyLarge),
            const SizedBox(height: 24),
            switch (status) {
              AsyncData(:final value) => Card(
                  child: ListTile(
                    leading: Icon(value.cipher != null ? Icons.lock : Icons.lock_open),
                    title: Text(value.cipher != null ? l.dbEncrypted : l.dbNotEncrypted),
                    subtitle: Text(l.batchesSaved(value.batches)),
                  ),
                ),
              AsyncError() => Card(
                  child: ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: Text(l.dbOpenError),
                  ),
                ),
              _ => const LinearProgressIndicator(),
            },
          ],
        ),
      ),
    );
  }
}