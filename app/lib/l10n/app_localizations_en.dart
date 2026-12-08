// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Twoinone';

  @override
  String get homeGreeting => 'Hello, farm';

  @override
  String get homeTagline => 'Farm and market, two in one.';

  @override
  String get dbEncrypted => 'Farm records are encrypted';

  @override
  String get dbNotEncrypted => 'Database is NOT encrypted';

  @override
  String get dbOpenError => 'Could not open farm records';

  @override
  String batchesSaved(int count) {
    return 'Batches saved: $count';
  }

  @override
  String get checkGear => 'Boots and overalls on';

  @override
  String get checkFootbath => 'Stepped through the footbath';

  @override
  String get checkDeadCount => 'Dead birds';

  @override
  String get checkSickCount => 'Sick birds';

  @override
  String get checkFeeders => 'Feeders topped up';

  @override
  String get checkDrinkers => 'Drinkers washed and refilled';

  @override
  String get checkNoLeaks => 'No water leaks';

  @override
  String get checkLitter => 'Wet litter turned or replaced';

  @override
  String get checkVents => 'Curtains and vents set';

  @override
  String get checkBirdsSpread => 'Birds spread out, not huddling or panting';

  @override
  String get checkNoPests => 'Doors shut, no rodent or predator signs';

  @override
  String get eveningDeadCount => 'Dead birds since morning';

  @override
  String get lockFeeders => 'Feeders filled for the night';

  @override
  String get lockDrinkers => 'Drinkers full';

  @override
  String get lockCurtains => 'Curtains lowered';

  @override
  String get lockHeat => 'Brooder heat or lights on';

  @override
  String get lockDoors => 'Doors and windows locked';

  @override
  String get lockFootbath => 'Footbath topped up';
}
