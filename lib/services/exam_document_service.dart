import 'dart:io';
import 'dart:typed_data';

import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

final examDocumentProvider = Provider((ref) => const ExamDocumentService());

/// Downloads an exam timetable and shows it in the phone's PDF viewer.
///
/// A browser cannot open these links from the app: some department sites answer
/// 403 unless the request names the page that links to the file.
class ExamDocumentService {
  const ExamDocumentService();

  static const maxBytes = 15 * 1024 * 1024;
  static const _timeout = Duration(seconds: 45);
  static const _maxRedirects = 5;

  /// Both match android/app/src/main/res/xml/filepaths.xml.
  static const _folder = 'exams';
  static const _providerPath = 'exam_documents';

  static const _fileName = 'exam_timetable.pdf';

  /// The PDF at [url], linked from the official [post]. Throws when the answer
  /// is anything but a PDF of a sensible size.
  Future<Uint8List> download(String url, {required String post}) async {
    final client = http.Client();
    try {
      return await _read(client, Uri.parse(url), post).timeout(_timeout);
    } finally {
      client.close();
    }
  }

  /// Saves [pdf] over the previous one and opens it. Throws when no installed
  /// app can show a PDF.
  Future<void> open(Uint8List pdf) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw UnsupportedError('PDF viewing is only wired up on Android');
    }

    final cache = await getTemporaryDirectory();
    final folder = await Directory('${cache.path}/$_folder').create();
    await File('${folder.path}/$_fileName').writeAsBytes(pdf);

    await const AndroidIntent(
      action: 'android.intent.action.VIEW',
      data:
          'content://gr.uth.uthme2.ota_update_provider/$_providerPath/$_fileName',
      type: 'application/pdf',
      flags: [Flag.FLAG_GRANT_READ_URI_PERMISSION],
    ).launch();
  }

  /// Follows redirects by hand, so the Referer never reaches another site.
  Future<Uint8List> _read(http.Client client, Uri uri, String post) async {
    for (var hop = 0; hop <= _maxRedirects; hop++) {
      if (!uri.isScheme('https') && !uri.isScheme('http')) {
        throw FormatException('Not a web link', uri);
      }

      final request = http.Request('GET', uri)..followRedirects = false;
      if (_wantsReferer(uri)) {
        request.headers['Referer'] = Uri.parse(post).toString();
      }
      final response = await client.send(request);

      final location = response.headers['location'];
      if (response.isRedirect && location != null) {
        uri = uri.resolve(location);
        continue;
      }
      if (response.statusCode != 200) {
        throw HttpException('Status ${response.statusCode}', uri: uri);
      }
      return _readPdf(response.stream);
    }
    throw HttpException('Too many redirects', uri: uri);
  }

  static bool _wantsReferer(Uri uri) =>
      uri.isScheme('https') &&
      (uri.host == 'uth.gr' || uri.host.endsWith('.uth.gr'));

  static Future<Uint8List> _readPdf(Stream<List<int>> stream) async {
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in stream) {
      bytes.add(chunk);
      if (bytes.length > maxBytes) {
        throw const FormatException('The document is too large');
      }
    }

    final pdf = bytes.takeBytes();
    if (String.fromCharCodes(pdf.take(4)) != '%PDF') {
      throw const FormatException('The document is not a PDF');
    }
    return pdf;
  }
}
