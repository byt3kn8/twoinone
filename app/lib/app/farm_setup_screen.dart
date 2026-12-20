import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/counties.dart';
import '../data/repos/farm_repo.dart';
import '../data/round_times.dart';
import '../data/tables.dart';
import '../l10n/app_localizations.dart';
import 'providers.dart';
import 'theme.dart';

/// Max lengths match the columns in data/tables.dart, so the database never
/// rejects what the form accepted.
const _farmNameMax = 80;
const _personNameMax = 60;

/// First run step 2 (#15): the owner names the farm, picks the county and
/// adds the people who work there. One tap on Save writes it all in one
/// transaction. StartGate is watching the farm table, so once the farm row
/// exists the app moves on to New batch by itself.
class FarmSetupScreen extends ConsumerStatefulWidget {
  const FarmSetupScreen({super.key});

  @override
  ConsumerState<FarmSetupScreen> createState() => _FarmSetupScreenState();
}

class _FarmSetupScreenState extends ConsumerState<FarmSetupScreen> {
  final _form = GlobalKey<FormState>();
  final _farmName = TextEditingController();
  final _ownerName = TextEditingController();
  String _county = defaultCounty;
  final _people = <NewMember>[];
  RoundTimes _times = RoundTimes.defaults;
  bool _saving = false;

  @override
  void dispose() {
    _farmName.dispose();
    _ownerName.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final formOk = _form.currentState?.validate() ?? false;
    if (!formOk || !_times.isValid) return;
    setState(() => _saving = true);
    try {
      // No actorProvider here: nobody exists on the farm yet. createFarm
      // makes the owner first and stamps every row with the owner's id.
      await FarmRepo(ref.read(databaseProvider), deviceId: ref.read(deviceIdProvider)).createFarm(
        farmName: _farmName.text.trim(),
        ownerName: _ownerName.text.trim(),
        county: _county,
        workers: List.of(_people),
        roundTimes: _times,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).saveFailed)));
    } finally {
      // On success StartGate swaps this screen out, so it may be gone.
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addPerson() async {
    final person = await showDialog<NewMember>(context: context, builder: (_) => const _AddPersonDialog());
    if (person != null) setState(() => _people.add(person));
  }

  Future<void> _pickTime({required bool morning}) async {
    final current = morning ? _times.morning : _times.evening;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    final minute = picked.hour * 60 + picked.minute;
    setState(
      () => _times = morning
          ? RoundTimes(morning: minute, evening: _times.evening)
          : RoundTimes(morning: _times.morning, evening: minute),
    );
  }

  /// DEBUG ONLY: fills the form with test data and saves. Not a real farm
  /// or real people. Other tests use this to get past first run quickly.
  Future<void> _debugFill() async {
    _farmName.text = 'Test farm';
    _ownerName.text = 'Test owner';
    setState(
      () => _people
        ..clear()
        ..add((name: 'Test worker', role: MemberRole.worker)),
    );
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          // A scroll view with a Column, not a ListView: a ListView only builds
          // the rows on screen, and Form.validate() skips fields not built.
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.farmSetupTitle, style: text.headlineMedium?.copyWith(color: FarmColors.leaf)),
                const SizedBox(height: 4),
                Text(l.farmSetupIntro, style: text.bodyMedium),
                // Debug builds only, kept at the top so tests can reach it
                // without scrolling.
                if (kDebugMode)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(onPressed: _saving ? null : _debugFill, child: Text(l.debugFillTestData)),
                  ),
                const SizedBox(height: 24),
                TextFormField(
                  key: const Key('farmName'),
                  controller: _farmName,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: _field(l.farmNameLabel, hint: l.farmNameHint),
                  validator: (v) => _checkName(l, v, empty: l.farmNameRequired, max: _farmNameMax),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('ownerName'),
                  controller: _ownerName,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: _field(l.ownerNameLabel, help: l.ownerNameHelp),
                  validator: (v) => _checkName(l, v, empty: l.ownerNameRequired, max: _personNameMax),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  key: const Key('county'),
                  initialValue: _county,
                  decoration: _field(l.countyLabel),
                  items: [for (final c in kenyaCounties) DropdownMenuItem(value: c, child: Text(c))],
                  onChanged: (c) => setState(() => _county = c ?? defaultCounty),
                ),
                const SizedBox(height: 28),
                Text(l.raiseLabel, style: text.titleMedium),
                const SizedBox(height: 8),
                _EnterpriseChoice(l),
                const SizedBox(height: 28),
                Text(l.roundTimesLabel, style: text.titleMedium),
                const SizedBox(height: 4),
                Text(l.roundTimesHelp, style: text.bodyMedium),
                const SizedBox(height: 8),
                _TimeRow(
                  key: const Key('morningDue'),
                  label: l.morningDueLabel,
                  minute: _times.morning,
                  icon: Icons.wb_sunny_outlined,
                  onTap: () => _pickTime(morning: true),
                ),
                _TimeRow(
                  key: const Key('eveningDue'),
                  label: l.eveningDueLabel,
                  minute: _times.evening,
                  icon: Icons.nightlight_outlined,
                  onTap: () => _pickTime(morning: false),
                ),
                if (!_times.isValid)
                  Text(l.roundTimesOrder, style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
                const SizedBox(height: 28),
                Text(l.peopleLabel, style: text.titleMedium),
                const SizedBox(height: 4),
                if (_people.isEmpty) Text(l.peopleNone, style: text.bodyMedium),
                for (final (i, p) in _people.indexed)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline, color: FarmColors.leaf),
                    title: Text(p.name),
                    subtitle: Text(_roleName(l, p.role)),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: l.removePerson(p.name),
                      onPressed: () => setState(() => _people.removeAt(i)),
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _addPerson,
                  icon: const Icon(Icons.person_add_alt),
                  label: Text(l.addWorker),
                ),
                const SizedBox(height: 8),
                Text(l.emailInvitesSoon, style: text.bodySmall),
                const SizedBox(height: 32),
                FilledButton(
                  key: const Key('saveFarm'),
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3))
                      : Text(l.saveFarm),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration _field(String label, {String? hint, String? help}) => InputDecoration(
  labelText: label,
  hintText: hint,
  helperText: help,
  filled: true,
  fillColor: Colors.white,
  border: const OutlineInputBorder(),
);

