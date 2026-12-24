// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get academicIdNumber => 'Academic ID number';

  @override
  String get account => 'Account';

  @override
  String get appTitle => 'UTHME2';

  @override
  String get averageSimple => 'Simple';

  @override
  String get averageWeighted => 'Weighted';

  @override
  String get browseDiningMenus => 'Browse dining menus';

  @override
  String get cancel => 'Cancel';

  @override
  String get change => 'Change';

  @override
  String get checkConnection => 'Check your connection and try again.';

  @override
  String get copied => 'Copied';

  @override
  String get couldNotLoadExams => 'Could not load your exams';

  @override
  String couldNotLoadMenu(Object error) {
    return 'Could not load menu: $error';
  }

  @override
  String couldNotLoadRestaurants(Object error) {
    return 'Could not load restaurants: $error';
  }

  @override
  String get couldNotOpenLink => 'Could not open the link';

  @override
  String get couldNotReachPortal => 'Couldn\'t reach the grade portal';

  @override
  String get diningCard => 'Dining card';

  @override
  String get diningCardActive => 'Active';

  @override
  String get diningCardInactive => 'Inactive';

  @override
  String diningCardValidity(Object from, Object to) {
    return 'Valid from $from to $to';
  }

  @override
  String get ectsEarned => 'ECTS earned';

  @override
  String get enterBothCredentials => 'Please enter both username and password.';

  @override
  String examClashCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clashes between your exams',
      one: '$count clash between your exams',
    );
    return '$_temp0';
  }

  @override
  String examClashesWith(Object title) {
    return 'Clashes with $title';
  }

  @override
  String get examPleaseConfirm =>
      'Please confirm: the title is not an exact match';

  @override
  String get examPleaseConfirmDate =>
      'Please confirm: the printed date or time may be wrong';

  @override
  String examPrintedAs(Object title) {
    return 'Printed in the timetable as: $title';
  }

  @override
  String examRoom(Object room) {
    return 'Room: $room';
  }

  @override
  String examsChecked(Object timestamp) {
    return 'Timetable last checked $timestamp';
  }

  @override
  String get examsFooter =>
      'Only courses you registered for and have not passed are listed. Times are in Athens time. Always check the official announcement.';

  @override
  String get examsNotReadable => 'An exam timetable is published';

  @override
  String get examsNotReadableSubtitle =>
      'We could not read it automatically. Open the official announcement to find your exams.';

  @override
  String get fetchingGrades => 'Fetching your latest grades...';

  @override
  String get freeMealsUnavailable => 'Free meals are not available today';

  @override
  String get languageLabel => 'Language';

  @override
  String get lastGrade => 'last grade';

  @override
  String lastUpdated(Object timestamp) {
    return 'Last updated $timestamp';
  }

  @override
  String get logIn => 'Log in';

  @override
  String loginFailed(Object error) {
    return 'Login failed: $error';
  }

  @override
  String get loginHeroSubtitle =>
      'Sign in with your UTH account. We keep you logged in on this device.';

  @override
  String get loginHeroTitle => 'Grades and menu,\nin one tap.';

  @override
  String get logOut => 'Log Out';

  @override
  String get logOutConfirmMessage =>
      'Your saved grades will be removed from this device.';

  @override
  String get logOutConfirmTitle => 'Log out?';

  @override
  String get menuNotifications => 'Meal notifications';

  @override
  String get menuNotificationsSubtitle =>
      'Main courses of your preferred restaurant, 2 hours before lunch and dinner.';

  @override
  String get myExams => 'My Exams';

  @override
  String get myGrades => 'My Grades';

  @override
  String nextExam(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Next exam, in $days days',
      one: 'Next exam, tomorrow',
      zero: 'Next exam, today',
    );
    return '$_temp0';
  }

  @override
  String get noDiningCard => 'No dining card';

  @override
  String get noExamTimetable => 'No exam timetable yet';

  @override
  String get noExamTimetableSubtitle =>
      'Your department has not published one yet, or we do not follow your department.';

  @override
  String get noGradesYet => 'No grades yet';

  @override
  String get noGradesYetSubtitle =>
      'They\'ll show up here once your professors post them.';

  @override
  String get noMenuForDay => 'No menu for this day';

  @override
  String get noMenuForDaySubtitle => 'Use the arrows to check another date.';

  @override
  String get noRestaurantsAvailable =>
      'No restaurants are available at the moment.';

  @override
  String get noStudentDetails => 'No student details yet';

  @override
  String get noStudentDetailsSubtitle =>
      'They will appear after your next grade sync. Pull down to sync now.';

  @override
  String get notificationsLabel => 'Notifications';

  @override
  String notificationsSyncFailed(Object error) {
    return 'Could not update notifications: $error';
  }

  @override
  String get noUpcomingExams => 'No upcoming exams found';

  @override
  String get noUpcomingExamsSubtitle =>
      'We found no upcoming exam for the courses you registered for and have not passed. Check the official announcement to be sure.';

  @override
  String get openingOfficialDocument => 'Opening the official document...';

  @override
  String get openOfficialAnnouncement => 'Open the official announcement';

  @override
  String get openOfficialDocument => 'Open the official document';

  @override
  String get orSeparator => 'or';

  @override
  String get passed => 'passed';

  @override
  String get password => 'Password';

  @override
  String get pickYourRestaurant => 'Pick your restaurant';

  @override
  String preferenceSyncFailed(Object error) {
    return 'Preference saved locally. Server sync failed: $error';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get refreshing => 'REFRESHING…';

  @override
  String get rememberRestaurant => 'We\'ll remember it for next time.';

  @override
  String get restaurant => 'Restaurant';

  @override
  String get retry => 'Retry';

  @override
  String get scanAtRestaurant => 'Show this code at the restaurant checkout.';

  @override
  String semester(int number) {
    return 'Semester $number';
  }

  @override
  String get servingNow => 'Serving now';

  @override
  String get settings => 'Settings';

  @override
  String get showingSavedExams => 'Showing saved exams';

  @override
  String get showingSavedGrades => 'Showing saved grades';

  @override
  String get showingSavedMenu => 'Showing the saved menu';

  @override
  String get studentId => 'Student ID';

  @override
  String get studentNumber => 'Student number (AEM)';

  @override
  String subjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subjects',
      one: '$count subject',
    );
    return '$_temp0';
  }

  @override
  String get systemDefault => 'System default';

  @override
  String get tabGrades => 'Grades';

  @override
  String get tabMenu => 'Menu';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get universityMenus => 'University Menus';

  @override
  String get unweightedAverage => 'UNWEIGHTED AVERAGE';

  @override
  String get updateAvailable => 'Update available';

  @override
  String get updateDismiss => 'Not now';

  @override
  String updateDownloading(int percent) {
    return 'Downloading the update, $percent%';
  }

  @override
  String get updateFailed => 'The update could not be downloaded';

  @override
  String get updateNow => 'Update';

  @override
  String updateVersion(Object version) {
    return 'Version $version';
  }

  @override
  String get usernameLabel => 'UTH Username';

  @override
  String get weightedAverage => 'WEIGHTED AVERAGE';

  @override
  String get yesterday => 'Yesterday';
}
