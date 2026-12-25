import 'dart:typed_data';

import '../domain/belonging_photo.dart';
import '../domain/belonging_repository.dart';
import 'belonging_error_mapper.dart';
import 'belonging_supabase_data_source.dart';

/// Implementasi [BelongingRepository] berbasis Supabase.
class BelongingRepositoryImpl implements BelongingRepository {
  const BelongingRepositoryImpl(this._dataSource);

  final BelongingSupabaseDataSource _dataSource;

  @override
  Future<List<BelongingPhoto>> getPhotos(String vehicleId) async {
    try {
      final rows = await _dataSource.fetchPhotos(vehicleId);
      return rows
          .map(
            (item) =>
                BelongingPhoto.fromJson(item.row, signedUrl: item.signedUrl),
          )
          .toList();
    } catch (error) {
      throw BelongingErrorMapper.map(error);
    }
  }

  @override
  Future<BelongingPhoto> uploadPhoto({
    required String vehicleId,
    required Uint8List bytes,
    String extension = 'jpg',
  }) async {
    try {
      final item = await _dataSource.uploadPhoto(
        vehicleId: vehicleId,
        bytes: bytes,
        extension: extension,
      );
      return BelongingPhoto.fromJson(item.row, signedUrl: item.signedUrl);
    } catch (error) {
      throw BelongingErrorMapper.map(error);
    }
  }

  @override
  Future<void> deletePhoto(BelongingPhoto photo) async {
    try {
      await _dataSource.deletePhoto(photo);
    } catch (error) {
      throw BelongingErrorMapper.map(error);
    }
  }
}
