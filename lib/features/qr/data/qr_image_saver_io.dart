import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import '../domain/qr_image_saver.dart';

/// Implementasi penyimpanan PNG QR untuk platform dengan `dart:io`.
class PlatformQrImageSaver implements QrImageSaver {
  const PlatformQrImageSaver();

  @override
  Future<String> savePng({
    required Uint8List bytes,
    required String fileName,
  }) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (_) {
      throw const UnknownFailure(AppStrings.qrSaveFailed);
    }
  }
}
