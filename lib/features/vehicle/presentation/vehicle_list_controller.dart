import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_list_use_cases.dart';
import '../domain/vehicle_registration_input.dart';
import 'vehicle_registration_controller.dart';

final getMyVehiclesUseCaseProvider = Provider<GetMyVehiclesUseCase>((ref) {
  return GetMyVehiclesUseCase(ref.watch(vehicleRepositoryProvider));
});

final updateVehicleUseCaseProvider = Provider<UpdateVehicleUseCase>((ref) {
  return UpdateVehicleUseCase(ref.watch(vehicleRepositoryProvider));
});

final deleteVehicleUseCaseProvider = Provider<DeleteVehicleUseCase>((ref) {
  return DeleteVehicleUseCase(ref.watch(vehicleRepositoryProvider));
});

final vehicleListControllerProvider =
    AsyncNotifierProvider.autoDispose<VehicleListController, List<Vehicle>>(
      VehicleListController.new,
    );

/// Controller Riverpod untuk daftar, edit, dan hapus motor milik pengguna.
class VehicleListController extends AsyncNotifier<List<Vehicle>> {
  @override
  Future<List<Vehicle>> build() {
    return ref.watch(getMyVehiclesUseCaseProvider).call();
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<Vehicle>>();
    final next = await AsyncValue.guard<List<Vehicle>>(
      () => ref.read(getMyVehiclesUseCaseProvider).call(),
    );
    if (!ref.mounted) return;
    state = next;
  }

  void prependRegistered(Vehicle vehicle) {
    final current = state.value ?? const <Vehicle>[];
    final exists = current.any((item) => item.id == vehicle.id);
    if (exists) return;
    state = AsyncData<List<Vehicle>>(<Vehicle>[vehicle, ...current]);
  }

  /// Mengembalikan `null` jika berhasil, atau [AppFailure] jika gagal
  /// (tanpa menghapus daftar motor yang sudah tampil).
  Future<AppFailure?> updateVehicle({
    required String id,
    required String plateNumber,
    required String stnkName,
    required String chassisNumber,
  }) async {
    try {
      final updated = await ref
          .read(updateVehicleUseCaseProvider)
          .call(
            id: id,
            rawInput: VehicleRegistrationInput(
              plateNumber: plateNumber,
              stnkName: stnkName,
              chassisNumber: chassisNumber,
            ),
          );
      if (!ref.mounted) return null;
      final current = state.value ?? const <Vehicle>[];
      state = AsyncData<List<Vehicle>>(
        current.map((item) => item.id == updated.id ? updated : item).toList(),
      );
      return null;
    } on AppFailure catch (failure) {
      return failure;
    } catch (_) {
      return const UnknownFailure();
    }
  }

  /// Mengembalikan `null` jika berhasil, atau [AppFailure] jika gagal.
  Future<AppFailure?> deleteVehicle(String id) async {
    try {
      await ref.read(deleteVehicleUseCaseProvider).call(id);
      if (!ref.mounted) return null;
      final current = state.value ?? const <Vehicle>[];
      state = AsyncData<List<Vehicle>>(
        current.where((item) => item.id != id).toList(),
      );
      return null;
    } on AppFailure catch (failure) {
      return failure;
    } catch (_) {
      return const UnknownFailure();
    }
  }
}
