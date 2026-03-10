import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Lightweight helpers for reading and writing image files.
class ImageUtils {
  ImageUtils._();

  /// Reads [filePath] and decodes it to an [img.Image].
  ///
  /// Returns `null` if decoding fails.
  static Future<img.Image?> loadImage(String filePath) async {
    final bytes = await File(filePath).readAsBytes();
    return img.decodeImage(bytes);
  }

  /// Encodes [image] to PNG bytes inside a background isolate to avoid
  /// blocking the UI thread.
  static Future<Uint8List> encodeToPng(img.Image image) async {
    return Isolate.run(() => Uint8List.fromList(img.encodePng(image)));
  }

  /// Encodes [image] to JPEG bytes with the given [quality] (0–100).
  static Future<Uint8List> encodeToJpeg(
    img.Image image, {
    int quality = 90,
  }) async {
    return Isolate.run(
      () => Uint8List.fromList(img.encodeJpg(image, quality: quality)),
    );
  }

  /// Writes [bytes] to a temporary file and returns its [File].
  ///
  /// Uses [extension] (e.g. `.png`, `.jpg`) for the suffix.
  static Future<File> writeTempFile(
    Uint8List bytes, {
    String extension = '.png',
  }) async {
    final dir = await getTemporaryDirectory();
    final name = 'pixelify_${DateTime.now().millisecondsSinceEpoch}$extension';
    final file = File(p.join(dir.path, name));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// Deletes [file] silently (ignores errors).
  static Future<void> deleteFile(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Intentionally swallowed – best effort cleanup.
    }
  }
}
