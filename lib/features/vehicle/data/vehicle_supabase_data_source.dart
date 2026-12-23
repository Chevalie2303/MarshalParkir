import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/vehicle_registration_input.dart';
import 'vehicle_error_mapper.dart';

/// Data source Supabase untuk tabel `public.vehicles`.
class VehicleSupabaseDataSource {
  const VehicleSupabaseDataSource(this._client);

  static const String tableName = 'vehicles';

  final SupabaseClient _client;

  Future<Map<String, dynamic>> insertVehicle(
    VehicleRegistrationInput input,
  ) async {
    final ownerId = _client.auth.currentUser?.id;
    if (ownerId == null) {
      throw const UnauthorizedFailure();
    }

    try {
      return await _client
          .from(tableName)
          .insert(<String, Object?>{
            'owner_id': ownerId,
            'plate_number': input.plateNumber,
            'stnk_name': input.stnkName,
            'chassis_number': input.chassisNumber,
          })
          .select()
          .single();
    } catch (error) {
      throw VehicleErrorMapper.map(error);
    }
  }
}
