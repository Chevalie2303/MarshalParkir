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

  // Auth role switcher
  static const String authRoleOwner = 'Pemilik Motor';
  static const String authRoleOfficer = 'Petugas Gerbang';

  // Auth hero copy
  static const String authOwnerHeroTitle = 'Parkir motor lebih cepat dengan QR.';
  static const String authOwnerHeroSubtitle =
      'Validasi QR di gerbang, terverifikasi STNK, dan tercatat rapi tanpa antre.';
  static const String authOfficerHeroTitle = 'Validasi gerbang lebih cepat.';
  static const String authOfficerHeroSubtitle =
      'Mode Petugas Gerbang untuk memindai QR kendaraan, memeriksa STNK, dan foto barang bawaan.';
  static const String authRegisterHeroTitle = 'Daftar akun QParkir.';
  static const String authRegisterHeroSubtitle =
      'Satu akun untuk mendaftarkan motor, menyimpan kartu QR, dan memantau riwayat parkir.';
  static const String authHighlightQr =
      'Token QR acak tanpa data pribadi (sesuai UU PDP)';
  static const String authHighlightStnk =
      'Verifikasi kepemilikan kendaraan berbasis data STNK';
  static const String authHighlightMulti =
      'Dukungan multi-motor dan riwayat keluar-masuk lengkap';

  // Login form copy
  static const String authLoginOwnerTitle = 'Masuk ke akun';
  static const String authLoginOwnerSubtitle =
      'Gunakan email atau nomor HP yang terdaftar';
  static const String authLoginOfficerTitle = 'Masuk Petugas Gerbang';
  static const String authLoginOfficerSubtitle =
      'Akun petugas aktif tercatat di setiap log pemindaian';
  static const String authIdentifierLabel = 'Email atau Nomor HP';
  static const String authIdentifierHint = 'nama@contoh.com atau 08xxxxxxxxxx';
  static const String authEmailLabel = 'Email';
  static const String authEmailHint = 'nama@contoh.com';
  static const String authPhoneOptionalLabel = 'Nomor HP (Opsional)';
  static const String authPhoneHint = '08xxxxxxxxxx';
  static const String authFullNameLabel = 'Nama Lengkap';
  static const String authFullNameHint = 'Nama sesuai identitas';
  static const String authPasswordLabel = 'Kata Sandi';
  static const String authPasswordHint = 'Masukkan kata sandi';
  static const String authConfirmPasswordLabel = 'Konfirmasi Kata Sandi';
  static const String authConfirmPasswordHint = 'Ulangi kata sandi';
  static const String authForgotPassword = 'Lupa kata sandi?';
  static const String authLoginOwnerCta = 'Masuk Sekarang';
  static const String authLoginOfficerCta = 'Masuk Mode Petugas';
  static const String authNoAccountPrompt = 'Belum punya akun?';
  static const String authRegisterLink = 'Daftar Akun';

  // Register form copy
  static const String authRegisterTitle = 'Buat akun baru';
  static const String authRegisterSubtitle =
      'Lengkapi data dasar untuk mulai mendaftarkan motor Anda';
  static const String authRegisterCta = 'Daftar Sekarang';
  static const String authHaveAccountPrompt = 'Sudah punya akun?';
  static const String authLoginLink = 'Masuk';
  static const String authRegisterPrivacyNote =
      'Akun baru otomatis berperan sebagai Pemilik Motor. Data Anda dilindungi sesuai prinsip privasi UU PDP.';

  // Reset password dialog copy
  static const String authResetTitle = 'Reset Kata Sandi';
  static const String authResetSubtitle =
      'Masukkan email terdaftar untuk menerima tautan pengaturan ulang kata sandi.';
  static const String authResetCta = 'Kirim Tautan Reset';
  static const String authResetSentMessage =
      'Permintaan reset sandi telah dikirim. Periksa kotak masuk email Anda.';
  static const String authClose = 'Tutup';

  // Auth validation messages
  static const String authErrIdentifierRequired =
      'Email atau nomor HP wajib diisi.';
  static const String authErrIdentifierInvalid =
      'Masukkan format email atau nomor HP Indonesia yang valid.';
  static const String authErrEmailRequired = 'Email wajib diisi.';
  static const String authErrEmailInvalid = 'Format email tidak valid.';
  static const String authErrPhoneInvalid =
      'Format nomor HP tidak valid (contoh: 081234567890).';
  static const String authErrNameRequired = 'Nama lengkap wajib diisi.';
  static const String authErrNameTooShort =
      'Nama lengkap minimal 3 karakter.';
  static const String authErrPasswordRequired = 'Kata sandi wajib diisi.';
  static const String authErrPasswordMinLogin =
      'Kata sandi minimal 6 karakter.';
  static const String authErrPasswordMinRegister =
      'Kata sandi minimal 8 karakter.';
  static const String authErrConfirmRequired =
      'Konfirmasi kata sandi wajib diisi.';
  static const String authErrConfirmMismatch =
      'Konfirmasi kata sandi tidak sama.';

  // Vehicle registration header & steps
  static const String vehicleRegTitle = 'Daftar Motor Baru';
  static const String vehicleRegStep1 =
      'Langkah 1 dari 3 · Identitas Kendaraan';
  static const String vehicleRegStep2 =
      'Langkah 2 dari 3 · Siap Simpan & Barang Opsional';
  static const String vehicleRegStep3 =
      'Langkah 3 dari 3 · Menerbitkan Kartu QR';

  // Live normalized plate preview
  static const String vehiclePlatePreviewLabel =
      'PRATINJAU PLAT TERNORMALISASI';
  static const String vehiclePlatePreviewEmpty = 'Belum diisi';
  static const String vehiclePlateFormatValid = 'Format Valid';
  static const String vehiclePlateFormatInvalid = 'Perlu Perbaikan';

  // Vehicle registration fields & helpers
  static const String vehiclePlateLabel = 'Nomor Polisi';
  static const String vehiclePlateHint = 'Contoh: B 1234 XYZ';
  static const String vehiclePlateHelper =
      'Otomatis huruf besar dan tanpa spasi berlebih';
  static const String vehicleStnkNameLabel = 'Nama Sesuai STNK';
  static const String vehicleStnkNameHint =
      'Masukkan nama pemilik sesuai STNK';
  static const String vehicleChassisLabel = 'Nomor Rangka (VIN)';
  static const String vehicleChassisHint = 'Contoh: MH1JM2110NK123456';
  static const String vehicleChassisHelper =
      '5 sampai 17 karakter huruf/angka (tanpa I, O, Q)';

  // Belonging photos (optional 0-5)
  static const String vehiclePhotosLabel = 'Foto Barang Bawaan';
  static const String vehiclePhotosOptionalPrefix = 'Opsional';
  static const String vehiclePhotosAttachedPrefix = 'Terlampir';
  static const String vehiclePhotosAddTitle =
      'Ketuk untuk tambah foto helm, tas, atau jaket';
  static const String vehiclePhotosAddSubtitle =
      'Opsional, maks. 5 foto. Dikompres sebelum unggah ke penyimpanan privat.';
  static const String vehiclePhotosLimitReached =
      'Batas maksimal 5 foto telah tercapai.';
  static const String vehiclePhotosRemoveTooltip = 'Hapus foto';

  // Submit & privacy hint
  static const String vehicleRegSubmitCta = 'Simpan & Terbitkan QR';
  static const String vehicleRegPrivacyHint =
      'QR yang diterbitkan hanya berisi token acak. Data STNK dan nomor rangka Anda disensor otomatis pada tampilan kartu QR.';

  // Registration success dialog
  static const String vehicleRegSuccessTitle = 'Motor Berhasil Terdaftar';
  static const String vehicleRegSuccessSubPrefix = 'Plat ';
  static const String vehicleRegSuccessSubSuffix =
      ' telah terdaftar dan kartu QR akses aktif siap digunakan di gerbang.';
  static const String vehicleRegSuccessCtaQr = 'Lihat Kartu QR Sekarang';
  static const String vehicleRegSuccessCtaHome = 'Kembali ke Beranda';

  // Vehicle validation messages
  static const String vehicleErrPlateRequired = 'Nomor polisi wajib diisi.';
  static const String vehicleErrPlateInvalid =
      'Format nomor polisi Indonesia tidak valid (contoh: B 1234 XYZ).';
  static const String vehicleErrStnkRequired = 'Nama sesuai STNK wajib diisi.';
  static const String vehicleErrStnkTooShort =
      'Nama di STNK minimal 3 karakter.';
  static const String vehicleErrChassisRequired = 'Nomor rangka wajib diisi.';
  static const String vehicleErrChassisInvalid =
      'Nomor rangka harus 5 sampai 17 karakter huruf/angka tanpa I, O, Q.';

  // QR access card & detail motor
  static const String qrScreenTitle = 'Kartu Akses QR';
  static const String qrTokenPrivacyTag = 'Token Acak · Bebas Data Pribadi';
  static const String qrParkingInside = 'Sedang Parkir';
  static const String qrParkingOutside = 'Di Luar Area';
  static const String qrStatusActive = 'QR Aktif';
  static const String qrStatusInactive = 'QR Nonaktif';
  static const String qrVerifiedInfoTitle = 'Informasi Terverifikasi';
  static const String qrFieldStnkName = 'Nama di STNK';
  static const String qrFieldChassis = 'Nomor Rangka';
  static const String qrFieldRegisteredSince = 'Terdaftar Sejak';
  static const String qrFieldBelongings = 'Barang Bawaan';
  static const String qrRegenerateLink = 'QR bocor? Buat ulang token baru';
  static const String qrSaveButton = 'Simpan QR';
  static const String qrHistoryButton = 'Riwayat Parkir';
  static const String qrEmptyTitle = 'Kartu QR belum tersedia';
  static const String qrEmptySubtitle =
      'Daftarkan motor terlebih dahulu untuk menerbitkan kartu QR akses parkir.';
  static const String qrRegenDialogTitle = 'Buat Ulang Token QR?';
  static const String qrRegenDialogSubPrefix = 'Token lama (';
  static const String qrRegenDialogSubSuffix =
      ') akan langsung dinonaktifkan. Cetak ulang stiker bila QR terpasang pada kendaraan.';
  static const String qrRegenConfirmCta = 'Ya, Terbitkan Token Baru';
  static const String qrCancelCta = 'Batal';
  static const String qrSavedDialogTitle = 'Kartu QR Tersimpan';
  static const String qrSavedDialogSubtitle =
      'Gambar kartu QR telah disimpan. QR aman dibagikan karena hanya memuat token acak tanpa data pribadi.';
  static const String qrDoneCta = 'Selesai';

  // Scan QR screen
  static const String scanScreenTitle = 'Scan QR Gerbang';
  static const String scanGuidePrimary =
      'Arahkan kamera ke kode QR pada ponsel atau kendaraan';
  static const String scanGuideSecondary =
      'Validasi sesi masuk dan keluar dilakukan otomatis';
  static const String scanReadyTitle = 'Siap memindai';
  static const String scanReadySubtitle =
      'Pindai QR kendaraan untuk mencatat masuk atau keluar.';
  static const String scanValidatingMessage = 'Memvalidasi kode QR...';
  static const String scanFlashOn = 'Matikan lampu kilat';
  static const String scanFlashOff = 'Nyalakan lampu kilat';
  static const String scanManualButton = 'Input Kode / Plat Manual';
  static const String scanCameraFallbackTitle = 'Kamera tidak tersedia';
  static const String scanCameraFallbackSubtitle =
      'Izin kamera ditolak atau perangkat tidak memiliki kamera. Gunakan input manual nomor polisi atau kode token di bawah.';

  // Manual scan sheet
  static const String scanManualTitle = 'Input Kode / Plat Manual';
  static const String scanManualSubtitle =
      'Cadangan saat kamera terkendala atau stiker QR sulit terbaca.';
  static const String scanManualFieldLabel = 'Nomor Polisi atau Kode Token';
  static const String scanManualFieldHint =
      'Contoh: B 1234 XYZ atau QP-7F2A-91C3';
  static const String scanManualSubmitCta = 'Validasi Sekarang';
  static const String scanManualErrRequired =
      'Nomor polisi atau kode token wajib diisi.';
  static const String scanManualErrTooShort = 'Masukkan minimal 4 karakter.';

  // Scan result outcomes
  static const String scanResAllowedEntryTitle = 'Akses Masuk Diizinkan';
  static const String scanResAllowedExitTitle = 'Akses Keluar Diizinkan';
  static const String scanResAllowedEntrySub =
      'Kendaraan terverifikasi, silakan masuk area parkir.';
  static const String scanResAllowedExitSub =
      'Sesi parkir selesai, kendaraan diperbolehkan keluar.';
  static const String scanResAllowedCallout =
      'Sesi tercatat otomatis. Pastikan nomor polisi dan barang bawaan sesuai sebelum kendaraan melintas.';
  static const String scanResRejectedTitle = 'Akses Ditolak';
  static const String scanResRejectedSub =
      'Kode QR tidak terdaftar atau sudah dinonaktifkan.';
  static const String scanResRejectedCallout =
      'Akses diblokir sistem. Minta pengendara memeriksa status QR atau mendaftar di QParkir.';
  static const String scanResInsideTitle = 'Sudah di Dalam';
  static const String scanResInsideSub =
      'Terdeteksi sesi parkir aktif (mencegah scan masuk ganda).';
  static const String scanResInsideCallout =
      'Kendaraan masih tercatat di dalam area parkir. Lanjutkan scan keluar atau kembali ke scanner.';
  static const String scanResFieldPlate = 'Nomor Polisi';
  static const String scanResFieldToken = 'Kode Terpindai';
  static const String scanResFieldStatus = 'Status';
  static const String scanResFieldTime = 'Waktu';
  static const String scanResFieldDuration = 'Durasi Parkir';
  static const String scanResFieldBelongings = 'Barang Bawaan';
  static const String scanResNoBelongings = 'Tidak ada foto barang terdaftar';
  static const String scanResNextCta = 'Scan Berikutnya';
  static const String scanResBackCta = 'Kembali';
  static const String scanResReportCta = 'Laporkan Insiden';
  static const String scanResProcessExitCta = 'Proses Scan Keluar';

  // Incident reported dialog
  static const String scanIncidentTitle = 'Insiden Dilaporkan';
  static const String scanIncidentSubPrefix = 'Percobaan akses tidak valid (';
  static const String scanIncidentSubSuffix =
      ') telah dicatat untuk ditinjau Admin.';
  static const String scanIncidentBackCta = 'Kembali ke Scanner';

  // Parking history screen
  static const String historyScreenTitle = 'Riwayat Parkir';
  static const String historyScreenSubtitle =
      'Catatan aktivitas keluar-masuk kendaraan';
  static const String historyFilterAll = 'Semua';
  static const String historyFilterEntry = 'Masuk';
  static const String historyFilterExit = 'Keluar';
  static const String historyFilterRejected = 'Ditolak';
  static const String historySearchLabel = 'Cari Nomor Polisi atau Gerbang';
  static const String historySearchHint = 'Contoh: B 1234 XYZ';
  static const String historySummaryTotal = 'Total Catatan';
  static const String historySummaryEntry = 'Masuk';
  static const String historySummaryExit = 'Keluar';
  static const String historySummaryRejected = 'Ditolak';
  static const String historyTypeEntry = 'Masuk';
  static const String historyTypeExit = 'Keluar';
  static const String historyTypeRejected = 'Akses Ditolak';
  static const String historyEmptyTitle = 'Belum ada riwayat parkir';
  static const String historyEmptySubtitle =
      'Aktivitas masuk dan keluar setelah QR dipindai di gerbang akan muncul di sini.';
  static const String historyFilterEmptyTitle =
      'Tidak ada riwayat yang cocok';
  static const String historyFilterEmptySubtitle =
      'Ubah filter status atau kata kunci pencarian untuk melihat catatan lainnya.';
  static const String historyResetFilterCta = 'Reset Filter';
  static const String historyAvgDurationLabel = 'Rata-rata Durasi';
  static const String historySessionsThisMonth = 'Sesi Bulan Ini';
  static const String historyRejectedNotice =
      'Percobaan akses dengan QR tidak aktif tercatat otomatis untuk keamanan area parkir Anda.';

  // Auth hero glass badge
  static const String authHeroBadge = 'Token QR Acak · Aman UU PDP';
  static const String authOfficerHeroBadge = 'Shift Aktif · Gerbang Utama';

  // Scan live status pill
  static const String scanLiveBadgePrefix = 'LIVE · ';
  static const String scanFlashActivePrefix = 'FLASH AKTIF · ';

  // User home screen (`Pengguna/Beranda`)
  static const String homeGreetingPrefix = 'Selamat datang,';
  static const String homeBannerTitle = 'Tunjukkan QR di Gerbang';
  static const String homeBannerSubtitleSuffix =
      'motor terdaftar · Ketuk untuk buka QR';
  static const String homeInsideCountSuffix = 'Motor di Dalam';
  static const String homeQuickRegister = '+ Daftar';
  static const String homeQuickQr = 'Kartu QR';
  static const String homeQuickOfficer = 'Petugas';
  static const String homeMyVehiclesTitle = 'Motor Saya';
  static const String homeAddVehicleLink = '+ Tambah';
  static const String homeVehicleInside = 'Di dalam';
  static const String homeVehicleOutside = 'Di luar';
  static const String homeLastActivityTitle = 'Aktivitas Terakhir';
  static const String homeEmptyVehiclesTitle = 'Belum ada motor terdaftar';
  static const String homeEmptyVehiclesSubtitle =
      'Daftarkan motor Anda untuk menerbitkan kartu QR akses parkir.';
  static const String homeEmptyVehiclesCta = 'Daftar Motor Pertama';
  static const String homeNoActivityText = 'Belum ada aktivitas parkir tercatat.';

  // Profile & UU PDP privacy sheet (`Pengguna/Profil`)
  static const String profileTitle = 'Profil & Peran';
  static const String profileVerifiedOwnerBadge = 'Pemilik Motor Terverifikasi';
  static const String profileRoleSectionHeader = 'ALIH PERAN PROTOTIPE';
  static const String profileOfficerModeTitle = 'Mode Petugas Gerbang';
  static const String profileOfficerModeSubtitle =
      'Pindai QR kamera & 3 status validasi';
  static const String profileAddVehicleTitle = 'Tambah Motor Baru';
  static const String profileAddVehicleSubtitle =
      'Daftarkan kendaraan kedua atau baru';
  static const String profileAdminWebTitle = 'Panel Admin Web';
  static const String profileAdminWebSubtitle =
      'Pantau kapasitas, grafik & ekspor CSV';
  static const String profileSettingsSectionHeader = 'PENGATURAN AKUN';
  static const String profilePrivacyTitle = 'Keamanan & Privasi (UU PDP)';
  static const String profileNotifTitle = 'Notifikasi Akses Gerbang';
  static const String profileVersionNote =
      'QParkir Mobile v1.0 · Panel Admin di halaman Panel Admin Web';
  static const String profileSignOutCta = 'Keluar dari Akun';

  static const String privacySheetTitle = 'Keamanan & Privasi Data';
  static const String privacySheetSubtitle =
      'Kepatuhan UU PDP & Row-Level Security';
  static const String privacyPointQr =
      'QR hanya berisi token acak 32-byte — tanpa nama STNK atau nomor rangka.';
  static const String privacyPointStorage =
      'Foto barang disimpan di bucket privat dengan Signed URL sementara.';
  static const String privacyPointRls =
      'Supabase RLS aktif: akses data ketat per peran.';
  static const String privacySheetAcknowledge = 'Mengerti';

  // Panel Admin Web (`designs/exports/10..18*.png`)
  static const String adminQuickActionHeader = 'Aksi Cepat';
  static const String adminDownloadCsvToday = 'Unduh CSV Hari Ini';
  static const String adminFooterName = 'Admin QParkir';
  static const String adminFooterSubtitle = 'Super Admin · Aktif';
  static const String adminLiveLabel = 'Live';
  static const String adminSearchHint = 'Cari plat, nama, atau petugas...';
  static const String adminExportCsvButton = 'Ekspor CSV';
  static const String adminFlatFeeBadge =
      'Tarif Tetap: Rp 2.000 / motor selesai';

  static const String adminDashboardBreadcrumb = 'Dashboard Operasional';
  static const String adminDashboardSubtitle =
      'Ringkasan operasional parkir & pencatatan pendapatan flat Rp 2.000/motor selesai';
  static const String adminKpiTotalVehicles = 'Total Motor';
  static const String adminKpiParkedNow = 'Sedang Parkir';
  static const String adminKpiRevenueToday = 'Pendapatan Hari Ini';
  static const String adminKpiRejected = 'Akses Ditolak';
  static const String adminTrafficChartTitle = 'Arus Kendaraan';
  static const String adminTrafficChartSubtitle =
      'Total pemindaian keluar-masuk 7 hari terakhir';
  static const String adminVehicleStatusTitle = 'Status Motor';
  static const String adminVehicleStatusSubtitle =
      'Distribusi kapasitas saat ini';
  static const String adminVehiclesRegisteredSuffix = 'motor terdaftar';
  static const String adminInsideAreaLabel = 'Di dalam area';
  static const String adminOutsideAreaLabel = 'Di luar area';
  static const String adminRecentActivityTitle = 'Aktivitas Gerbang Terbaru';

  static const String adminVehiclesBreadcrumb = 'Data Motor Terdaftar';
  static const String adminVehiclesSubtitle =
      'Kelola kendaraan terverifikasi STNK, cek foto barang bawaan, dan kontrol status aktif QR.';
  static const String adminFilterAllVehicles = 'Semua Motor';
  static const String adminFilterInactiveQr = 'QR Nonaktif';
  static const String adminInactiveQrWarning =
      'QR berstatus Nonaktif otomatis ditolak oleh fungsi RPC scan_vehicle di seluruh gerbang hingga diaktifkan kembali atau diterbitkan token baru.';
  static const String adminViewDetailCta = 'Lihat Detail';

  static const String adminUsersBreadcrumb = 'Manajemen Pengguna';
  static const String adminUsersSubtitle =
      'Daftar akun pemilik kendaraan terdaftar dengan kebijakan akses Row-Level Security (role: user).';
  static const String adminUsersCardTitle = 'Daftar Pemilik Kendaraan';
  static const String adminUserVerified = 'Terverifikasi';

  static const String adminOfficersBreadcrumb = 'Manajemen Petugas';
  static const String adminOfficersSubtitle =
      'Kelola akun peran officer, penugasan gerbang, dan pemantauan aktivitas pemindaian per shift.';
  static const String adminOfficersCardTitle = 'Daftar Petugas Gerbang';
  static const String adminAddOfficerCta = '+ Tambah Petugas';
  static const String adminOfficerOnDuty = 'Bertugas';
  static const String adminOfficerScheduled = 'Terjadwal';

  static const String adminLogsBreadcrumb = 'Riwayat Log Parkir';
  static const String adminLogsSubtitle =
      'Audit lengkap seluruh transaksi masuk, keluar (+Rp 2.000 otomatis saat selesai), dan penolakan.';
  static const String adminFilterAllLogs = 'Semua Log';
  static const String adminFilterRejectedLogs = 'Akses Ditolak';

  static const String adminRevenueBreadcrumb = 'Catatan Pendapatan Parkir';
  static const String adminRevenueTitle = 'Pendapatan Parkir';
  static const String adminRevenueSubtitle =
      'Perhitungan otomatis Rp 2.000 setiap kendaraan tercatat selesai parkir (scan keluar) — khusus Admin.';
  static const String adminRevenueKpiToday = 'Pendapatan Hari Ini';
  static const String adminRevenueKpiWeek = 'Pendapatan 7 Hari';
  static const String adminRevenueKpiMonth = 'Pendapatan Bulan Ini';
  static const String adminRevenueKpiFlatFee = 'Tarif Flat Aktif';
  static const String adminRevenueAutoOnExit = 'Otomatis saat scan keluar';
  static const String adminRevenueTabToday = 'Hari Ini';
  static const String adminRevenueTabWeek = 'Rekap 7 Hari';
  static const String adminRevenueExportRecap = 'Ekspor Rekap CSV';
  static const String adminRevenueFooterToday =
      'Total Pendapatan Tercatat Hari Ini (Khusus Admin)';
  static const String adminRevenueFooterWeek =
      'Total Akumulasi Pendapatan 7 Hari Terakhir (Khusus Admin)';

  static const String adminCsvBreadcrumb = 'Laporan & Ekspor CSV';
  static const String adminCsvTitle = 'Laporan CSV';
  static const String adminCsvSubtitle =
      'Unduh rekap operasional parkir beserta perhitungan pendapatan Rp 2.000/motor selesai.';
  static const String adminCsvPreviewTitle =
      'Pratinjau Berkas CSV (Log & Pendapatan Rp 2.000)';
  static const String adminCsvPreviewSubtitle =
      'Kolom fee_idr otomatis bernilai 2000 pada setiap transaksi keluar (out) dan 0 saat masuk.';
  static const String adminCsvDownloadCta = 'Unduh Laporan CSV';
  static const String adminCsvReadyPick = 'Siap Unduh';
  static const String adminCsvSelectedPick = 'Periode Dipilih';
  static const String adminCsvSummaryExited = 'Motor Selesai Parkir';
  static const String adminCsvSummaryTotal = 'Total Pendapatan';
  static const String adminCsvSummaryAnomaly = 'Anomali / Akses Ditolak';

  // Admin modals
  static const String adminModalVehicleTitle = 'Detail Kendaraan & Kontrol QR';
  static const String adminModalBelongingsHeader =
      'Foto Barang Bawaan (Bucket Privat · Signed URL)';
  static const String adminModalQrWarning =
      'Bila QR hilang atau disalahgunakan, nonaktifkan segera agar akses kendaraan langsung ditolak di seluruh gerbang.';
  static const String adminModalDeactivateQr = 'Nonaktifkan QR';
  static const String adminModalActivateQr = 'Aktifkan Kembali QR';
  static const String adminModalAddOfficerTitle = 'Tambah Akun Petugas Gerbang';
  static const String adminModalAddOfficerSub =
      'Akun baru otomatis diberi peran officer untuk akses pemindai QR.';
  static const String adminModalOfficerNameLabel = 'Nama Lengkap';
  static const String adminModalOfficerEmailLabel = 'Email Petugas';
  static const String adminModalShiftLabel = 'Penugasan Shift & Gerbang';
  static const String adminModalGuardNote =
      'Role officer dilindungi trigger guard_user_role di Postgres.';
  static const String adminModalSaveOfficer = 'Simpan Petugas';
  static const String adminModalCsvReadyTitle = 'Laporan CSV Siap Diunduh';
  static const String adminModalCsvDone = 'Selesai';

  // Vehicle management (edit & delete)
  static const String vehicleEditTitle = 'Edit Data Motor';
  static const String vehicleEditButton = 'Edit Motor';
  static const String vehicleEditSaveCta = 'Simpan Perubahan';
  static const String vehicleEditSuccessMessage =
      'Data motor berhasil diperbarui.';
  static const String vehicleDeleteButton = 'Hapus Motor';
  static const String vehicleDeleteDialogTitle = 'Hapus Data Motor?';
  static const String vehicleDeleteDialogMessage =
      'Motor, kartu QR, dan foto barang bawaannya akan dihapus permanen. Tindakan ini tidak dapat dibatalkan.';
  static const String vehicleDeleteConfirmCta = 'Ya, Hapus Motor';
  static const String vehicleDeleteSuccessMessage = 'Motor berhasil dihapus.';

  // Owner QR active toggle & manage section
  static const String qrManageSectionTitle = 'Kelola Kendaraan & QR';
  static const String qrDeactivateButton = 'Nonaktifkan QR';
  static const String qrActivateButton = 'Aktifkan Kembali QR';
  static const String qrDeactivateDialogTitle = 'Nonaktifkan Kartu QR?';
  static const String qrDeactivateDialogMessage =
      'Saat nonaktif, pemindaian QR ini di seluruh gerbang akan otomatis ditolak sampai Anda mengaktifkannya kembali.';
  static const String qrActivateDialogTitle = 'Aktifkan Kembali Kartu QR?';
  static const String qrActivateDialogMessage =
      'Kartu QR akan aktif kembali dan dapat dipindai untuk masuk/keluar parkir.';
  static const String qrDeactivateConfirmCta = 'Ya, Nonaktifkan';
  static const String qrActivateConfirmCta = 'Ya, Aktifkan';

  // Belonging photos gallery on detail screen
  static const String belongingsCardTitle = 'Foto Barang Bawaan';
  static const String belongingsCardSubtitle =
      'Opsional · Bucket privat dengan Signed URL';
  static const String belongingsEmptyHint =
      'Belum ada foto barang bawaan. Tambahkan hingga 5 foto helm, tas, atau jaket sebagai bukti tambahan.';
  static const String belongingsAddGalleryCta = 'Galeri';
  static const String belongingsAddCameraCta = 'Kamera';
  static const String belongingsDeleteDialogTitle = 'Hapus Foto Barang?';
  static const String belongingsDeleteDialogMessage =
      'Foto ini akan dihapus dari penyimpanan privat QParkir.';
  static const String belongingsDeleteConfirmCta = 'Hapus Foto';
  static const String belongingsImageError = 'Foto gagal dimuat';

  // End-to-end flow audit strings
  static const String adminSwitchToScan = 'Mode Scan Petugas';
  static const String adminSwitchToHome = 'Tampilan Pemilik Motor';
  static const String authSignUpVerifyTitle = 'Verifikasi Email Diperlukan';
  static const String authSignUpVerifyMessage =
      'Akun berhasil dibuat. Periksa kotak masuk email Anda untuk verifikasi sebelum masuk ke QParkir.';
  static const String authSignUpVerifyCta = 'Ke Halaman Masuk';
  static const String authErrPhoneLoginUnsupported =
      'Masuk dengan nomor HP belum diaktifkan di server ini. Gunakan alamat email terdaftar Anda.';
  static const String vehicleRegPickSourceTitle = 'Pilih Sumber Foto';
  static const String vehicleRegPartialPhotoWarning =
      'Motor berhasil terdaftar, namun sebagian foto barang gagal diunggah. Anda dapat menambahkannya lewat Detail Motor.';
}
