import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/exam.dart';
import '../providers/exams_provider.dart';
import '../screens/exams_screen.dart';
import '../theme/app_theme.dart';
import 'pressable.dart';

/// Next exam on the Grades tab. Takes no space when there is no timetable or
/// the exams could not be loaded.
class ExamsCard extends ConsumerWidget {
  const ExamsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(examsProvider).value;
    final timetable = snapshot?.schedule.timetable;
    if (snapshot == null || timetable == null) return const SizedBox.shrink();

    final p = context.palette;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final exams = snapshot.schedule.listed(now);
    final next = exams
        .where((exam) => !exam.restricted && !exam.isOver(now))
        .firstOrNull;
    // Without a next exam, a restricted one or a doubtful one whose printed
    // date has passed.
    final shown = next ?? exams.firstOrNull;
    final clashes = countClashes(exams);
    final checked = l10n.examsChecked(
      DateFormat('d MMM, HH:mm', locale).format(timetable.checkedAt.wallClock),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      child: Semantics(
        button: true,
        child: Pressable(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ExamsScreen()),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        next == null
                            ? l10n.myExams
                            : l10n.nextExam(next.startsAt.daysFrom(now)),
                        style: AppText.footnote.copyWith(
                          color: p.secondaryLabel,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        shown?.title ??
                            (timetable.read
                                ? l10n.noUpcomingExams
                                : l10n.examsNotReadable),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.headline.copyWith(color: p.label),
                      ),
                      if (shown != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          examWhen(shown, locale),
                          style: figures(
                            AppText.subheadline,
                          ).copyWith(color: p.label),
                        ),
                        if (shown.needsConfirmation)
                          ExamFlag(
                            text: examConfirmText(shown, l10n),
                            color: p.warning,
                          ),
                        if (shown.note case final note?)
                          ExamFlag(text: note, color: p.warning),
                      ],
                      if (clashes > 0)
                        ExamFlag(
                          text: l10n.examClashCount(clashes),
                          color: p.danger,
                        ),
                      const SizedBox(height: 6),
                      Text(
                        checked,
                        style: figures(
                          AppText.footnote,
                        ).copyWith(color: p.secondaryLabel),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  CupertinoIcons.chevron_forward,
                  size: 17,
                  color: p.tertiaryLabel,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What the student has to check on an exam that needs confirmation.
String examConfirmText(Exam exam, AppLocalizations l10n) =>
    exam.doubtfulDate ? l10n.examPleaseConfirmDate : l10n.examPleaseConfirm;

/// Day and hours of an exam, in Athens time.
String examWhen(Exam exam, String locale) {
  final day = DateFormat.MMMMEEEEd(locale).format(exam.startsAt.wallClock);
  final hour = DateFormat.Hm(locale);
  final start = hour.format(exam.startsAt.wallClock);
  final endsAt = exam.endsAt;
  if (endsAt == null) return '$day, $start';
  return '$day, $start – ${hour.format(endsAt.wallClock)}';
}

/// A warning line about one exam: a clash, a doubt or a printed condition.
class ExamFlag extends StatelessWidget {
  final String text;
  final Color color;

  const ExamFlag({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            CupertinoIcons.exclamationmark_circle_fill,
            size: 17,
            color: color,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: AppText.footnote.copyWith(
                color: context.palette.label,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
