import 'package:material_ui/material_ui.dart';

import '../data/flock_stats.dart';
import '../data/tables.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

/// Colour plus a word, never colour alone: some people can't tell red
/// from green, and a word still reads in bright sun.
class FlockStatusChip extends StatelessWidget {
  const FlockStatusChip(this.status, {super.key});

  final FlockStatus status;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (bg, fg, word, icon) = switch (status) {
      FlockStatus.ok => (FarmColors.leaf, Colors.white, l.flockStatusOk, Icons.check_circle),
      FlockStatus.check => (FarmColors.maize, FarmColors.ink, l.flockStatusCheck, Icons.schedule),
      FlockStatus.deaths => (FarmColors.alert, Colors.white, l.flockStatusDeaths, Icons.warning_amber),
    };
    return Container(
      key: Key('flockStatus-${status.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 6),
          Text(word, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg)),
        ],
      ),
    );
  }
}

/// Small tag for numbers the vet has not signed off yet.
class PlaceholderTag extends StatelessWidget {
  const PlaceholderTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: FarmColors.maize.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        AppLocalizations.of(context).placeholderVetTag,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: FarmColors.alertDark),
      ),
    );
  }
}

/// The batch at a glance, top of Home.
class BatchCard extends StatelessWidget {
  const BatchCard(this.s, {super.key});

  final FlockSummary s;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final overAlert = s.deathsToday >= s.alertLevel;
    final v = s.nextVaccine;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.batch.name, style: text.titleLarge?.copyWith(color: FarmColors.leaf)),
                      Text(l.batchDayOf(s.day, kMarketDay), style: text.bodyMedium),
                    ],
                  ),
                ),
                FlockStatusChip(s.status),
              ],
            ),
            const SizedBox(height: 16),
            Text(l.birdsAliveLabel, style: text.labelMedium),
            Text(s.birdsAlive.toString(), key: const Key('birdsAlive'), style: text.displaySmall),
            const SizedBox(height: 12),
            Text(
              l.deathsTodayOfAlert(s.deathsToday, s.alertLevel),
              style: text.titleSmall?.copyWith(color: overAlert ? FarmColors.alert : FarmColors.ink),
            ),
            if (s.placeholderPlan) ...[const SizedBox(height: 4), const PlaceholderTag()],
            const SizedBox(height: 4),
            Text(l.deathsYesterday(s.deathsYesterday), style: text.bodyMedium),
            const Divider(height: 28),
            Row(
              children: [
                const Icon(Icons.vaccines_outlined, color: FarmColors.leaf),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    v == null
                        ? l.vaccinePlanDone
                        : s.dayOf(v) == s.day
                        ? l.vaccineDueToday(v.vaccine)
                        : l.vaccineNext(s.dayOf(v), v.vaccine),
                    style: text.bodyMedium?.copyWith(
                      fontWeight: v != null && s.dayOf(v) == s.day ? FontWeight.w600 : null,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.storefront_outlined, color: FarmColors.leaf),
                const SizedBox(width: 8),
                Expanded(child: Text(l.daysToMarket(s.daysToMarket), style: text.bodyMedium)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Big round button with a tick when that round is done today.
class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.type, required this.done, required this.onPressed});

  final RoundType type;
  final bool done;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final label = type == RoundType.morning ? l.morningRoundButton : l.eveningRoundButton;
    final icon = type == RoundType.morning ? Icons.wb_sunny_outlined : Icons.nightlight_outlined;
    // icon-rule: the icon sits in the Row below, next to two lines of text.
    return OutlinedButton(
      key: Key('roundButton-${type.name}'),
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(kTapHeight + 16),
        backgroundColor: done ? FarmColors.leaf.withValues(alpha: 0.08) : Colors.white,
      ),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label),
                Text(done ? l.roundButtonDone : l.roundButtonNotDone, style: text.bodySmall),
              ],
            ),
          ),
          Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            key: Key('roundTick-${type.name}-${done ? 'done' : 'open'}'),
            color: done ? FarmColors.leaf : FarmColors.ink.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }
}
