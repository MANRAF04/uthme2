/// A server timestamp that carries the Athens offset, for example
/// `2027-01-18T09:00:00+02:00`. Dart drops the offset when it parses, so the
/// raw text is kept to show Athens time whatever the device time zone is.
class AthensTime {
  final String raw;
  final DateTime instant;

  /// The date and time as read on a clock in Athens. Flagged UTC only so no
  /// device time zone rule can shift it.
  final DateTime wallClock;

  AthensTime(this.raw)
    : instant = DateTime.parse(raw).toUtc(),
      wallClock = DateTime.parse('${raw.substring(0, 19)}Z');

  /// Calendar days in Athens from [now] until this moment.
  int daysFrom(DateTime now) {
    final athensNow = now.toUtc().add(wallClock.difference(instant));
    return _day(wallClock).difference(_day(athensNow)).inDays;
  }

  static DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
}

class Exam {
  final int id;
  final String courseCode;
  final String title;
  final String printedTitle;
  final AthensTime startsAt;
  final AthensTime? endsAt;
  final String? room;
  final String? note;

  /// The student has to check this exam: its date when [doubtfulDate] is true,
  /// otherwise its title, which is not an exact match for the course.
  final bool needsConfirmation;
  final bool doubtfulDate;

  /// An extra exam this student most likely may not sit yet. [note] says why.
  final bool restricted;
  final List<int> clashesWith;
  final String sourceUrl;

  const Exam({
    required this.id,
    required this.courseCode,
    required this.title,
    required this.printedTitle,
    required this.startsAt,
    required this.endsAt,
    required this.room,
    required this.note,
    required this.needsConfirmation,
    required this.doubtfulDate,
    required this.restricted,
    required this.clashesWith,
    required this.sourceUrl,
  });

  // shortcut: an exam without an end counts as over 3 hours after it starts,
  // revisit if the server starts sending an end for every exam.
  bool isOver(DateTime now) {
    final end =
        endsAt?.instant ?? startsAt.instant.add(const Duration(hours: 3));
    return !end.isAfter(now);
  }

  factory Exam.fromJson(Map<String, dynamic> json) {
    final endsAt = json['ends_at'] as String?;
    final doubtfulDate = json['doubtful_date'] == true;
    return Exam(
      id: json['id'] as int,
      courseCode: json['course_code'] as String,
      title: json['title'] as String,
      printedTitle: json['printed_title'] as String,
      startsAt: AthensTime(json['starts_at'] as String),
      endsAt: endsAt == null ? null : AthensTime(endsAt),
      room: json['room'] as String?,
      note: json['note'] as String?,
      // Anything but an explicit false is shown as "please confirm".
      needsConfirmation: doubtfulDate || json['needs_confirmation'] != false,
      doubtfulDate: doubtfulDate,
      restricted: json['restricted'] == true,
      clashesWith: (json['clashes_with'] as List<dynamic>).cast<int>(),
      sourceUrl: json['source_url'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'course_code': courseCode,
    'title': title,
    'printed_title': printedTitle,
    'starts_at': startsAt.raw,
    'ends_at': endsAt?.raw,
    'room': room,
    'note': note,
    'needs_confirmation': needsConfirmation,
    'doubtful_date': doubtfulDate,
    'restricted': restricted,
    'clashes_with': clashesWith,
    'source_url': sourceUrl,
  };
}

/// The official post the exams were read from.
class ExamTimetable {
  final String title;
  final String url;
  final AthensTime checkedAt;

  /// False when a timetable is published but could not be read.
  final bool read;

  const ExamTimetable({
    required this.title,
    required this.url,
    required this.checkedAt,
    required this.read,
  });

  factory ExamTimetable.fromJson(Map<String, dynamic> json) => ExamTimetable(
    title: json['title'] as String,
    url: json['url'] as String,
    checkedAt: AthensTime(json['checked_at'] as String),
    read: json['read'] == true,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'url': url,
    'checked_at': checkedAt.raw,
    'read': read,
  };
}

class ExamSchedule {
  /// Null when the department is not followed or has published nothing yet.
  final ExamTimetable? timetable;
  final List<Exam> exams;

  const ExamSchedule({required this.timetable, required this.exams});

  /// The server leaves out exams that ended, a saved copy can still hold them.
  /// An exam with a doubtful date stays: the real one may still be ahead, and
  /// the server drops it when the exam period is over.
  List<Exam> listed(DateTime now) =>
      exams.where((exam) => exam.doubtfulDate || !exam.isOver(now)).toList();

  factory ExamSchedule.fromJson(Map<String, dynamic> json) {
    final timetable = json['timetable'] as Map<String, dynamic>?;
    return ExamSchedule(
      timetable: timetable == null ? null : ExamTimetable.fromJson(timetable),
      exams: (json['data'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(Exam.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'timetable': timetable?.toJson(),
    'data': exams.map((exam) => exam.toJson()).toList(),
  };
}

/// Pairs of [exams] that overlap.
int countClashes(List<Exam> exams) {
  var pairs = 0;
  for (var i = 0; i < exams.length; i++) {
    for (var j = i + 1; j < exams.length; j++) {
      if (exams[i].clashesWith.contains(exams[j].id) ||
          exams[j].clashesWith.contains(exams[i].id)) {
        pairs++;
      }
    }
  }
  return pairs;
}
