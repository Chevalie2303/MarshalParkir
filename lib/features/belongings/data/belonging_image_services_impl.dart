import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import '../domain/belonging_image_service.dart';

/// Implementasi [BelongingImagePicker] menggunakan plugin `image_picker`.
class ImagePickerBelongingService implements BelongingImagePicker {
  ImagePickerBelongingService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pickImage(BelongingImageSource source) async {
    try {
      final imageSource = source == BelongingImageSource.camera
          ? ImageSource.camera
          : ImageSource.gallery;

      final file = await _picker.pickImage(
        source: imageSource,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (file == null) return null;

      return await file.readAsBytes();
    } catch (_) {
      throw const ValidationFailure(AppStrings.belongingErrPickFailed);
    }
  }
}

/// Implementasi [BelongingImageCompressor] menggunakan `flutter_image_compress`.
///
/// Melakukan kompresi bertahap agar ukuran file idealnya <= [maxBytes] (±1 MB)
/// sebelum diunggah ke bucket privat Supabase.
class FlutterImageCompressService implements BelongingImageCompressor {
  const FlutterImageCompressService();

  @override
  Future<Uint8List> compress(Uint8List bytes, {required int maxBytes}) async {
    if (bytes.length <= maxBytes) return bytes;

    try {
      final firstPass = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: 1280,
        minHeight: 1280,
        quality: 80,
        format: CompressFormat.jpeg,
      );
      if (firstPass.length <= maxBytes) return firstPass;

      final secondPass = await FlutterImageCompress.compressWithList(
        firstPass,
        minWidth: 1024,
        minHeight: 1024,
        quality: 60,
        format: CompressFormat.jpeg,
      );
      return secondPass;
    } catch (_) {
      // Bila platform tidak mendukung kompresi, kembalikan byte asli agar
      // validator batas ukuran 2 MB tetap menjaga upload tetap aman.
      return bytes;
    }
  }
}