/// Plain-English checks. Returns null when the name is fine.
String? _checkName(AppLocalizations l, String? value, {required String empty, required int max}) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return empty;
  if (v.length > max) return l.nameTooLong(max);
  return null;
}

String _roleName(AppLocalizations l, MemberRole role) => switch (role) {
  MemberRole.owner => l.roleOwner,
  MemberRole.supervisor => l.roleSupervisor,
  MemberRole.worker => l.roleWorker,
};

/// One round time: a label and the time, shown in the phone's 12 or 24
/// hour style. Tapping it opens the time picker.
class _TimeRow extends StatelessWidget {
  const _TimeRow({super.key, required this.label, required this.minute, required this.icon, required this.onTap});

  final String label;
  final int minute;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: kTapHeight,
      leading: Icon(icon, color: FarmColors.leaf),
      title: Text(label),
      trailing: Text(time, style: Theme.of(context).textTheme.titleMedium),
      onTap: onTap,
    );
  }
}

/// Broilers is the only choice in v0.1. The others show the farm where the
/// app is going, but cannot be picked yet.
class _EnterpriseChoice extends StatelessWidget {
  const _EnterpriseChoice(this.l);

  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(label: Text(l.enterpriseBroilers), selected: true, onSelected: (_) {}),
        for (final name in [l.enterpriseLayers, l.enterpriseDairy, l.enterprisePigs])
          ChoiceChip(label: Text(l.comingLater(name)), selected: false, onSelected: null),
      ],
    );
  }
}

/// Name and job for one person. Returns the person, or null on Cancel.
class _AddPersonDialog extends StatefulWidget {
  const _AddPersonDialog();

  @override
  State<_AddPersonDialog> createState() => _AddPersonDialogState();
}

class _AddPersonDialogState extends State<_AddPersonDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  MemberRole _role = MemberRole.worker;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _add() {
    if (!(_form.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop<NewMember>((name: _name.text.trim(), role: _role));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.addWorker),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('workerName'),
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: _field(l.workerNameLabel),
              validator: (v) => _checkName(l, v, empty: l.workerNameRequired, max: _personNameMax),
            ),
            const SizedBox(height: 16),
            Text(l.roleLabel, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<MemberRole>(
              segments: [
                ButtonSegment(value: MemberRole.worker, label: Text(l.roleWorker)),
                ButtonSegment(value: MemberRole.supervisor, label: Text(l.roleSupervisor)),
              ],
              selected: {_role},
              onSelectionChanged: (s) => setState(() => _role = s.first),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.cancel)),
        FilledButton(
          onPressed: _add,
          style: FilledButton.styleFrom(minimumSize: const Size(96, kTapHeight)),
          child: Text(l.add),
        ),
      ],
    );
  }
}
