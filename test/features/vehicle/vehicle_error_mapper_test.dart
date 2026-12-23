import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/errors/app_failure.dart';
import 'package:qparkir/features/vehicle/data/vehicle_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('VehicleErrorMapper.map', () {
    test('mempertahankan AppFailure yang sudah dipetakan', () {
      const failure = UnauthorizedFailure();
      expect(VehicleErrorMapper.map(failure), same(failure));
    });

    test('memetakan 23505 plat ke DuplicateFailure khusus plat', () {
      const error = PostgrestException(
        message:
            'duplicate key value violates unique constraint '
            '"vehicles_plate_unique"',
        code: '23505',
        details: 'Key (plate_number)=(B 1234 XYZ) already exists.',
      );

      final result = VehicleErrorMapper.map(error);

      expect(result, isA<DuplicateFailure>());
      expect(result.code, '23505');
      expect(result.message, AppStrings.vehicleErrDuplicatePlate);
    });

    test('memetakan 23505 nomor rangka ke DuplicateFailure khusus rangka', () {
      const error = PostgrestException(
        message:
            'duplicate key value violates unique constraint '
            '"vehicles_chassis_unique"',
        code: '23505',
        details: 'Key (chassis_number)=(MH1JFZ110KK123456) already exists.',
      );

      final result = VehicleErrorMapper.map(error);

      expect(result, isA<DuplicateFailure>());
      expect(result.code, '23505');
      expect(result.message, AppStrings.vehicleErrDuplicateChassis);
      expect(result.message.contains('MH1JFZ'), isFalse);
    });

    test('memetakan 23505 lain ke DuplicateFailure umum', () {
      const error = PostgrestException(
        message:
            'duplicate key value violates unique constraint '
            '"vehicles_qr_token_unique"',
        code: '23505',
      );

      final result = VehicleErrorMapper.map(error);

      expect(result, isA<DuplicateFailure>());
      expect(result.message, AppStrings.vehicleErrDuplicateGeneric);
    });

    test('memetakan 42501 ke ForbiddenFailure', () {
      const error = PostgrestException(message: 'RLS denied', code: '42501');
      expect(VehicleErrorMapper.map(error), isA<ForbiddenFailure>());
    });

    test('memetakan 23514 ke ValidationFailure', () {
      const error = PostgrestException(message: 'check failed', code: '23514');
      final result = VehicleErrorMapper.map(error);
      expect(result, isA<ValidationFailure>());
      expect(result.message, AppStrings.vehicleErrInvalidCheck);
    });

    test('memetakan PGRST116 ke NotFoundFailure', () {
      const error = PostgrestException(
        message: 'JSON object requested, multiple (or no) rows returned',
        code: 'PGRST116',
      );
      final result = VehicleErrorMapper.map(error);
      expect(result, isA<NotFoundFailure>());
      expect(result.message, AppStrings.vehicleErrNotFound);
    });

    test('memetakan error tak dikenal tanpa membocorkan detail', () {
      final result = VehicleErrorMapper.map(
        Exception('sensitive stnk_name=Zakia'),
      );
      expect(result, isA<UnknownFailure>());
      expect(result.message.contains('Zakia'), isFalse);
    });
  });
}
