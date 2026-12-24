import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uthme2/l10n/app_localizations.dart';
import 'package:uthme2/models/exam.dart';
import 'package:uthme2/models/grade.dart';
import 'package:uthme2/providers/average_mode_controller.dart';
import 'package:uthme2/providers/exams_provider.dart';
import 'package:uthme2/screens/exams_screen.dart';
import 'package:uthme2/screens/grades_screen.dart';
import 'package:uthme2/services/cache_service.dart';
import 'package:uthme2/theme/app_theme.dart';
import 'package:uthme2/widgets/exams_card.dart';

Map<String, dynamic> _examJson({
  int id = 1,
  String title = 'GIS',
  String startsAt = '2099-01-18T09:00:00+02:00',
  String? endsAt = '2099-01-18T11:00:00+02:00',
  bool needsConfirmation = false,
  bool doubtfulDate = false,
  bool restricted = false,
  List<int> clashesWith = const [],
}) => {
  'id': id,
  'course_code': 'C$id',
  'title': title,
  'printed_title': 'printed $title',
  'starts_at': startsAt,
  'ends_at': endsAt,
  'room': null,
  'note': null,
  'needs_confirmation': needsConfirmation,
  'doubtful_date': doubtfulDate,
  'restricted': restricted,
  'clashes_with': clashesWith,
  'source_url': 'https://example.org/exams.pdf',
};

Map<String, dynamic> _scheduleJson(
  List<Map<String, dynamic>> exams, {
  bool read = true,
}) => {
  'status': 'success',
  'timetable': {
    'title': 'Exam timetable',
    'url': 'https://example.org/post',
    'checked_at': '2026-12-24T07:00:00+02:00',
    'read': read,
  },
  'data': exams,
};

/// Serves one grade and answers /exams with [examsStatus] and [exams].
MockClient _server({int examsStatus = 200, Object? exams}) {
  return MockClient((request) async {
    if (request.url.path.endsWith('/exams')) {
      return http.Response(jsonEncode(exams ?? {'detail': 'x'}), examsStatus);
    }
    final grade = Grade(
      id: '1',
      title: 'Algebra',
      code: 'A1',
      semester: 1,
      ects: 5,
      grade: 8,
      passed: true,
    );
    return http.Response(
      jsonEncode({
        'status': 'success',
        'data': [grade.toJson()],
      }),
      200,
    );
  });
}

/// The state once the request has ended, past the saved copy shown meanwhile.
Future<ExamsSnapshot?> _loadExams(MockClient client) {
  return http.runWithClient(() async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final settled = Completer<ExamsSnapshot?>();
    container.listen(examsProvider, (_, next) {
      if (next.isLoading || (next.value?.isRefreshing ?? false)) return;
      if (!settled.isCompleted) settled.complete(next.value);
    });
    return settled.future.timeout(const Duration(seconds: 5));
  }, () => client);
}

Future<void> _pumpGrades(WidgetTester tester, MockClient client) {
  return http.runWithClient(() async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [initialWeightedModeProvider.overrideWithValue(true)],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const GradesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }, () => client);
}

