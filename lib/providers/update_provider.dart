import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ota_update/ota_update.dart';

import '../services/update_service.dart';

/// Set by the release workflow. Empty in local builds, which are signed with
/// another key and could not install a release anyway.
final appVersionProvider = Provider<String>(
  (ref) => const String.fromEnvironment('APP_VERSION'),
);

/// A newer version on GitHub. [progress] is the download percentage, null when
/// no download is running.
class AppUpdate {
  final String version;
  final int? progress;
  final bool failed;

  const AppUpdate(this.version, {this.progress, this.failed = false});
}

/// Null when the app is up to date, the check failed or the user said not now.
/// Checks once per app start.
final updateProvider = NotifierProvider<UpdateController, AppUpdate?>(
  UpdateController.new,
);

class UpdateController extends Notifier<AppUpdate?> {
  @override
  AppUpdate? build() {
    _check(ref.read(appVersionProvider));
    return null;
  }

  Future<void> _check(String current) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    if (current.isEmpty) return;

    try {
      final version = await UpdateService.findNewer(current);
      if (version != null && ref.mounted) state = AppUpdate(version);
    } catch (error) {
      debugPrint('[Update] Check failed: $error');
    }
  }

  /// Downloads the APK and opens the Android installer, which asks the user to
  /// confirm and refuses a file signed with another key.
  void install() {
    final version = state?.version;
    if (version == null || state?.progress != null) return;

    state = AppUpdate(version, progress: 0);
    OtaUpdate()
        .execute(
          UpdateService.apkUrl(version),
          destinationFilename: 'uthme2.apk',
        )
        .listen(
          (event) => state = switch (event.status) {
            OtaStatus.DOWNLOADING => AppUpdate(
              version,
              progress: int.tryParse(event.value ?? '') ?? 0,
            ),
            // The installer is open. The offer stays, in case it is cancelled.
            OtaStatus.INSTALLING => AppUpdate(version),
            _ => AppUpdate(version, failed: true),
          },
          onDone: () {
            if (state?.progress != null) {
              state = AppUpdate(version, failed: true);
            }
          },
        );
  }

  void dismiss() => state = null;
}
