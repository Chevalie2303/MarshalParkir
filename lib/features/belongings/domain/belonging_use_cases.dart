import 'dart:typed_data';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import 'belonging_image_service.dart';
import 'belonging_photo.dart';
import 'belonging_repository.dart';

/// Mengambil foto barang bawaan milik satu kendaraan.
class GetBelongingPhotosUseCase {
  const GetBelongingPhotosUseCase(this._repository);

  final BelongingRepository _repository;

  Future<List<BelongingPhoto>> call(String vehicleId) {
    return _repository.getPhotos(vehicleId);
  }
}

/// Validasi kuota maks 5 foto, kompresi ke ±1 MB, lalu upload ke Storage.
class UploadBelongingPhotoUseCase {
  const UploadBelongingPhotoUseCase({
    required BelongingRepository repository,
    required BelongingImageCompressor compressor,
  }) : _repository = repository,
       _compressor = compressor;

  final BelongingRepository _repository;
  final BelongingImageCompressor _compressor;

  Future<BelongingPhoto> call({
    required String vehicleId,
    required Uint8List rawBytes,
    required int currentPhotoCount,
  }) async {
    if (currentPhotoCount >= BelongingConstraints.maxPhotos) {
      throw const ValidationFailure(AppStrings.belongingErrMaxPhotos);
    }

    if (rawBytes.isEmpty) {
      throw const ValidationFailure(AppStrings.belongingErrEmptyFile);
    }

    final compressed = await _compressor.compress(
      rawBytes,
      maxBytes: BelongingConstraints.targetMaxBytes,
    );

    if (compressed.isEmpty) {
      throw const ValidationFailure(AppStrings.belongingErrEmptyFile);
    }

    if (compressed.length > BelongingConstraints.bucketMaxBytes) {
      throw const ValidationFailure(AppStrings.belongingErrFileTooLarge);
    }

    return _repository.uploadPhoto(
      vehicleId: vehicleId,
      bytes: compressed,
      extension: 'jpg',
    );
  }
}

/// Menghapus satu foto barang bawaan.
class DeleteBelongingPhotoUseCase {
  const DeleteBelongingPhotoUseCase(this._repository);

  final BelongingRepository _repository;

  Future<void> call(BelongingPhoto photo) {
    return _repository.deletePhoto(photo);
  }
}
