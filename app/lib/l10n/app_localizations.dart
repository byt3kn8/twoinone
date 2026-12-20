import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// App name. Do not translate.
  ///
  /// In en, this message translates to:
  /// **'Twoinone'**
  String get appTitle;

  /// Big heading on the home screen.
  ///
  /// In en, this message translates to:
  /// **'Hello, farm'**
  String get homeGreeting;

  /// Slogan under the home heading.
  ///
  /// In en, this message translates to:
  /// **'Farm and market, two in one.'**
  String get homeTagline;

  /// Shown when the local database is encrypted.
  ///
  /// In en, this message translates to:
  /// **'Farm records are encrypted'**
  String get dbEncrypted;

  /// Warning when the local database is not encrypted.
  ///
  /// In en, this message translates to:
  /// **'Database is NOT encrypted'**
  String get dbNotEncrypted;

  /// Shown when the local database fails to open.
  ///
  /// In en, this message translates to:
  /// **'Could not open farm records'**
  String get dbOpenError;

  /// How many batches are stored on this phone.
  ///
  /// In en, this message translates to:
  /// **'Batches saved: {count}'**
  String batchesSaved(int count);

  /// Home batch card: batch day (arrival day = Day 1) out of the usual days to market.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {total}'**
  String batchDayOf(int day, int total);

  /// Batch status word, green: rounds done and deaths under the alert level.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get flockStatusOk;

  /// Batch status word, amber: a round is late or missed.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get flockStatusCheck;

  /// Batch status word, red: deaths today at or above the alert level.
  ///
  /// In en, this message translates to:
  /// **'Deaths'**
  String get flockStatusDeaths;

  /// Chicks in, minus deaths, minus birds sold.
  ///
  /// In en, this message translates to:
  /// **'Birds alive'**
  String get birdsAliveLabel;

  /// Deaths counted today and the alert level, e.g. Deaths today: 1 (alert at 3).
  ///
  /// In en, this message translates to:
  /// **'Deaths today: {count} (alert at {alert})'**
  String deathsTodayOfAlert(int count, int alert);

  /// Deaths counted yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday: {count, plural, =0{no deaths} =1{1 death} other{{count} deaths}}'**
  String deathsYesterday(int count);

  /// A vaccine on the plan is due today.
  ///
  /// In en, this message translates to:
  /// **'Vaccine today: {vaccine}'**
  String vaccineDueToday(String vaccine);

  /// The next vaccine on the plan and its day of age.
  ///
  /// In en, this message translates to:
  /// **'Next vaccine, day {day}: {vaccine}'**
  String vaccineNext(int day, String vaccine);

  /// No more vaccines on the plan for this batch.
  ///
  /// In en, this message translates to:
  /// **'All planned vaccines are past'**
  String get vaccinePlanDone;

  /// Countdown to the usual selling day.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Market day reached} =1{About 1 day to market} other{About {days} days to market}}'**
  String daysToMarket(int days);

  /// Tag on the vaccine plan and death alert level until the vet signs them off.
  ///
  /// In en, this message translates to:
  /// **'Placeholder, vet to confirm'**
  String get placeholderVetTag;

  /// Home button that opens the morning round.
  ///
  /// In en, this message translates to:
  /// **'Morning round'**
  String get morningRoundButton;

  /// Home button that opens the evening lock-up round.
  ///
  /// In en, this message translates to:
  /// **'Evening round'**
  String get eveningRoundButton;

  /// Home: under a round button when that round is finished today.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get roundButtonDone;

  /// Home: under a round button when that round is not done today.
  ///
  /// In en, this message translates to:
  /// **'Not done yet'**
  String get roundButtonNotDone;

  /// Home and My Flock when there is no active batch.
  ///
  /// In en, this message translates to:
  /// **'No batch on the farm right now'**
  String get noActiveBatch;

  /// My Flock tab for meat chickens.
  ///
  /// In en, this message translates to:
  /// **'Broilers'**
  String get flockBroilers;

  /// My Flock tab for egg chickens. Not built yet.
  ///
  /// In en, this message translates to:
  /// **'Layers'**
  String get flockLayers;

  /// My Flock tab for indigenous chickens. Kenyan word, do not translate.
  ///
  /// In en, this message translates to:
  /// **'Kienyeji'**
  String get flockKienyeji;

  /// My Flock tab that is not built yet, e.g. Layers · coming later.
  ///
  /// In en, this message translates to:
  /// **'{name} · coming later'**
  String flockTabLater(String name);

  /// My Flock heading over the batch numbers.
  ///
  /// In en, this message translates to:
  /// **'This batch'**
  String get flockStatsTitle;

  /// Number of day-old chicks placed.
  ///
  /// In en, this message translates to:
  /// **'Chicks in'**
  String get statChicksIn;

  /// All deaths in this batch.
  ///
  /// In en, this message translates to:
  /// **'Deaths so far'**
  String get statDeathsTotal;

  /// Deaths as a percentage of chicks in.
  ///
  /// In en, this message translates to:
  /// **'Mortality'**
  String get statMortality;

  /// Birds sold from this batch.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get statSold;

  /// Days since the chicks arrived.
  ///
  /// In en, this message translates to:
  /// **'Day of age'**
  String get statDay;

  /// A percentage, e.g. 1.2%.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percentValue(String value);

  /// Day of age on a vaccine plan row.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String vaccineDayLabel(int day);

  /// Vaccine plan row due today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get vaccineToday;

  /// Vaccine plan row whose day has gone by.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get vaccinePast;

  /// My Flock when the batch has no vaccine plan rows.
  ///
  /// In en, this message translates to:
  /// **'No vaccine plan for this batch yet'**
  String get vaccinePlanEmpty;

  /// Morning round step 1: farm clothes on before entering.
  ///
  /// In en, this message translates to:
  /// **'Boots and overalls on'**
  String get checkGear;

  /// Morning round step 2: disinfectant footbath at the door.
  ///
  /// In en, this message translates to:
  /// **'Stepped through the footbath'**
  String get checkFootbath;

  /// Morning round step 3: number of dead birds found.
  ///
  /// In en, this message translates to:
  /// **'Dead birds'**
  String get checkDeadCount;

  /// Morning round step 3: number of sick-looking birds.
  ///
  /// In en, this message translates to:
  /// **'Sick birds'**
  String get checkSickCount;

  /// Morning comfort checklist.
  ///
  /// In en, this message translates to:
  /// **'Feeders topped up'**
  String get checkFeeders;

  /// Morning comfort checklist.
  ///
  /// In en, this message translates to:
  /// **'Drinkers washed and refilled'**
  String get checkDrinkers;

  /// Morning comfort checklist.
  ///
  /// In en, this message translates to:
  /// **'No water leaks'**
  String get checkNoLeaks;

  /// Morning comfort checklist. Litter = wood shavings on the floor.
  ///
  /// In en, this message translates to:
  /// **'Wet litter turned or replaced'**
  String get checkLitter;

  /// Morning comfort checklist.
  ///
  /// In en, this message translates to:
  /// **'Curtains and vents set'**
  String get checkVents;

  /// Morning comfort checklist. Huddling = cold, panting = hot.
  ///
  /// In en, this message translates to:
  /// **'Birds spread out, not huddling or panting'**
  String get checkBirdsSpread;

  /// Morning comfort checklist.
  ///
  /// In en, this message translates to:
  /// **'Doors shut, no rodent or predator signs'**
  String get checkNoPests;

  /// Evening round: deaths since the morning round.
  ///
  /// In en, this message translates to:
  /// **'Dead birds since morning'**
  String get eveningDeadCount;

  /// Evening lock-up job.
  ///
  /// In en, this message translates to:
  /// **'Feeders filled for the night'**
  String get lockFeeders;

  /// Evening lock-up job.
  ///
  /// In en, this message translates to:
  /// **'Drinkers full'**
  String get lockDrinkers;

  /// Evening lock-up job.
  ///
  /// In en, this message translates to:
  /// **'Curtains lowered'**
  String get lockCurtains;

  /// Evening lock-up job.
  ///
  /// In en, this message translates to:
  /// **'Brooder heat or lights on'**
  String get lockHeat;

  /// Evening lock-up job.
  ///
  /// In en, this message translates to:
  /// **'Doors and windows locked'**
  String get lockDoors;

  /// Evening lock-up job.
  ///
  /// In en, this message translates to:
  /// **'Footbath topped up'**
  String get lockFootbath;

  /// Worker bottom bar tab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Worker bottom bar tab: the birds in the current batch.
  ///
  /// In en, this message translates to:
  /// **'Flock'**
  String get navFlock;

  /// Worker bottom bar tab: the morning round.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get navRound;

  /// Worker bottom bar tab: the evening lock-up round.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get navEvening;

  /// Owner bottom bar tab.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// Owner bottom bar tab: batch numbers and charts.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// Owner bottom bar tab: history of rounds done.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get navRounds;

  /// Owner bottom bar tab: costs and sales. Owner only.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get navMoney;

  /// Shown on tabs that are not built yet.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// First run step 1: terms and privacy.
  ///
  /// In en, this message translates to:
  /// **'Before we start'**
  String get consentTitle;

  /// Warning shown on the consent screen until a Kenyan data protection lawyer approves the wording. Remove when the real text lands.
  ///
  /// In en, this message translates to:
  /// **'DRAFT: this text is a placeholder. A lawyer in Kenya must check it before real farm records are kept.'**
  String get consentDraftBanner;

  /// Opening line on the consent screen.
  ///
  /// In en, this message translates to:
  /// **'Please read this short note. It says what the app keeps about your farm and what we ask of you.'**
  String get consentIntro;

  /// Heading for the terms section.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get consentTermsHeading;

  /// Sub-heading: what the user must do.
  ///
  /// In en, this message translates to:
  /// **'Your part'**
  String get consentTermsDuties;

  /// User duty. PLACEHOLDER legal text.
  ///
  /// In en, this message translates to:
  /// **'Keep your phone and PIN safe. Do not share your PIN.'**
  String get consentDutyPhone;

  /// User duty. PLACEHOLDER legal text.
  ///
  /// In en, this message translates to:
  /// **'Record honestly: count deaths, feed and costs as they really are.'**
  String get consentDutyHonest;

  /// User duty / limit of the app. PLACEHOLDER legal text.
  ///
  /// In en, this message translates to:
  /// **'The app gives reminders and tips, not a vet\'s diagnosis. Call your vet when birds are sick.'**
  String get consentDutyVet;

  /// Heading for the privacy section.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get consentPrivacyHeading;

  /// What data is kept. PLACEHOLDER legal text.
  ///
  /// In en, this message translates to:
  /// **'We keep your farm records: rounds, deaths, feed, vaccines, costs and sales, plus the names and county you type in.'**
  String get consentPrivacyKept;

  /// Where data is stored. PLACEHOLDER legal text.
  ///
  /// In en, this message translates to:
  /// **'Records are locked (encrypted) on this phone. Later they will also be backed up to the Twoinone server.'**
  String get consentPrivacyWhere;

  /// Who sees data. PLACEHOLDER legal text.
  ///
  /// In en, this message translates to:
  /// **'Only people on your farm see your records. Workers do not see money. We do not sell your data.'**
  String get consentPrivacyWho;

  /// User rights under the Kenya Data Protection Act. PLACEHOLDER legal text.
  ///
  /// In en, this message translates to:
  /// **'You can ask to see, fix or delete your records at any time.'**
  String get consentPrivacyRights;

  /// Tick box 1 on the consent screen.
  ///
  /// In en, this message translates to:
  /// **'I agree to the terms of use'**
  String get consentAgreeTerms;

  /// Tick box 2 on the consent screen.
  ///
  /// In en, this message translates to:
  /// **'I have read the privacy notice and agree'**
  String get consentAgreePrivacy;

  /// Button on the consent screen. Enabled only when both boxes are ticked.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get consentContinue;

  /// Small text showing which version of the terms is shown.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String consentVersion(String version);

  /// Shown if saving consent fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get consentSaveError;

  /// First run step 2.
  ///
  /// In en, this message translates to:
  /// **'Set up your farm'**
  String get farmSetupTitle;

  /// First run step 3.
  ///
  /// In en, this message translates to:
  /// **'Add your first batch'**
  String get newBatchTitle;

  /// New batch form field.
  ///
  /// In en, this message translates to:
  /// **'Batch name'**
  String get batchNameLabel;

  /// Suggested name for a new batch, e.g. Batch 1.
  ///
  /// In en, this message translates to:
  /// **'Batch {number}'**
  String batchDefaultName(int number);

  /// Error when the batch name is empty.
  ///
  /// In en, this message translates to:
  /// **'Give the batch a name'**
  String get batchNameRequired;

  /// New batch form: the day the chicks came to the farm.
  ///
  /// In en, this message translates to:
  /// **'Chicks arrived on'**
  String get batchArrivalLabel;

  /// New batch form: number of day-old chicks placed.
  ///
  /// In en, this message translates to:
  /// **'Chicks in'**
  String get batchChicksLabel;

  /// Error when chicks in is empty or 0.
  ///
  /// In en, this message translates to:
  /// **'Enter how many chicks came, more than 0'**
  String get batchChicksError;

  /// New batch form field.
  ///
  /// In en, this message translates to:
  /// **'Breed (optional)'**
  String get batchBreedLabel;

  /// Hint for the breed field. Common broiler breeds in Kenya.
  ///
  /// In en, this message translates to:
  /// **'For example Cobb 500 or Ross 308'**
  String get batchBreedHint;

  /// New batch form: price paid per day-old chick.
  ///
  /// In en, this message translates to:
  /// **'Cost per chick (optional)'**
  String get batchChickCostLabel;

  /// New batch form: heading for the price unit choice.
  ///
  /// In en, this message translates to:
  /// **'Buyers pay'**
  String get batchSellLabel;

  /// Price unit: per kilogram of live weight.
  ///
  /// In en, this message translates to:
  /// **'Per kg'**
  String get priceUnitPerKg;

  /// Price unit: per whole bird.
  ///
  /// In en, this message translates to:
  /// **'Per bird'**
  String get priceUnitPerBird;

  /// New batch form: the price the owner hopes to sell at.
  ///
  /// In en, this message translates to:
  /// **'Target price'**
  String get batchTargetPriceLabel;

  /// Helper under the target price field.
  ///
  /// In en, this message translates to:
  /// **'A first guess. Check with 2 local buyers.'**
  String get batchTargetPriceHelp;

  /// New batch form: deaths in one day that raise an alert.
  ///
  /// In en, this message translates to:
  /// **'Alert me at deaths per day'**
  String get batchAlertLabel;

  /// Helper under the deaths alert field.
  ///
  /// In en, this message translates to:
  /// **'Placeholder. Set this with your vet.'**
  String get batchAlertHelp;

  /// Error when the deaths alert is empty or 0.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 or more'**
  String get batchAlertError;

  /// Error on a money field that is not a whole number.
  ///
  /// In en, this message translates to:
  /// **'Enter whole shillings, for example 85'**
  String get moneyInvalid;

  /// Shown before money amounts. Kenyan shillings.
  ///
  /// In en, this message translates to:
  /// **'KES '**
  String get kesPrefix;

  /// Heading over a batch's vaccines: New batch form and My Flock.
  ///
  /// In en, this message translates to:
  /// **'Vaccine plan'**
  String get vaccinePlanTitle;

  /// Badge on a vaccine plan the vet has not approved yet.
  ///
  /// In en, this message translates to:
  /// **'Not vet-signed'**
  String get notVetSigned;

  /// Under the vaccine plan while it is a placeholder.
  ///
  /// In en, this message translates to:
  /// **'Taken from public guidance. Your vet must check it before you rely on it.'**
  String get vaccinePlanPlaceholderNote;

  /// New batch form: main button.
  ///
  /// In en, this message translates to:
  /// **'Save batch'**
  String get saveBatch;

  /// Error when a batch is already active. v0.1 runs one batch at a time.
  ///
  /// In en, this message translates to:
  /// **'{name} is still running. Finish it before starting a new one.'**
  String batchAlreadyActive(String name);

  /// General error when a save fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get saveFailed;

  /// Temporary text on first run steps that are not built yet.
  ///
  /// In en, this message translates to:
  /// **'This step is still being built (ticket #{ticket}).'**
  String stepBuiltInTicket(int ticket);

  /// Farm member role.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// Farm member role.
  ///
  /// In en, this message translates to:
  /// **'Supervisor'**
  String get roleSupervisor;

  /// Farm member role.
  ///
  /// In en, this message translates to:
  /// **'Worker'**
  String get roleWorker;

  /// A farm member and their role, e.g. Mama (Owner).
  ///
  /// In en, this message translates to:
  /// **'{name} ({role})'**
  String memberWithRole(String name, String role);

  /// Under the Farm setup title.
  ///
  /// In en, this message translates to:
  /// **'You only do this once. It works without internet.'**
  String get farmSetupIntro;

  /// Farm setup field.
  ///
  /// In en, this message translates to:
  /// **'Farm name'**
  String get farmNameLabel;

  /// Example farm name. Not a real farm.
  ///
  /// In en, this message translates to:
  /// **'For example, Mlima Poultry'**
  String get farmNameHint;

  /// Validation: farm name left empty.
  ///
  /// In en, this message translates to:
  /// **'Please type the farm name.'**
  String get farmNameRequired;

  /// Farm setup field: the owner's name.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get ownerNameLabel;

  /// Help text under Your name.
  ///
  /// In en, this message translates to:
  /// **'Your workers will see this name.'**
  String get ownerNameHelp;

  /// Validation: owner name left empty.
  ///
  /// In en, this message translates to:
  /// **'Please type your name.'**
  String get ownerNameRequired;

  /// Validation: a name over the length limit.
  ///
  /// In en, this message translates to:
  /// **'That is too long. Use {max} letters or fewer.'**
  String nameTooLong(int max);

  /// Farm setup dropdown of Kenyan counties.
  ///
  /// In en, this message translates to:
  /// **'County'**
  String get countyLabel;

  /// Farm setup: enterprise type.
  ///
  /// In en, this message translates to:
  /// **'What do you raise?'**
  String get raiseLabel;

  /// Meat chickens. The only type in v0.1.
  ///
  /// In en, this message translates to:
  /// **'Broilers'**
  String get enterpriseBroilers;

  /// Egg chickens. Coming later.
  ///
  /// In en, this message translates to:
  /// **'Layers'**
  String get enterpriseLayers;

  /// Coming later.
  ///
  /// In en, this message translates to:
  /// **'Dairy cows'**
  String get enterpriseDairy;

  /// Coming later.
  ///
  /// In en, this message translates to:
  /// **'Pigs'**
  String get enterprisePigs;

  /// A choice that cannot be picked yet.
  ///
  /// In en, this message translates to:
  /// **'{name} (coming later)'**
  String comingLater(String name);

  /// Farm setup: workers section.
  ///
  /// In en, this message translates to:
  /// **'People who work here'**
  String get peopleLabel;

  /// Shown when no workers are added.
  ///
  /// In en, this message translates to:
  /// **'No one added yet. You can skip this.'**
  String get peopleNone;

  /// Button that opens the add worker form.
  ///
  /// In en, this message translates to:
  /// **'Add a worker'**
  String get addWorker;

  /// Add worker field.
  ///
  /// In en, this message translates to:
  /// **'Their name'**
  String get workerNameLabel;

  /// Validation: worker name left empty.
  ///
  /// In en, this message translates to:
  /// **'Please type their name.'**
  String get workerNameRequired;

  /// Add worker: worker or supervisor.
  ///
  /// In en, this message translates to:
  /// **'Their job'**
  String get roleLabel;

  /// Screen reader label for the remove button.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removePerson(String name);

  /// Invites come with sign-in in Sprint 4.
  ///
  /// In en, this message translates to:
  /// **'Email invites are coming soon. For now, everyone uses this phone.'**
  String get emailInvitesSoon;

  /// Closes a form without saving.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Confirms adding a person.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// Main button on Farm setup.
  ///
  /// In en, this message translates to:
  /// **'Save farm'**
  String get saveFarm;

  /// Debug builds only. Not shown to farmers.
  ///
  /// In en, this message translates to:
  /// **'Fill with test data (debug)'**
  String get debugFillTestData;

  /// Debug builds only. Not shown to farmers.
  ///
  /// In en, this message translates to:
  /// **'Switch person (debug)'**
  String get debugSwitchPerson;

  /// Evening round screen heading.
  ///
  /// In en, this message translates to:
  /// **'Evening round'**
  String get eveningTitle;

  /// Evening round screen intro.
  ///
  /// In en, this message translates to:
  /// **'Count the birds that died since morning, then lock up for the night.'**
  String get eveningIntro;

  /// Evening round when there is no active batch.
  ///
  /// In en, this message translates to:
  /// **'No batch yet. Ask the owner to add one.'**
  String get eveningNoBatch;

  /// All deaths for the batch today, morning and evening together.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No deaths today} =1{1 death today} other{{count} deaths today}}'**
  String eveningDeathsToday(int count);

  /// Red alert when deaths today reach the vet alert level.
  ///
  /// In en, this message translates to:
  /// **'Call the vet and tell the owner'**
  String get eveningAlertTitle;

  /// Red alert body. Level is the batch's deaths-per-day alert level.
  ///
  /// In en, this message translates to:
  /// **'Deaths today reached the alert level of {level} birds. Call the vet now and tell the owner.'**
  String eveningAlertBody(int level);

  /// Heading above the evening lock-up checklist.
  ///
  /// In en, this message translates to:
  /// **'Lock-up jobs'**
  String get eveningLockUp;

  /// How many lock-up jobs are ticked.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String eveningJobsDone(int done, int total);

  /// Hint under the save button when some jobs are not ticked.
  ///
  /// In en, this message translates to:
  /// **'Jobs left unticked are saved as not done.'**
  String get eveningUnticked;

  /// Button that saves the evening round.
  ///
  /// In en, this message translates to:
  /// **'Save evening round'**
  String get eveningSave;

  /// Kiswahili for 'sleep well'. Heading after the evening round is saved.
  ///
  /// In en, this message translates to:
  /// **'Lala salama'**
  String get eveningSavedTitle;

  /// Shown after the evening round is saved.
  ///
  /// In en, this message translates to:
  /// **'Evening round saved on this phone. It will sync when there is signal.'**
  String get eveningSavedBody;

  /// Button after saving, to record a second evening round.
  ///
  /// In en, this message translates to:
  /// **'Do another evening round'**
  String get eveningStartAgain;

  /// Heading of the morning round screens.
  ///
  /// In en, this message translates to:
  /// **'Morning round'**
  String get morningRoundTitle;

  /// Morning round progress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String roundStepOf(int step, int total);

  /// Button that starts the morning round.
  ///
  /// In en, this message translates to:
  /// **'Start morning round'**
  String get roundStart;

  /// Under the start button.
  ///
  /// In en, this message translates to:
  /// **'About 3 minutes. Clean gear first, then the count.'**
  String get roundStartHint;

  /// Round tab once today's round is saved.
  ///
  /// In en, this message translates to:
  /// **'Morning round done at {time}'**
  String roundDoneToday(String time);

  /// Round tab after a worker said they are not well.
  ///
  /// In en, this message translates to:
  /// **'Round paused today. Someone else can do it.'**
  String get roundPausedToday;

  /// Round tab when there is no active batch.
  ///
  /// In en, this message translates to:
  /// **'No batch yet. Ask the owner to add one.'**
  String get roundNoBatch;

  /// Go to the next round step.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get roundNext;

  /// Morning round step 1 heading.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get roundCheckInTitle;

  /// Step 1. The answer is never saved.
  ///
  /// In en, this message translates to:
  /// **'Are you feeling well today?'**
  String get roundCheckInQuestion;

  /// Step 1 answer. Never saved.
  ///
  /// In en, this message translates to:
  /// **'Yes, I\'m well'**
  String get roundCheckInWell;

  /// Step 1 answer. Pauses the round. Never saved.
  ///
  /// In en, this message translates to:
  /// **'Not well'**
  String get roundCheckInNotWell;

  /// Step 1 privacy line.
  ///
  /// In en, this message translates to:
  /// **'Your answer stays on this screen. It is not saved.'**
  String get roundCheckInPrivacy;

  /// Step 1, above the gear tick.
  ///
  /// In en, this message translates to:
  /// **'Put on farm boots and overalls before you go in.'**
  String get gearHint;

  /// Shown after the worker taps Not well.
  ///
  /// In en, this message translates to:
  /// **'Rest today'**
  String get notWellTitle;

  /// Shown after Not well. owner = the owner's name.
  ///
  /// In en, this message translates to:
  /// **'Ask {owner} for cover. Someone else can do the round today.'**
  String notWellBody(String owner);

  /// Closes the round screens.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get roundClose;

  /// Morning round step 2 heading.
  ///
  /// In en, this message translates to:
  /// **'Footbath'**
  String get footbathTitle;

  /// Step 2 help text.
  ///
  /// In en, this message translates to:
  /// **'Step through the footbath at the door. If it is dry or dirty, refill it first.'**
  String get footbathHint;

  /// Morning round step 3 heading.
  ///
  /// In en, this message translates to:
  /// **'Count the birds'**
  String get countTitle;

  /// Step 3 help text.
  ///
  /// In en, this message translates to:
  /// **'Tap a box, then type the number. 0 is fine.'**
  String get countHint;

  /// Step 3 warning at or above the batch alert level.
  ///
  /// In en, this message translates to:
  /// **'{count} dead is a lot. Tell the owner today.'**
  String deathAlert(int count);

  /// Disabled photo button on the sick count.
  ///
  /// In en, this message translates to:
  /// **'Add a photo (coming soon)'**
  String get photoComingSoon;

  /// Step 3: bags of feed used.
  ///
  /// In en, this message translates to:
  /// **'Feed used this morning (bags)'**
  String get feedUsedLabel;

  /// No feed used.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get feedNone;

  /// Morning round step 4 heading.
  ///
  /// In en, this message translates to:
  /// **'Feed, water, comfort'**
  String get comfortTitle;

  /// Step 4 help text.
  ///
  /// In en, this message translates to:
  /// **'Tick what you did or checked.'**
  String get comfortHint;

  /// Morning round step 5 heading.
  ///
  /// In en, this message translates to:
  /// **'Check and save'**
  String get summaryTitle;

  /// Summary answer for a ticked item.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get answerYes;

  /// Summary answer for an unticked item.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get answerNo;

  /// Summary of feed used.
  ///
  /// In en, this message translates to:
  /// **'{bags} bags ({kg} kg)'**
  String feedSummary(String bags, String kg);

  /// Summary note field label. owner = the owner's name.
  ///
  /// In en, this message translates to:
  /// **'Note to {owner} (optional)'**
  String noteToOwner(String owner);

  /// Used when the owner's name is not known.
  ///
  /// In en, this message translates to:
  /// **'the owner'**
  String get theOwner;

  /// Saves the morning round.
  ///
  /// In en, this message translates to:
  /// **'Save round'**
  String get roundSave;

  /// Shown after saving. Asante = thank you.
  ///
  /// In en, this message translates to:
  /// **'Round saved. Asante!'**
  String get roundSaved;

  /// Shown when saving fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Try again.'**
  String get roundSaveError;

  /// Number pad key that removes the last digit (screen readers).
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get padDelete;

  /// Number pad key that sets the number to 0 (screen readers).
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get padClear;

  /// Under the round heading. The chicks' arrival day is Day 1.
  ///
  /// In en, this message translates to:
  /// **'{batch} · Day {day}'**
  String roundBatchDay(String batch, int day);

  /// Button on My Flock and Home that opens the weigh-in form.
  ///
  /// In en, this message translates to:
  /// **'Weigh birds'**
  String get weighBirds;

  /// Weigh-in screen heading.
  ///
  /// In en, this message translates to:
  /// **'Weigh birds'**
  String get weighTitle;

  /// Help text on the weigh-in screen: how to take a fair sample.
  ///
  /// In en, this message translates to:
  /// **'Catch birds from different corners of the house, weigh each one, then enter the average.'**
  String get weighHint;

  /// Weigh-in field: how many birds were in the sample.
  ///
  /// In en, this message translates to:
  /// **'Birds weighed'**
  String get weighBirdsCountLabel;

  /// Weigh-in error when the bird count is empty or 0.
  ///
  /// In en, this message translates to:
  /// **'Enter how many birds you weighed (1 or more).'**
  String get weighBirdsCountError;

  /// Weigh-in field: average weight per bird, in grams.
  ///
  /// In en, this message translates to:
  /// **'Average weight'**
  String get weighAverageLabel;

  /// Example average weight in grams.
  ///
  /// In en, this message translates to:
  /// **'e.g. 1450'**
  String get weighAverageHint;

  /// Unit shown after a weight in grams.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get gramsSuffix;

  /// Weigh-in error when the average is empty or 0 g.
  ///
  /// In en, this message translates to:
  /// **'Enter the average weight in grams (more than 0).'**
  String get weighAverageError;

  /// Saves the weigh-in.
  ///
  /// In en, this message translates to:
  /// **'Save weigh-in'**
  String get weighSave;

  /// Shown after a weigh-in is saved. Asante = thank you.
  ///
  /// In en, this message translates to:
  /// **'Weigh-in saved. Asante!'**
  String get weighSaved;

  /// Saved as the weigh-in note: the sample size.
  ///
  /// In en, this message translates to:
  /// **'{birds} birds weighed'**
  String weighNote(int birds);

  /// My Flock row: average bird weight from the latest weigh-in.
  ///
  /// In en, this message translates to:
  /// **'Avg weight'**
  String get statAvgWeight;

  /// Latest average weight and the date it was taken, e.g. 1450 g · 12 Dec 2026.
  ///
  /// In en, this message translates to:
  /// **'{grams} g · {date}'**
  String avgWeightValue(String grams, String date);

  /// My Flock Avg weight row before the first weigh-in.
  ///
  /// In en, this message translates to:
  /// **'Not weighed yet'**
  String get avgWeightNone;

  /// Gentle Home prompt when the batch is a week old and has never been weighed.
  ///
  /// In en, this message translates to:
  /// **'Time to weigh a few birds. No weigh-in yet this batch.'**
  String get weighPromptFirst;

  /// Gentle Home prompt when the last weigh-in is 7 or more days old.
  ///
  /// In en, this message translates to:
  /// **'Time to weigh a few birds. Last weigh-in was {days} days ago.'**
  String weighPromptDays(int days);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
