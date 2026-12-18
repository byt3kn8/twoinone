import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/repos/batch_repo.dart';
import '../data/tables.dart';
import '../l10n/app_localizations.dart';
import 'farm_setup_screen.dart';
import 'providers.dart';
import 'shell.dart';
import 'theme.dart';

/// Decides the first screen from what is saved on the phone:
///
///   no consent  -> Consent (#26)
///   no farm     -> Farm setup (#15)
///   no batch    -> New batch (#16)
///   otherwise   -> the owner or worker app
///
/// Because the providers watch the database, saving a farm moves the user
/// on to the next step by itself. No Navigator.push needed for first run.
class StartGate extends ConsumerWidget {
  const StartGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final consent = ref.watch(consentDoneProvider);
    final farm = ref.watch(farmProvider);
    final batch = ref.watch(activeBatchProvider);
    final member = ref.watch(currentMemberProvider);

    for (final step in [consent, farm, batch, member]) {
      if (step.hasError) return const _OpenError();
      if (!step.hasValue) return const _Loading();
    }

    if (consent.value != true) return const ConsentStep();
    if (farm.value == null) return const FarmSetupStep();
    if (batch.value == null) return const NewBatchStep();

    final role = member.value?.role ?? MemberRole.worker;
    // Only the owner gets the owner app (with Money). Supervisors and
    // workers get the worker app.
    return role == MemberRole.owner ? const OwnerShell() : const WorkerShell();
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _OpenError extends StatelessWidget {
  const _OpenError();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Text(l.dbOpenError, style: const TextStyle(color: FarmColors.alert)),
      ),
    );
  }
}

/// A first-run step that another ticket will build. Shows what is coming,
/// and in debug builds a button to get past it with test data.
class _PlaceholderStep extends StatelessWidget {
  const _PlaceholderStep({required this.title, required this.ticket, required this.debugLabel, this.onDebug});

  final String title;
  final int ticket;
  final String debugLabel;
  final Future<void> Function()? onDebug;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(title, style: text.headlineMedium?.copyWith(color: FarmColors.leaf)),
              const SizedBox(height: 8),
              Text(l.stepBuiltInTicket(ticket), style: text.bodyLarge),
              const Spacer(),
              if (kDebugMode && onDebug != null) FilledButton(onPressed: onDebug, child: Text(debugLabel)),
            ],
          ),
        ),
      ),
    );
  }
}

class ConsentStep extends ConsumerWidget {
  const ConsentStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return _PlaceholderStep(
      title: l.consentTitle,
      ticket: 26,
      debugLabel: l.debugSkipStep,
      onDebug: () async => ref.read(debugConsentSkippedProvider.notifier).skip(),
    );
  }
}

/// Farm setup (#15). The screen lives in farm_setup_screen.dart.
class FarmSetupStep extends StatelessWidget {
  const FarmSetupStep({super.key});

  @override
  Widget build(BuildContext context) => const FarmSetupScreen();
}

class NewBatchStep extends ConsumerWidget {
  const NewBatchStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return _PlaceholderStep(
      title: l.newBatchTitle,
      ticket: 16,
      debugLabel: l.debugFillTestData,
      onDebug: () async {
        final actor = ref.read(actorProvider);
        final farm = ref.read(farmProvider).value;
        if (actor == null || farm == null) return;
        final db = ref.read(databaseProvider);
        final enterprise = await (db.select(db.enterprises)..where((e) => e.farmId.equals(farm.id))).getSingle();
        await BatchRepo(db, actor).createBatch(
          BatchesCompanion.insert(
            farmId: farm.id,
            enterpriseId: enterprise.id,
            name: 'Test batch',
            startDate: DateTime.now(),
            chicksIn: 500,
          ),
        );
      },
    );
  }
}