void main() {
  // Off Android, so the home screen widget channel is never called.
  final linux = TargetPlatformVariant.only(TargetPlatform.linux);

  setUp(
    () => FlutterSecureStorage.setMockInitialValues({
      'username': 'demo',
      'password': 'secret',
    }),
  );

  test('shows Athens time and counts Athens days', () {
    final time = AthensTime('2027-01-18T09:00:00+02:00');

    expect(time.instant, DateTime.utc(2027, 1, 18, 7));
    expect(time.wallClock, DateTime.utc(2027, 1, 18, 9));
    // 23:30 in Athens on the 17th, then 00:30 on the 18th.
    expect(time.daysFrom(DateTime.utc(2027, 1, 17, 21, 30)), 1);
    expect(time.daysFrom(DateTime.utc(2027, 1, 17, 22, 30)), 0);
  });

  test('an unclear match is never shown as certain', () {
    final json = _examJson()..remove('needs_confirmation');
    expect(Exam.fromJson(json).needsConfirmation, isTrue);
  });

  test('a doubtful date always needs confirmation, a missing one is false', () {
    final doubtful = Exam.fromJson(_examJson(doubtfulDate: true));
    expect(doubtful.doubtfulDate, isTrue);
    expect(doubtful.needsConfirmation, isTrue);

    final json = _examJson()..remove('doubtful_date');
    expect(Exam.fromJson(json).doubtfulDate, isFalse);
  });

  test('reads a real server response', () {
    final json =
        jsonDecode(File('test/fixtures/exams_real.json').readAsStringSync())
            as Map<String, dynamic>;
    final schedule = ExamSchedule.fromJson(json);

    // Recorded before the server sent restricted, so it reads as false.
    for (final exam in json['data'] as List) {
      (exam as Map)['restricted'] = false;
    }
    expect({'status': 'success', ...schedule.toJson()}, json);
    expect(schedule.timetable!.read, isTrue);
    expect(
      schedule.timetable!.checkedAt.wallClock,
      DateTime.utc(2026, 12, 24, 17, 13, 32),
    );
    expect(schedule.listed(DateTime.utc(2026, 12, 24)), hasLength(5));
    expect(countClashes(schedule.exams), 1);

    final matlab = schedule.exams.first;
    expect(matlab.startsAt.wallClock, DateTime.utc(2027, 2, 3, 13));
    expect(
      [for (final exam in schedule.exams) exam.doubtfulDate],
      [true, false, false, true, false],
    );
    expect(
      [for (final exam in schedule.exams) exam.needsConfirmation],
      [true, false, false, true, true],
    );
  });

  test('the list leaves out exams that ended', () {
    final schedule = ExamSchedule.fromJson(
      _scheduleJson([_examJson(id: 1), _examJson(id: 2, endsAt: null)]),
    );

    List<int> idsAt(DateTime now) =>
        schedule.listed(now).map((exam) => exam.id).toList();
    expect(idsAt(DateTime.utc(2099, 1, 18, 8)), [1, 2]);
    expect(idsAt(DateTime.utc(2099, 1, 18, 9)), [2]);
    expect(idsAt(DateTime.utc(2099, 1, 18, 10)), isEmpty);
  });

  test('a clash counts once, whichever side reports it', () {
    final exams = [
      Exam.fromJson(_examJson(id: 1, clashesWith: [2])),
      Exam.fromJson(_examJson(id: 2, clashesWith: [1])),
      Exam.fromJson(_examJson(id: 3)),
    ];
    expect(countClashes(exams), 1);
  });

  test('a 404 without a saved copy is null, not an error', () async {
    expect(await _loadExams(_server(examsStatus: 404)), isNull);
  });

  test('a failure falls back to the saved copy, marked as saved', () async {
    final fresh = await _loadExams(
      _server(
        exams: _scheduleJson([
          _examJson(needsConfirmation: true, restricted: true),
        ]),
      ),
    );
    expect(fresh!.schedule.exams.single.restricted, isTrue);
    expect(fresh.isStale, isFalse);

    final saved = await _loadExams(_server(examsStatus: 500));
    expect(saved!.isStale, isTrue);
    expect(saved.schedule.toJson(), fresh.schedule.toJson());

    await CacheService.clearExams('demo');
    expect(await _loadExams(_server(examsStatus: 500)), isNull);
  });

  testWidgets('Grades still works when the server has no exams endpoint', (
    tester,
  ) async {
    await _pumpGrades(tester, _server(examsStatus: 404));

    expect(find.text('Algebra'), findsWidgets);
    expect(find.textContaining('exam'), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: linux);

  testWidgets('the card opens the list with doubts, clashes and sources', (
    tester,
  ) async {
    final client = _server(
      exams: _scheduleJson([
        _examJson(needsConfirmation: true, clashesWith: [2]),
        _examJson(id: 2, title: 'Farming', clashesWith: [1]),
      ]),
    );
    await _pumpGrades(tester, client);

    expect(find.textContaining('Next exam'), findsOneWidget);
    expect(find.textContaining('Please confirm'), findsOneWidget);
    expect(find.text('1 clash between your exams'), findsOneWidget);
    expect(find.textContaining('24 Dec, 07:00'), findsOneWidget);

    await tester.tap(find.text('GIS'));
    await tester.pumpAndSettle();

    expect(find.byType(ExamsScreen), findsOneWidget);
    expect(find.textContaining('Please confirm'), findsOneWidget);
    expect(find.textContaining('printed GIS'), findsOneWidget);
    expect(find.text('Clashes with Farming'), findsOneWidget);
    expect(find.text('Open the official document'), findsNWidgets(2));
    await tester.scrollUntilVisible(
      find.text('Open the official announcement'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.textContaining('24 Dec, 07:00'), findsOneWidget);
  }, variant: linux);

  testWidgets('a doubtful date never blames the title', (tester) async {
    await _pumpGrades(
      tester,
      _server(
        exams: _scheduleJson([
          _examJson(needsConfirmation: true, doubtfulDate: true),
        ]),
      ),
    );
    final dateText = find.textContaining('date or time may be wrong');
    final titleText = find.textContaining('not an exact match');

    expect(dateText, findsOneWidget);
    expect(titleText, findsNothing);

    await tester.tap(find.text('GIS'));
    await tester.pumpAndSettle();

    expect(find.byType(ExamsScreen), findsOneWidget);
    expect(dateText, findsOneWidget);
    expect(titleText, findsNothing);
  }, variant: linux);

  final pastDoubtful = _examJson(
    id: 9,
    title: 'Matlab',
    startsAt: '2020-02-03T13:00:00+02:00',
    endsAt: '2020-02-03T15:00:00+02:00',
    needsConfirmation: true,
    doubtfulDate: true,
  );

  testWidgets('a passed doubtful date is listed but is not the next exam', (
    tester,
  ) async {
    await _pumpGrades(
      tester,
      _server(exams: _scheduleJson([pastDoubtful, _examJson()])),
    );

    expect(find.textContaining('Next exam'), findsOneWidget);
    expect(find.text('GIS'), findsOneWidget);
    expect(find.text('Matlab'), findsNothing);

    await tester.tap(find.text('GIS'));
    await tester.pumpAndSettle();

    expect(find.text('Matlab'), findsOneWidget);
    expect(find.text('GIS'), findsOneWidget);
    expect(find.textContaining('date or time may be wrong'), findsOneWidget);
  }, variant: linux);

  testWidgets('only a passed doubtful date left shows no day count', (
    tester,
  ) async {
    await _pumpGrades(tester, _server(exams: _scheduleJson([pastDoubtful])));

    expect(find.text('My Exams'), findsOneWidget);
    expect(find.text('Matlab'), findsOneWidget);
    expect(find.textContaining('date or time may be wrong'), findsOneWidget);
    expect(find.textContaining('Next exam'), findsNothing);
    expect(find.textContaining('days'), findsNothing);
  }, variant: linux);

  testWidgets('the card shows the condition of the next exam only', (
    tester,
  ) async {
    await _pumpGrades(
      tester,
      _server(
        exams: _scheduleJson([
          _examJson()..['note'] = 'Final year only',
          _examJson(id: 2, title: 'Farming')..['note'] = 'Second condition',
        ]),
      ),
    );

    expect(find.widgetWithText(ExamFlag, 'Final year only'), findsOneWidget);
    expect(find.text('Second condition'), findsNothing);
  }, variant: linux);

  final restricted = _examJson(
    id: 8,
    title: 'Calculus',
    startsAt: '2098-01-18T09:00:00+02:00',
    endsAt: '2098-01-18T11:00:00+02:00',
    restricted: true,
  )..['note'] = 'Final year only';

  testWidgets('a restricted exam is listed but is not the next exam', (
    tester,
  ) async {
    await _pumpGrades(
      tester,
      _server(exams: _scheduleJson([restricted, _examJson()])),
    );

    expect(find.textContaining('Next exam'), findsOneWidget);
    expect(find.text('GIS'), findsOneWidget);
    expect(find.text('Calculus'), findsNothing);
    expect(find.text('Final year only'), findsNothing);

    await tester.tap(find.text('GIS'));
    await tester.pumpAndSettle();

    expect(find.text('Calculus'), findsOneWidget);
    expect(find.text('Final year only'), findsOneWidget);
  }, variant: linux);

  testWidgets('only a restricted exam left shows no day count', (tester) async {
    await _pumpGrades(tester, _server(exams: _scheduleJson([restricted])));

    expect(find.text('My Exams'), findsOneWidget);
    expect(find.text('Calculus'), findsOneWidget);
    expect(find.text('Final year only'), findsOneWidget);
    expect(find.textContaining('Next exam'), findsNothing);
    expect(find.textContaining('days'), findsNothing);
  }, variant: linux);

  testWidgets('an unreadable timetable says so and keeps the link', (
    tester,
  ) async {
    await _pumpGrades(tester, _server(exams: _scheduleJson([], read: false)));

    await tester.tap(find.text('An exam timetable is published'));
    await tester.pumpAndSettle();

    expect(find.textContaining('could not read it'), findsOneWidget);
    expect(find.text('Open the official announcement'), findsOneWidget);
  }, variant: linux);
}
