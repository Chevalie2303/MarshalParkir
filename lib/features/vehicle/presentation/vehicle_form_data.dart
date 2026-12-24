import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/validators.dart';

/// Data draft satu foto barang bawaan sebelum diunggah ke penyimpanan privat.
@immutable
class BelongingPhotoDraft {
  const BelongingPhotoDraft({
    required this.id,
    required this.label,
    this.sizeLabel,
    this.localPath,
  });

  final String id;
  final String label;
  final String? sizeLabel;
  final String? localPath;
}

/// Data form pendaftaran motor yang telah dinormalisasi.
@immutable
class VehicleRegistrationFormData {
  const VehicleRegistrationFormData({
    required this.plateNumber,
    required this.stnkName,
    required this.chassisNumber,
    this.photos = const <BelongingPhotoDraft>[],
  });

  final String plateNumber;
  final String stnkName;
  final String chassisNumber;
  final List<BelongingPhotoDraft> photos;
}

/// Validator sisi UI untuk pendaftaran kendaraan.
class VehicleValidators {
  const VehicleValidators._();

  static const int maxPhotos = 5;

  static String? validatePlate(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return AppStrings.vehicleErrPlateRequired;
    if (!PlateUtils.isValid(value)) return AppStrings.vehicleErrPlateInvalid;
    return null;
  }

  static String? validateStnkName(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return AppStrings.vehicleErrStnkRequired;
    if (value.length < 3) return AppStrings.vehicleErrStnkTooShort;
    return null;
  }

  static String? validateChassis(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return AppStrings.vehicleErrChassisRequired;
    if (!ChassisUtils.isValid(value)) {
      return AppStrings.vehicleErrChassisInvalid;
    }
    return null;
  }
}
