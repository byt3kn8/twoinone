import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/flock_stats.dart';
import '../l10n/app_localizations.dart';
import 'batch_card.dart';
import 'flock_providers.dart';
import 'theme.dart';
import 'weigh_birds_screen.dart';

/// My Flock: numbers for the batch and its vaccine plan. Broilers only in
/// v0.1; Layers and Kienyeji are shown greyed so farmers see what's coming.
class MyFlockScreen extends ConsumerWidget {
  const MyFlockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final summary = ref.watch(flockSummaryProvider);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const _EnterpriseTabs(),
        const SizedBox(height: 20),
        switch (summary) {
          AsyncData(value: final FlockSummary s) => _FlockBody(s),
          AsyncData() => Text(l.noActiveBatch),
          AsyncError() => Text(l.dbOpenError, style: const TextStyle(color: FarmColors.alert)),
          _ => const LinearProgressIndicator(),
        },
      ],
    );
  }
}

/// Broilers selected; the others can't be picked yet.
class _EnterpriseTabs extends StatelessWidget {
  const _EnterpriseTabs();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(label: Text(l.flockBroilers), selected: true, onSelected: (_) {}),
        // onSelected: null makes a chip disabled (greyed, not tappable).
        ChoiceChip(label: Text(l.flockTabLater(l.flockLayers)), selected: false, onSelected: null),
        ChoiceChip(label: Text(l.flockTabLater(l.flockKienyeji)), selected: false, onSelected: null),
      ],
    );
  }
}

class _FlockBody extends StatelessWidget {
  const _FlockBody(this.s);

  final FlockSummary s;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final w = s.latestWeight;
    final stats = [
      (l.statDay, l.batchDayOf(s.day, kMarketDay)),
      (l.statChicksIn, '${s.batch.chicksIn}'),
      (l.birdsAliveLabel, '${s.birdsAlive}'),
      (l.statDeathsTotal, '${s.deathsTotal}'),
      (l.statMortality, l.percentValue(s.mortalityPercent.toStringAsFixed(1))),
      (l.statSold, '${s.soldTotal}'),
      (
        l.statAvgWeight,
        w == null
            ? l.avgWeightNone
            : l.avgWeightValue(
                w.quantity.toStringAsFixed(0),
                MaterialLocalizations.of(context).formatMediumDate(w.occurredAt),
              ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(s.batch.name, style: text.headlineSmall?.copyWith(color: FarmColors.leaf)),
        Text(l.daysToMarket(s.daysToMarket), style: text.bodyLarge),
        const SizedBox(height: 16),
        Text(l.flockStatsTitle, style: text.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (final (label, value) in stats)
                ListTile(
                  dense: true,
                  title: Text(label, style: text.bodyMedium),
                  trailing: Text(value, style: text.titleSmall),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          key: const Key('weighBirdsButton'),
          icon: const Icon(Icons.scale_outlined),
          onPressed: () => WeighBirdsScreen.open(context, s.batch),
          label: Text(l.weighBirds),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: Text(l.vaccinePlanTitle, style: text.titleMedium)),
            if (s.placeholderPlan) const PlaceholderTag(),
          ],
        ),
        const SizedBox(height: 8),
        if (s.plan.isEmpty)
          Text(l.vaccinePlanEmpty)
        else
          Card(
            child: Column(
              children: [for (final v in s.plan) _VaccineRow(v, day: s.dayOf(v), today: s.day)],
            ),
          ),
      ],
    );
  }
}

class _VaccineRow extends StatelessWidget {
  const _VaccineRow(this.v, {required this.day, required this.today});

  final VaccinePlan v;

  /// The batch day this vaccine is due.
  final int day;
  final int today;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final isToday = day == today;
    final isPast = day < today;
    final route = v.route;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: isToday ? FarmColors.maize : FarmColors.leaf.withValues(alpha: isPast ? 0.1 : 0.15),
        foregroundColor: FarmColors.ink,
        child: Text(day.toString(), style: text.labelLarge),
      ),
      title: Text(
        v.vaccine,
        style: text.bodyMedium?.copyWith(color: isPast ? FarmColors.ink.withValues(alpha: 0.5) : null),
      ),
      subtitle: route == null ? null : Text(route, style: text.bodySmall),
      trailing: isToday
          ? Text(l.vaccineToday, style: text.labelLarge?.copyWith(color: FarmColors.alertDark))
          : isPast
          ? Text(l.vaccinePast, style: text.labelMedium)
          : Text(l.vaccineDayLabel(day), style: text.labelMedium),
    );
  }
}
