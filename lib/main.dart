import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'l10n/app_localizations.dart';
import 'l10n/locale_controller.dart';
import 'providers/average_mode_controller.dart';
import 'providers/exams_provider.dart';
import 'providers/grades_provider.dart';
import 'providers/menu_notifications_controller.dart';
import 'screens/exams_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_shell.dart';
import 'screens/menu_screen.dart';
import 'services/push_service.dart';
import 'services/widget_service.dart';
import 'theme/app_theme.dart';

void main() async {
  // Ensure Flutter engine is ready before we read from storage
  WidgetsFlutterBinding.ensureInitialized();

  // Load locale-aware date symbols (weekday/month names) for all locales.
  await initializeDateFormatting();
  await PushService.initialize();

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await HomeWidget.registerInteractivityCallback(widgetInteractivityCallback);
  }

  const storage = FlutterSecureStorage();
  final username = (await storage.read(key: 'username'))?.trim();
  final password = await storage.read(key: 'password');
  final isLoggedIn =
      username != null &&
      username.isNotEmpty &&
      password != null &&
      password.isNotEmpty;
  final initialLocale = await readStoredLocale();
  final initialWeightedMode = await readStoredWeightedMode();
  final initialMenuNotifications = await readStoredMenuNotifications();

  runApp(
    ProviderScope(
      overrides: [
        initialLocaleProvider.overrideWithValue(initialLocale),
        initialWeightedModeProvider.overrideWithValue(initialWeightedMode),
        initialMenuNotificationsProvider.overrideWithValue(
          initialMenuNotifications,
        ),
      ],
      child: UthGradesApp(isLoggedIn: isLoggedIn),
    ),
  );
}

class UthGradesApp extends ConsumerStatefulWidget {
  final bool isLoggedIn;

  const UthGradesApp({super.key, required this.isLoggedIn});

  @override
  ConsumerState<UthGradesApp> createState() => _UthGradesAppState();
}

class _UthGradesAppState extends ConsumerState<UthGradesApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<void>? _courseGradedSubscription;
  StreamSubscription<void>? _menuOpenedSubscription;
  StreamSubscription<String?>? _examChangedSubscription;
  StreamSubscription<void>? _examsOpenedSubscription;

  @override
  void initState() {
    super.initState();
    _courseGradedSubscription = PushService.onCourseGraded.listen(
      (_) => _refreshGrades(),
    );
    _menuOpenedSubscription = PushService.onMenuOpened.listen(
      (_) => _openMenu(),
    );
    _examChangedSubscription = PushService.onExamChanged.listen(
      _showExamChange,
    );
    _examsOpenedSubscription = PushService.onExamsOpened.listen(
      (_) => _openExams(),
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => PushService.handleLaunchMessage(),
    );
  }

  @override
  void dispose() {
    _courseGradedSubscription?.cancel();
    _menuOpenedSubscription?.cancel();
    _examChangedSubscription?.cancel();
    _examsOpenedSubscription?.cancel();
    super.dispose();
  }

  void _refreshGrades() {
    if (ref.exists(gradesProvider)) {
      ref.read(gradesProvider.notifier).refreshGrades();
    }
  }

  void _showExamChange(String? text) {
    ref.invalidate(examsProvider);
    if (text == null) return;
    _messengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 10)),
    );
  }

  /// Signed out there is no account to load exams for, so nothing opens.
  Future<void> _openExams() async {
    const storage = FlutterSecureStorage();
    final username = (await storage.read(key: 'username'))?.trim();
    final navigator = _navigatorKey.currentState;
    if (navigator == null || username == null || username.isEmpty) return;

    ref.invalidate(examsProvider);
    navigator.popUntil((route) => route.isFirst);
    navigator.push(MaterialPageRoute(builder: (_) => const ExamsScreen()));
  }

  /// Signed in, the shell switches itself to the Menu tab; here we only clear
  /// whatever is pushed above it. Signed out, there is no shell, so the menu
  /// opens on top of the login screen.
  Future<void> _openMenu() async {
    const storage = FlutterSecureStorage();
    final username = (await storage.read(key: 'username'))?.trim();
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;

    if (username != null && username.isNotEmpty) {
      navigator.popUntil((route) => route.isFirst);
    } else {
      navigator.push(
        MaterialPageRoute(builder: (context) => const RestaurantMenuScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _messengerKey,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      scrollBehavior: const AppScrollBehavior(),
      // null = follow the device locale (Greek fallback via supportedLocales).
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Automatically route based on storage
      home: widget.isLoggedIn ? const HomeShell() : const LoginScreen(),
    );
  }
}
