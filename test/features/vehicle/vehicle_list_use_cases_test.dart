import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/errors/app_failure.dart';
import 'package:qparkir/features/vehicle/domain/vehicle.dart';
import 'package:qparkir/features/vehicle/domain/vehicle_list_use_cases.dart';
import 'package:qparkir/features/vehicle/domain/vehicle_registration_input.dart';
import 'package:qparkir/features/vehicle/domain/vehicle_repository.dart';

class _FakeListRepository implements VehicleRepository {
  _FakeListRepository({List<Vehicle>? initial})
    : items = List<Vehicle>.from(initial ?? const <Vehicle>[]);

  final List<Vehicle> items;
  VehicleRegistrationInput? lastUpdatedInput;
  String? lastUpdatedId;
  String? lastDeletedId;
  AppFailure? updateError;

  @override
  Future<Vehicle> registerVehicle(VehicleRegistrationInput input) async {
    throw UnimplementedError();
  }

  @override
  Future<List<Vehicle>> getMyVehicles() async => List<Vehicle>.of(items);

  @override
  Future<Vehicle> updateVehicle({
    required String id,
    required VehicleRegistrationInput input,
  }) async {
    lastUpdatedId = id;
    lastUpdatedInput = input;
    if (updateError != null) throw updateError!;
    return Vehicle(
      id: id,
      ownerId: 'user-1',
      plateNumber: input.plateNumber,
      stnkName: input.stnkName,
      chassisNumber: input.chassisNumber,
      qrToken: 'tok-1',
      createdAt: DateTime.utc(2026, 12, 23),
    );
  }

  @override
  Future<void> deleteVehicle(String id) async {
    lastDeletedId = id;
    items.removeWhere((item) => item.id == id);
  }
}

void main() {
  final sample = Vehicle(
    id: 'veh-1',
    ownerId: 'user-1',
    plateNumber: 'B 1234 XYZ',
    stnkName: 'Zakia',
    chassisNumber: 'MH1JFZ110KK123456',
    qrToken: 'tok-1',
    createdAt: DateTime.utc(2026, 12, 23),
  );

  test(
    'GetMyVehiclesUseCase mengembalikan daftar motor dari repository',
    () async {
      final repo = _FakeListRepository(initial: <Vehicle>[sample]);
      final useCase = GetMyVehiclesUseCase(repo);

      final result = await useCase();

      expect(result, hasLength(1));
      expect(result.first.plateNumber, 'B 1234 XYZ');
    },
  );

  test('UpdateVehicleUseCase menormalisasi input sebelum update', () async {
    final repo = _FakeListRepository(initial: <Vehicle>[sample]);
    final useCase = UpdateVehicleUseCase(repo);

    final updated = await useCase(
      id: 'veh-1',
      rawInput: const VehicleRegistrationInput(
        plateNumber: '  d  9876  ab ',
        stnkName: '  Zakia   M  ',
        chassisNumber: ' mh1-abc 12345 ',
      ),
    );

    expect(repo.lastUpdatedId, 'veh-1');
    expect(repo.lastUpdatedInput?.plateNumber, 'D 9876 AB');
    expect(repo.lastUpdatedInput?.stnkName, 'Zakia M');
    expect(repo.lastUpdatedInput?.chassisNumber, 'MH1ABC12345');
    expect(updated.plateNumber, 'D 9876 AB');
  });

  test(
    'UpdateVehicleUseCase menolak input tidak valid tanpa memanggil repo',
    () async {
      final repo = _FakeListRepository(initial: <Vehicle>[sample]);
      final useCase = UpdateVehicleUseCase(repo);

      expect(
        () => useCase(
          id: 'veh-1',
          rawInput: const VehicleRegistrationInput(
            plateNumber: '123',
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
      expect(repo.lastUpdatedId, isNull);
    },
  );

  test('DeleteVehicleUseCase meneruskan id ke repository', () async {
    final repo = _FakeListRepository(initial: <Vehicle>[sample]);
    final useCase = DeleteVehicleUseCase(repo);

    await useCase('veh-1');

    expect(repo.lastDeletedId, 'veh-1');
    expect(repo.items, isEmpty);
  });
}
