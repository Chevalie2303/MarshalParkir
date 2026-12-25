import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/errors/app_failure.dart';
import 'package:qparkir/features/qr/data/qr_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('QrErrorMapper.map', () {
    test('memetakan PGRST116 ke NotFoundFailure', () {
      const error = PostgrestException(message: 'not found', code: 'PGRST116');
      final result = QrErrorMapper.map(error);
      expect(result, isA<NotFoundFailure>());
      expect(result.message, AppStrings.qrErrNotFound);
    });

    test('memetakan 42501 ke ForbiddenFailure', () {
      const error = PostgrestException(message: 'RLS denied', code: '42501');
      expect(QrErrorMapper.map(error), isA<ForbiddenFailure>());
    });

    test('memetakan 401 ke UnauthorizedFailure', () {
      const error = PostgrestException(message: 'jwt expired', code: '401');
      expect(QrErrorMapper.map(error), isA<UnauthorizedFailure>());
    });

    test('memetakan error tak dikenal tanpa membocorkan token', () {
      final result = QrErrorMapper.map(Exception('qr_token=secret123'));
      expect(result, isA<UnknownFailure>());
      expect(result.message.contains('secret123'), isFalse);
    });
  });
}
