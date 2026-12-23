import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_service.dart';
import '../../../core/errors/app_failure.dart';
import '../data/vehicle_repository_impl.dart';
import '../data/vehicle_supabase_data_source.dart';
import '../domain/register_vehicle_use_case.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_registration_input.dart';
import '../domain/vehicle_repository.dart';

/// State immutable untuk proses registrasi kendaraan baru.
@immutable
sealed class VehicleRegistrationState {
  const VehicleRegistrationState();
}

final class VehicleRegistrationIdle extends VehicleRegistrationState {
  const VehicleRegistrationIdle();
}

final class VehicleRegistrationSubmitting extends VehicleRegistrationState {
  const VehicleRegistrationSubmitting();
}

final class VehicleRegistrationSuccess extends VehicleRegistrationState {
  const VehicleRegistrationSuccess(this.vehicle);

  final Vehicle vehicle;
}

final class VehicleRegistrationError extends VehicleRegistrationState {
  const VehicleRegistrationError(this.failure);

  final AppFailure failure;
}

final vehicleDataSourceProvider = Provider<VehicleSupabaseDataSource>((ref) {
  return VehicleSupabaseDataSource(SupabaseService.supabaseClient);
});

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  return VehicleRepositoryImpl(ref.watch(vehicleDataSourceProvider));
});

final registerVehicleUseCaseProvider = Provider<RegisterVehicleUseCase>((ref) {
  return RegisterVehicleUseCase(ref.watch(vehicleRepositoryProvider));
});

final vehicleRegistrationControllerProvider =
    NotifierProvider.autoDispose<
      VehicleRegistrationController,
      VehicleRegistrationState
    >(VehicleRegistrationController.new);

/// Controller Riverpod untuk layar registrasi kendaraan.
class VehicleRegistrationController extends Notifier<VehicleRegistrationState> {
  @override
  VehicleRegistrationState build() {
    return const VehicleRegistrationIdle();
  }

  Future<bool> submit({
    required String plateNumber,
    required String stnkName,
    required String chassisNumber,
  }) async {
    state = const VehicleRegistrationSubmitting();
    try {
      final useCase = ref.read(registerVehicleUseCaseProvider);
      final vehicle = await useCase(
        VehicleRegistrationInput(
          plateNumber: plateNumber,
          stnkName: stnkName,
          chassisNumber: chassisNumber,
        ),
      );
      if (!ref.mounted) return true;
      state = VehicleRegistrationSuccess(vehicle);
      return true;
    } on AppFailure catch (failure) {
      if (!ref.mounted) return false;
      state = VehicleRegistrationError(failure);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = const VehicleRegistrationError(UnknownFailure());
      return false;
    }
  }

  void reset() {
    state = const VehicleRegistrationIdle();
  }
}
