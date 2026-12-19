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
