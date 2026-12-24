import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uthme2/l10n/app_localizations.dart';
import 'package:uthme2/screens/home_shell.dart';
import 'package:uthme2/screens/login_screen.dart';
import 'package:uthme2/theme/app_theme.dart';
import 'package:uthme2/widgets/buttons.dart';

/// Logs in against a server that has to scrape first. [taskStatus] is how the
/// scrape ends.
Future<void> _logIn(WidgetTester tester, {required String taskStatus}) {
  var gradesCalls = 0;
  final client = MockClient((request) async {
    if (request.url.path.endsWith('/task-status/t1')) {
      return http.Response(
        jsonEncode({'status': taskStatus, 'message': 'rejected'}),
        200,
      );
    }
    gradesCalls++;
    return http.Response(
      jsonEncode(
        gradesCalls == 1
            ? {'status': 'processing', 'task_id': 't1'}
            : {'status': 'success', 'data': []},
      ),
      200,
    );
  });

  return http.runWithClient(() async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField).at(0), 'demo');
    await tester.enterText(find.byType(TextField).at(1), 'secret');
    await tester.ensureVisible(find.byType(PrimaryButton));
    await tester.tap(find.byType(PrimaryButton));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }, () => client);
}

void main() {
  const storage = FlutterSecureStorage();
  // Off Android, so the home screen widget channel is never called.
  final linux = TargetPlatformVariant.only(TargetPlatform.linux);

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('a first login that has to scrape saves and opens the app', (
    tester,
  ) async {
    await _logIn(tester, taskStatus: 'completed');

    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(await storage.read(key: 'username'), 'demo');
    expect(await storage.read(key: 'password'), 'secret');
  }, variant: linux);

  testWidgets('a failed scrape stays on login and saves nothing', (
    tester,
  ) async {
    await _logIn(tester, taskStatus: 'failed');

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.textContaining('rejected'), findsOneWidget);
    expect(await storage.read(key: 'username'), isNull);
    expect(await storage.read(key: 'password'), isNull);
  }, variant: linux);
}
