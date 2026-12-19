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

  /// Tooltip on the minus button for the deaths count.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get eveningLess;

  /// Tooltip on the plus button for the deaths count.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get eveningMore;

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

  /// Shown if saving the evening round fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get eveningSaveFailed;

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
