import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme.dart';

/// A big 0-9 keypad, easier than the phone keyboard with wet or gloved
/// hands. It does not hold the number: it tells the parent which key was
/// pressed, and the parent works out the new value with [applyKey].
class NumberPad extends StatelessWidget {
  const NumberPad({super.key, required this.onKey});

  /// '0' to '9', 'back' or 'clear'.
  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['clear', '0', 'back'],
    ];
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (final (i, key) in row.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _Key(keyName: key, onTap: () => onKey(key)),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// The new value after pressing [key] on a pad showing [value].
/// Numbers stop at [max] so a slip cannot record 50000 dead birds.
int applyKey(int value, String key, {int max = 9999}) {
  final next = switch (key) {
    'back' => value ~/ 10,
    'clear' => 0,
    _ => value * 10 + int.parse(key),
  };
  return next > max ? value : next;
}

class _Key extends StatelessWidget {
  const _Key({required this.keyName, required this.onTap});

  final String keyName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final child = switch (keyName) {
      'back' => Icon(Icons.backspace_outlined, semanticLabel: l.padDelete),
      'clear' => Icon(Icons.clear, semanticLabel: l.padClear),
      _ => Text(keyName, style: Theme.of(context).textTheme.headlineSmall),
    };
    return SizedBox(
      height: kTapHeight + 8,
      // icon-rule: a number key's digit is its label.
      child: OutlinedButton(
        key: Key('pad-$keyName'),
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: BorderSide(color: FarmColors.leaf.withValues(alpha: 0.3)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: child,
      ),
    );
  }
}
