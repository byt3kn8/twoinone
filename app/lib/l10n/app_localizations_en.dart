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
  String get roundButtonDone => 'Done today';

  @override
  String get roundButtonNotDone => 'Not done yet';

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
  String get consentDraftBanner =>
      'DRAFT: this text is a placeholder. A lawyer in Kenya must check it before real farm records are kept.';

  @override
  String get consentIntro =>
      'Please read this short note. It says what the app keeps about your farm and what we ask of you.';

  @override
  String get consentTermsHeading => 'Terms of use';

  @override
  String get consentTermsDuties => 'Your part';

  @override
  String get consentDutyPhone =>
      'Keep your phone and PIN safe. Do not share your PIN.';

  @override
  String get consentDutyHonest =>
      'Record honestly: count deaths, feed and costs as they really are.';

  @override
  String get consentDutyVet =>
      'The app gives reminders and tips, not a vet\'s diagnosis. Call your vet when birds are sick.';

  @override
  String get consentPrivacyHeading => 'Privacy notice';

  @override
  String get consentPrivacyKept =>
      'We keep your farm records: rounds, deaths, feed, vaccines, costs and sales, plus the names and county you type in.';

  @override
  String get consentPrivacyWhere =>
      'Records are locked (encrypted) on this phone. Later they will also be backed up to the Twoinone server.';

  @override
  String get consentPrivacyWho =>
      'Only people on your farm see your records. Workers do not see money. We do not sell your data.';

  @override
  String get consentPrivacyRights =>
      'You can ask to see, fix or delete your records at any time.';

  @override
  String get consentAgreeTerms => 'I agree to the terms of use';

  @override
  String get consentAgreePrivacy => 'I have read the privacy notice and agree';

  @override
  String get consentContinue => 'Continue';

  @override
  String consentVersion(String version) {
    return 'Version $version';
  }

  @override
  String get consentSaveError => 'Could not save. Please try again.';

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
  String get eveningSavedTitle => 'Lala salama';

  @override
  String get eveningSavedBody =>
      'Evening round saved on this phone. It will sync when there is signal.';

  @override
  String get eveningStartAgain => 'Do another evening round';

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

  @override
  String roundBatchDay(String batch, int day) {
    return '$batch · Day $day';
  }

  @override
  String get weighBirds => 'Weigh birds';

  @override
  String get weighTitle => 'Weigh birds';

  @override
  String get weighHint =>
      'Catch birds from different corners of the house, weigh each one, then enter the average.';

  @override
  String get weighBirdsCountLabel => 'Birds weighed';

  @override
  String get weighBirdsCountError =>
      'Enter how many birds you weighed (1 or more).';

  @override
  String get weighAverageLabel => 'Average weight';

  @override
  String get weighAverageHint => 'e.g. 1450';

  @override
  String get gramsSuffix => 'g';

  @override
  String get weighAverageError =>
      'Enter the average weight in grams (more than 0).';

  @override
  String get weighSave => 'Save weigh-in';

  @override
  String get weighSaved => 'Weigh-in saved. Asante!';

  @override
  String weighNote(int birds) {
    return '$birds birds weighed';
  }

  @override
  String get statAvgWeight => 'Avg weight';

  @override
  String avgWeightValue(String grams, String date) {
    return '$grams g · $date';
  }

  @override
  String get avgWeightNone => 'Not weighed yet';

  @override
  String get weighPromptFirst =>
      'Time to weigh a few birds. No weigh-in yet this batch.';

  @override
  String weighPromptDays(int days) {
    return 'Time to weigh a few birds. Last weigh-in was $days days ago.';
  }
}
