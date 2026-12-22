/// Kumpulan teks UI dalam Bahasa Indonesia.
///
/// Sesuai `AGENT.md` aturan #4: semua teks dikumpulkan di satu tempat
/// agar mudah dilokalisasi nanti. Tambahkan teks baru di sini,
/// jangan hardcode di widget.
class AppStrings {
  const AppStrings._();

  static const String appName = 'QParkir';
  static const String appTagline = 'Parkir motor cukup dengan QR';

  // Status badge labels
  static const String statusAllowed = 'Diizinkan';
  static const String statusRejected = 'Ditolak';
  static const String statusAlreadyInside = 'Sudah di dalam';
  static const String statusActive = 'Aktif';
  static const String statusInactive = 'Nonaktif';

  // Default state views
  static const String loadingDefault = 'Memuat data...';
  static const String emptyDefaultTitle = 'Belum ada data';
  static const String emptyDefaultSubtitle =
      'Data akan tampil di sini setelah tersedia.';
  static const String errorDefaultTitle = 'Gagal memuat data';
  static const String errorDefaultMessage =
      'Terjadi kendala saat memuat data. Periksa koneksi lalu coba lagi.';
  static const String retryButton = 'Coba Lagi';

  // Privacy & password toggles
  static const String showSensitiveData = 'Tampilkan data sensitif';
  static const String hideSensitiveData = 'Sembunyikan data sensitif';
  static const String showPassword = 'Tampilkan kata sandi';
  static const String hidePassword = 'Sembunyikan kata sandi';
}
