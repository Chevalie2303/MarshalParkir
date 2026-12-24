import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/file_saver.dart';

/// Mengekspor token QR menjadi berkas gambar PNG lintas platform.
class QrImageExporter {
  const QrImageExporter();

  Future<String> exportQrPng({
    required String qrToken,
    required String plateNumber,
  }) async {
    final painter = QrPainter(
      data: qrToken,
      version: QrVersions.auto,
      errorCorrectionLevel: QrErrorCorrectLevel.H,
      eyeStyle: const QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: AppColors.neutral900,
      ),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: AppColors.neutral900,
      ),
    );
    final byteData = await painter.toImageData(512);
    if (byteData == null) {
      throw StateError('Gagal merender gambar QR.');
    }
    final bytes = byteData.buffer.asUint8List();
    final safePlate =
        plateNumber.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), '-');
    return FileSaver.saveBytes(
      bytes: bytes,
      fileName: 'qparkir-qr-$safePlate.png',
      mimeType: 'image/png',
    );
  }
}

final qrImageExporterProvider = Provider<QrImageExporter>((ref) {
  return const QrImageExporter();
});
