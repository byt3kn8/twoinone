import 'package:drift/drift.dart' hide Column;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/batch_defaults.dart';
import '../data/database.dart';
import '../data/repos/batch_repo.dart';
import '../data/seed.dart';
import '../data/tables.dart';
import '../l10n/app_localizations.dart';
import 'providers.dart';
import 'theme.dart';

/// First run step 3, and later "start a new batch" for the owner.
///
/// Saving writes the batch and its placeholder vaccine plan. There is no
/// Navigator.push afterwards: StartGate watches the active batch, so it
/// moves on to the app by itself once the row exists.
class NewBatchStep extends ConsumerStatefulWidget {
  const NewBatchStep({super.key});

  @override
  ConsumerState<NewBatchStep> createState() => _NewBatchStepState();
}

class _NewBatchStepState extends ConsumerState<NewBatchStep> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _chicks = TextEditingController();
  final _breed = TextEditingController();
  final _chickCost = TextEditingController();
  final _target = TextEditingController(text: '${BatchDefaults.targetKes(BatchDefaults.priceUnit)}');
  final _alert = TextEditingController(text: '${BatchDefaults.alertDeathsDay}');

  DateTime _arrival = _today();
  PriceUnit _unit = BatchDefaults.priceUnit;
  bool _saving = false;

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _suggestName();
  }

  /// Fills in "Batch N" once we know how many batches came before.
  /// Leaves the field alone if the owner already typed something.
  Future<void> _suggestName() async {
    final farm = ref.read(farmProvider).value;
    final actor = ref.read(actorProvider);
    if (farm == null || actor == null) return;
    final repo = BatchRepo(ref.read(databaseProvider), actor);
    final enterprise = await repo.broilers(farm.id);
    final count = await repo.batchCount(enterprise.id);
    if (!mounted || _name.text.isNotEmpty) return;
    _name.text = AppLocalizations.of(context).batchDefaultName(count + 1);
  }

  @override
  void dispose() {
    for (final c in [_name, _chicks, _breed, _chickCost, _target, _alert]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Switching per kg / per bird swaps the target price to that unit's
  /// default, unless the owner already typed their own price.
  void _setUnit(PriceUnit unit) {
    setState(() {
      if (_target.text == '${BatchDefaults.targetKes(_unit)}') {
        _target.text = '${BatchDefaults.targetKes(unit)}';
      }
      _unit = unit;
    });
  }

  Future<void> _pickDate() async {
    final today = _today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _arrival,
      firstDate: today.subtract(const Duration(days: 60)),
      lastDate: today.add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => _arrival = picked);
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final actor = ref.read(actorProvider);
    final farm = ref.read(farmProvider).value;
    if (actor == null || farm == null) return;

    setState(() => _saving = true);
    try {
      final repo = BatchRepo(ref.read(databaseProvider), actor);
      final enterprise = await repo.broilers(farm.id);
      final cost = int.tryParse(_chickCost.text);
      final breed = _breed.text.trim();
      await repo.createBatch(
        BatchesCompanion.insert(
          farmId: farm.id,
          enterpriseId: enterprise.id,
          name: _name.text.trim(),
          startDate: _arrival,
          chicksIn: int.parse(_chicks.text),
          breed: Value(breed.isEmpty ? null : breed),
          chickCostCents: Value(cost == null ? null : kesToCents(cost)),
          currency: const Value(BatchDefaults.currency),
          priceUnit: Value(_unit),
          targetPriceCents: Value(kesToCents(int.parse(_target.text))),
          alertDeathsDay: Value(int.parse(_alert.text)),
        ),
      );
      // Done. StartGate sees the new batch and shows the app.
    } on ActiveBatchExists catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l.batchAlreadyActive(e.batch.name))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.saveFailed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final dateText = MaterialLocalizations.of(context).formatMediumDate(_arrival);
    const gap = SizedBox(height: 16);

    String? wholeKes(String? v, {required bool required}) {
      if (v == null || v.isEmpty) return required ? l.moneyInvalid : null;
      return int.tryParse(v) == null ? l.moneyInvalid : null;
    }

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          // A Column in a scroll view, not a ListView: a ListView only builds
          // the rows on screen, and a field that isn't built is skipped by
          // validate(). Short forms like this one should build every field.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.newBatchTitle, style: text.headlineMedium?.copyWith(color: FarmColors.leaf)),
                const SizedBox(height: 24),
                TextFormField(
                  key: const Key('batchName'),
                  controller: _name,
                  maxLength: 80,
                  decoration: InputDecoration(labelText: l.batchNameLabel, counterText: ''),
                  validator: (v) => (v == null || v.trim().isEmpty) ? l.batchNameRequired : null,
                ),
                gap,
                _DateField(label: l.batchArrivalLabel, value: dateText, onTap: _pickDate),
                gap,
                TextFormField(
                  key: const Key('batchChicks'),
                  controller: _chicks,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                  decoration: InputDecoration(labelText: l.batchChicksLabel),
                  validator: (v) => (int.tryParse(v ?? '') ?? 0) > 0 ? null : l.batchChicksError,
                ),
                gap,
                TextFormField(
                  key: const Key('batchBreed'),
                  controller: _breed,
                  maxLength: 60,
                  decoration: InputDecoration(
                    labelText: l.batchBreedLabel,
                    hintText: l.batchBreedHint,
                    counterText: '',
                  ),
                ),
                gap,
                _MoneyField(
                  fieldKey: const Key('batchChickCost'),
                  controller: _chickCost,
                  label: l.batchChickCostLabel,
                  prefix: l.kesPrefix,
                  validator: (v) => wholeKes(v, required: false),
                ),
                const SizedBox(height: 24),
                Text(l.batchSellLabel, style: text.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<PriceUnit>(
                  key: const Key('priceUnit'),
                  segments: [
                    ButtonSegment(value: PriceUnit.perKg, label: Text(l.priceUnitPerKg)),
                    ButtonSegment(value: PriceUnit.perBird, label: Text(l.priceUnitPerBird)),
                  ],
                  selected: {_unit},
                  onSelectionChanged: (s) => _setUnit(s.first),
                  style: const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size.fromHeight(kTapHeight))),
                ),
                gap,
                _MoneyField(
                  fieldKey: const Key('batchTargetPrice'),
                  controller: _target,
                  label: l.batchTargetPriceLabel,
                  prefix: l.kesPrefix,
                  suffix: _unit == PriceUnit.perKg ? l.priceUnitPerKg : l.priceUnitPerBird,
                  helper: l.batchTargetPriceHelp,
                  validator: (v) => wholeKes(v, required: true),
                ),
                gap,
                TextFormField(
                  key: const Key('batchAlert'),
                  controller: _alert,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                  decoration: InputDecoration(labelText: l.batchAlertLabel, helperText: l.batchAlertHelp),
                  validator: (v) => (int.tryParse(v ?? '') ?? 0) >= 1 ? null : l.batchAlertError,
                ),
                const SizedBox(height: 24),
                const _VaccinePlanCard(),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const Key('saveBatch'),
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.check),
                  label: Text(l.saveBatch),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('batchArrival'),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.calendar_today_outlined)),
        child: Text(value),
      ),
    );
  }
}

/// Whole shillings only. Saved as cents (KES 85 -> 8500) with currency KES.
class _MoneyField extends StatelessWidget {
  const _MoneyField({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.prefix,
    required this.validator,
    this.suffix,
    this.helper,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final String prefix;
  final String? suffix;
  final String? helper;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: fieldKey,
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
      decoration: InputDecoration(labelText: label, prefixText: prefix, suffixText: suffix, helperText: helper),
      validator: validator,
    );
  }
}

/// The placeholder plan every new batch gets, so the owner sees it before
/// saving. The badge stays until the vet signs the plan off.
class _VaccinePlanCard extends StatelessWidget {
  const _VaccinePlanCard();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(l.vaccinePlanTitle, style: text.titleMedium)),
                Container(
                  key: const Key('notVetSignedBadge'),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: FarmColors.alert.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(l.notVetSigned, style: text.labelMedium?.copyWith(color: FarmColors.alertDark)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final v in placeholderVaccinePlan)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.vaccines_outlined, color: FarmColors.leaf),
                title: Text(v.vaccine),
                subtitle: Text(v.route),
              ),
            Text(l.vaccinePlanPlaceholderNote, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}
