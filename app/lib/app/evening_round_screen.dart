import 'package:drift/drift.dart' hide Batch, Column;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/repos/round_repo.dart';
import '../data/tables.dart';
import '../l10n/app_localizations.dart';
import '../l10n/checklist_labels.dart';
import 'providers.dart';
import 'theme.dart';

/// The evening items for this batch's enterprise, in checklist order.
/// Watched, so an owner edit to the list shows up straight away.
final _eveningItemsProvider = StreamProvider.autoDispose.family<List<ChecklistItem>, Batch>((ref, batch) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.checklistTemplates)
        ..where(
          (t) =>
              t.enterpriseId.equals(batch.enterpriseId) &
              t.roundType.equalsValue(RoundType.evening) &
              t.active &
              t.deletedAt.isNull(),
        )
        ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
      .watch();
});

/// Deaths already saved for this batch today (phone's local day), from
/// the morning round and any earlier evening round. Corrections are
/// negative rows, so a plain sum gives the true count.
final _deathsTodayProvider = StreamProvider.autoDispose.family<int, Batch>((ref, batch) {
  final db = ref.watch(databaseProvider);
  final now = DateTime.now();
  final dayStart = DateTime(now.year, now.month, now.day);
  final dayEnd = dayStart.add(const Duration(days: 1));
  final total = db.events.quantity.sum();
  final query = db.selectOnly(db.events)
    ..addColumns([total])
    ..where(
      db.events.batchId.equals(batch.id) &
          db.events.type.equalsValue(EventType.death) &
          db.events.deletedAt.isNull() &
          db.events.occurredAt.isBiggerOrEqualValue(dayStart) &
          db.events.occurredAt.isSmallerThanValue(dayEnd),
    );
  return query.map((row) => (row.read(total) ?? 0).round()).watchSingle();
});

/// Evening round: deaths since morning, then the lock-up jobs.
/// Everything is saved on the phone, so it works with no signal.
class EveningRoundScreen extends ConsumerWidget {
  const EveningRoundScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final batch = ref.watch(activeBatchProvider).value;
    if (batch == null) return Center(child: Text(l.eveningNoBatch));

