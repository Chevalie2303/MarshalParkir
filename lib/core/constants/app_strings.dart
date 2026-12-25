/// Kumpulan teks UI dalam Bahasa Indonesia.
///
/// Sesuai `AGENT.md` aturan #4: semua teks dikumpulkan di satu tempat
/// agar mudah dilokalisasi nanti. Tambahkan teks baru di sini,
/// jangan hardcode di widget.
class AppStrings {
  const AppStrings._();

  static const String appName = 'QParkir';
  static const String appTagline = 'Parkir motor cukup dengan QR';

  // Registrasi kendaraan
  static const String vehicleRegisterTitle = 'Daftarkan Motor';
  static const String vehicleRegisterSubtitle =
      'Isi data sesuai STNK. Satu motor akan mendapat satu QR unik.';
  static const String vehiclePlateLabel = 'Nomor Polisi';
  static const String vehiclePlateHint = 'Contoh: B 1234 XYZ';
  static const String vehiclePlateNormalizedPrefix = 'Akan disimpan sebagai: ';
  static const String vehicleStnkNameLabel = 'Nama di STNK';
  static const String vehicleStnkNameHint = 'Masukkan nama pemilik di STNK';
  static const String vehicleChassisLabel = 'Nomor Rangka';
  static const String vehicleChassisHint = 'Contoh: MH1JFZ110KK123456';
  static const String vehiclePhotoOptionalNote =
      'Foto barang bawaan bersifat opsional dan dapat ditambahkan setelah motor terdaftar.';
  static const String vehicleSubmitButton = 'Daftarkan Motor';
  static const String vehicleSubmittingButton = 'Menyimpan...';
  static const String vehicleRegisterAnotherButton = 'Daftarkan Motor Lain';
  static const String vehicleRegisterSuccessTitle = 'Motor Berhasil Terdaftar';
  static const String vehicleRegisterSuccessMessage =
      'Kendaraan Anda sudah tersimpan dan siap digunakan.';
  static const String vehicleClearFormButton = 'Reset';

  // Validasi & error registrasi kendaraan
  static const String vehicleErrPlateRequired = 'Nomor polisi wajib diisi.';
  static const String vehicleErrPlateInvalid =
      'Format nomor polisi tidak valid (contoh: B 1234 XYZ).';
  static const String vehicleErrStnkRequired = 'Nama di STNK wajib diisi.';
  static const String vehicleErrStnkTooShort =
      'Nama di STNK minimal 3 karakter.';
  static const String vehicleErrChassisRequired = 'Nomor rangka wajib diisi.';
  static const String vehicleErrChassisInvalid =
      'Nomor rangka harus 5–17 karakter alfanumerik (tanpa I, O, Q).';
  static const String vehicleErrDuplicatePlate =
      'Nomor polisi sudah terdaftar di sistem.';
  static const String vehicleErrDuplicateChassis =
      'Nomor rangka sudah terdaftar di sistem.';
  static const String vehicleErrDuplicateGeneric =
      'Data kendaraan sudah terdaftar di sistem.';
  static const String vehicleErrInvalidCheck =
      'Data kendaraan tidak memenuhi syarat. Periksa kembali isian Anda.';
  static const String vehicleErrNotFound = 'Kendaraan tidak ditemukan.';

  // Daftar motor, edit, dan hapus
  static const String vehicleListTitle = 'Motor Saya';
  static const String vehicleListEmptyTitle = 'Belum ada motor terdaftar';
  static const String vehicleListEmptySubtitle =
      'Daftarkan motor pertama Anda untuk mulai menggunakan QR parkir.';
  static const String vehicleListRetryButton = 'Coba Lagi';
  static const String vehicleListRefreshTooltip = 'Muat ulang';
  static const String vehicleStatusInside = 'Di dalam';
  static const String vehicleStatusOutside = 'Di luar';
  static const String vehicleQrActive = 'QR Aktif';
  static const String vehicleQrInactive = 'QR Nonaktif';
  static const String vehicleEditAction = 'Edit';
  static const String vehicleDeleteAction = 'Hapus';
  static const String vehicleEditDialogTitle = 'Edit Data Motor';
  static const String vehicleSaveButton = 'Simpan';
  static const String vehicleSavingButton = 'Menyimpan...';
  static const String vehicleCancelButton = 'Batal';
  static const String vehicleUpdateSuccess = 'Data motor berhasil diperbarui.';
  static const String vehicleDeleteDialogTitle = 'Hapus Motor?';
  static const String vehicleDeleteDialogMessage =
      'Menghapus motor ini juga akan menghapus foto barang bawaan dan riwayat parkir terkait. Tindakan ini tidak bisa dibatalkan.';
  static const String vehicleDeleteConfirmButton = 'Hapus';
  static const String vehicleDeleteSuccess = 'Motor berhasil dihapus.';

