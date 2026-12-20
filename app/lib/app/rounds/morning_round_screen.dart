import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/repos/round_repo.dart';
import '../../data/tables.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/checklist_labels.dart';
import '../providers.dart';
import '../theme.dart';
import 'morning_draft.dart';
import 'number_pad.dart';
import 'round_providers.dart';

/// Where the worker is in the round.
enum _Phase { steps, paused, saved }

const _stepCount = 5;

/// The morning round, one step per screen:
///
///   1 check-in + gear   2 footbath   3 dead, sick, feed
///   4 feed-water-comfort checklist   5 summary + save
///
/// Answers build up in a [MorningDraft] and are saved together on step 5,
/// in one transaction, so a half-done round never lands in the database.
class MorningRoundScreen extends ConsumerStatefulWidget {
  const MorningRoundScreen({super.key, required this.batch});

  final Batch batch;

  @override
  ConsumerState<MorningRoundScreen> createState() => _MorningRoundScreenState();
}

class _MorningRoundScreenState extends ConsumerState<MorningRoundScreen> {
  final _startedAt = DateTime.now();
  MorningDraft? _draft;
  int _step = 0;
  _Phase _phase = _Phase.steps;
  bool _saving = false;

  /// The "are you well?" answer. Only this widget holds it, and it is gone
  /// when the screen closes. It is never passed to a repo.
  bool _feltWell = false;

  /// Which box the number pad types into on step 3: dead or sick.
  bool _padOnDead = true;

  Batch get batch => widget.batch;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(morningItemsProvider(batch.enterpriseId));
    // Watched (not just read at save time) so the signed-in person is loaded
    // and ready before the worker taps Save or Not well.
    ref.watch(actorProvider);

