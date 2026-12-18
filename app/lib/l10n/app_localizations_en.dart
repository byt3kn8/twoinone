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
  String get batchNameLabel => 'Batch name';

  @override
  String batchDefaultName(int number) {
    return 'Batch $number';
  }

  @override
  String get batchNameRequired => 'Give the batch a name';

  @override
  String get batchArrivalLabel => 'Chicks arrived on';

  @override
  String get batchChicksLabel => 'Chicks in';

  @override
  String get batchChicksError => 'Enter how many chicks came, more than 0';

  @override
  String get batchBreedLabel => 'Breed (optional)';

  @override
  String get batchBreedHint => 'For example Cobb 500 or Ross 308';

  @override
  String get batchChickCostLabel => 'Cost per chick (optional)';

  @override
  String get batchSellLabel => 'Buyers pay';

  @override
  String get priceUnitPerKg => 'Per kg';

  @override
  String get priceUnitPerBird => 'Per bird';

  @override
  String get batchTargetPriceLabel => 'Target price';

  @override
  String get batchTargetPriceHelp =>
      'A first guess. Check with 2 local buyers.';

  @override
  String get batchAlertLabel => 'Alert me at deaths per day';

  @override
  String get batchAlertHelp => 'Placeholder. Set this with your vet.';

  @override
  String get batchAlertError => 'Enter 1 or more';

  @override
  String get moneyInvalid => 'Enter whole shillings, for example 85';

  @override
  String get kesPrefix => 'KES ';

  @override
  String get vaccinePlanTitle => 'Vaccine plan';

  @override
  String get notVetSigned => 'Not vet-signed';

  @override
  String get vaccinePlanPlaceholderNote =>
      'Taken from public guidance. Your vet must check it before you rely on it.';

  @override
  String get saveBatch => 'Save batch';

  @override
  String batchAlreadyActive(String name) {
    return '$name is still running. Finish it before starting a new one.';
  }

  @override
  String get saveFailed => 'Could not save. Please try again.';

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
}
