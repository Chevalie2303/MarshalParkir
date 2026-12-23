import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/features/vehicle/domain/vehicle_registration_input.dart';

void main() {
  group('VehicleRegistrationValidator.normalize', () {
    test('menormalisasi no polisi, nama STNK, dan nomor rangka', () {
      const raw = VehicleRegistrationInput(
        plateNumber: '  b   1234   xyz ',
        stnkName: '  Zakia   Mustafidah  ',
        chassisNumber: ' mh1-jfz 110kk123456 ',
      );

      final normalized = VehicleRegistrationValidator.normalizeInput(raw);

      expect(normalized.plateNumber, 'B 1234 XYZ');
      expect(normalized.stnkName, 'Zakia Mustafidah');
      expect(normalized.chassisNumber, 'MH1JFZ110KK123456');
    });
  });

  group('VehicleRegistrationValidator.validatePlate', () {
    test('menerima plat valid meski huruf kecil dan spasi berlebih', () {
      expect(
        VehicleRegistrationValidator.validatePlate('  b 1234 xyz '),
        isNull,
      );
    });

    test('menolak plat kosong', () {
      expect(
        VehicleRegistrationValidator.validatePlate('   '),
        AppStrings.vehicleErrPlateRequired,
      );
    });

    test('menolak format plat tidak valid', () {
      expect(
        VehicleRegistrationValidator.validatePlate('12345'),
        AppStrings.vehicleErrPlateInvalid,
      );
    });
  });

  group('VehicleRegistrationValidator.validateStnkName', () {
    test('menerima nama minimal 3 karakter', () {
      expect(VehicleRegistrationValidator.validateStnkName('Adi'), isNull);
    });

    test('menolak nama kosong', () {
      expect(
        VehicleRegistrationValidator.validateStnkName(''),
        AppStrings.vehicleErrStnkRequired,
      );
    });

    test('menolak nama kurang dari 3 karakter setelah dirapikan', () {
      expect(
        VehicleRegistrationValidator.validateStnkName('  A  '),
        AppStrings.vehicleErrStnkTooShort,
      );
    });
  });

  group('VehicleRegistrationValidator.validateChassis', () {
    test('menerima nomor rangka valid dengan tanda hubung/spasi', () {
      expect(
        VehicleRegistrationValidator.validateChassis('mh1-jfz 110kk123456'),
        isNull,
      );
    });

    test('menolak nomor rangka kosong', () {
      expect(
        VehicleRegistrationValidator.validateChassis(''),
        AppStrings.vehicleErrChassisRequired,
      );
    });

    test('menolak nomor rangka berisi huruf I, O, Q atau terlalu pendek', () {
      expect(
        VehicleRegistrationValidator.validateChassis('MH1O123'),
        AppStrings.vehicleErrChassisInvalid,
      );
      expect(
        VehicleRegistrationValidator.validateChassis('AB12'),
        AppStrings.vehicleErrChassisInvalid,
      );
    });
  });
}
