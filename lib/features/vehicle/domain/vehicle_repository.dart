import 'vehicle.dart';
import 'vehicle_registration_input.dart';

/// Kontrak repository untuk fitur kendaraan.
abstract interface class VehicleRepository {
  /// Mendaftarkan motor baru untuk pengguna yang sedang login.
  ///
  /// Melempar `AppFailure` (mis. `DuplicateFailure` untuk kode Postgres `23505`,
  /// `UnauthorizedFailure`, `NetworkFailure`) bila operasi gagal.
  Future<Vehicle> registerVehicle(VehicleRegistrationInput input);
}