    final items = ref.watch(_eveningItemsProvider(batch));
    final deathsToday = ref.watch(_deathsTodayProvider(batch));
    // Watched (not just read on save) so who is saving is loaded already.
    final actor = ref.watch(actorProvider);
    if (actor == null) return const Center(child: CircularProgressIndicator());
    return switch ((items, deathsToday)) {
      (AsyncData(value: final items), AsyncData(value: final saved)) => _EveningForm(
        // A new batch starts a fresh form.
        key: ValueKey(batch.id),
        batch: batch,
        items: items,
        savedDeathsToday: saved,
      ),
      (AsyncError(), _) || (_, AsyncError()) => Center(child: Text(l.dbOpenError)),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _EveningForm extends ConsumerStatefulWidget {
  const _EveningForm({super.key, required this.batch, required this.items, required this.savedDeathsToday});

  final Batch batch;
  final List<ChecklistItem> items;
  final int savedDeathsToday;

  @override
  ConsumerState<_EveningForm> createState() => _EveningFormState();
}

class _EveningFormState extends ConsumerState<_EveningForm> {
  final _deaths = TextEditingController(text: '0');
  final _ticked = <String>{};
  DateTime? _startedAt;
  bool _saving = false;
  bool _saved = false;

  /// The first number item on the evening list is the deaths count. The
  /// rest are the lock-up jobs (ticks).
  ChecklistItem? get _deathItem => widget.items.where((i) => i.answerType == AnswerType.number).firstOrNull;
  List<ChecklistItem> get _jobs => widget.items.where((i) => i.answerType == AnswerType.tick).toList();

  int get _enteredDeaths => int.tryParse(_deaths.text) ?? 0;

  @override
  void dispose() {
    _deaths.dispose();
    super.dispose();
  }

  /// The round starts at the first tap, not when the tab is opened.
  void _touch() => _startedAt ??= DateTime.now();

  void _setDeaths(int n) {
    _touch();
    setState(() => _deaths.text = '${n.clamp(0, 9999)}');
  }

  Future<void> _save() async {
    final actor = ref.read(actorProvider);
    if (actor == null) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final deaths = _enteredDeaths;
    final deathItem = _deathItem;
    try {
      await RoundRepo(ref.read(databaseProvider), actor).saveRound(
        batch: widget.batch,
        type: RoundType.evening,
        startedAt: _startedAt ?? now,
        finishedAt: now,
        checks: [
          if (deathItem != null) CheckAnswer(deathItem.id, answer: '$deaths'),
          for (final job in _jobs) CheckAnswer(job.id, answer: _ticked.contains(job.id) ? 'yes' : 'no'),
        ],
        events: [if (deaths > 0) RoundEvent(EventType.death, deaths.toDouble())],
      );
      if (mounted) setState(() => _saved = true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).eveningSaveFailed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _startAgain() => setState(() {
    _saved = false;
    _startedAt = null;
    _ticked.clear();
    _deaths.text = '0';
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // Once saved, the deaths are in savedDeathsToday, so don't add them twice.
    final deathsToday = widget.savedDeathsToday + (_saved ? 0 : _enteredDeaths);
    final alert = deathsToday >= widget.batch.alertDeathsDay;
    final jobs = _jobs;

    if (_saved) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l.eveningSavedTitle, style: text.headlineSmall?.copyWith(color: FarmColors.leaf)),
          const SizedBox(height: 8),
          Text(l.eveningSavedBody, style: text.bodyLarge),
          const SizedBox(height: 16),
          _DeathsTodayLine(deathsToday: deathsToday),
          if (alert) ...[const SizedBox(height: 16), _VetAlert(level: widget.batch.alertDeathsDay)],
          const SizedBox(height: 24),
          OutlinedButton(onPressed: _startAgain, child: Text(l.eveningStartAgain)),
        ],
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.eveningTitle, style: text.headlineSmall?.copyWith(color: FarmColors.leaf)),
          const SizedBox(height: 4),
          Text(l.eveningIntro, style: text.bodyLarge),
          const SizedBox(height: 24),

          // 1. Deaths since morning.
          Text(_deathItem == null ? l.eveningDeadCount : checklistLabel(l, _deathItem!.label), style: text.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              _CountButton(
                key: const Key('deathsMinus'),
                icon: Icons.remove,
                tooltip: l.eveningLess,
                onPressed: _enteredDeaths > 0 ? () => _setDeaths(_enteredDeaths - 1) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  key: const Key('deathsField'),
                  controller: _deaths,
                  textAlign: TextAlign.center,
                  style: text.headlineMedium,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  onTap: () => _deaths.selection = TextSelection(baseOffset: 0, extentOffset: _deaths.text.length),
                  onChanged: (_) => setState(_touch),
                ),
              ),
              const SizedBox(width: 12),
              _CountButton(
                key: const Key('deathsPlus'),
                icon: Icons.add,
                tooltip: l.eveningMore,
                onPressed: () => _setDeaths(_enteredDeaths + 1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _DeathsTodayLine(deathsToday: deathsToday),
          if (alert) ...[const SizedBox(height: 12), _VetAlert(level: widget.batch.alertDeathsDay)],
          const SizedBox(height: 32),

          // 2. Lock-up jobs.
          Text(l.eveningLockUp, style: text.titleMedium),
          Text(l.eveningJobsDone(_ticked.length, jobs.length), style: text.bodyMedium),
          const SizedBox(height: 8),
          for (final job in jobs)
            CheckboxListTile(
              value: _ticked.contains(job.id),
              title: Text(checklistLabel(l, job.label), style: text.bodyLarge),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              minTileHeight: kTapHeight,
              onChanged: (on) => setState(() {
                _touch();
                on == true ? _ticked.add(job.id) : _ticked.remove(job.id);
              }),
            ),
          const SizedBox(height: 24),
          FilledButton(key: const Key('saveEvening'), onPressed: _saving ? null : _save, child: Text(l.eveningSave)),
          if (_ticked.length < jobs.length) ...[
            const SizedBox(height: 8),
            Text(l.eveningUnticked, style: text.bodySmall, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}

class _CountButton extends StatelessWidget {
  const _CountButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: kTapHeight + 8,
    child: IconButton.filledTonal(onPressed: onPressed, tooltip: tooltip, icon: Icon(icon, size: 32)),
  );
}

class _DeathsTodayLine extends StatelessWidget {
  const _DeathsTodayLine({required this.deathsToday});

  final int deathsToday;

  @override
  Widget build(BuildContext context) =>
      Text(AppLocalizations.of(context).eveningDeathsToday(deathsToday), style: Theme.of(context).textTheme.bodyLarge);
}

/// Red box with an icon AND words, so it works for colour-blind readers too.
class _VetAlert extends StatelessWidget {
  const _VetAlert({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('vetAlert'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: FarmColors.alert.withValues(alpha: 0.12),
          border: Border.all(color: FarmColors.alert, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.warning_amber_rounded, color: FarmColors.alert, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.eveningAlertTitle, style: text.titleMedium?.copyWith(color: FarmColors.alertDark)),
                  const SizedBox(height: 4),
                  Text(l.eveningAlertBody(level), style: text.bodyMedium?.copyWith(color: FarmColors.alertDark)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
