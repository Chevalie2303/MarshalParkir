import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/core/errors/app_failure.dart';
import 'package:qparkir/features/belongings/domain/belonging_image_service.dart';
import 'package:qparkir/features/belongings/domain/belonging_photo.dart';
import 'package:qparkir/features/belongings/domain/belonging_repository.dart';
import 'package:qparkir/features/belongings/domain/belonging_use_cases.dart';

class _FakeBelongingRepository implements BelongingRepository {
  Uint8List? uploadedBytes;
  String? uploadedExtension;
  BelongingPhoto? deletedPhoto;
  int uploadCalls = 0;

  @override
  Future<List<BelongingPhoto>> getPhotos(String vehicleId) async {
    return const <BelongingPhoto>[];
  }

  @override
  Future<BelongingPhoto> uploadPhoto({
    required String vehicleId,
    required Uint8List bytes,
    String extension = 'jpg',
  }) async {
    uploadCalls++;
    uploadedBytes = bytes;
    uploadedExtension = extension;
    return BelongingPhoto(
      id: 'photo-1',
      vehicleId: vehicleId,
      storagePath: '$vehicleId/1.jpg',
      createdAt: DateTime.utc(2026, 12, 25),
      signedUrl: 'https://example.com/signed.jpg',
    );
  }

  @override
  Future<void> deletePhoto(BelongingPhoto photo) async {
    deletedPhoto = photo;
  }
}

class _FakeCompressor implements BelongingImageCompressor {
  _FakeCompressor(this._output);

  final Uint8List _output;
  int? lastMaxBytes;

  @override
  Future<Uint8List> compress(Uint8List bytes, {required int maxBytes}) async {
    lastMaxBytes = maxBytes;
    return _output;
  }
}

void main() {
  test('UploadBelongingPhotoUseCase mengompres lalu mengunggah foto', () async {
    final repo = _FakeBelongingRepository();
    final compressed = Uint8List.fromList(<int>[1, 2, 3]);
    final compressor = _FakeCompressor(compressed);
    final useCase = UploadBelongingPhotoUseCase(
      repository: repo,
      compressor: compressor,
    );

    final photo = await useCase(
      vehicleId: 'veh-1',
      rawBytes: Uint8List.fromList(<int>[9, 8, 7, 6]),
      currentPhotoCount: 2,
    );

    expect(compressor.lastMaxBytes, BelongingConstraints.targetMaxBytes);
    expect(repo.uploadCalls, 1);
    expect(repo.uploadedBytes, compressed);
    expect(repo.uploadedExtension, 'jpg');
    expect(photo.signedUrl, isNotNull);
  });

  test('UploadBelongingPhotoUseCase menolak saat sudah 5 foto', () async {
    final repo = _FakeBelongingRepository();
    final useCase = UploadBelongingPhotoUseCase(
      repository: repo,
      compressor: _FakeCompressor(Uint8List.fromList(<int>[1])),
    );

    expect(
      () => useCase(
        vehicleId: 'veh-1',
        rawBytes: Uint8List.fromList(<int>[1, 2]),
        currentPhotoCount: 5,
      ),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          AppStrings.belongingErrMaxPhotos,
        ),
      ),
    );
    expect(repo.uploadCalls, 0);
  });

  test('UploadBelongingPhotoUseCase menolak file kosong', () async {
    final repo = _FakeBelongingRepository();
    final useCase = UploadBelongingPhotoUseCase(
      repository: repo,
      compressor: _FakeCompressor(Uint8List(0)),
    );

    expect(
      () => useCase(
        vehicleId: 'veh-1',
        rawBytes: Uint8List(0),
        currentPhotoCount: 0,
      ),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          AppStrings.belongingErrEmptyFile,
        ),
      ),
    );
    expect(repo.uploadCalls, 0);
  });

  test(
    'UploadBelongingPhotoUseCase menolak file > 2 MB setelah kompresi',
    () async {
      final repo = _FakeBelongingRepository();
      final oversized = Uint8List(BelongingConstraints.bucketMaxBytes + 1);
      final useCase = UploadBelongingPhotoUseCase(
        repository: repo,
        compressor: _FakeCompressor(oversized),
      );

      expect(
        () => useCase(
          vehicleId: 'veh-1',
          rawBytes: oversized,
          currentPhotoCount: 0,
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.message,
            'message',
            AppStrings.belongingErrFileTooLarge,
          ),
        ),
      );
      expect(repo.uploadCalls, 0);
    },
  );

  test('DeleteBelongingPhotoUseCase meneruskan foto ke repository', () async {
    final repo = _FakeBelongingRepository();
    final useCase = DeleteBelongingPhotoUseCase(repo);
    final photo = BelongingPhoto(
      id: 'photo-1',
      vehicleId: 'veh-1',
      storagePath: 'veh-1/1.jpg',
      createdAt: DateTime.utc(2026, 12, 25),
    );

    await useCase(photo);
    expect(repo.deletedPhoto, photo);
  });
}
