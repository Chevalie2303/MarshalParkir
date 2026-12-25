import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import 'qr_repository.dart';
import 'qr_token.dart';

/// Mengambil data QR kendaraan dan memvalidasi bahwa token acak aman.
class GetVehicleQrUseCase {
  const GetVehicleQrUseCase(this._repository);

  final QrRepository _repository;

  Future<VehicleQrInfo> call(String vehicleId) async {
    final info = await _repository.getVehicleQr(vehicleId);
    if (!QrTokenGenerator.isValidFormat(info.qrToken)) {
      throw const ValidationFailure(AppStrings.qrErrInvalidToken);
    }

    final isSafe = QrTokenGenerator.doesNotContainPersonalData(
      info.qrToken,
      plateNumber: info.plateNumber,
      stnkName: info.stnkName,
    );
    if (!isSafe) {
      throw const ValidationFailure(AppStrings.qrErrTokenContainsPersonalData);
    }

    return info;
  }
}
