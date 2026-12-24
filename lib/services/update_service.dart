import 'package:http/http.dart' as http;

/// Finds new versions among the GitHub releases of the app.
///
/// Uses the public release links and not api.github.com, which allows 60
/// requests per hour per address: a campus network shares one address.
class UpdateService {
  UpdateService._();

  static const _releases = 'https://github.com/MANRAF04/uthme2/releases';
  static const _timeout = Duration(seconds: 15);

  /// The file name is set by .github/workflows/android-release.yml.
  static String apkUrl(String version) =>
      '$_releases/download/v$version/uthme2-v$version.apk';

  /// The latest released version when it is newer than [current] and has an
  /// APK, else null. Pre-releases are never the latest on GitHub.
  static Future<String?> findNewer(String current) async {
    final latest = await _head('$_releases/latest');
    final tag = Uri.parse(latest.headers['location'] ?? '').pathSegments;
    if (tag.isEmpty || !tag.last.startsWith('v')) return null;

    final version = tag.last.substring(1);
    if (!isNewer(version, current)) return null;

    final apk = await _head(apkUrl(version));
    return apk.isRedirect || apk.statusCode == 200 ? version : null;
  }

  /// Compares `1.2.3` style versions. Anything else is never newer.
  static bool isNewer(String candidate, String current) {
    final a = _parse(candidate);
    final b = _parse(current);
    if (a == null || b == null) return false;
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i] > b[i];
    }
    return false;
  }

  static List<int>? _parse(String version) {
    final match = RegExp(r'^(\d+)\.(\d+)\.(\d+)$').firstMatch(version);
    return match?.groups([1, 2, 3]).map((part) => int.parse(part!)).toList();
  }

  /// GitHub answers with a redirect, which is the answer we want to read.
  static Future<http.StreamedResponse> _head(String url) async {
    final client = http.Client();
    try {
      final request = http.Request('HEAD', Uri.parse(url))
        ..followRedirects = false;
      return await client.send(request).timeout(_timeout);
    } finally {
      client.close();
    }
  }
}
