import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';

/// Memetakan error teknis dari Supabase/Postgres menjadi [AppFailure]
/// berbahasa Indonesia tanpa membocorkan data pribadi atau pesan mentah.
class VehicleErrorMapper {
  const VehicleErrorMapper._();

  static AppFailure map(Object error) {
    if (error is AppFailure) return error;

    if (error is PostgrestException) {
      return _mapPostgrest(error);
    }

    if (error is AuthException) {
      final status = error.statusCode;
      if (status == '401' || status == '403') {
        return const UnauthorizedFailure();
      }
      return const UnknownFailure();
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

  static AppFailure _mapPostgrest(PostgrestException error) {
    final code = error.code;
    final detail = '${error.message} ${error.details ?? ''}'.toLowerCase();

    if (code == '23505') {
      if (detail.contains('plate_number') ||
          detail.contains('vehicles_plate_unique')) {
        return const DuplicateFailure(AppStrings.vehicleErrDuplicatePlate);
      }
      if (detail.contains('chassis_number') ||
          detail.contains('vehicles_chassis_unique')) {
        return const DuplicateFailure(AppStrings.vehicleErrDuplicateChassis);
      }
      return const DuplicateFailure(AppStrings.vehicleErrDuplicateGeneric);
    }

    if (code == '42501') {
      return const ForbiddenFailure();
    }

    if (code == 'PGRST301' || code == '401') {
      return const UnauthorizedFailure();
    }

    if (code == '23514') {
      return const ValidationFailure(
        AppStrings.vehicleErrInvalidCheck,
        code: '23514',
      );
    }

    if (code == 'PGRST116') {
      return const NotFoundFailure(AppStrings.vehicleErrNotFound);
    }

    return const UnknownFailure();
  }
}
