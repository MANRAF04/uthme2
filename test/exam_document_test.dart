import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uthme2/l10n/app_localizations.dart';
import 'package:uthme2/models/exam.dart';
import 'package:uthme2/providers/exams_provider.dart';
import 'package:uthme2/screens/exams_screen.dart';
import 'package:uthme2/services/exam_document_service.dart';
import 'package:uthme2/theme/app_theme.dart';

const _post = 'https://www.e-ce.uth.gr/πρόγραμμα/';
const _file = 'https://www.e-ce.uth.gr/wp-content/uploads/a.pdf';
final _pdf = Uint8List.fromList('%PDF-1.7 content'.codeUnits);

Future<Uint8List> _download(
  Future<http.Response> Function(http.Request) server, {
  String url = _file,
}) => http.runWithClient(
  () => const ExamDocumentService().download(url, post: _post),
  () => MockClient(server),
);

class _FakeDocuments extends ExamDocumentService {
  final downloads = <String>[];
  final pdf = Completer<Uint8List>();
  final bool hasViewer;
  var opened = 0;

  _FakeDocuments({this.hasViewer = true});

  @override
  Future<Uint8List> download(String url, {required String post}) {
    expect(post, _post);
    downloads.add(url);
    return pdf.future;
  }

  @override
  Future<void> open(Uint8List pdf) async {
    if (!hasViewer) throw PlatformException(code: 'error');
    opened++;
  }
}

class _FakeExams extends ExamsNotifier {
  @override
  Future<ExamsSnapshot?> build() async => ExamsSnapshot(
    fetchedAt: null,
    schedule: ExamSchedule.fromJson({
      'timetable': {
        'title': 'Exams',
        'url': _post,
        'checked_at': '2026-12-24T07:00:00+02:00',
        'read': true,
      },
      'data': [
        for (final id in [1, 2])
          {
            'id': id,
            'course_code': 'C$id',
            'title': 'Course $id',
            'printed_title': 'COURSE $id',
            'starts_at': '2099-01-18T09:00:00+02:00',
            'needs_confirmation': false,
            'clashes_with': <int>[],
            'source_url': '$_file?$id',
          },
      ],
    }),
  );
}

/// Pumps the exams screen and returns the addresses sent to the browser.
Future<List<String>> _pumpScreen(
  WidgetTester tester,
  _FakeDocuments documents,
) async {
  final browser = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/url_launcher'),
    (call) async {
      if (call.method == 'launch') {
        browser.add((call.arguments as Map)['url'] as String);
      }
      return true;
    },
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        examsProvider.overrideWith(_FakeExams.new),
        examDocumentProvider.overrideWithValue(documents),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ExamsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return browser;
}

void main() {
  final openLink = find.text('Open the official document');
  final openingLink = find.text('Opening the official document...');

  test('names the official post to uth.gr and sends no credentials', () async {
    late http.Request request;
    final pdf = await _download((r) async {
      request = r;
      return http.Response.bytes(_pdf, 200);
    });

    expect(pdf, _pdf);
    expect(request.headers, {'Referer': Uri.parse(_post).toString()});
  });

  test('sends no Referer over http or to other sites', () async {
    for (final url in [
      'http://www.e-ce.uth.gr/a.pdf',
      'https://example.org/a.pdf',
      'https://notuth.gr/a.pdf',
      'https://uth.gr.example.org/a.pdf',
    ]) {
      await _download((request) async {
        expect(request.headers, isEmpty, reason: url);
        return http.Response.bytes(_pdf, 200);
      }, url: url);
    }
  });

  test('a redirect to another site does not carry the Referer', () async {
    final referers = <String, String?>{};
    await _download((request) async {
      referers[request.url.host] = request.headers['Referer'];
      if (request.url.host == 'example.org') {
        return http.Response.bytes(_pdf, 200);
      }
      return http.Response(
        '',
        302,
        headers: {'location': 'https://example.org/a.pdf'},
        isRedirect: true,
      );
    });

    expect(referers['www.e-ce.uth.gr'], isNotNull);
    expect(referers.containsKey('example.org'), isTrue);
    expect(referers['example.org'], isNull);
  });

  test('refuses errors, other content, large files and other links', () async {
    Future<void> refuses(http.Response response, {String url = _file}) =>
        expectLater(
          _download((_) async => response, url: url),
          throwsA(isA<Exception>()),
        );

    await refuses(http.Response.bytes(_pdf, 403));
    await refuses(http.Response('<html>', 200));
    await refuses(http.Response('', 200));
    await refuses(
      http.Response.bytes(
        Uint8List(ExamDocumentService.maxBytes + 1)..setAll(0, _pdf),
        200,
      ),
    );
    await refuses(http.Response.bytes(_pdf, 200), url: 'file:///a.pdf');
  });

  testWidgets(
    'saves over the old file, in the folder Android shares',
    (tester) async {
      await tester.runAsync(() async {
        final cache = await Directory.systemTemp.createTemp();
        addTearDown(() => cache.delete(recursive: true));
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => cache.path,
        );

        const documents = ExamDocumentService();
        await documents.open(Uint8List.fromList([..._pdf, ..._pdf]));
        await documents.open(_pdf);

        final files = cache.listSync(recursive: true).whereType<File>();
        expect(files.single.path, '${cache.path}/exams/exam_timetable.pdf');
        expect(files.single.readAsBytesSync(), _pdf);
      });

      final paths = File('android/app/src/main/res/xml/filepaths.xml');
      expect(
        paths.readAsStringSync(),
        contains('<cache-path name="exam_documents" path="exams/" />'),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('shows progress, ignores more taps, then opens the file', (
    tester,
  ) async {
    final documents = _FakeDocuments();
    final browser = await _pumpScreen(tester, documents);

    await tester.tap(openLink.first);
    await tester.pump();
    expect(openingLink, findsOneWidget);

    await tester.tap(openingLink);
    await tester.tap(openLink);
    await tester.pump();
    expect(documents.downloads, ['$_file?1']);

    documents.pdf.complete(_pdf);
    await tester.pumpAndSettle();
    expect(documents.opened, 1);
    expect(openingLink, findsNothing);
    expect(browser, isEmpty);
  });

  testWidgets('a failed download opens the official post', (tester) async {
    final documents = _FakeDocuments();
    final browser = await _pumpScreen(tester, documents);

    await tester.tap(openLink.first);
    await tester.pump();
    documents.pdf.completeError(Exception('403'));
    await tester.pumpAndSettle();

    expect(documents.opened, 0);
    expect(browser, [Uri.parse(_post).toString()]);
    expect(openLink, findsNWidgets(2));
  });

  testWidgets('no PDF viewer opens the official post', (tester) async {
    final documents = _FakeDocuments(hasViewer: false);
    final browser = await _pumpScreen(tester, documents);

    await tester.tap(openLink.first);
    documents.pdf.complete(_pdf);
    await tester.pumpAndSettle();

    expect(browser, [Uri.parse(_post).toString()]);
  });

  testWidgets('leaving the screen while loading opens nothing', (tester) async {
    final documents = _FakeDocuments();
    final browser = await _pumpScreen(tester, documents);

    await tester.tap(openLink.first);
    await tester.pumpWidget(const SizedBox());
    documents.pdf.complete(_pdf);
    await tester.pump();

    expect(documents.opened, 0);
    expect(browser, isEmpty);
  });
}
