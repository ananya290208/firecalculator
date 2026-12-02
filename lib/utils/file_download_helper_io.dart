import 'dart:io';
import 'dart:typed_data';

Future<String> saveFileImpl({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) async {
  Directory targetDir = Directory.systemTemp;

  try {
    final home = Platform.environment['USERPROFILE'] ??
        Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      final downloadsDir = Directory('$home${Platform.pathSeparator}Downloads');
      if (await downloadsDir.exists()) {
        targetDir = downloadsDir;
      }
    }
  } catch (_) {}

  final filePath = '${targetDir.path}${Platform.pathSeparator}$fileName';
  final file = File(filePath);
  await file.writeAsBytes(bytes, flush: true);
  return 'Saved to $filePath';
}
