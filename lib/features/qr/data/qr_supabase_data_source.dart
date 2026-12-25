import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import 'qr_error_mapper.dart';

/// Data source Supabase untuk membaca informasi QR kendaraan.
class QrSupabaseDataSource {
  const QrSupabaseDataSource(this._client);

  static const String tableName = 'vehicles';

  final SupabaseClient _client;

  Future<Map<String, dynamic>> fetchVehicleQr(String vehicleId) async {
    if (_client.auth.currentUser == null) {
      throw const UnauthorizedFailure();
    }

    try {
      return await _client
          .from(tableName)
          .select(
            'id, plate_number, stnk_name, qr_token, qr_active, inside_now, updated_at',
          )
          .eq('id', vehicleId)
          .single();
    } catch (error) {
      throw QrErrorMapper.map(error);
    }
  }
}
