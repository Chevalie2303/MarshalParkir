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
}
