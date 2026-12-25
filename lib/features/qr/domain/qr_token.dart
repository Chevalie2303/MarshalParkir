import 'dart:math';

import 'package:flutter/foundation.dart';

/// Entity ringkas untuk menampilkan QR akses satu kendaraan.
@immutable
class VehicleQrInfo {
  const VehicleQrInfo({
    required this.vehicleId,
    required this.plateNumber,
    required this.stnkName,
    required this.qrToken,
    this.qrActive = true,
    this.insideNow = false,
    this.updatedAt,
  });

  factory VehicleQrInfo.fromJson(Map<String, dynamic> json) {
    final updatedAtRaw = json['updated_at'];
    return VehicleQrInfo(
      vehicleId: json['id'] as String,
      plateNumber: json['plate_number'] as String,
      stnkName: json['stnk_name'] as String,
      qrToken: json['qr_token'] as String,
      qrActive: (json['qr_active'] as bool?) ?? true,
      insideNow: (json['inside_now'] as bool?) ?? false,
      updatedAt: updatedAtRaw == null
          ? null
          : DateTime.parse(updatedAtRaw as String),
    );
  }

  final String vehicleId;
  final String plateNumber;
  final String stnkName;
  final String qrToken;
  final bool qrActive;
  final bool insideNow;
  final DateTime? updatedAt;

  VehicleQrInfo copyWith({
    String? vehicleId,
    String? plateNumber,
    String? stnkName,
    String? qrToken,
    bool? qrActive,
    bool? insideNow,
    DateTime? updatedAt,
  }) {
    return VehicleQrInfo(
      vehicleId: vehicleId ?? this.vehicleId,
      plateNumber: plateNumber ?? this.plateNumber,
      stnkName: stnkName ?? this.stnkName,
      qrToken: qrToken ?? this.qrToken,
      qrActive: qrActive ?? this.qrActive,
      insideNow: insideNow ?? this.insideNow,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VehicleQrInfo &&
        other.vehicleId == vehicleId &&
        other.plateNumber == plateNumber &&
        other.stnkName == stnkName &&
        other.qrToken == qrToken &&
        other.qrActive == qrActive &&
        other.insideNow == insideNow &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    vehicleId,
    plateNumber,
    stnkName,
    qrToken,
    qrActive,
    insideNow,
    updatedAt,
  );

  /// Sengaja menyembunyikan `qrToken` dan `stnkName` agar tidak bocor ke log.
  @override
  String toString() =>
      'VehicleQrInfo(vehicleId: $vehicleId, qrActive: $qrActive)';
}

/// Generator dan validator token QR acak (32 byte = 64 karakter hex).
///
/// Format cocok dengan default Postgres `encode(gen_random_bytes(32), 'hex')`.
/// Sesuai `AGENT.md`: QR hanya berisi token acak, tanpa data pribadi.
class QrTokenGenerator {
  QrTokenGenerator({Random? random}) : _random = random ?? Random.secure();

  static const int tokenByteLength = 32;
  static const int minValidHexLength = 32;

  final Random _random;

  String generate() {
    final buffer = StringBuffer();
    for (var i = 0; i < tokenByteLength; i++) {
      final byte = _random.nextInt(256);
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  static bool isValidFormat(String token) {
    final trimmed = token.trim();
    if (trimmed != token || trimmed.length < minValidHexLength) {
      return false;
    }
    return RegExp(r'^[0-9a-fA-F]+$').hasMatch(trimmed);
  }

  /// Memastikan token tidak mengandung no polisi, nama STNK, atau nomor rangka.
  static bool doesNotContainPersonalData(
    String token, {
    required String plateNumber,
    required String stnkName,
    String? chassisNumber,
  }) {
    final lowerToken = token.toLowerCase();
    final compactPlate = plateNumber.replaceAll(' ', '').toLowerCase();
    final trimmedName = stnkName.trim().toLowerCase();
    final compactChassis = (chassisNumber ?? '')
        .replaceAll(' ', '')
        .toLowerCase();

    if (compactPlate.length >= 4 && lowerToken.contains(compactPlate)) {
      return false;
    }
    if (trimmedName.length >= 4 && lowerToken.contains(trimmedName)) {
      return false;
    }
    if (compactChassis.length >= 5 && lowerToken.contains(compactChassis)) {
      return false;
    }
    return true;
  }
}
