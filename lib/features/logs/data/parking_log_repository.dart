import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_service.dart';
import '../../../core/errors/supabase_error_mapper.dart';

/// Model baris tabel `public.parking_logs`.
class ParkingLogRecord {
  const ParkingLogRecord({
    required this.id,
    required this.vehicleId,
    required this.plateNumber,
    required this.type,
    required this.officerId,
    required this.createdAt,
    this.notes,
  });

  factory ParkingLogRecord.fromJson(Map<String, dynamic> json) {
    return ParkingLogRecord(
      id: json['id'] as String,
      vehicleId: json['vehicle_id'] as String,
      plateNumber: json['plate_number'] as String,
      type: json['type'] as String,
      officerId: json['officer_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String vehicleId;
  final String plateNumber;
  final String type;
  final String? officerId;
  final DateTime createdAt;
  final String? notes;
}

/// Repository untuk `public.parking_logs` dan RPC atomik `scan_vehicle`.
class ParkingLogRepository {
  ParkingLogRepository(this._client);

  final SupabaseClient _client;

  Future<Map<String, dynamic>> scanVehicle({
    required String qrToken,
    String? action,
  }) async {
    try {
      final result = await _client.rpc<Map<String, dynamic>>(
        'scan_vehicle',
        params: {
          'p_qr_token': qrToken.trim(),
          'p_action': ?action,
        },
      );
      return result;
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<List<ParkingLogRecord>> fetchLogs({int limit = 100}) async {
    try {
      final rows = await _client
          .from('parking_logs')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);
      return rows.map(ParkingLogRecord.fromJson).toList();
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }
}

final parkingLogRepositoryProvider = Provider<ParkingLogRepository>((ref) {
  return ParkingLogRepository(SupabaseService.supabaseClient);
});
