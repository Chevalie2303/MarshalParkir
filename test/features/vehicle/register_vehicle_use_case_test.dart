import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/errors/app_failure.dart';
import 'package:qparkir/features/vehicle/domain/register_vehicle_use_case.dart';
import 'package:qparkir/features/vehicle/domain/vehicle.dart';
import 'package:qparkir/features/vehicle/domain/vehicle_registration_input.dart';
import 'package:qparkir/features/vehicle/domain/vehicle_repository.dart';

class _FakeVehicleRepository implements VehicleRepository {
  VehicleRegistrationInput? lastInput;
  AppFailure? errorToThrow;
  int callCount = 0;

  @override
  Future<Vehicle> registerVehicle(VehicleRegistrationInput input) async {
    callCount++;
    lastInput = input;
    if (errorToThrow != null) throw errorToThrow!;

    return Vehicle(
      id: 'veh-1',
      ownerId: 'user-1',
      plateNumber: input.plateNumber,
      stnkName: input.stnkName,
      chassisNumber: input.chassisNumber,
      qrToken: 'tok-acak-123',
      createdAt: DateTime.utc(2026, 12, 23),
    );
  }

  @override
  Future<List<Vehicle>> getMyVehicles() async => const <Vehicle>[];

  @override
  Future<Vehicle> updateVehicle({
    required String id,
    required VehicleRegistrationInput input,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteVehicle(String id) async {}
}

void main() {
  test('menormalisasi input sebelum memanggil repository', () async {
    final repo = _FakeVehicleRepository();
    final useCase = RegisterVehicleUseCase(repo);

    final vehicle = await useCase(
      const VehicleRegistrationInput(
        plateNumber: '  d   5678  abc ',
        stnkName: '  Zakia   M  ',
        chassisNumber: ' mh1-abc 12345 ',
      ),
    );

    expect(repo.callCount, 1);
    expect(repo.lastInput?.plateNumber, 'D 5678 ABC');
    expect(repo.lastInput?.stnkName, 'Zakia M');
    expect(repo.lastInput?.chassisNumber, 'MH1ABC12345');
    expect(vehicle.plateNumber, 'D 5678 ABC');
  });

  test('menolak input tidak valid tanpa memanggil repository', () async {
    final repo = _FakeVehicleRepository();
    final useCase = RegisterVehicleUseCase(repo);

    expect(
      () => useCase(
        const VehicleRegistrationInput(
          plateNumber: 'INVALID',
          stnkName: 'Zakia',
          chassisNumber: 'MH1ABC12345',
        ),
      ),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          AppStrings.vehicleErrPlateInvalid,
        ),
      ),
    );
    expect(repo.callCount, 0);
  });

  test('meneruskan DuplicateFailure dari repository', () async {
    final repo = _FakeVehicleRepository()
      ..errorToThrow = const DuplicateFailure(
        AppStrings.vehicleErrDuplicatePlate,
      );
    final useCase = RegisterVehicleUseCase(repo);

    expect(
      () => useCase(
        const VehicleRegistrationInput(
          plateNumber: 'B 1234 XYZ',
          stnkName: 'Zakia',
          chassisNumber: 'MH1ABC12345',
        ),
      ),
      throwsA(isA<DuplicateFailure>()),
    );
  });
}