    final Widget body;
    if (items.hasError) {
      body = Center(child: Text(l.dbOpenError));
    } else if (!items.hasValue) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      // Built once, from the checklist as it was when the round started.
      final draft = _draft ??= MorningDraft(items.value!);
      body = switch (_phase) {
        _Phase.paused => _EndView(
          icon: Icons.local_hospital_outlined,
          title: l.notWellTitle,
          body: l.notWellBody(ref.watch(ownerNameProvider) ?? l.theOwner),
        ),
        _Phase.saved => _EndView(icon: Icons.check_circle_outline, title: l.roundSaved),
        _Phase.steps => _stepView(l, draft),
      };
    }

    return PopScope(
      // The system back button goes to the previous step, not out of the round.
      canPop: _phase != _Phase.steps || _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.morningRoundTitle),
          bottom: _phase == _Phase.steps
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(28),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Row(
                      children: [
                        Text(l.roundStepOf(_step + 1, _stepCount)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: (_step + 1) / _stepCount,
                            color: FarmColors.leaf,
                            backgroundColor: FarmColors.leaf.withValues(alpha: 0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        ),
        body: SafeArea(child: body),
      ),
    );
  }

  Widget _stepView(AppLocalizations l, MorningDraft draft) {
    final (title, children, canGoOn) = switch (_step) {
      0 => (l.roundCheckInTitle, _checkIn(l, draft), _feltWell && draft.gearDone),
      1 => (l.footbathTitle, _footbath(l, draft), draft.footbathDone),
      2 => (l.countTitle, _count(l, draft), true),
      3 => (l.comfortTitle, _comfort(l, draft), true),
      _ => (l.summaryTitle, _summary(l, draft), !_saving),
    };
    final isLast = _step == _stepCount - 1;
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: text.headlineMedium?.copyWith(color: FarmColors.leaf)),
                const SizedBox(height: 12),
                ...children,
              ],
            ),
          ),
        ),
        // Step 1 shows Next only once the worker said they are well.
        if (_step > 0 || _feltWell)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: FilledButton.icon(
              key: const Key('roundNext'),
              onPressed: canGoOn ? (isLast ? () => _save(draft) : () => setState(() => _step++)) : null,
              icon: Icon(isLast ? Icons.check : Icons.arrow_forward),
              label: Text(isLast ? l.roundSave : l.roundNext),
            ),
          ),
      ],
    );
  }

  // ---- Step 1: check-in + gear ----

  List<Widget> _checkIn(AppLocalizations l, MorningDraft draft) {
    final text = Theme.of(context).textTheme;
    return [
      Text(l.roundCheckInQuestion, style: text.titleLarge),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: _feltWell ? null : () => setState(() => _feltWell = true),
        icon: Icon(_feltWell ? Icons.check : Icons.sentiment_satisfied_alt),
        label: Text(l.roundCheckInWell),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _saving ? null : _pause,
        style: OutlinedButton.styleFrom(
          foregroundColor: FarmColors.alertDark,
          side: const BorderSide(color: FarmColors.alertDark, width: 1.5),
        ),
        icon: const Icon(Icons.sick_outlined),
        label: Text(l.roundCheckInNotWell),
      ),
      const SizedBox(height: 8),
      Text(l.roundCheckInPrivacy, style: text.bodySmall),
      if (_feltWell && draft.gearItem != null) ...[
        const SizedBox(height: 24),
        Text(l.gearHint, style: text.bodyLarge),
        const SizedBox(height: 8),
        _TickTile(item: draft.gearItem!, draft: draft, onChanged: () => setState(() {})),
      ],
    ];
  }

  /// "Not well": save a paused round with NO answers, so the owner can see
  /// the round needs cover, then show who to ask. The health answer itself
  /// is never written anywhere.
  Future<void> _pause() async {
    final ok = await _write(
      (repo) =>
          repo.saveRound(batch: batch, type: RoundType.morning, startedAt: _startedAt, status: RoundStatus.paused),
    );
    if (ok && mounted) setState(() => _phase = _Phase.paused);
  }

  // ---- Step 2: footbath ----

  List<Widget> _footbath(AppLocalizations l, MorningDraft draft) => [
    Text(l.footbathHint, style: Theme.of(context).textTheme.bodyLarge),
    const SizedBox(height: 16),
    if (draft.footbathItem != null)
      _TickTile(item: draft.footbathItem!, draft: draft, onChanged: () => setState(() {})),
  ];

  // ---- Step 3: dead and sick count, feed ----

  List<Widget> _count(AppLocalizations l, MorningDraft draft) {
    final text = Theme.of(context).textTheme;
    final alertAt = batch.alertDeathsDay;
    return [
      Text(l.countHint, style: text.bodyLarge),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: _CounterBox(
              key: const Key('countDead'),
              label: l.checkDeadCount,
              value: draft.dead,
              selected: _padOnDead,
              onTap: () => setState(() => _padOnDead = true),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _CounterBox(
              key: const Key('countSick'),
              label: l.checkSickCount,
              value: draft.sick,
              selected: !_padOnDead,
              onTap: () => setState(() => _padOnDead = false),
            ),
          ),
        ],
      ),
      if (draft.dead >= alertAt) ...[
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: FarmColors.alert.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: FarmColors.alertDark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l.deathAlert(draft.dead), style: text.bodyLarge?.copyWith(color: FarmColors.alertDark)),
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 16),
      NumberPad(
        onKey: (key) => setState(() {
          // A count can never be more birds than the batch started with.
          if (_padOnDead) {
            draft.dead = applyKey(draft.dead, key, max: batch.chicksIn);
          } else {
            draft.sick = applyKey(draft.sick, key, max: batch.chicksIn);
          }
        }),
      ),
      const SizedBox(height: 4),
      // Placeholder for v0.2 photo proof. Kept visible so the flow is ready.
      OutlinedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.photo_camera_outlined),
        label: Text(l.photoComingSoon),
      ),
      const SizedBox(height: 24),
      Text(l.feedUsedLabel, style: text.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final bags in feedBagChoices)
            ChoiceChip(
              key: Key('feed-$bags'),
              label: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: Text(bags == 0 ? l.feedNone : bagsLabel(bags), style: text.titleMedium),
              ),
              selected: draft.feedBags == bags,
              selectedColor: FarmColors.maize.withValues(alpha: 0.5),
              onSelected: (_) => setState(() => draft.feedBags = bags),
            ),
        ],
      ),
    ];
  }

  // ---- Step 4: feed, water, comfort ----

  List<Widget> _comfort(AppLocalizations l, MorningDraft draft) => [
    Text(l.comfortHint, style: Theme.of(context).textTheme.bodyLarge),
    const SizedBox(height: 12),
    for (final item in draft.comfortItems)
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: switch (item.answerType) {
          AnswerType.tick => _TickTile(item: item, draft: draft, onChanged: () => setState(() {})),
          // Items an owner may add later, like "Water meter reading".
          AnswerType.number || AnswerType.text => TextFormField(
            key: Key('answer-${item.id}'),
            initialValue: draft.textAnswer(item),
            maxLength: 120,
            keyboardType: item.answerType == AnswerType.number ? TextInputType.number : TextInputType.text,
            inputFormatters: [if (item.answerType == AnswerType.number) FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: checklistLabel(l, item.label),
              filled: true,
              fillColor: Colors.white,
              border: const OutlineInputBorder(),
            ),
            onChanged: (v) => draft.setText(item, v),
          ),
        },
      ),
  ];

  // ---- Step 5: summary + save ----

  List<Widget> _summary(AppLocalizations l, MorningDraft draft) {
    final owner = ref.watch(ownerNameProvider) ?? l.theOwner;
    final rows = <(String, String)>[];
    for (final item in draft.items) {
      final answer = draft.answerFor(item);
      final shown = switch (answer) {
        'yes' => l.answerYes,
        'no' => l.answerNo,
        null => '-',
        _ => answer,
      };
      rows.add((checklistLabel(l, item.label), shown));
      // Feed has no checklist item; show it right after the bird count.
      if (item.label == 'checkSickCount') rows.add(_feedRow(l, draft));
    }
    if (!draft.items.any((i) => i.label == 'checkSickCount')) rows.add(_feedRow(l, draft));

    final text = Theme.of(context).textTheme;
    return [
      Card(
        child: Column(
          children: [
            for (final (label, answer) in rows)
              ListTile(
                title: Text(label, style: text.bodyLarge),
                trailing: Text(
                  answer,
                  style: text.titleMedium?.copyWith(
                    color: answer == l.answerNo ? FarmColors.alertDark : FarmColors.leaf,
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      TextFormField(
        key: const Key('roundNote'),
        initialValue: draft.note,
        maxLength: 280,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: l.noteToOwner(owner),
          filled: true,
          fillColor: Colors.white,
          border: const OutlineInputBorder(),
        ),
        onChanged: (v) => draft.note = v,
      ),
    ];
  }

  (String, String) _feedRow(AppLocalizations l, MorningDraft draft) => (
    l.feedUsedLabel,
    draft.feedBags == 0 ? l.feedNone : l.feedSummary(bagsLabel(draft.feedBags), draft.feedKg.toStringAsFixed(0)),
  );

  Future<void> _save(MorningDraft draft) async {
    final ok = await _write(
      (repo) => repo.saveRound(
        batch: batch,
        type: RoundType.morning,
        startedAt: _startedAt,
        finishedAt: DateTime.now(),
        checks: draft.toChecks(),
        events: draft.toEvents(),
        note: draft.cleanNote,
      ),
    );
    if (ok && mounted) setState(() => _phase = _Phase.saved);
  }

  /// Runs one save through the repo, stamped with whoever is using the app.
  Future<bool> _write(Future<Object?> Function(RoundRepo repo) save) async {
    final actor = ref.read(actorProvider);
    final messenger = ScaffoldMessenger.of(context);
    final error = AppLocalizations.of(context).roundSaveError;
    if (actor == null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return false;
    }
    setState(() => _saving = true);
    try {
      await save(RoundRepo(ref.read(databaseProvider), actor));
      return true;
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

/// A big tickable row for one checklist item.
class _TickTile extends StatelessWidget {
  const _TickTile({required this.item, required this.draft, required this.onChanged});

  final ChecklistItem item;
  final MorningDraft draft;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Card(
      child: CheckboxListTile(
        key: Key('tick-${item.label}'),
        minTileHeight: kTapHeight + 8,
        value: draft.isTicked(item),
        activeColor: FarmColors.leaf,
        title: Text(checklistLabel(l, item.label), style: Theme.of(context).textTheme.bodyLarge),
        onChanged: (on) {
          draft.setTicked(item, on ?? false);
          onChanged();
        },
      ),
    );
  }
}

/// One of the two count boxes on step 3. The selected one gets the pad.
class _CounterBox extends StatelessWidget {
  const _CounterBox({super.key, required this.label, required this.value, required this.selected, required this.onTap});

  final String label;
  final int value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? FarmColors.maize : FarmColors.leaf.withValues(alpha: 0.2),
          width: selected ? 3 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          child: Column(
            children: [
              Text(label, style: text.titleMedium),
              Text(value.toString(), style: text.displaySmall?.copyWith(color: FarmColors.leaf)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The last screen: saved, or paused because the worker is not well.
class _EndView extends StatelessWidget {
  const _EndView({required this.icon, required this.title, this.body});

  final IconData icon;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(icon, size: 72, color: FarmColors.leaf),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: text.headlineMedium?.copyWith(color: FarmColors.leaf),
          ),
          if (body != null) ...[
            const SizedBox(height: 12),
            Text(body!, textAlign: TextAlign.center, style: text.bodyLarge),
          ],
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.done),
            label: Text(l.roundClose),
          ),
        ],
      ),
    );
  }
}
