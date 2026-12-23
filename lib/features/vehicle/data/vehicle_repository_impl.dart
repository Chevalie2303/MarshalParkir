import '../domain/vehicle.dart';
import '../domain/vehicle_registration_input.dart';
import '../domain/vehicle_repository.dart';
import 'vehicle_error_mapper.dart';
import 'vehicle_supabase_data_source.dart';

/// Implementasi [VehicleRepository] berbasis Supabase.
class VehicleRepositoryImpl implements VehicleRepository {
  const VehicleRepositoryImpl(this._dataSource);

  final VehicleSupabaseDataSource _dataSource;

  @override
  Future<Vehicle> registerVehicle(VehicleRegistrationInput input) async {
    try {
      final row = await _dataSource.insertVehicle(input);
      return Vehicle.fromJson(row);
    } catch (error) {
      throw VehicleErrorMapper.map(error);
    }
  }
}
