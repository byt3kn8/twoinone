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
  String get morningRoundTitle => 'Morning round';

  @override
  String roundStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get roundStart => 'Start morning round';

  @override
  String get roundStartHint =>
      'About 3 minutes. Clean gear first, then the count.';

  @override
  String roundDoneToday(String time) {
    return 'Morning round done at $time';
  }

  @override
  String get roundPausedToday => 'Round paused today. Someone else can do it.';

  @override
  String get roundNoBatch => 'No batch yet. Ask the owner to add one.';

  @override
  String get roundNext => 'Next';

  @override
  String get roundCheckInTitle => 'Check in';

  @override
  String get roundCheckInQuestion => 'Are you feeling well today?';

  @override
  String get roundCheckInWell => 'Yes, I\'m well';

  @override
  String get roundCheckInNotWell => 'Not well';

  @override
  String get roundCheckInPrivacy =>
      'Your answer stays on this screen. It is not saved.';

  @override
  String get gearHint => 'Put on farm boots and overalls before you go in.';

  @override
  String get notWellTitle => 'Rest today';

  @override
  String notWellBody(String owner) {
    return 'Ask $owner for cover. Someone else can do the round today.';
  }

  @override
  String get roundClose => 'Back to Home';

  @override
  String get footbathTitle => 'Footbath';

  @override
  String get footbathHint =>
      'Step through the footbath at the door. If it is dry or dirty, refill it first.';

  @override
  String get countTitle => 'Count the birds';

  @override
  String get countHint => 'Tap a box, then type the number. 0 is fine.';

  @override
  String deathAlert(int count) {
    return '$count dead is a lot. Tell the owner today.';
  }

  @override
  String get photoComingSoon => 'Add a photo (coming soon)';

  @override
  String get feedUsedLabel => 'Feed used this morning (bags)';

  @override
  String get feedNone => 'None';

  @override
  String get comfortTitle => 'Feed, water, comfort';

  @override
  String get comfortHint => 'Tick what you did or checked.';

  @override
  String get summaryTitle => 'Check and save';

  @override
  String get answerYes => 'Yes';

  @override
  String get answerNo => 'No';

  @override
  String feedSummary(String bags, String kg) {
    return '$bags bags ($kg kg)';
  }

  @override
  String noteToOwner(String owner) {
    return 'Note to $owner (optional)';
  }

  @override
  String get theOwner => 'the owner';

  @override
  String get roundSave => 'Save round';

  @override
  String get roundSaved => 'Round saved. Asante!';

  @override
  String get roundSaveError => 'Could not save. Try again.';

  @override
  String get padDelete => 'Delete';

  @override
  String get padClear => 'Clear';
}
