import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twoinone/l10n/app_localizations.dart';
import 'package:twoinone/l10n/checklist_labels.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final arb = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync()) as Map<String, dynamic>;

  test('every checklist key has English words', () {
    for (final key in checklistLabels.keys) {
      expect(arb[key], isA<String>(), reason: '$key is missing from app_en.arb');
      expect(checklistLabel(en, key), arb[key]);
    }
  });

  test('every checklist string in the arb file is in the key map', () {
    final arbChecklistKeys = arb.keys.where(
      (k) => k.startsWith('check') || k.startsWith('lock') || k == 'eveningDeadCount',
    );
    expect(checklistLabels.keys.toSet(), arbChecklistKeys.toSet());
  });

  test('keys fit the 120 character label column', () {
    for (final key in checklistLabels.keys) {
      expect(key.length, lessThanOrEqualTo(120));
    }
  });

  test("an owner's own checklist text is shown as typed", () {
    expect(checklistLabel(en, 'Check the water tank'), 'Check the water tank');
  });

  test('no hard-coded Text strings in lib (use AppLocalizations)', () {
    // Catches Text('...') and Text("...") in hand-written code.
    final hardCoded = RegExp(r'''Text\(\s*['"]''');
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !f.path.contains('${Platform.pathSeparator}l10n${Platform.pathSeparator}'))
        .where((f) => !f.path.endsWith('.g.dart'))
        .where((f) => hardCoded.hasMatch(f.readAsStringSync()))
        .map((f) => f.path)
        .toList();
    expect(offenders, isEmpty, reason: 'Move these strings into lib/l10n/app_en.arb');
  });
}
