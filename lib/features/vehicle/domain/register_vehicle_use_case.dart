import '../../../core/errors/app_failure.dart';
import 'vehicle.dart';
import 'vehicle_registration_input.dart';
import 'vehicle_repository.dart';

/// Menormalisasi, memvalidasi, lalu menyimpan registrasi motor baru.
class RegisterVehicleUseCase {
  const RegisterVehicleUseCase(this._repository);

  final VehicleRepository _repository;

  Future<Vehicle> call(VehicleRegistrationInput rawInput) async {
    final normalized = VehicleRegistrationValidator.normalizeInput(rawInput);
    final error = VehicleRegistrationValidator.validateInput(normalized);
    if (error != null) {
      throw ValidationFailure(error);
    }

    return _repository.registerVehicle(normalized);
  }
}
