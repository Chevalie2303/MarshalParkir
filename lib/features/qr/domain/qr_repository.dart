import 'qr_token.dart';

/// Kontrak repository untuk membaca dan mengelola QR kendaraan.
abstract interface class QrRepository {
  Future<VehicleQrInfo> getVehicleQr(String vehicleId);

  Future<VehicleQrInfo> setQrActive({
    required String vehicleId,
    required bool active,
  });

  /// Memanggil RPC `regenerate_qr_token` dan mengembalikan token hex baru.
  Future<String> regenerateQrToken(String vehicleId);
}
