import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/batch_day.dart';
import '../../data/tables.dart';
import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../theme.dart';
import 'morning_round_screen.dart';
import 'round_providers.dart';

/// The worker's Round tab: today's status and the button that starts the
/// morning round.
class MorningRoundTab extends ConsumerWidget {
  const MorningRoundTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final batch = ref.watch(activeBatchProvider).value;
    if (batch == null) {
      return Center(child: Text(l.roundNoBatch, style: text.bodyLarge));
    }
    final today = ref.watch(todayMorningRoundProvider(batch.id)).value;
    final done = today?.status == RoundStatus.done;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(l.morningRoundTitle, style: text.headlineMedium?.copyWith(color: FarmColors.leaf)),
        const SizedBox(height: 4),
        Text(l.roundBatchDay(batch.name, batchDay(batch.startDate, DateTime.now())), style: text.titleMedium),
        const SizedBox(height: 16),
        if (done)
          Card(
            child: ListTile(
              leading: const Icon(Icons.check_circle, color: FarmColors.leaf, size: 32),
              title: Text(
                l.roundDoneToday(
                  MaterialLocalizations.of(context)
                      .formatTimeOfDay(TimeOfDay.fromDateTime(today!.finishedAt ?? today.startedAt)),
                ),
                style: text.titleMedium,
              ),
            ),
          )
        else ...[
          if (today?.status == RoundStatus.paused) ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.pause_circle_outline, color: FarmColors.alertDark, size: 32),
                title: Text(l.roundPausedToday, style: text.bodyLarge),
              ),
            ),
            const SizedBox(height: 16),
          ],
          FilledButton.icon(
            key: const Key('startMorningRound'),
            icon: const Icon(Icons.wb_sunny_outlined),
            label: Text(l.roundStart),
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => MorningRoundScreen(batch: batch))),
          ),
          const SizedBox(height: 8),
          Text(l.roundStartHint, style: text.bodyMedium),
        ],
      ],
    );
  }
}
