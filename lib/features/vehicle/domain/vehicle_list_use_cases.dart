import '../../../core/errors/app_failure.dart';
import 'vehicle.dart';
import 'vehicle_registration_input.dart';
import 'vehicle_repository.dart';

/// Mengambil seluruh motor milik pengguna yang sedang login.
class GetMyVehiclesUseCase {
  const GetMyVehiclesUseCase(this._repository);

  final VehicleRepository _repository;

  Future<List<Vehicle>> call() => _repository.getMyVehicles();
}

/// Menormalisasi, memvalidasi, lalu memperbarui data motor milik pengguna.
class UpdateVehicleUseCase {
  const UpdateVehicleUseCase(this._repository);

  final VehicleRepository _repository;

  Future<Vehicle> call({
    required String id,
    required VehicleRegistrationInput rawInput,
  }) async {
    final normalized = VehicleRegistrationValidator.normalizeInput(rawInput);
    final error = VehicleRegistrationValidator.validateInput(normalized);
    if (error != null) {
      throw ValidationFailure(error);
    }

    return _repository.updateVehicle(id: id, input: normalized);
  }
}

/// Menghapus motor milik pengguna yang sedang login.
class DeleteVehicleUseCase {
  const DeleteVehicleUseCase(this._repository);

  final VehicleRepository _repository;

  Future<void> call(String id) => _repository.deleteVehicle(id);
}
