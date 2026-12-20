import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:twoinone/app/theme.dart';

/// Checks the style tokens in docs/design-tokens.md, so the theme and the
/// doc can't drift apart without a test failing.
void main() {
  group('style tokens', () {
    final theme = farmTheme();

    test('five colours', () {
      expect(FarmColors.cream, const Color(0xFFF7F2E7));
      expect(FarmColors.leaf, const Color(0xFF2F5D3A));
      expect(FarmColors.maize, const Color(0xFFE2B23C));
      expect(FarmColors.alert, const Color(0xFFC2412D));
      expect(FarmColors.ink, const Color(0xFF2A2418));
      expect(theme.scaffoldBackgroundColor, FarmColors.cream);
      expect(theme.colorScheme.primary, FarmColors.leaf);
      expect(theme.colorScheme.error, FarmColors.alert);
    });

    test('Fraunces for headings, Inter for body text', () {
      final t = theme.textTheme;
      for (final s in [t.displaySmall, t.headlineMedium, t.headlineSmall, t.titleLarge]) {
        expect(s?.fontFamily, 'Fraunces');
      }
      for (final s in [t.titleMedium, t.bodyLarge, t.bodyMedium, t.bodySmall, t.labelLarge]) {
        expect(s?.fontFamily, 'Inter');
      }
      expect(t.bodyLarge?.fontSize, 17);
      expect(t.headlineMedium?.fontSize, 28);
    });

    test('main buttons are at least 56dp tall', () {
      expect(kTapHeight, 56);
      for (final style in [theme.filledButtonTheme.style, theme.outlinedButtonTheme.style]) {
        expect(style?.minimumSize?.resolve({})?.height, kTapHeight);
      }
    });
  });

  test('every button has an icon and a word', () {
    // Plain FilledButton(...), OutlinedButton(...), TextButton(...) or
    // ElevatedButton(...) have no icon. Use the .icon constructor, or put
    // "// icon-rule: <why>" on the line above if the icon is drawn inside.
    final plain = RegExp(r'\b(Filled|Outlined|Text|Elevated)Button\(');
    final offenders = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))
        .where((f) => !f.path.contains('${Platform.pathSeparator}l10n${Platform.pathSeparator}'));
    for (final f in files) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (!plain.hasMatch(lines[i])) continue;
        final excused = i > 0 && lines[i - 1].trim().startsWith('// icon-rule:');
        if (!excused) offenders.add('${f.path}:${i + 1}');
      }
    }
    expect(offenders, isEmpty, reason: 'Buttons need an icon + word (docs/design-tokens.md)');
  });
}
