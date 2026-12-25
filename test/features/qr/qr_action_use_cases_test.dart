import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/errors/app_failure.dart';
import 'package:qparkir/features/qr/domain/qr_action_use_cases.dart';
import 'package:qparkir/features/qr/domain/qr_image_saver.dart';
import 'package:qparkir/features/qr/domain/qr_repository.dart';
import 'package:qparkir/features/qr/domain/qr_token.dart';

class _FakeQrImageSaver implements QrImageSaver {
  String? lastFileName;
  Uint8List? lastBytes;

  @override
  Future<String> savePng({
    required Uint8List bytes,
    required String fileName,
  }) async {
    lastBytes = bytes;
    lastFileName = fileName;
    return '/docs/$fileName';
  }
}

class _FakeQrActionRepository implements QrRepository {
  _FakeQrActionRepository({this.newToken = ''});

  String newToken;
  bool? lastActive;

  @override
  Future<VehicleQrInfo> getVehicleQr(String vehicleId) async {
    throw UnimplementedError();
  }

  @override
  Future<VehicleQrInfo> setQrActive({
    required String vehicleId,
    required bool active,
  }) async {
    lastActive = active;
    return VehicleQrInfo(
      vehicleId: vehicleId,
      plateNumber: 'B 1234 XYZ',
      stnkName: 'Zakia',
      qrToken: 'a1b2c3d4' * 8,
      qrActive: active,
    );
  }

  @override
  Future<String> regenerateQrToken(String vehicleId) async => newToken;
}

void main() {
  group('buildQrFileName', () {
    test('merapikan plat nomor menjadi nama file aman', () {
      expect(buildQrFileName('  b 1234  xyz '), 'qparkir_B_1234_XYZ.png');
      expect(buildQrFileName('   '), 'qparkir_motor.png');
    });
  });

  group('SaveQrImageUseCase', () {
    test('menyimpan byte PNG dengan nama file aman', () async {
      final saver = _FakeQrImageSaver();
      final useCase = SaveQrImageUseCase(saver);
      final bytes = Uint8List.fromList(<int>[137, 80, 78, 71]);

      final path = await useCase(bytes: bytes, plateNumber: 'B 1234 XYZ');

      expect(path, '/docs/qparkir_B_1234_XYZ.png');
      expect(saver.lastBytes, bytes);
      expect(saver.lastFileName, 'qparkir_B_1234_XYZ.png');
    });

    test('menolak byte PNG kosong', () async {
      final saver = _FakeQrImageSaver();
      final useCase = SaveQrImageUseCase(saver);

      expect(
        () => useCase(bytes: Uint8List(0), plateNumber: 'B 1234 XYZ'),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.message,
            'message',
            AppStrings.qrSaveFailed,
          ),
        ),
      );
    });
  });

  test('SetQrActiveUseCase meneruskan status aktif ke repository', () async {
    final repo = _FakeQrActionRepository();
    final useCase = SetQrActiveUseCase(repo);

    final updated = await useCase(vehicleId: 'veh-1', active: false);

    expect(repo.lastActive, isFalse);
    expect(updated.qrActive, isFalse);
  });

  group('RegenerateQrTokenUseCase', () {
    test('mengembalikan token baru bila format valid', () async {
      final token = 'f0e1d2c3' * 8;
      final useCase = RegenerateQrTokenUseCase(
        _FakeQrActionRepository(newToken: token),
      );

      expect(await useCase('veh-1'), token);
    });

    test('menolak token baru bila format tidak valid', () async {
      final useCase = RegenerateQrTokenUseCase(
        _FakeQrActionRepository(newToken: 'pendek'),
      );

      expect(() => useCase('veh-1'), throwsA(isA<ValidationFailure>()));
    });
  });
}
