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

  /// New batch form: the vaccines this batch will get.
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

  /// Debug builds only. Not shown to farmers.
  ///
  /// In en, this message translates to:
  /// **'Skip for now (debug)'**
  String get debugSkipStep;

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
