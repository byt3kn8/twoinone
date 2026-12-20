import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/tables.dart';
import '../l10n/app_localizations.dart';
import 'consent_screen.dart';
import 'farm_setup_screen.dart';
import 'new_batch_screen.dart';
import 'providers.dart';
import 'shell.dart';
import 'theme.dart';

/// Decides the first screen from what is saved on the phone:
///
///   no consent  -> Consent (#26), asked again for a new doc version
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
    // Links first-run consent to the owner once the farm exists.
    ref.watch(consentClaimProvider);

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

/// Farm setup (#15). The screen lives in farm_setup_screen.dart.
class FarmSetupStep extends StatelessWidget {
  const FarmSetupStep({super.key});

  @override
  Widget build(BuildContext context) => const FarmSetupScreen();
}
