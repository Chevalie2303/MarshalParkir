import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';

/// Memetakan error teknis fitur QR menjadi [AppFailure] berbahasa Indonesia.
class QrErrorMapper {
  const QrErrorMapper._();

  static AppFailure map(Object error) {
    if (error is AppFailure) return error;

    if (error is PostgrestException) {
      switch (error.code) {
        case 'PGRST116':
          return const NotFoundFailure(AppStrings.qrErrNotFound);
        case '42501':
          return const ForbiddenFailure();
        case 'PGRST301':
        case '401':
          return const UnauthorizedFailure();
        default:
          return const UnknownFailure();
      }
    }

    final text = error.toString().toLowerCase();
    if (text.contains('socketexception') ||
        text.contains('failed host lookup') ||
        text.contains('connection') ||
        text.contains('network')) {
      return const NetworkFailure();
    }

    return const UnknownFailure();
  }
}