  // Foto barang bawaan (opsional, maks 5)
  static const String belongingSectionTitle = 'Foto Barang Bawaan (Opsional)';
  static const String belongingSectionSubtitle =
      'Tambahkan hingga 5 foto barang seperti helm, jaket, atau tas. Boleh dikosongkan.';
  static const String belongingScreenTitlePrefix = 'Barang Bawaan — ';
  static const String belongingCountSuffix = ' foto';
  static const String belongingEmptyMessage =
      'Belum ada foto barang bawaan. Anda tetap bisa parkir tanpa foto.';
  static const String belongingCameraButton = 'Kamera';
  static const String belongingGalleryButton = 'Galeri';
  static const String belongingUploadingLabel = 'Mengompres & mengunggah...';
  static const String belongingUploadSuccess = 'Foto barang berhasil diunggah.';
  static const String belongingDeleteSuccess = 'Foto barang berhasil dihapus.';
  static const String belongingDeleteTooltip = 'Hapus foto';
  static const String belongingDeleteDialogTitle = 'Hapus Foto?';
  static const String belongingDeleteDialogMessage =
      'Foto barang bawaan ini akan dihapus permanen dari penyimpanan.';
  static const String belongingMaxReachedNote =
      'Batas maksimal 5 foto sudah tercapai.';
  static const String belongingImageLoadError = 'Gagal memuat foto.';
  static const String belongingWebCameraFallback =
      'Di browser tanpa kamera, gunakan tombol Galeri untuk memilih foto.';
  static const String belongingErrMaxPhotos =
      'Batas maksimal 5 foto barang bawaan per motor sudah tercapai.';
  static const String belongingErrEmptyFile =
      'File foto kosong atau tidak dapat dibaca.';
  static const String belongingErrFileTooLarge =
      'Ukuran foto melebihi batas maksimal 2 MB.';
  static const String belongingErrDuplicatePath =
      'Foto dengan nama yang sama sudah ada. Coba unggah ulang.';
  static const String belongingErrNotFound = 'Foto tidak ditemukan.';
  static const String belongingErrPickFailed =
      'Gagal memilih foto. Pastikan izin kamera/galeri aktif.';

  // QR Code (tampil & token acak)
  static const String qrScreenTitle = 'QR Parkir';
  static const String qrSubtitle =
      'Tunjukkan QR ini kepada petugas saat masuk atau keluar area parkir.';
  static const String qrPrivacyNote =
      'QR hanya berisi token acak dan tidak memuat nama, nomor polisi, atau nomor rangka.';
  static const String qrSemanticsLabel = 'Kode QR akses parkir kendaraan';
  static const String qrInactiveBanner =
      'QR ini sedang nonaktif dan tidak dapat digunakan untuk masuk atau keluar.';
  static const String qrErrInvalidToken =
      'Token QR tidak valid. Silakan buat ulang QR.';
  static const String qrErrTokenContainsPersonalData =
      'Token QR tidak aman karena mengandung data pribadi.';
  static const String qrErrNotFound = 'Data QR kendaraan tidak ditemukan.';

  // Aksi QR: simpan gambar, nonaktifkan, buat ulang
  static const String qrSaveButton = 'Simpan Gambar QR';
  static const String qrSavingLabel = 'Menyimpan gambar QR...';
  static const String qrSaveSuccessPrefix = 'Gambar QR tersimpan di: ';
  static const String qrSaveFailed =
      'Gagal menyimpan gambar QR. Coba lagi nanti.';
  static const String qrSaveWebNote =
      'Penyimpanan file langsung belum tersedia di browser. Gunakan screenshot untuk menyimpan QR.';
  static const String qrDeactivateButton = 'Nonaktifkan QR';
  static const String qrActivateButton = 'Aktifkan QR';
  static const String qrRegenerateButton = 'Buat Ulang QR';
  static const String qrDeactivateDialogTitle = 'Nonaktifkan QR?';
  static const String qrDeactivateDialogMessage =
      'QR yang nonaktif akan ditolak petugas saat masuk maupun keluar sampai Anda mengaktifkannya kembali.';
  static const String qrDeactivateSuccess = 'QR berhasil dinonaktifkan.';
  static const String qrActivateSuccess = 'QR berhasil diaktifkan kembali.';
  static const String qrRegenerateDialogTitle = 'Buat Ulang QR?';
  static const String qrRegenerateDialogMessage =
      'Token QR lama akan langsung tidak berlaku dan diganti dengan token acak baru. Lanjutkan?';
  static const String qrRegenerateSuccess = 'Token QR baru berhasil dibuat.';
}
