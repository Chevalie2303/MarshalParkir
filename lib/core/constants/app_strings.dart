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

  // Role labels
  static const String roleUser = 'Pengguna';
  static const String roleOfficer = 'Petugas';
  static const String roleAdmin = 'Admin';

  // Navigation labels (mobile & officer)
  static const String navHome = 'Beranda';
  static const String navHistory = 'Riwayat';
  static const String navQr = 'QR';
  static const String navProfile = 'Profil';
  static const String navScanQr = 'Scan QR';

  // Navigation labels (admin web)
  static const String navDashboard = 'Dashboard';
  static const String navVehicles = 'Data Motor';
  static const String navUsers = 'Pengguna';
  static const String navOfficers = 'Petugas';
  static const String navLogs = 'Riwayat Log';
  static const String navRevenue = 'Pendapatan';
  static const String navCsvReport = 'Laporan CSV';

  // Navigation shell & accessibility labels
  static const String navSectionMain = 'Menu Utama';
  static const String navMenuButton = 'Menu';
  static const String navOpenMenu = 'Buka menu navigasi';
  static const String navCloseMenu = 'Tutup menu navigasi';
  static const String navCollapseSidebar = 'Perkecil sidebar';
  static const String navExpandSidebar = 'Perluas sidebar';
}
