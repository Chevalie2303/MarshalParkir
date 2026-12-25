import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/errors/app_failure.dart';
import 'package:qparkir/features/belongings/data/belonging_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('BelongingErrorMapper.map', () {
    test('mempertahankan AppFailure yang sudah dipetakan', () {
      const failure = UnauthorizedFailure();
      expect(BelongingErrorMapper.map(failure), same(failure));
    });

    test('memetakan 23514 ke pesan batas 5 foto', () {
      const error = PostgrestException(
        message: 'Batas maksimal 5 foto tercapai',
        code: '23514',
      );
      final result = BelongingErrorMapper.map(error);
      expect(result, isA<ValidationFailure>());
      expect(result.message, AppStrings.belongingErrMaxPhotos);
    });

    test('memetakan 23505 ke DuplicateFailure', () {
      const error = PostgrestException(
        message: 'duplicate storage_path',
        code: '23505',
      );
      final result = BelongingErrorMapper.map(error);
      expect(result, isA<DuplicateFailure>());
      expect(result.message, AppStrings.belongingErrDuplicatePath);
    });

    test('memetakan 42501 ke ForbiddenFailure', () {
      const error = PostgrestException(message: 'RLS denied', code: '42501');
      expect(BelongingErrorMapper.map(error), isA<ForbiddenFailure>());
    });

    test('memetakan StorageException 403 ke ForbiddenFailure', () {
      const error = StorageException(
        'new row violates row-level security',
        statusCode: '403',
      );
      expect(BelongingErrorMapper.map(error), isA<ForbiddenFailure>());
    });

    test('memetakan StorageException 413 ke ValidationFailure ukuran', () {
      const error = StorageException('Payload too large', statusCode: '413');
      final result = BelongingErrorMapper.map(error);
      expect(result, isA<ValidationFailure>());
      expect(result.message, AppStrings.belongingErrFileTooLarge);
    });

    test('memetakan StorageException 404 ke NotFoundFailure', () {
      const error = StorageException('Object not found', statusCode: '404');
      final result = BelongingErrorMapper.map(error);
      expect(result, isA<NotFoundFailure>());
      expect(result.message, AppStrings.belongingErrNotFound);
    });
  });
}
