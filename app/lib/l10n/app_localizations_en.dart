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
  String get farmSetupIntro =>
      'You only do this once. It works without internet.';

  @override
  String get farmNameLabel => 'Farm name';

  @override
  String get farmNameHint => 'For example, Mlima Poultry';

  @override
  String get farmNameRequired => 'Please type the farm name.';

  @override
  String get ownerNameLabel => 'Your name';

  @override
  String get ownerNameHelp => 'Your workers will see this name.';

  @override
  String get ownerNameRequired => 'Please type your name.';

  @override
  String nameTooLong(int max) {
    return 'That is too long. Use $max letters or fewer.';
  }

  @override
  String get countyLabel => 'County';

  @override
  String get raiseLabel => 'What do you raise?';

  @override
  String get enterpriseBroilers => 'Broilers';

  @override
  String get enterpriseLayers => 'Layers';

  @override
  String get enterpriseDairy => 'Dairy cows';

  @override
  String get enterprisePigs => 'Pigs';

  @override
  String comingLater(String name) {
    return '$name (coming later)';
  }

  @override
  String get peopleLabel => 'People who work here';

  @override
  String get peopleNone => 'No one added yet. You can skip this.';

  @override
  String get addWorker => 'Add a worker';

  @override
  String get workerNameLabel => 'Their name';

  @override
  String get workerNameRequired => 'Please type their name.';

  @override
  String get roleLabel => 'Their job';

  @override
  String removePerson(String name) {
    return 'Remove $name';
  }

  @override
  String get emailInvitesSoon =>
      'Email invites are coming soon. For now, everyone uses this phone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get add => 'Add';

  @override
  String get saveFarm => 'Save farm';

  @override
  String get saveFailed => 'Could not save. Please try again.';

  @override
  String get debugSkipStep => 'Skip for now (debug)';

  @override
  String get debugFillTestData => 'Fill with test data (debug)';

  @override
  String get debugSwitchPerson => 'Switch person (debug)';
}
