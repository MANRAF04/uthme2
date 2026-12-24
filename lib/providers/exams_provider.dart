import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/exam.dart';
import '../services/cache_service.dart';
import 'grades_provider.dart';

/// The schedule on screen. [isStale] means the newest request failed and this
/// is the copy saved on the device. [isRefreshing] means it is that copy while
/// the request is still running.
class ExamsSnapshot {
  final ExamSchedule schedule;
  final DateTime? fetchedAt;
  final bool isStale;
  final bool isRefreshing;

  const ExamsSnapshot({
    required this.schedule,
    required this.fetchedAt,
    this.isStale = false,
    this.isRefreshing = false,
  });
}

/// Null when there is nothing to show: the request failed (an older server
/// answers 404) and no copy is saved. Never an error, so the Grades tab cannot
/// break because of exams. Reload with `ref.invalidate(examsProvider)`.
final examsProvider =
    AsyncNotifierProvider.autoDispose<ExamsNotifier, ExamsSnapshot?>(
      ExamsNotifier.new,
    );

class ExamsNotifier extends AsyncNotifier<ExamsSnapshot?> {
  static const _storage = FlutterSecureStorage();

  @override
  Future<ExamsSnapshot?> build() async {
    ExamsSnapshot? saved;
    try {
      final username = (await _storage.read(key: 'username'))?.trim();
      final password = await _storage.read(key: 'password');
      if (username == null ||
          username.isEmpty ||
          password == null ||
          password.isEmpty) {
        return null;
      }

      final cached = await CacheService.readExams(username);
      if (cached != null) {
        saved = ExamsSnapshot(
          schedule: cached.data,
          fetchedAt: cached.fetchedAt,
          isStale: true,
        );
        // Paint the saved copy while the request below is running.
        if (ref.mounted) {
          state = AsyncValue.data(
            ExamsSnapshot(
              schedule: cached.data,
              fetchedAt: cached.fetchedAt,
              isRefreshing: true,
            ),
          );
        }
      }

      if (!ref.mounted) return saved;
      final schedule = await ref
          .read(apiProvider)
          .fetchExams(username: username, password: password);
      // Gone after a logout, which has just cleared this cache.
      if (!ref.mounted) return saved;
      await CacheService.writeExams(username, schedule);
      return ExamsSnapshot(schedule: schedule, fetchedAt: DateTime.now());
    } catch (error) {
      debugPrint('[Exams] Could not load exams: $error');
      return saved;
    }
  }
}
