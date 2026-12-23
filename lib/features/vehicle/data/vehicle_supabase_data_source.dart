import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/vehicle_registration_input.dart';
import 'vehicle_error_mapper.dart';

/// Data source Supabase untuk tabel `public.vehicles`.
class VehicleSupabaseDataSource {
  const VehicleSupabaseDataSource(this._client);

  static const String tableName = 'vehicles';

  final SupabaseClient _client;

  String _requireOwnerId() {
    final ownerId = _client.auth.currentUser?.id;
    if (ownerId == null) {
      throw const UnauthorizedFailure();
    }
    return ownerId;
  }

  Future<Map<String, dynamic>> insertVehicle(
    VehicleRegistrationInput input,
  ) async {
    final ownerId = _requireOwnerId();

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

  Future<List<Map<String, dynamic>>> fetchMyVehicles() async {
    final ownerId = _requireOwnerId();

    try {
      return await _client
          .from(tableName)
          .select()
          .eq('owner_id', ownerId)
          .order('created_at', ascending: false);
    } catch (error) {
      throw VehicleErrorMapper.map(error);
    }
  }

  Future<Map<String, dynamic>> updateVehicle({
    required String id,
    required VehicleRegistrationInput input,
  }) async {
    final ownerId = _requireOwnerId();

    try {
      return await _client
          .from(tableName)
          .update(<String, Object?>{
            'plate_number': input.plateNumber,
            'stnk_name': input.stnkName,
            'chassis_number': input.chassisNumber,
          })
          .eq('id', id)
          .eq('owner_id', ownerId)
          .select()
          .single();
    } catch (error) {
      throw VehicleErrorMapper.map(error);
    }
  }

  Future<void> deleteVehicle(String id) async {
    final ownerId = _requireOwnerId();

    try {
      await _client
          .from(tableName)
          .delete()
          .eq('id', id)
          .eq('owner_id', ownerId);
    } catch (error) {
      throw VehicleErrorMapper.map(error);
    }
  }
}
