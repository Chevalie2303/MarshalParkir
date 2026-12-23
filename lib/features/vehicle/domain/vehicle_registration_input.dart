import 'package:flutter/foundation.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/validators.dart';

/// Input immutable pendaftaran kendaraan baru.
@immutable
class VehicleRegistrationInput {
  const VehicleRegistrationInput({
    required this.plateNumber,
    required this.stnkName,
    required this.chassisNumber,
  });

  final String plateNumber;
  final String stnkName;
  final String chassisNumber;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VehicleRegistrationInput &&
        other.plateNumber == plateNumber &&
        other.stnkName == stnkName &&
        other.chassisNumber == chassisNumber;
  }

  @override
  int get hashCode => Object.hash(plateNumber, stnkName, chassisNumber);

  /// Sengaja tidak menyertakan data pribadi (nama STNK / nomor rangka).
  @override
  String toString() => 'VehicleRegistrationInput(plateNumber: $plateNumber)';
}

/// Normalisasi dan validasi untuk form & use case registrasi kendaraan.
///
/// Memakai ulang [PlateUtils] dan [ChassisUtils] dari `core/utils/validators.dart`
/// agar aturan normalisasi konsisten di seluruh aplikasi.
class VehicleRegistrationValidator {
  const VehicleRegistrationValidator._();

  static const int minStnkNameLength = 3;

  static String normalizePlate(String raw) => PlateUtils.normalize(raw);

  static String normalizeChassis(String raw) => ChassisUtils.normalize(raw);

  static String normalizeStnkName(String raw) {
    return raw.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  static VehicleRegistrationInput normalizeInput(
    VehicleRegistrationInput input,
  ) {
    return VehicleRegistrationInput(
      plateNumber: normalizePlate(input.plateNumber),
      stnkName: normalizeStnkName(input.stnkName),
      chassisNumber: normalizeChassis(input.chassisNumber),
    );
  }

  static String? validatePlate(String? raw) {
    final normalized = normalizePlate(raw ?? '');
    if (normalized.isEmpty) return AppStrings.vehicleErrPlateRequired;
    if (!PlateUtils.isValid(normalized)) {
      return AppStrings.vehicleErrPlateInvalid;
    }
    return null;
  }

  static String? validateStnkName(String? raw) {
    final normalized = normalizeStnkName(raw ?? '');
    if (normalized.isEmpty) return AppStrings.vehicleErrStnkRequired;
    if (normalized.length < minStnkNameLength) {
      return AppStrings.vehicleErrStnkTooShort;
    }
    return null;
  }

  static String? validateChassis(String? raw) {
    final normalized = normalizeChassis(raw ?? '');
    if (normalized.isEmpty) return AppStrings.vehicleErrChassisRequired;
    if (!ChassisUtils.isValid(normalized)) {
      return AppStrings.vehicleErrChassisInvalid;
    }
    return null;
  }

  static String? validateInput(VehicleRegistrationInput input) {
    return validatePlate(input.plateNumber) ??
        validateStnkName(input.stnkName) ??
        validateChassis(input.chassisNumber);
  }
}
