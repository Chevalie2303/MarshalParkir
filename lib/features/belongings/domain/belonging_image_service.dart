import 'dart:typed_data';

/// Sumber pengambilan foto barang bawaan.
enum BelongingImageSource { camera, gallery }

/// Aturan teknis untuk foto barang bawaan (lihat `ARCHITECTURE.md`).
class BelongingConstraints {
  const BelongingConstraints._();

  static const int maxPhotos = 5;
  static const int targetMaxBytes = 1024 * 1024; // ±1 MB setelah kompresi
  static const int bucketMaxBytes = 2 * 1024 * 1024; // 2 MB di bucket Storage
  static const int signedUrlExpiresInSeconds = 300; // 5 menit
}

/// Kontrak pemilihan foto dari kamera atau galeri.
abstract interface class BelongingImagePicker {
  /// Mengembalikan byte gambar, atau `null` bila pengguna membatalkan.
  Future<Uint8List?> pickImage(BelongingImageSource source);
}

/// Kontrak kompresi gambar sebelum diunggah ke Supabase Storage.
abstract interface class BelongingImageCompressor {
  Future<Uint8List> compress(Uint8List bytes, {required int maxBytes});
}
