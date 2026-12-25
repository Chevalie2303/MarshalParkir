import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';

/// Memetakan error Postgres/Storage saat mengelola foto barang bawaan
/// ke [AppFailure] berbahasa Indonesia yang aman ditampilkan.
class BelongingErrorMapper {
  const BelongingErrorMapper._();

  static AppFailure map(Object error) {
    if (error is AppFailure) return error;

    if (error is PostgrestException) {
      return _mapPostgrest(error);
    }

    if (error is StorageException) {
      return _mapStorage(error);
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
    switch (error.code) {
      case '23514':
        return const ValidationFailure(
          AppStrings.belongingErrMaxPhotos,
          code: '23514',
        );
      case '23505':
        return const DuplicateFailure(AppStrings.belongingErrDuplicatePath);
      case '42501':
        return const ForbiddenFailure();
      case 'PGRST301':
      case '401':
        return const UnauthorizedFailure();
      case 'PGRST116':
        return const NotFoundFailure(AppStrings.belongingErrNotFound);
      default:
        return const UnknownFailure();
    }
  }

  static AppFailure _mapStorage(StorageException error) {
    final status = error.statusCode;
    final message = error.message.toLowerCase();

    if (status == '401') return const UnauthorizedFailure();
    if (status == '403' || message.contains('row-level security')) {
      return const ForbiddenFailure();
    }
    if (status == '404' || message.contains('not found')) {
      return const NotFoundFailure(AppStrings.belongingErrNotFound);
    }
    if (status == '413' || message.contains('size')) {
      return const ValidationFailure(
        AppStrings.belongingErrFileTooLarge,
        code: '413',
      );
    }

    return const UnknownFailure();
  }
}
