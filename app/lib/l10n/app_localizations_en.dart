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

  @override
  String get navHome => 'Home';

  @override
  String get navFlock => 'Flock';

  @override
  String get navRound => 'Round';

  @override
  String get navEvening => 'Evening';

  @override
  String get navToday => 'Today';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navRounds => 'Rounds';

  @override
  String get navMoney => 'Money';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get consentTitle => 'Before we start';

  @override
  String get farmSetupTitle => 'Set up your farm';

  @override
  String get newBatchTitle => 'Add your first batch';

  @override
  String stepBuiltInTicket(int ticket) {
    return 'This step is still being built (ticket #$ticket).';
  }

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleSupervisor => 'Supervisor';

  @override
  String get roleWorker => 'Worker';

  @override
  String memberWithRole(String name, String role) {
    return '$name ($role)';
  }

  @override
  String get debugSkipStep => 'Skip for now (debug)';

  @override
  String get debugFillTestData => 'Fill with test data (debug)';

  @override
  String get debugSwitchPerson => 'Switch person (debug)';

  @override
  String get eveningTitle => 'Evening round';

  @override
  String get eveningIntro =>
      'Count the birds that died since morning, then lock up for the night.';

  @override
  String get eveningNoBatch => 'No batch yet. Ask the owner to add one.';

  @override
  String get eveningLess => 'One less';

  @override
  String get eveningMore => 'One more';

  @override
  String eveningDeathsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deaths today',
      one: '1 death today',
      zero: 'No deaths today',
    );
    return '$_temp0';
  }

  @override
  String get eveningAlertTitle => 'Call the vet and tell the owner';

  @override
  String eveningAlertBody(int level) {
    return 'Deaths today reached the alert level of $level birds. Call the vet now and tell the owner.';
  }

  @override
  String get eveningLockUp => 'Lock-up jobs';

  @override
  String eveningJobsDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String get eveningUnticked => 'Jobs left unticked are saved as not done.';

  @override
  String get eveningSave => 'Save evening round';

  @override
  String get eveningSaveFailed => 'Could not save. Please try again.';

  @override
  String get eveningSavedTitle => 'Lala salama';

  @override
  String get eveningSavedBody =>
      'Evening round saved on this phone. It will sync when there is signal.';

  @override
  String get eveningStartAgain => 'Do another evening round';
}
