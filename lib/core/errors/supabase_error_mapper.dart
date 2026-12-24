import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_failure.dart';
import 'network_exception_check.dart';

/// Memetakan error teknis Supabase (Postgrest, Auth, Storage, Jaringan)
/// menjadi [AppFailure] berbahasa Indonesia yang aman ditampilkan ke pengguna.
class SupabaseErrorMapper {
  const SupabaseErrorMapper._();

  static AppFailure map(Object error) {
    if (error is AppFailure) return error;

    if (isNetworkSocketException(error)) {
      return const NetworkFailure();
    }

    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        return const ValidationFailure('Email atau kata sandi salah.');
      }
      if (msg.contains('already registered') || msg.contains('already exists')) {
        return const DuplicateFailure('Email sudah terdaftar.');
      }
      if (msg.contains('expired') || msg.contains('jwt')) {
        return const UnauthorizedFailure();
      }
      return ValidationFailure(error.message);
    }

    if (error is PostgrestException) {
      if (error.code == '23505') {
        final detail = '${error.message} ${error.details ?? ''}'.toLowerCase();
        if (detail.contains('chassis')) {
          return const DuplicateFailure(
            'Nomor rangka sudah terdaftar di sistem QParkir.',
          );
        }
        if (detail.contains('plate')) {
          return const DuplicateFailure(
            'Nomor polisi sudah terdaftar di sistem QParkir.',
          );
        }
        return const DuplicateFailure('Data sudah terdaftar sebelumnya.');
      }

      if (error.code == '42501') {
        return const ForbiddenFailure();
      }

      if (error.code == 'PGRST301' || error.code == '401') {
        return const UnauthorizedFailure();
      }

      if (error.code == 'P0001') {
        return ValidationFailure(error.message);
      }

      return UnknownFailure(
        error.message.isNotEmpty ? error.message : 'Terjadi kesalahan database.',
      );
    }

    if (error is StorageException) {
      if (error.statusCode == '403') {
        return const ForbiddenFailure();
      }
      if (error.statusCode == '404') {
        return const NotFoundFailure('Foto barang tidak ditemukan.');
      }
      return UnknownFailure(error.message);
    }

    return const UnknownFailure();
  }
}
