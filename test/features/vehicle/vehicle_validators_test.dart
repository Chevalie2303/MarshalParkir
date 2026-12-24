import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/features/vehicle/presentation/vehicle_form_data.dart';

void main() {
  group('VehicleValidators', () {
    test('validatePlate memvalidasi nomor polisi Indonesia', () {
      expect(VehicleValidators.validatePlate('B 1234 XYZ'), isNull);
      expect(VehicleValidators.validatePlate('  ab 1 a '), isNull);
      expect(
        VehicleValidators.validatePlate(''),
        AppStrings.vehicleErrPlateRequired,
      );
      expect(
        VehicleValidators.validatePlate('12345'),
        AppStrings.vehicleErrPlateInvalid,
      );
    });

    test('validateStnkName memeriksa minimal 3 karakter', () {
      expect(VehicleValidators.validateStnkName('Budi Santoso'), isNull);
      expect(
        VehicleValidators.validateStnkName(''),
        AppStrings.vehicleErrStnkRequired,
      );
      expect(
        VehicleValidators.validateStnkName('Ab'),
        AppStrings.vehicleErrStnkTooShort,
      );
    });

    test('validateChassis menolak kosong, pendek, dan huruf I/O/Q', () {
      expect(VehicleValidators.validateChassis('MH1JM2110NK123456'), isNull);
      expect(VehicleValidators.validateChassis(' mh1 ab-123 '), isNull);
      expect(
        VehicleValidators.validateChassis(''),
        AppStrings.vehicleErrChassisRequired,
      );
      expect(
        VehicleValidators.validateChassis('ABC'),
        AppStrings.vehicleErrChassisInvalid,
      );
      expect(
        VehicleValidators.validateChassis('MH1AB1O3'),
        AppStrings.vehicleErrChassisInvalid,
      );
    });
  });
}
