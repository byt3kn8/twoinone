import 'app_localizations.dart';

/// Default checklist items are saved in the database by KEY (for example
/// 'checkFootbath'), not by English text. The screen turns the key into
/// words in the phone's language, so adding Kiswahili later needs no data
/// change.
///
/// Items the owner types in themselves are saved as plain text and shown
/// as they are.
///
/// The seed in the checklist templates ticket uses these keys.
final Map<String, String Function(AppLocalizations)> checklistLabels = {
  // Morning round
  'checkGear': (l) => l.checkGear,
  'checkFootbath': (l) => l.checkFootbath,
  'checkDeadCount': (l) => l.checkDeadCount,
  'checkSickCount': (l) => l.checkSickCount,
  'checkFeeders': (l) => l.checkFeeders,
  'checkDrinkers': (l) => l.checkDrinkers,
  'checkNoLeaks': (l) => l.checkNoLeaks,
  'checkLitter': (l) => l.checkLitter,
  'checkVents': (l) => l.checkVents,
  'checkBirdsSpread': (l) => l.checkBirdsSpread,
  'checkNoPests': (l) => l.checkNoPests,
  // Evening round
  'eveningDeadCount': (l) => l.eveningDeadCount,
  'lockFeeders': (l) => l.lockFeeders,
  'lockDrinkers': (l) => l.lockDrinkers,
  'lockCurtains': (l) => l.lockCurtains,
  'lockHeat': (l) => l.lockHeat,
  'lockDoors': (l) => l.lockDoors,
  'lockFootbath': (l) => l.lockFootbath,
};

/// The words to show for a checklist item's stored label.
String checklistLabel(AppLocalizations l, String label) =>
    checklistLabels[label]?.call(l) ?? label;