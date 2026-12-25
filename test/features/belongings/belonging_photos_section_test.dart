import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/constants/app_strings.dart';
import 'package:qparkir/features/belongings/domain/belonging_image_service.dart';
import 'package:qparkir/features/belongings/domain/belonging_photo.dart';
import 'package:qparkir/features/belongings/domain/belonging_repository.dart';
import 'package:qparkir/features/belongings/presentation/belonging_photos_controller.dart';
import 'package:qparkir/features/belongings/presentation/belonging_photos_section.dart';

class _StubBelongingRepository implements BelongingRepository {
  _StubBelongingRepository({List<BelongingPhoto>? initial})
    : items = List<BelongingPhoto>.from(initial ?? const <BelongingPhoto>[]);

  final List<BelongingPhoto> items;

  @override
  Future<List<BelongingPhoto>> getPhotos(String vehicleId) async {
    return List<BelongingPhoto>.of(items);
  }

  @override
  Future<BelongingPhoto> uploadPhoto({
    required String vehicleId,
    required Uint8List bytes,
    String extension = 'jpg',
  }) async {
    final photo = BelongingPhoto(
      id: 'photo-${items.length + 1}',
      vehicleId: vehicleId,
      storagePath: '$vehicleId/${items.length + 1}.$extension',
      createdAt: DateTime.utc(2026, 12, 25),
      signedUrl: null,
    );
    items.add(photo);
    return photo;
  }

  @override
  Future<void> deletePhoto(BelongingPhoto photo) async {
    items.removeWhere((item) => item.id == photo.id);
  }
}

class _StubPicker implements BelongingImagePicker {
  _StubPicker(this.bytes);

  final Uint8List? bytes;

  @override
  Future<Uint8List?> pickImage(BelongingImageSource source) async => bytes;
}

class _PassThroughCompressor implements BelongingImageCompressor {
  @override
  Future<Uint8List> compress(Uint8List bytes, {required int maxBytes}) async =>
      bytes;
}

BelongingPhoto _photo(String id) => BelongingPhoto(
  id: id,
  vehicleId: 'veh-1',
  storagePath: 'veh-1/$id.jpg',
  createdAt: DateTime.utc(2026, 12, 25),
  signedUrl: null,
);

Widget _wrapSection({
  required BelongingRepository repository,
  required BelongingImagePicker picker,
}) {
  return ProviderScope(
    overrides: [
      belongingRepositoryProvider.overrideWithValue(repository),
      belongingImagePickerProvider.overrideWithValue(picker),
      belongingImageCompressorProvider.overrideWithValue(
        _PassThroughCompressor(),
      ),
    ],
    child: const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: BelongingPhotosSection(vehicleId: 'veh-1'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('menampilkan state kosong opsional dan counter 0 / 5', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapSection(
        repository: _StubBelongingRepository(),
        picker: _StubPicker(null),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.belongingEmptyMessage), findsOneWidget);
    expect(
      find.text('0 / 5${AppStrings.belongingCountSuffix}'),
      findsOneWidget,
    );
  });

  testWidgets('mengunggah foto dari galeri memperbarui counter dan grid', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapSection(
        repository: _StubBelongingRepository(),
        picker: _StubPicker(Uint8List.fromList(<int>[1, 2, 3])),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('belonging_gallery_button')));
    await tester.pumpAndSettle();

    expect(
      find.text('1 / 5${AppStrings.belongingCountSuffix}'),
      findsOneWidget,
    );
    expect(find.text(AppStrings.belongingUploadSuccess), findsOneWidget);
  });

  testWidgets('menonaktifkan tombol tambah saat sudah 5 foto', (tester) async {
    final fullPhotos = List<BelongingPhoto>.generate(
      5,
      (index) => _photo('p-${index + 1}'),
    );

    await tester.pumpWidget(
      _wrapSection(
        repository: _StubBelongingRepository(initial: fullPhotos),
        picker: _StubPicker(Uint8List.fromList(<int>[1, 2, 3])),
      ),
    );
    await tester.pumpAndSettle();

    final galleryButton = tester.widget<FilledButton>(
      find.byKey(const Key('belonging_gallery_button')),
    );
    final cameraButton = tester.widget<OutlinedButton>(
      find.byKey(const Key('belonging_camera_button')),
    );

    expect(galleryButton.onPressed, isNull);
    expect(cameraButton.onPressed, isNull);
    expect(find.text(AppStrings.belongingMaxReachedNote), findsOneWidget);
  });

  testWidgets('menghapus foto setelah konfirmasi', (tester) async {
    await tester.pumpWidget(
      _wrapSection(
        repository: _StubBelongingRepository(
          initial: <BelongingPhoto>[_photo('p-1')],
        ),
        picker: _StubPicker(null),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('belonging_delete_p-1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('belonging_delete_confirm_button')));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.belongingEmptyMessage), findsOneWidget);
    expect(find.text(AppStrings.belongingDeleteSuccess), findsOneWidget);
  });
}
