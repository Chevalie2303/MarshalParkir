import '../domain/qr_repository.dart';
import '../domain/qr_token.dart';
import 'qr_error_mapper.dart';
import 'qr_supabase_data_source.dart';

/// Implementasi [QrRepository] berbasis Supabase.
class QrRepositoryImpl implements QrRepository {
  const QrRepositoryImpl(this._dataSource);

  final QrSupabaseDataSource _dataSource;

  @override
  Future<VehicleQrInfo> getVehicleQr(String vehicleId) async {
    try {
      final row = await _dataSource.fetchVehicleQr(vehicleId);
      return VehicleQrInfo.fromJson(row);
    } catch (error) {
      throw QrErrorMapper.map(error);
    }
  }

  @override
  Future<VehicleQrInfo> setQrActive({
    required String vehicleId,
    required bool active,
  }) async {
    try {
      final row = await _dataSource.updateQrActive(
        vehicleId: vehicleId,
        active: active,
      );
      return VehicleQrInfo.fromJson(row);
    } catch (error) {
      throw QrErrorMapper.map(error);
    }
  }

  @override
  Future<String> regenerateQrToken(String vehicleId) async {
    try {
      return await _dataSource.regenerateQrToken(vehicleId);
    } catch (error) {
      throw QrErrorMapper.map(error);
    }
  }
}
