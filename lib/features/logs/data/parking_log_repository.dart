import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_service.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../../core/utils/validators.dart';

/// Model baris tabel `public.parking_logs`.
class ParkingLogRecord {
  const ParkingLogRecord({
    required this.id,
    required this.vehicleId,
    required this.plateNumber,
    required this.type,
    required this.officerId,
    required this.createdAt,
    this.feeIdr = 0,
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
      feeIdr: (json['fee_idr'] as num?)?.toInt() ?? 0,
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String vehicleId;
  final String plateNumber;
  final String type;
  final String? officerId;
  final DateTime createdAt;
  final int feeIdr;
  final String? notes;
}

/// Ringkasan pendapatan parkir khusus Admin dari RPC `admin_revenue_summary`.
class AdminRevenueSummaryRecord {
  const AdminRevenueSummaryRecord({
    required this.flatFeeIdr,
    required this.todayCount,
    required this.todayRevenueIdr,
    required this.weekCount,
    required this.weekRevenueIdr,
    required this.monthCount,
    required this.monthRevenueIdr,
  });

  factory AdminRevenueSummaryRecord.fromJson(Map<String, dynamic> json) {
    return AdminRevenueSummaryRecord(
      flatFeeIdr: (json['flat_fee_idr'] as num?)?.toInt() ?? 2000,
      todayCount: (json['today_count'] as num?)?.toInt() ?? 0,
      todayRevenueIdr: (json['today_revenue_idr'] as num?)?.toInt() ?? 0,
      weekCount: (json['week_count'] as num?)?.toInt() ?? 0,
      weekRevenueIdr: (json['week_revenue_idr'] as num?)?.toInt() ?? 0,
      monthCount: (json['month_count'] as num?)?.toInt() ?? 0,
      monthRevenueIdr: (json['month_revenue_idr'] as num?)?.toInt() ?? 0,
    );
  }

  static const AdminRevenueSummaryRecord empty = AdminRevenueSummaryRecord(
    flatFeeIdr: 2000,
    todayCount: 0,
    todayRevenueIdr: 0,
    weekCount: 0,
    weekRevenueIdr: 0,
    monthCount: 0,
    monthRevenueIdr: 0,
  );

  final int flatFeeIdr;
  final int todayCount;
  final int todayRevenueIdr;
  final int weekCount;
  final int weekRevenueIdr;
  final int monthCount;
  final int monthRevenueIdr;
}

/// Baris detail pendapatan khusus Admin dari RPC `admin_revenue_records`.
class AdminRevenueRowRecord {
  const AdminRevenueRowRecord({
    required this.logId,
    required this.exitedAt,
    required this.plateNumber,
    required this.stnkName,
    required this.officerName,
    required this.feeIdr,
  });

  factory AdminRevenueRowRecord.fromJson(Map<String, dynamic> json) {
    return AdminRevenueRowRecord(
      logId: json['log_id'] as String,
      exitedAt: DateTime.parse(json['exited_at'] as String),
      plateNumber: json['plate_number'] as String,
      stnkName: (json['stnk_name'] as String?) ?? '-',
      officerName: (json['officer_name'] as String?) ?? '-',
      feeIdr: (json['fee_idr'] as num?)?.toInt() ?? 0,
    );
  }

  final String logId;
  final DateTime exitedAt;
  final String plateNumber;
  final String stnkName;
  final String officerName;
  final int feeIdr;
}

/// Repository untuk `public.parking_logs` dan RPC atomik scan & pendapatan admin.
class ParkingLogRepository {
  ParkingLogRepository(this._client);

  final SupabaseClient _client;

  Map<String, dynamic> _asMap(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return const <String, dynamic>{};
  }

  /// Panggil RPC `public.scan_vehicle(p_qr_token text)` secara atomik.
  Future<Map<String, dynamic>> scanVehicle({
    required String qrToken,
  }) async {
    try {
      final result = await _client.rpc<dynamic>(
        'scan_vehicle',
        params: <String, dynamic>{
          'p_qr_token': qrToken.trim(),
        },
      );
      return _asMap(result);
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  /// Cadangan scan manual web/petugas memakai `public.scan_by_plate(p_plate text)`.
  Future<Map<String, dynamic>> scanByPlate({
    required String plateNumber,
  }) async {
    try {
      final result = await _client.rpc<dynamic>(
        'scan_by_plate',
        params: <String, dynamic>{
          'p_plate': PlateUtils.normalize(plateNumber),
        },
      );
      return _asMap(result);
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

  /// Ringkasan pendapatan flat Rp 2.000 khusus role `admin`.
  Future<AdminRevenueSummaryRecord> fetchAdminRevenueSummary() async {
    try {
      final raw = await _client.rpc<dynamic>('admin_revenue_summary');
      return AdminRevenueSummaryRecord.fromJson(_asMap(raw));
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  /// Daftar transaksi selesai parkir (`type = 'out'`) khusus role `admin`.
  Future<List<AdminRevenueRowRecord>> fetchAdminRevenueRecords({
    int days = 1,
    int limit = 200,
  }) async {
    try {
      final raw = await _client.rpc<dynamic>(
        'admin_revenue_records',
        params: <String, dynamic>{
          'p_days': days,
          'p_limit': limit,
        },
      );
      if (raw is List) {
        return raw.map((item) => AdminRevenueRowRecord.fromJson(_asMap(item))).toList();
      }
      return const <AdminRevenueRowRecord>[];
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }
}

final parkingLogRepositoryProvider = Provider<ParkingLogRepository>((ref) {
  return ParkingLogRepository(SupabaseService.supabaseClient);
});
