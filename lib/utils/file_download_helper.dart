import 'dart:typed_data';

import 'file_download_helper_io.dart'
    if (dart.library.js_interop) 'file_download_helper_web.dart' as impl;

/// Cross-platform binary file downloader (browser download on Web; file save on Desktop/Mobile).
class FileDownloadHelper {
  FileDownloadHelper._();

  /// Downloads or saves [bytes] as [fileName] with [mimeType].
  /// Returns a human-readable confirmation message (e.g. saved path or browser download notice).
  static Future<String> saveFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) {
    return impl.saveFileImpl(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }
}
