import 'qr_token.dart';

/// Kontrak repository untuk membaca data QR kendaraan.
abstract interface class QrRepository {
  Future<VehicleQrInfo> getVehicleQr(String vehicleId);
}
