import 'package:flutter/foundation.dart';

/// Entity immutable kendaraan terdaftar (`public.vehicles`).
@immutable
class Vehicle {
  const Vehicle({
    required this.id,
    required this.ownerId,
    required this.plateNumber,
    required this.stnkName,
    required this.chassisNumber,
    required this.qrToken,
    this.qrActive = true,
    this.insideNow = false,
    required this.createdAt,
    this.updatedAt,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    final updatedAtRaw = json['updated_at'];
    return Vehicle(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      plateNumber: json['plate_number'] as String,
      stnkName: json['stnk_name'] as String,
      chassisNumber: json['chassis_number'] as String,
      qrToken: json['qr_token'] as String,
      qrActive: (json['qr_active'] as bool?) ?? true,
      insideNow: (json['inside_now'] as bool?) ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: updatedAtRaw == null
          ? null
          : DateTime.parse(updatedAtRaw as String),
    );
  }

  final String id;
  final String ownerId;
  final String plateNumber;
  final String stnkName;
  final String chassisNumber;
  final String qrToken;
  final bool qrActive;
  final bool insideNow;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Vehicle copyWith({
    String? id,
    String? ownerId,
    String? plateNumber,
    String? stnkName,
    String? chassisNumber,
    String? qrToken,
    bool? qrActive,
    bool? insideNow,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      plateNumber: plateNumber ?? this.plateNumber,
      stnkName: stnkName ?? this.stnkName,
      chassisNumber: chassisNumber ?? this.chassisNumber,
      qrToken: qrToken ?? this.qrToken,
      qrActive: qrActive ?? this.qrActive,
      insideNow: insideNow ?? this.insideNow,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Vehicle &&
        other.id == id &&
        other.ownerId == ownerId &&
        other.plateNumber == plateNumber &&
        other.stnkName == stnkName &&
        other.chassisNumber == chassisNumber &&
        other.qrToken == qrToken &&
        other.qrActive == qrActive &&
        other.insideNow == insideNow &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    plateNumber,
    stnkName,
    chassisNumber,
    qrToken,
    qrActive,
    insideNow,
    createdAt,
    updatedAt,
  );

  /// Sengaja tidak menyertakan `stnkName` atau `chassisNumber` agar data
  /// pribadi tidak tercetak ke log (`AGENT.md` bagian Keamanan).
  @override
  String toString() => 'Vehicle(id: $id, plateNumber: $plateNumber)';
}
