import 'dart:typed_data';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import 'qr_image_saver.dart';
import 'qr_repository.dart';
import 'qr_token.dart';

/// Memvalidasi byte PNG lalu menyimpannya melalui [QrImageSaver].
class SaveQrImageUseCase {
  const SaveQrImageUseCase(this._saver);

  final QrImageSaver _saver;

  Future<String> call({
    required Uint8List bytes,
    required String plateNumber,
  }) async {
    if (bytes.isEmpty) {
      throw const ValidationFailure(AppStrings.qrSaveFailed);
    }
    return _saver.savePng(bytes: bytes, fileName: buildQrFileName(plateNumber));
  }
}

/// Mengaktifkan atau menonaktifkan status QR kendaraan.
class SetQrActiveUseCase {
  const SetQrActiveUseCase(this._repository);

  final QrRepository _repository;

  Future<VehicleQrInfo> call({
    required String vehicleId,
    required bool active,
  }) {
    return _repository.setQrActive(vehicleId: vehicleId, active: active);
  }
}

/// Membuat ulang token QR acak dan memvalidasi format hasilnya.
class RegenerateQrTokenUseCase {
  const RegenerateQrTokenUseCase(this._repository);

  final QrRepository _repository;

  Future<String> call(String vehicleId) async {
    final token = await _repository.regenerateQrToken(vehicleId);
    if (!QrTokenGenerator.isValidFormat(token)) {
      throw const ValidationFailure(AppStrings.qrErrInvalidToken);
    }
    return token;
  }
}
