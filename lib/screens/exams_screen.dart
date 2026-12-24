import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../models/exam.dart';
import '../providers/exams_provider.dart';
import '../services/exam_document_service.dart';
import '../theme/app_theme.dart';
import '../widgets/exams_card.dart';
import '../widgets/grouped.dart';
import '../widgets/large_title_bar.dart';
import '../widgets/pressable.dart';
import '../widgets/saved_data_banner.dart';
import '../widgets/status_view.dart';

/// Upcoming exams of the courses the student registered for and has not
/// passed, as read from the department's official timetable.
class ExamsScreen extends ConsumerWidget {
  const ExamsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final examsAsync = ref.watch(examsProvider);
    final snapshot = examsAsync.value;
    final timetable = snapshot?.schedule.timetable;
    void reload() => ref.invalidate(examsProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          LargeTitleBar(
            title: l10n.myExams,
            actions: [
              if (snapshot != null &&
                  (examsAsync.isLoading || snapshot.isRefreshing))
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: CupertinoActivityIndicator(),
                ),
            ],
          ),
          if (snapshot != null)
            CupertinoSliverRefreshControl(
              onRefresh: () => ref.refresh(examsProvider.future),
            ),
          if (snapshot == null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: examsAsync.isLoading
                  ? const Center(child: CupertinoActivityIndicator(radius: 12))
                  : StatusView(
                      icon: CupertinoIcons.wifi_exclamationmark,
                      title: l10n.couldNotLoadExams,
                      message: l10n.checkConnection,
                      actionLabel: l10n.retry,
                      onAction: reload,
                    ),
            )
          else ...[
            if (snapshot.isStale)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: SavedDataBanner(
                    title: l10n.showingSavedExams,
                    fetchedAt: snapshot.fetchedAt,
                    onRetry: reload,
                  ),
                ),
              ),
            if (timetable == null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: StatusView(
                  icon: CupertinoIcons.calendar,
                  title: l10n.noExamTimetable,
                  message: l10n.noExamTimetableSubtitle,
                ),
              )
            else
              SliverToBoxAdapter(
                child: _Timetable(
                  timetable: timetable,
                  exams: snapshot.schedule.listed(DateTime.now()),
                ),
              ),
          ],
          SliverToBoxAdapter(
            child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 12),
          ),
        ],
      ),
    );
  }
}

class _Timetable extends ConsumerStatefulWidget {
  final ExamTimetable timetable;
  final List<Exam> exams;

  const _Timetable({required this.timetable, required this.exams});

  @override
  ConsumerState<_Timetable> createState() => _TimetableState();
}

class _TimetableState extends ConsumerState<_Timetable> {
  /// The exam whose document is loading. One at a time, for the whole list.
  int? _openingId;

  /// Opens the document, or the official post in the browser when that fails,
  /// so the student always reaches the official source.
  Future<void> _openDocument(Exam exam) async {
    if (_openingId != null) return;
    setState(() => _openingId = exam.id);

    final documents = ref.read(examDocumentProvider);
    final post = widget.timetable.url;
    var opened = false;
    try {
      final pdf = await documents.download(exam.sourceUrl, post: post);
      // The student has left the screen: do not open a viewer over the app.
      if (!mounted) return;
      await documents.open(pdf);
      opened = true;
    } catch (error) {
      debugPrint('[Exams] Could not open the document: $error');
    }

    if (!mounted) return;
    setState(() => _openingId = null);
    if (!opened) await _openLink(context, post);
  }

  @override
  Widget build(BuildContext context) {
    final timetable = widget.timetable;
    final exams = widget.exams;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final titles = {for (final exam in exams) exam.id: exam.title};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (exams.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: StatusView(
              icon: CupertinoIcons.calendar,
              title: timetable.read
                  ? l10n.noUpcomingExams
                  : l10n.examsNotReadable,
              message: timetable.read
                  ? l10n.noUpcomingExamsSubtitle
                  : l10n.examsNotReadableSubtitle,
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: GroupedSection(
              footer: l10n.examsFooter,
              children: [
                for (final exam in exams)
                  _ExamRow(
                    exam: exam,
                    clashTitles: [
                      for (final id in exam.clashesWith) ?titles[id],
                    ],
                    opening: exam.id == _openingId,
                    onOpenDocument: () => _openDocument(exam),
                  ),
              ],
            ),
          ),
        GroupedSection(
          footer: l10n.examsChecked(
            DateFormat(
              'd MMM, HH:mm',
              locale,
            ).format(timetable.checkedAt.wallClock),
          ),
          children: [
            GroupedRow(
              title: l10n.openOfficialAnnouncement,
              subtitle: timetable.title,
              showChevron: true,
              onTap: () => _openLink(context, timetable.url),
            ),
          ],
        ),
      ],
    );
  }
}

class _ExamRow extends StatelessWidget {
  final Exam exam;
  final List<String> clashTitles;
  final bool opening;
  final VoidCallback onOpenDocument;

  const _ExamRow({
    required this.exam,
    required this.clashTitles,
    required this.opening,
    required this.onOpenDocument,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final room = exam.room;
    final note = exam.note;
    final secondary = AppText.footnote.copyWith(color: p.secondaryLabel);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            examWhen(exam, locale),
            style: figures(
              AppText.subheadline,
            ).copyWith(color: p.accent, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(exam.title, style: AppText.callout.copyWith(color: p.label)),
          if (room != null) Text(l10n.examRoom(room), style: secondary),
          if (exam.needsConfirmation) ...[
            ExamFlag(text: examConfirmText(exam, l10n), color: p.warning),
            const SizedBox(height: 2),
            Text(l10n.examPrintedAs(exam.printedTitle), style: secondary),
          ],
          for (final title in clashTitles)
            ExamFlag(text: l10n.examClashesWith(title), color: p.danger),
          if (note != null) ExamFlag(text: note, color: p.warning),
          Semantics(
            link: true,
            child: Pressable(
              pressedScale: 1,
              pressedOpacity: 0.4,
              onTap: opening ? null : onOpenDocument,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    if (opening) ...[
                      const CupertinoActivityIndicator(radius: 7),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        opening
                            ? l10n.openingOfficialDocument
                            : l10n.openOfficialDocument,
                        style: AppText.footnote.copyWith(
                          color: opening ? p.secondaryLabel : p.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The addresses come from department websites, so only web links are opened.
Future<void> _openLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = AppLocalizations.of(context).couldNotOpenLink;
  final uri = Uri.tryParse(url);
  var opened = false;

  if (uri != null && (uri.isScheme('https') || uri.isScheme('http'))) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint('[Exams] Could not open $uri: $error');
    }
  }
  if (!opened) messenger.showSnackBar(SnackBar(content: Text(message)));
}
