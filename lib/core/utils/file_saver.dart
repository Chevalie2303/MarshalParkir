import 'dart:typed_data';

import 'file_saver_stub.dart'
    if (dart.library.io) 'file_saver_io.dart'
    if (dart.library.js_interop) 'file_saver_web.dart';

/// Penyimpan berkas lintas platform (dokumen lokal di mobile/desktop, unduhan Blob di web).
class FileSaver {
  const FileSaver._();

  static Future<String> saveBytes({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) {
    return saveBytesPlatform(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }
}
