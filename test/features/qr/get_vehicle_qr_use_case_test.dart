import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/errors/app_failure.dart';
import 'package:qparkir/features/qr/domain/get_vehicle_qr_use_case.dart';
import 'package:qparkir/features/qr/domain/qr_repository.dart';
import 'package:qparkir/features/qr/domain/qr_token.dart';

class _FakeQrRepository implements QrRepository {
  _FakeQrRepository(this.info);

  final VehicleQrInfo info;

  @override
  Future<VehicleQrInfo> getVehicleQr(String vehicleId) async => info;

  @override
  Future<VehicleQrInfo> setQrActive({
    required String vehicleId,
    required bool active,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<String> regenerateQrToken(String vehicleId) async {
    throw UnimplementedError();
  }
}

void main() {
  test('mengembalikan VehicleQrInfo saat token acak valid', () async {
    final validToken = 'a1b2c3d4' * 8;
    final repo = _FakeQrRepository(
      VehicleQrInfo(
        vehicleId: 'veh-1',
        plateNumber: 'B 1234 XYZ',
        stnkName: 'Zakia',
        qrToken: validToken,
      ),
    );
    final useCase = GetVehicleQrUseCase(repo);

    final result = await useCase('veh-1');
    expect(result.qrToken, validToken);
  });

  test('menolak token tidak valid', () async {
    final repo = _FakeQrRepository(
      const VehicleQrInfo(
        vehicleId: 'veh-1',
        plateNumber: 'B 1234 XYZ',
        stnkName: 'Zakia',
        qrToken: 'B 1234 XYZ',
      ),
    );
    final useCase = GetVehicleQrUseCase(repo);

    expect(
      () => useCase('veh-1'),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          AppStrings.qrErrInvalidToken,
        ),
      ),
    );
  });
}
