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
}
