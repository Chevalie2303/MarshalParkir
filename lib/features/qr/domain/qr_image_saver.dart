import 'dart:typed_data';

/// Kontrak penyimpanan PNG gambar QR ke penyimpanan perangkat.
abstract interface class QrImageSaver {
  /// Menyimpan [bytes] PNG dengan nama [fileName] dan mengembalikan lokasi file.
  Future<String> savePng({required Uint8List bytes, required String fileName});
}

/// Membentuk nama file PNG yang aman dari nomor polisi.
String buildQrFileName(String plateNumber) {
  final sanitized = plateNumber
      .trim()
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  final suffix = sanitized.isEmpty ? 'motor' : sanitized;
  return 'qparkir_$suffix.png';
}
