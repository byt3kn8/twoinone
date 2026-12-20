import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/flock_stats.dart';
import '../data/repos/event_repo.dart';
import '../l10n/app_localizations.dart';
import 'flock_providers.dart';
import 'providers.dart';
import 'theme.dart';

/// Weekly weigh-in (#28): how many birds were weighed and their average in
/// grams. Saves one `weight` event, outside any round. Per-kg prices need
/// this number to turn a price per kg into money per bird.
class WeighBirdsScreen extends ConsumerStatefulWidget {
  const WeighBirdsScreen({super.key, required this.batch});

  final Batch batch;

  /// Opens the screen over the current tab.
  static Future<void> open(BuildContext context, Batch batch) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => WeighBirdsScreen(batch: batch)));

  @override
  ConsumerState<WeighBirdsScreen> createState() => _WeighBirdsScreenState();
}

class _WeighBirdsScreenState extends ConsumerState<WeighBirdsScreen> {
  final _form = GlobalKey<FormState>();
  final _birds = TextEditingController(text: '$kWeighSampleBirds');
  final _grams = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _birds.dispose();
    _grams.dispose();
    super.dispose();
  }

  /// A whole number above 0, or null. "0", "" and "007"-style junk that
  /// parses to 0 all fail.
  static int? _positive(String? v) {
    final n = int.tryParse(v ?? '');
    return n != null && n > 0 ? n : null;
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final actor = ref.read(actorProvider);
    if (actor == null) return;

    setState(() => _saving = true);
    try {
      final birds = _positive(_birds.text)!;
      await EventRepo(ref.read(databaseProvider), actor).recordWeight(
        batch: widget.batch,
        averageGrams: _positive(_grams.text)!.toDouble(),
        weighedAt: ref.read(clockProvider)(),
        note: l.weighNote(birds),
      );
      messenger.showSnackBar(SnackBar(content: Text(l.weighSaved)));
      navigator.pop();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.saveFailed)));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final digits = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)];

    return Scaffold(
      appBar: AppBar(title: Text(l.weighTitle)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.batch.name, style: text.titleLarge?.copyWith(color: FarmColors.leaf)),
                const SizedBox(height: 8),
                Text(l.weighHint, style: text.bodyLarge),
                const SizedBox(height: 24),
                TextFormField(
                  key: const Key('weighBirdsCount'),
                  controller: _birds,
                  keyboardType: TextInputType.number,
                  inputFormatters: digits,
                  decoration: InputDecoration(labelText: l.weighBirdsCountLabel),
                  validator: (v) => _positive(v) == null ? l.weighBirdsCountError : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('weighAverageGrams'),
                  controller: _grams,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: digits,
                  decoration: InputDecoration(
                    labelText: l.weighAverageLabel,
                    hintText: l.weighAverageHint,
                    suffixText: l.gramsSuffix,
                  ),
                  validator: (v) => _positive(v) == null ? l.weighAverageError : null,
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  key: const Key('saveWeighIn'),
                  icon: const Icon(Icons.scale_outlined),
                  onPressed: _saving ? null : _save,
                  label: Text(l.weighSave),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
