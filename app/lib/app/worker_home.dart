import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/batch_day.dart';
import '../data/flock_stats.dart';
import '../data/tables.dart';
import '../l10n/app_localizations.dart';
import 'batch_card.dart';
import 'flock_providers.dart';
import 'providers.dart';
import 'shell.dart';
import 'theme.dart';
import 'weigh_birds_screen.dart';

/// Worker Home: the batch card, the two round buttons, then the database
/// status card from Sprint 1.
class WorkerHome extends ConsumerWidget {
  const WorkerHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(dbStatusProvider);
    final summary = ref.watch(flockSummaryProvider);
    final text = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(l.homeGreeting, style: text.headlineMedium?.copyWith(color: FarmColors.leaf)),
        const SizedBox(height: 4),
        Text(l.homeTagline, style: text.bodyLarge),
        const SizedBox(height: 24),
        switch (summary) {
          AsyncData(value: final FlockSummary s) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BatchCard(s),
              if (s.weighDue(now)) ...[const SizedBox(height: 12), WeighPrompt(s, now: now)],
              const SizedBox(height: 16),
              // The round tabs are 2 and 3 in the worker bar.
              RoundButton(type: RoundType.morning, done: s.morningDone, onPressed: () => openTab(context, 2)),
              const SizedBox(height: 12),
              RoundButton(type: RoundType.evening, done: s.eveningDone, onPressed: () => openTab(context, 3)),
            ],
          ),
          AsyncData() => Text(l.noActiveBatch, style: text.bodyLarge),
          AsyncError() => Text(l.dbOpenError, style: const TextStyle(color: FarmColors.alert)),
          _ => const LinearProgressIndicator(),
        },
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
            child: ListTile(leading: const Icon(Icons.error_outline), title: Text(l.dbOpenError)),
          ),
          _ => const LinearProgressIndicator(),
        },
      ],
    );
  }
}

/// Gentle nudge on Home when nobody has weighed a sample for a week (#28).
/// Maize, not red: it is a reminder, not an alarm.
class WeighPrompt extends StatelessWidget {
  const WeighPrompt(this.s, {super.key, required this.now});

  final FlockSummary s;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final w = s.latestWeight;
    return Card(
      key: const Key('weighPrompt'),
      color: FarmColors.maize.withValues(alpha: 0.18),
      child: ListTile(
        leading: const Icon(Icons.scale_outlined, color: FarmColors.ink),
        title: Text(
          w == null ? l.weighPromptFirst : l.weighPromptDays(batchDay(w.occurredAt, now) - 1),
          style: text.bodyMedium,
        ),
        trailing: TextButton(onPressed: () => WeighBirdsScreen.open(context, s.batch), child: Text(l.weighBirds)),
      ),
    );
  }
}
