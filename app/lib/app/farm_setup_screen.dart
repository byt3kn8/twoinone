import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/counties.dart';
import '../data/repos/farm_repo.dart';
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
  bool _saving = false;

  @override
  void dispose() {
    _farmName.dispose();
    _ownerName.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      // No actorProvider here: nobody exists on the farm yet. createFarm
      // makes the owner first and stamps every row with the owner's id.
      await FarmRepo(ref.read(databaseProvider), deviceId: ref.read(deviceIdProvider)).createFarm(
        farmName: _farmName.text.trim(),
        ownerName: _ownerName.text.trim(),
        county: _county,
        workers: List.of(_people),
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
                    child: TextButton.icon(
                      onPressed: _saving ? null : _debugFill,
                      icon: const Icon(Icons.bug_report_outlined),
                      label: Text(l.debugFillTestData),
                    ),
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
                FilledButton.icon(
                  key: const Key('saveFarm'),
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 3))
                      : const Icon(Icons.check),
                  label: Text(l.saveFarm),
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
        TextButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
          label: Text(l.cancel),
        ),
        FilledButton.icon(
          onPressed: _add,
          style: FilledButton.styleFrom(minimumSize: const Size(96, kTapHeight)),
          icon: const Icon(Icons.person_add_alt),
          label: Text(l.add),
        ),
      ],
    );
  }
}
