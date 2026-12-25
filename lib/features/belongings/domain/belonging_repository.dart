import 'dart:typed_data';

import 'belonging_photo.dart';

/// Kontrak repository untuk foto barang bawaan (bucket privat `belongings`).
abstract interface class BelongingRepository {
  /// Mengambil daftar foto untuk satu motor beserta signed URL sementara.
  Future<List<BelongingPhoto>> getPhotos(String vehicleId);

  /// Mengunggah foto yang sudah dikompres dan menyimpan metadata di DB.
  Future<BelongingPhoto> uploadPhoto({
    required String vehicleId,
    required Uint8List bytes,
    String extension = 'jpg',
  });

  /// Menghapus metadata foto di DB lalu menghapus objeknya dari Storage.
  Future<void> deletePhoto(BelongingPhoto photo);
}
