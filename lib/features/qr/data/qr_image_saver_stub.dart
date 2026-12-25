import 'dart:typed_data';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import '../domain/qr_image_saver.dart';

/// Fallback untuk web (tidak mendukung `dart:io` filesystem).
class PlatformQrImageSaver implements QrImageSaver {
  const PlatformQrImageSaver();

  @override
  Future<String> savePng({
    required Uint8List bytes,
    required String fileName,
  }) async {
    throw const ValidationFailure(AppStrings.qrSaveWebNote);
  }
}
