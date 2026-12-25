import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/belonging_image_service.dart';
import '../domain/belonging_photo.dart';
import 'belonging_error_mapper.dart';

/// Hasil baris DB + signed URL sementara.
class BelongingPhotoRow {
  const BelongingPhotoRow({required this.row, required this.signedUrl});

  final Map<String, dynamic> row;
  final String signedUrl;
}

/// Data source Supabase untuk tabel `belonging_photos` dan bucket `belongings`.
class BelongingSupabaseDataSource {
  const BelongingSupabaseDataSource(this._client);

  static const String tableName = 'belonging_photos';
  static const String bucketName = 'belongings';

  final SupabaseClient _client;

  void _requireAuthenticated() {
    if (_client.auth.currentUser == null) {
      throw const UnauthorizedFailure();
    }
  }

  String _contentTypeFor(String extension) {
    switch (extension.toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  Future<String> createSignedUrl(String storagePath) async {
    try {
      return await _client.storage
          .from(bucketName)
          .createSignedUrl(
            storagePath,
            BelongingConstraints.signedUrlExpiresInSeconds,
          );
    } catch (error) {
      throw BelongingErrorMapper.map(error);
    }
  }

  Future<List<BelongingPhotoRow>> fetchPhotos(String vehicleId) async {
    _requireAuthenticated();

    try {
      final rows = await _client
          .from(tableName)
          .select()
          .eq('vehicle_id', vehicleId)
          .order('created_at', ascending: true);

      final results = <BelongingPhotoRow>[];
      for (final row in rows) {
        final path = row['storage_path'] as String;
        final signedUrl = await createSignedUrl(path);
        results.add(BelongingPhotoRow(row: row, signedUrl: signedUrl));
      }
      return results;
    } catch (error) {
      throw BelongingErrorMapper.map(error);
    }
  }

  Future<BelongingPhotoRow> uploadPhoto({
    required String vehicleId,
    required Uint8List bytes,
    String extension = 'jpg',
  }) async {
    _requireAuthenticated();

    final safeExt = extension.toLowerCase();
    final path = '$vehicleId/${DateTime.now().microsecondsSinceEpoch}.$safeExt';
    var uploaded = false;

    try {
      await _client.storage
          .from(bucketName)
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              contentType: _contentTypeFor(safeExt),
              upsert: false,
            ),
          );
      uploaded = true;

      final row = await _client
          .from(tableName)
          .insert(<String, Object?>{
            'vehicle_id': vehicleId,
            'storage_path': path,
          })
          .select()
          .single();

      final signedUrl = await createSignedUrl(path);
      return BelongingPhotoRow(row: row, signedUrl: signedUrl);
    } catch (error) {
      if (uploaded) {
        try {
          await _client.storage.from(bucketName).remove(<String>[path]);
        } catch (_) {
          // Best-effort cleanup agar tidak meninggalkan objek yatim.
        }
      }
      throw BelongingErrorMapper.map(error);
    }
  }

  Future<void> deletePhoto(BelongingPhoto photo) async {
    _requireAuthenticated();

    try {
      await _client.from(tableName).delete().eq('id', photo.id);
      await _client.storage.from(bucketName).remove(<String>[
        photo.storagePath,
      ]);
    } catch (error) {
      throw BelongingErrorMapper.map(error);
    }
  }
}
