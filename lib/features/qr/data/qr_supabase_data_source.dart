import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import 'qr_error_mapper.dart';

/// Data source Supabase untuk membaca dan mengelola QR kendaraan.
class QrSupabaseDataSource {
  const QrSupabaseDataSource(this._client);

  static const String tableName = 'vehicles';
  static const String regenerateRpc = 'regenerate_qr_token';
  static const String _columns =
      'id, plate_number, stnk_name, qr_token, qr_active, inside_now, updated_at';

  final SupabaseClient _client;

  void _requireAuthenticated() {
    if (_client.auth.currentUser == null) {
      throw const UnauthorizedFailure();
    }
  }

  Future<Map<String, dynamic>> fetchVehicleQr(String vehicleId) async {
    _requireAuthenticated();

    try {
      return await _client
          .from(tableName)
          .select(_columns)
          .eq('id', vehicleId)
          .single();
    } catch (error) {
      throw QrErrorMapper.map(error);
    }
  }

  Future<Map<String, dynamic>> updateQrActive({
    required String vehicleId,
    required bool active,
  }) async {
    _requireAuthenticated();

    try {
      return await _client
          .from(tableName)
          .update(<String, Object?>{'qr_active': active})
          .eq('id', vehicleId)
          .select(_columns)
          .single();
    } catch (error) {
      throw QrErrorMapper.map(error);
    }
  }

  Future<String> regenerateQrToken(String vehicleId) async {
    _requireAuthenticated();

    try {
      final result = await _client.rpc<Object?>(
        regenerateRpc,
        params: <String, Object?>{'p_vehicle_id': vehicleId},
      );
      if (result is! String) {
        throw const UnknownFailure();
      }
      return result;
    } catch (error) {
      throw QrErrorMapper.map(error);
    }
  }
}
