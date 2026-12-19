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
  String batchDayOf(int day, int total) {
    return 'Day $day of $total';
  }

  @override
  String get flockStatusOk => 'OK';

  @override
  String get flockStatusCheck => 'Check';

  @override
  String get flockStatusDeaths => 'Deaths';

  @override
  String get birdsAliveLabel => 'Birds alive';

  @override
  String deathsTodayOfAlert(int count, int alert) {
    return 'Deaths today: $count (alert at $alert)';
  }

  @override
  String deathsYesterday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deaths',
      one: '1 death',
      zero: 'no deaths',
    );
    return 'Yesterday: $_temp0';
  }

  @override
  String vaccineDueToday(String vaccine) {
    return 'Vaccine today: $vaccine';
  }

  @override
  String vaccineNext(int day, String vaccine) {
    return 'Next vaccine, day $day: $vaccine';
  }

  @override
  String get vaccinePlanDone => 'All planned vaccines are past';

  @override
  String daysToMarket(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'About $days days to market',
      one: 'About 1 day to market',
      zero: 'Market day reached',
    );
    return '$_temp0';
  }

  @override
  String get placeholderVetTag => 'Placeholder, vet to confirm';

  @override
  String get morningRoundButton => 'Morning round';

  @override
  String get eveningRoundButton => 'Evening round';

  @override
  String get roundDoneToday => 'Done today';

  @override
  String get roundNotDone => 'Not done yet';

  @override
  String get noActiveBatch => 'No batch on the farm right now';

  @override
  String get flockBroilers => 'Broilers';

  @override
  String get flockLayers => 'Layers';

  @override
  String get flockKienyeji => 'Kienyeji';

  @override
  String flockTabLater(String name) {
    return '$name · coming later';
  }

  @override
  String get flockStatsTitle => 'This batch';

  @override
  String get statChicksIn => 'Chicks in';

  @override
  String get statDeathsTotal => 'Deaths so far';

  @override
  String get statMortality => 'Mortality';

  @override
  String get statSold => 'Sold';

  @override
  String get statDay => 'Day of age';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String get vaccinePlanTitle => 'Vaccine plan';

  @override
  String vaccineDayLabel(int day) {
    return 'Day $day';
  }

  @override
  String get vaccineToday => 'Today';

  @override
  String get vaccinePast => 'Past';

  @override
  String get vaccinePlanEmpty => 'No vaccine plan for this batch yet';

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
}
