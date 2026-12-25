import 'package:flutter/foundation.dart';

/// Entity immutable foto barang bawaan (`public.belonging_photos`).
@immutable
class BelongingPhoto {
  const BelongingPhoto({
    required this.id,
    required this.vehicleId,
    required this.storagePath,
    required this.createdAt,
    this.signedUrl,
  });

  factory BelongingPhoto.fromJson(
    Map<String, dynamic> json, {
    String? signedUrl,
  }) {
    return BelongingPhoto(
      id: json['id'] as String,
      vehicleId: json['vehicle_id'] as String,
      storagePath: json['storage_path'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      signedUrl: signedUrl,
    );
  }

  final String id;
  final String vehicleId;
  final String storagePath;
  final DateTime createdAt;

  /// Signed URL sementara dari bucket privat `belongings`.
  final String? signedUrl;

  BelongingPhoto copyWith({
    String? id,
    String? vehicleId,
    String? storagePath,
    DateTime? createdAt,
    String? signedUrl,
  }) {
    return BelongingPhoto(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      storagePath: storagePath ?? this.storagePath,
      createdAt: createdAt ?? this.createdAt,
      signedUrl: signedUrl ?? this.signedUrl,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BelongingPhoto &&
        other.id == id &&
        other.vehicleId == vehicleId &&
        other.storagePath == storagePath &&
        other.createdAt == createdAt &&
        other.signedUrl == signedUrl;
  }

  @override
  int get hashCode =>
      Object.hash(id, vehicleId, storagePath, createdAt, signedUrl);

  @override
  String toString() => 'BelongingPhoto(id: $id, vehicleId: $vehicleId)';
}
