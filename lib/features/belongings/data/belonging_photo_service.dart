import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../vehicles/data/vehicle_repository.dart';

/// Foto barang bawaan yang sudah dipilih dan dikompres di sisi perangkat.
class PickedBelongingPhoto {
  const PickedBelongingPhoto({
    required this.id,
    required this.label,
    required this.bytes,
    required this.extension,
  });

  final String id;
  final String label;
  final Uint8List bytes;
  final String extension;

  String get sizeLabel {
    final kb = (bytes.length / 1024).round();
    return kb < 1024 ? '$kb KB' : '${(kb / 1024).toStringAsFixed(1)} MB';
  }
}

/// Layanan pemilihan, kompresi, dan unggah foto barang bawaan opsional (maks. 5).
class BelongingPhotoService {
  BelongingPhotoService(this._vehicleRepository, {ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final VehicleRepository _vehicleRepository;
  final ImagePicker _picker;

  Future<PickedBelongingPhoto?> pickAndCompress({
    ImageSource source = ImageSource.gallery,
  }) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (file == null) return null;

    final rawBytes = await file.readAsBytes();
    final compressed = await _compressBytes(rawBytes);
    final ext = file.name.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
    final label = file.name.isNotEmpty
        ? file.name
        : 'Barang ${DateTime.now().millisecondsSinceEpoch}';

    return PickedBelongingPhoto(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      label: label,
      bytes: compressed,
      extension: compressed == rawBytes ? ext : 'jpg',
    );
  }

  Future<Uint8List> _compressBytes(Uint8List rawBytes) async {
    try {
      final result = await FlutterImageCompress.compressWithList(
        rawBytes,
        minWidth: 1280,
        minHeight: 1280,
        quality: 75,
        format: CompressFormat.jpeg,
      );
      if (result.isNotEmpty && result.length < rawBytes.length) {
        return result;
      }
      return rawBytes;
    } catch (_) {
      // Fallback aman bila platform (mis. web/Linux desktop/test) tidak menyediakan codec native.
      return rawBytes;
    }
  }

  Future<List<BelongingPhotoRecord>> uploadSelectedPhotos({
    required String vehicleId,
    required List<PickedBelongingPhoto> photos,
  }) async {
    final uploaded = <BelongingPhotoRecord>[];
    for (final photo in photos) {
      final record = await _vehicleRepository.uploadBelongingPhoto(
        vehicleId: vehicleId,
        bytes: photo.bytes,
        extension: photo.extension,
      );
      uploaded.add(record);
    }
    return uploaded;
  }
}

final belongingPhotoServiceProvider = Provider<BelongingPhotoService>((ref) {
  return BelongingPhotoService(ref.watch(vehicleRepositoryProvider));
});
