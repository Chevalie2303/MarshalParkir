/// Konfigurasi environment aplikasi.
///
/// Nilai dibaca dari `--dart-define` saat build/run, misalnya:
/// ```bash
/// flutter run \
///   --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///   --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxx
/// ```
///
/// Ini mencegah kunci masuk ke source control dan tetap bekerja di web
/// (web tidak punya akses ke file `.env` saat runtime).
///
/// Catatan: Supabase kini menamai kunci publik sebagai *publishable key*
/// (menggantikan istilah *anon key*). Nilai lama `anon key` tetap diterima.
class AppConfig {
  const AppConfig._();

  static const String supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: '');

  static const String supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY', defaultValue: '');

  /// `true` bila kredensial Supabase sudah diisi.
  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

  /// Dipakai oleh `main.dart` untuk memberi pesan jelas bila konfigurasi lupa diisi.
  static void ensureSupabaseConfigured() {
    if (!isSupabaseConfigured) {
      throw StateError(
        'SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY belum diisi. '
        'Jalankan dengan --dart-define (lihat .env.example).',
      );
    }
  }
}
