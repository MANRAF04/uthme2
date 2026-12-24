import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_el.dart';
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('el'),
    Locale('en'),
  ];

  /// No description provided for @academicIdNumber.
  ///
  /// In en, this message translates to:
  /// **'Academic ID number'**
  String get academicIdNumber;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'UTHME2'**
  String get appTitle;

  /// No description provided for @averageSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get averageSimple;

  /// No description provided for @averageWeighted.
  ///
  /// In en, this message translates to:
  /// **'Weighted'**
  String get averageWeighted;

  /// No description provided for @browseDiningMenus.
  ///
  /// In en, this message translates to:
  /// **'Browse dining menus'**
  String get browseDiningMenus;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @checkConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get checkConnection;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @couldNotLoadExams.
  ///
  /// In en, this message translates to:
  /// **'Could not load your exams'**
  String get couldNotLoadExams;

  /// No description provided for @couldNotLoadMenu.
  ///
  /// In en, this message translates to:
  /// **'Could not load menu: {error}'**
  String couldNotLoadMenu(Object error);

  /// No description provided for @couldNotLoadRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Could not load restaurants: {error}'**
  String couldNotLoadRestaurants(Object error);

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get couldNotOpenLink;

  /// No description provided for @couldNotReachPortal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the grade portal'**
  String get couldNotReachPortal;

  /// No description provided for @diningCard.
  ///
  /// In en, this message translates to:
  /// **'Dining card'**
  String get diningCard;

  /// No description provided for @diningCardActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get diningCardActive;

  /// No description provided for @diningCardInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get diningCardInactive;

  /// No description provided for @diningCardValidity.
  ///
  /// In en, this message translates to:
  /// **'Valid from {from} to {to}'**
  String diningCardValidity(Object from, Object to);

  /// No description provided for @ectsEarned.
  ///
  /// In en, this message translates to:
  /// **'ECTS earned'**
  String get ectsEarned;

  /// No description provided for @enterBothCredentials.
  ///
  /// In en, this message translates to:
  /// **'Please enter both username and password.'**
  String get enterBothCredentials;

  /// No description provided for @examClashCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} clash between your exams} other{{count} clashes between your exams}}'**
  String examClashCount(int count);

  /// No description provided for @examClashesWith.
  ///
  /// In en, this message translates to:
  /// **'Clashes with {title}'**
  String examClashesWith(Object title);

  /// No description provided for @examPleaseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Please confirm: the title is not an exact match'**
  String get examPleaseConfirm;

  /// No description provided for @examPleaseConfirmDate.
  ///
  /// In en, this message translates to:
  /// **'Please confirm: the printed date or time may be wrong'**
  String get examPleaseConfirmDate;

  /// No description provided for @examPrintedAs.
  ///
  /// In en, this message translates to:
  /// **'Printed in the timetable as: {title}'**
  String examPrintedAs(Object title);

  /// No description provided for @examRoom.
  ///
  /// In en, this message translates to:
  /// **'Room: {room}'**
  String examRoom(Object room);

  /// No description provided for @examsChecked.
  ///
  /// In en, this message translates to:
  /// **'Timetable last checked {timestamp}'**
  String examsChecked(Object timestamp);

  /// No description provided for @examsFooter.
  ///
  /// In en, this message translates to:
  /// **'Only courses you registered for and have not passed are listed. Times are in Athens time. Always check the official announcement.'**
  String get examsFooter;

  /// No description provided for @examsNotReadable.
  ///
  /// In en, this message translates to:
  /// **'An exam timetable is published'**
  String get examsNotReadable;

  /// No description provided for @examsNotReadableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We could not read it automatically. Open the official announcement to find your exams.'**
  String get examsNotReadableSubtitle;

  /// No description provided for @fetchingGrades.
  ///
  /// In en, this message translates to:
  /// **'Fetching your latest grades...'**
  String get fetchingGrades;

  /// No description provided for @freeMealsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Free meals are not available today'**
  String get freeMealsUnavailable;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @lastGrade.
  ///
  /// In en, this message translates to:
  /// **'last grade'**
  String get lastGrade;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated {timestamp}'**
  String lastUpdated(Object timestamp);

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed: {error}'**
  String loginFailed(Object error);

  /// No description provided for @loginHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your UTH account. We keep you logged in on this device.'**
  String get loginHeroSubtitle;

  /// No description provided for @loginHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Grades and menu,\nin one tap.'**
  String get loginHeroTitle;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @logOutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Your saved grades will be removed from this device.'**
  String get logOutConfirmMessage;

  /// No description provided for @logOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logOutConfirmTitle;

  /// No description provided for @menuNotifications.
  ///
  /// In en, this message translates to:
  /// **'Meal notifications'**
  String get menuNotifications;

  /// No description provided for @menuNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Main courses of your preferred restaurant, 2 hours before lunch and dinner.'**
  String get menuNotificationsSubtitle;

  /// No description provided for @myExams.
  ///
  /// In en, this message translates to:
  /// **'My Exams'**
  String get myExams;

  /// No description provided for @myGrades.
  ///
  /// In en, this message translates to:
  /// **'My Grades'**
  String get myGrades;

  /// No description provided for @nextExam.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Next exam, today} =1{Next exam, tomorrow} other{Next exam, in {days} days}}'**
  String nextExam(int days);

  /// No description provided for @noDiningCard.
  ///
  /// In en, this message translates to:
  /// **'No dining card'**
  String get noDiningCard;

  /// No description provided for @noExamTimetable.
  ///
  /// In en, this message translates to:
  /// **'No exam timetable yet'**
  String get noExamTimetable;

  /// No description provided for @noExamTimetableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your department has not published one yet, or we do not follow your department.'**
  String get noExamTimetableSubtitle;

  /// No description provided for @noGradesYet.
  ///
  /// In en, this message translates to:
  /// **'No grades yet'**
  String get noGradesYet;

  /// No description provided for @noGradesYetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'They\'ll show up here once your professors post them.'**
  String get noGradesYetSubtitle;

  /// No description provided for @noMenuForDay.
  ///
  /// In en, this message translates to:
  /// **'No menu for this day'**
  String get noMenuForDay;

  /// No description provided for @noMenuForDaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the arrows to check another date.'**
  String get noMenuForDaySubtitle;

  /// No description provided for @noRestaurantsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No restaurants are available at the moment.'**
  String get noRestaurantsAvailable;

  /// No description provided for @noStudentDetails.
  ///
  /// In en, this message translates to:
  /// **'No student details yet'**
  String get noStudentDetails;

  /// No description provided for @noStudentDetailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'They will appear after your next grade sync. Pull down to sync now.'**
  String get noStudentDetailsSubtitle;

  /// No description provided for @notificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsLabel;

  /// No description provided for @notificationsSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update notifications: {error}'**
  String notificationsSyncFailed(Object error);

  /// No description provided for @noUpcomingExams.
  ///
  /// In en, this message translates to:
  /// **'No upcoming exams found'**
  String get noUpcomingExams;

  /// No description provided for @noUpcomingExamsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We found no upcoming exam for the courses you registered for and have not passed. Check the official announcement to be sure.'**
  String get noUpcomingExamsSubtitle;

  /// No description provided for @openingOfficialDocument.
  ///
  /// In en, this message translates to:
  /// **'Opening the official document...'**
  String get openingOfficialDocument;

  /// No description provided for @openOfficialAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Open the official announcement'**
  String get openOfficialAnnouncement;

  /// No description provided for @openOfficialDocument.
  ///
  /// In en, this message translates to:
  /// **'Open the official document'**
  String get openOfficialDocument;

  /// No description provided for @orSeparator.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orSeparator;

  /// No description provided for @passed.
  ///
  /// In en, this message translates to:
  /// **'passed'**
  String get passed;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @pickYourRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Pick your restaurant'**
  String get pickYourRestaurant;

  /// No description provided for @preferenceSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Preference saved locally. Server sync failed: {error}'**
  String preferenceSyncFailed(Object error);

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @refreshing.
  ///
  /// In en, this message translates to:
  /// **'REFRESHING…'**
  String get refreshing;

  /// No description provided for @rememberRestaurant.
  ///
  /// In en, this message translates to:
  /// **'We\'ll remember it for next time.'**
  String get rememberRestaurant;

  /// No description provided for @restaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get restaurant;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @scanAtRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Show this code at the restaurant checkout.'**
  String get scanAtRestaurant;

  /// No description provided for @semester.
  ///
  /// In en, this message translates to:
  /// **'Semester {number}'**
  String semester(int number);

  /// No description provided for @servingNow.
  ///
  /// In en, this message translates to:
  /// **'Serving now'**
  String get servingNow;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @showingSavedExams.
  ///
  /// In en, this message translates to:
  /// **'Showing saved exams'**
  String get showingSavedExams;

  /// No description provided for @showingSavedGrades.
  ///
  /// In en, this message translates to:
  /// **'Showing saved grades'**
  String get showingSavedGrades;

  /// No description provided for @showingSavedMenu.
  ///
  /// In en, this message translates to:
  /// **'Showing the saved menu'**
  String get showingSavedMenu;

  /// No description provided for @studentId.
  ///
  /// In en, this message translates to:
  /// **'Student ID'**
  String get studentId;

  /// No description provided for @studentNumber.
  ///
  /// In en, this message translates to:
  /// **'Student number (AEM)'**
  String get studentNumber;

  /// No description provided for @subjectCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} subject} other{{count} subjects}}'**
  String subjectCount(int count);

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @tabGrades.
  ///
  /// In en, this message translates to:
  /// **'Grades'**
  String get tabGrades;

  /// No description provided for @tabMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get tabMenu;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @universityMenus.
  ///
  /// In en, this message translates to:
  /// **'University Menus'**
  String get universityMenus;

  /// No description provided for @unweightedAverage.
  ///
  /// In en, this message translates to:
  /// **'UNWEIGHTED AVERAGE'**
  String get unweightedAverage;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailable;

  /// No description provided for @updateDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get updateDismiss;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading the update, {percent}%'**
  String updateDownloading(int percent);

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'The update could not be downloaded'**
  String get updateFailed;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @updateVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String updateVersion(Object version);

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'UTH Username'**
  String get usernameLabel;

  /// No description provided for @weightedAverage.
  ///
  /// In en, this message translates to:
  /// **'WEIGHTED AVERAGE'**
  String get weightedAverage;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;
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
      <String>['el', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'el':
      return AppLocalizationsEl();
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
