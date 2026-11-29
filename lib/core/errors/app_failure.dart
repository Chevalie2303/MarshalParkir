/// Kegagalan yang sudah dipetakan ke pesan berbahasa Indonesia
/// dan aman ditampilkan ke pengguna.
///
/// Repositori wajib membungkus error teknis (Supabase/Postgres)
/// menjadi [AppFailure] agar UI tidak pernah menampilkan pesan mentah
/// dan tidak membocorkan data pribadi (lihat `AGENT.md` bagian Keamanan).
sealed class AppFailure implements Exception {
  const AppFailure(this.message, {this.code});

  /// Pesan siap tampil ke pengguna.
  final String message;

  /// Kode opsional, mis. kode error Postgres.
  final String? code;

  @override
  String toString() => 'AppFailure($code): $message';
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure()
      : super('Tidak dapat terhubung. Periksa koneksi internet Anda.');
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure()
      : super('Sesi Anda berakhir. Silakan masuk kembali.');
}

final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure()
      : super('Anda tidak memiliki akses untuk tindakan ini.');
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, {super.code});
}

/// No polisi / nomor rangka sudah dipakai.
final class DuplicateFailure extends AppFailure {
  const DuplicateFailure(super.message, {super.code = '23505'});
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure(super.message);
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure([super.message = 'Terjadi kesalahan. Coba lagi.']);
}
