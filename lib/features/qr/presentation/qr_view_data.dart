import 'package:material_ui/material_ui.dart';

/// Sumber pemilihan foto barang bawaan di layar Detail Motor.
enum BelongingPhotoPickSource { gallery, camera }

/// Item tampilan satu foto barang bawaan dari bucket privat (`signedUrl`).
@immutable
class BelongingPhotoViewItem {
  const BelongingPhotoViewItem({
    required this.id,
    required this.storagePath,
    this.signedUrl,
  });

  final String id;
  final String storagePath;
  final String? signedUrl;
}

/// Data tampilan untuk layar Kartu Akses QR dan detail kendaraan.
@immutable
class VehicleQrViewData {
  const VehicleQrViewData({
    required this.vehicleId,
    required this.plateNumber,
    required this.stnkName,
    required this.chassisNumber,
    required this.qrToken,
    this.qrActive = true,
    this.insideNow = false,
    this.vehicleSubtitle,
    this.registeredSinceLabel,
    this.belongingLabels = const <String>[],
    this.belongingPhotos = const <BelongingPhotoViewItem>[],
  });

  final String vehicleId;
  final String plateNumber;
  final String stnkName;
  final String chassisNumber;
  final String qrToken;
  final bool qrActive;
  final bool insideNow;
  final String? vehicleSubtitle;
  final String? registeredSinceLabel;
  final List<String> belongingLabels;
  final List<BelongingPhotoViewItem> belongingPhotos;
}
