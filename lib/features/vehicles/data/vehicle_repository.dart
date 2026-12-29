import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_service.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/supabase_error_mapper.dart';

/// Model baris tabel `public.vehicles`.
class VehicleRecord {
  const VehicleRecord({
    required this.id,
    required this.ownerId,
    required this.plateNumber,
    required this.stnkName,
    required this.chassisNumber,
    required this.qrToken,
    required this.qrActive,
    required this.insideNow,
    required this.createdAt,
  });

  factory VehicleRecord.fromJson(Map<String, dynamic> json) {
    return VehicleRecord(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      plateNumber: json['plate_number'] as String,
      stnkName: json['stnk_name'] as String,
      chassisNumber: json['chassis_number'] as String,
      qrToken: json['qr_token'] as String,
      qrActive: (json['qr_active'] as bool?) ?? true,
      insideNow: (json['inside_now'] as bool?) ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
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
}

/// Model baris tabel `public.belonging_photos`.
class BelongingPhotoRecord {
  const BelongingPhotoRecord({
    required this.id,
    required this.vehicleId,
    required this.storagePath,
    required this.createdAt,
    this.signedUrl,
  });

  factory BelongingPhotoRecord.fromJson(
    Map<String, dynamic> json, {
    String? signedUrl,
  }) {
    return BelongingPhotoRecord(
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
  final String? signedUrl;
}

/// Repository untuk tabel `vehicles`, `belonging_photos`, dan bucket privat `belongings`.
class VehicleRepository {
  VehicleRepository(this._client);

  static const String belongingsBucket = 'belongings';

  final SupabaseClient _client;

  static String normalizePlate(String raw) {
    return raw.toUpperCase().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String normalizeChassis(String raw) {
    return raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  }

  Future<List<VehicleRecord>> fetchMyVehicles() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const UnauthorizedFailure();
    try {
      final rows = await _client
          .from('vehicles')
          .select()
          .eq('owner_id', uid)
          .order('created_at', ascending: false);
      return rows.map(VehicleRecord.fromJson).toList();
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<List<VehicleRecord>> fetchAllVehicles() async {
    try {
      final rows = await _client
          .from('vehicles')
          .select()
          .order('created_at', ascending: false);
      return rows.map(VehicleRecord.fromJson).toList();
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<VehicleRecord?> fetchVehicleById(String vehicleId) async {
    try {
      final row = await _client
          .from('vehicles')
          .select()
          .eq('id', vehicleId)
          .maybeSingle();
      if (row == null) return null;
      return VehicleRecord.fromJson(row);
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<VehicleRecord> registerVehicle({
    required String plateNumber,
    required String stnkName,
    required String chassisNumber,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const UnauthorizedFailure();

    try {
      final row = await _client
          .from('vehicles')
          .insert(<String, dynamic>{
            'owner_id': uid,
            'plate_number': normalizePlate(plateNumber),
            'stnk_name': stnkName.trim(),
            'chassis_number': normalizeChassis(chassisNumber),
          })
          .select()
          .single();
      return VehicleRecord.fromJson(row);
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<VehicleRecord> updateVehicle({
    required String vehicleId,
    required String plateNumber,
    required String stnkName,
    required String chassisNumber,
  }) async {
    try {
      final row = await _client
          .from('vehicles')
          .update(<String, dynamic>{
            'plate_number': normalizePlate(plateNumber),
            'stnk_name': stnkName.trim(),
            'chassis_number': normalizeChassis(chassisNumber),
          })
          .eq('id', vehicleId)
          .select()
          .single();
      return VehicleRecord.fromJson(row);
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<void> deleteVehicle(String vehicleId) async {
    try {
      try {
        final photoRows = await _client
            .from('belonging_photos')
            .select('storage_path')
            .eq('vehicle_id', vehicleId);
        final paths = photoRows
            .map((row) => row['storage_path'])
            .whereType<String>()
            .where((path) => path.isNotEmpty)
            .toList();
        if (paths.isNotEmpty) {
          await _client.storage.from(belongingsBucket).remove(paths);
        }
      } catch (_) {
        // Pembersihan objek storage bersifat best-effort agar penghapusan motor tetap berjalan.
      }

      await _client.from('vehicles').delete().eq('id', vehicleId);
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<VehicleRecord> setQrActive({
    required String vehicleId,
    required bool active,
  }) async {
    try {
      final row = await _client
          .from('vehicles')
          .update(<String, dynamic>{'qr_active': active})
          .eq('id', vehicleId)
          .select()
          .single();
      return VehicleRecord.fromJson(row);
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  /// Panggil RPC `public.regenerate_qr_token(p_vehicle_id uuid)`.
  Future<String> regenerateQrToken(String vehicleId) async {
    try {
      final result = await _client.rpc<dynamic>(
        'regenerate_qr_token',
        params: <String, dynamic>{'p_vehicle_id': vehicleId},
      );
      if (result is String && result.isNotEmpty) return result;
      throw const UnknownFailure('Token QR baru gagal diterbitkan.');
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<BelongingPhotoRecord> uploadBelongingPhoto({
    required String vehicleId,
    required Uint8List bytes,
    String extension = 'jpg',
  }) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$extension';
    final path = '$vehicleId/$fileName';
    final contentType = extension.toLowerCase() == 'png'
        ? 'image/png'
        : 'image/jpeg';

    try {
      await _client.storage.from(belongingsBucket).uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: contentType, upsert: false),
          );

      final row = await _client
          .from('belonging_photos')
          .insert(<String, dynamic>{
            'vehicle_id': vehicleId,
            'storage_path': path,
          })
          .select()
          .single();

      final signedUrl = await createSignedPhotoUrl(path);
      return BelongingPhotoRecord.fromJson(row, signedUrl: signedUrl);
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<List<BelongingPhotoRecord>> fetchBelongingPhotos(
    String vehicleId,
  ) async {
    try {
      final rows = await _client
          .from('belonging_photos')
          .select()
          .eq('vehicle_id', vehicleId)
          .order('created_at', ascending: true);

      final results = <BelongingPhotoRecord>[];
      for (final row in rows) {
        final path = row['storage_path'] as String;
        final url = await createSignedPhotoUrl(path);
        results.add(BelongingPhotoRecord.fromJson(row, signedUrl: url));
      }
      return results;
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  /// Ambil seluruh foto barang bawaan yang dikelompokkan per `vehicle_id`
  /// (khusus `officer`/`admin` sesuai RLS). Signed URL bersifat best-effort.
  Future<Map<String, List<BelongingPhotoRecord>>>
      fetchAllBelongingPhotosGrouped() async {
    try {
      final rows = await _client
          .from('belonging_photos')
          .select()
          .order('created_at', ascending: true);

      final grouped = <String, List<BelongingPhotoRecord>>{};
      for (final row in rows) {
        final path = row['storage_path'] as String;
        String? url;
        try {
          url = await createSignedPhotoUrl(path);
        } catch (_) {
          url = null;
        }
        final record = BelongingPhotoRecord.fromJson(row, signedUrl: url);
        grouped
            .putIfAbsent(record.vehicleId, () => <BelongingPhotoRecord>[])
            .add(record);
      }
      return grouped;
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<String> createSignedPhotoUrl(
    String storagePath, {
    int expiresInSeconds = 300,
  }) async {
    try {
      return await _client.storage
          .from(belongingsBucket)
          .createSignedUrl(storagePath, expiresInSeconds);
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<void> deleteBelongingPhoto({
    required String photoId,
    required String storagePath,
  }) async {
    try {
      await _client.storage.from(belongingsBucket).remove(<String>[storagePath]);
      await _client.from('belonging_photos').delete().eq('id', photoId);
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }
}

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  return VehicleRepository(SupabaseService.supabaseClient);
});
