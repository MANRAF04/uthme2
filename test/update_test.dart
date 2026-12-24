import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ota_update/ota_update.dart';
import 'package:uthme2/l10n/app_localizations.dart';
import 'package:uthme2/providers/update_provider.dart';
import 'package:uthme2/services/update_service.dart';
import 'package:uthme2/theme/app_theme.dart';
import 'package:uthme2/widgets/update_banner.dart';

/// GitHub with [latest] as its latest release, with or without an APK.
MockClient _gitHub(String latest, {bool hasApk = true}) {
  return MockClient((request) async {
    if (request.url.path.endsWith('/releases/latest')) {
      return http.Response(
        '',
        302,
        headers: {
          'location': 'https://github.com/MANRAF04/uthme2/releases/tag/$latest',
        },
        isRedirect: true,
      );
    }
    expect(request.url.toString(), UpdateService.apkUrl(latest.substring(1)));
    return http.Response('', hasApk ? 302 : 404, isRedirect: hasApk);
  });
}

Future<String?> _findNewer(MockClient client, {String current = '1.1.3'}) =>
    http.runWithClient(() => UpdateService.findNewer(current), () => client);

Future<void> _pumpBanner(
  WidgetTester tester,
  MockClient client, {
  String current = '1.1.3',
}) {
  return http.runWithClient(() async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appVersionProvider.overrideWithValue(current)],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(bottomNavigationBar: UpdateBanner()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }, () => client);
}

/// The Android side of ota_update: records downloads and sends its events.
class _FakePlugin {
  static const _channel = 'sk.fourq.ota_update/stream';
  static const _codec = StandardMethodCodec();

  final TestDefaultBinaryMessenger _messenger;
  final urls = <String>[];

  _FakePlugin(WidgetTester tester)
    : _messenger = tester.binding.defaultBinaryMessenger {
    _messenger.setMockMethodCallHandler(const MethodChannel(_channel), (
      call,
    ) async {
      if (call.method == 'listen') {
        urls.add((call.arguments as Map)['url'] as String);
      }
      return null;
    });
  }

  void send(int status, [String value = '']) =>
      _emit(_codec.encodeSuccessEnvelope(['$status', value]));

  void fail(int status) => _emit(_codec.encodeErrorEnvelope(code: '$status'));

  void end() => _emit(null);

  void _emit(ByteData? data) =>
      _messenger.handlePlatformMessage(_channel, data, (_) {});
}

void main() {
  final android = TargetPlatformVariant.only(TargetPlatform.android);

  test('compares versions as numbers', () {
    expect(UpdateService.isNewer('1.10.0', '1.9.9'), isTrue);
    expect(UpdateService.isNewer('2.0.0', '1.9.9'), isTrue);
    expect(UpdateService.isNewer('1.1.3', '1.1.3'), isFalse);
    expect(UpdateService.isNewer('1.1.2', '1.1.3'), isFalse);
    expect(UpdateService.isNewer('1.2', '1.1.3'), isFalse);
    expect(UpdateService.isNewer('1.2.0-beta', '1.1.3'), isFalse);
  });

  test('offers only a newer release that has an APK', () async {
    expect(await _findNewer(_gitHub('v1.2.0')), '1.2.0');
    expect(await _findNewer(_gitHub('v1.1.3')), isNull);
    expect(await _findNewer(_gitHub('v1.2.0', hasApk: false)), isNull);
    expect(
      await _findNewer(MockClient((_) async => http.Response('', 503))),
      isNull,
    );
  });

  testWidgets('downloads with progress and survives a cancelled install', (
    tester,
  ) async {
    final plugin = _FakePlugin(tester);
    await _pumpBanner(tester, _gitHub('v1.2.0'));
    expect(find.text('Update available'), findsOneWidget);
    expect(find.text('Version 1.2.0'), findsOneWidget);

    await tester.tap(find.text('Update'));
    await tester.pump();
    expect(plugin.urls, [UpdateService.apkUrl('1.2.0')]);

    plugin.send(OtaStatus.DOWNLOADING.index, '45');
    await tester.pumpAndSettle();
    expect(find.text('Downloading the update, 45%'), findsOneWidget);
    expect(find.text('Update'), findsNothing);

    plugin.send(OtaStatus.INSTALLING.index);
    plugin.end();
    await tester.pumpAndSettle();
    expect(find.text('Update available'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);
  }, variant: android);

  testWidgets('a failed download can be tried again', (tester) async {
    final plugin = _FakePlugin(tester);
    await _pumpBanner(tester, _gitHub('v1.2.0'));
    await tester.tap(find.text('Update'));
    await tester.pump();

    plugin.fail(OtaStatus.DOWNLOAD_ERROR.index);
    plugin.end();
    await tester.pumpAndSettle();
    expect(find.text('The update could not be downloaded'), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    await tester.pump();
    expect(plugin.urls, hasLength(2));
    expect(find.text('Downloading the update, 0%'), findsOneWidget);
  }, variant: android);

  testWidgets('not now hides the offer', (tester) async {
    await _pumpBanner(tester, _gitHub('v1.2.0'));
    await tester.tap(find.bySemanticsLabel('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Update available'), findsNothing);
  }, variant: android);

  testWidgets('a local build never offers an update', (tester) async {
    await _pumpBanner(tester, _gitHub('v9.0.0'), current: '');
    expect(find.text('Update available'), findsNothing);
  }, variant: android);

  testWidgets(
    'only Android offers an update',
    (tester) async {
      await _pumpBanner(tester, _gitHub('v9.0.0'));
      expect(find.text('Update available'), findsNothing);
    },
    variant: TargetPlatformVariant.all(excluding: {TargetPlatform.android}),
  );
}
