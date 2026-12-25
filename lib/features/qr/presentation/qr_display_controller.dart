import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_service.dart';
import '../data/qr_repository_impl.dart';
import '../data/qr_supabase_data_source.dart';
import '../domain/get_vehicle_qr_use_case.dart';
import '../domain/qr_repository.dart';
import '../domain/qr_token.dart';

final qrDataSourceProvider = Provider<QrSupabaseDataSource>(
  (ref) => QrSupabaseDataSource(SupabaseService.supabaseClient),
);

final qrRepositoryProvider = Provider<QrRepository>(
  (ref) => QrRepositoryImpl(ref.watch(qrDataSourceProvider)),
);

final getVehicleQrUseCaseProvider = Provider<GetVehicleQrUseCase>(
  (ref) => GetVehicleQrUseCase(ref.watch(qrRepositoryProvider)),
);

final qrDisplayControllerProvider = AsyncNotifierProvider.autoDispose
    .family<QrDisplayController, VehicleQrInfo, String>(
      QrDisplayController.new,
    );

/// Controller Riverpod untuk memuat dan menyegarkan QR satu kendaraan.
class QrDisplayController extends AsyncNotifier<VehicleQrInfo> {
  QrDisplayController(this.vehicleId);

  final String vehicleId;

  @override
  Future<VehicleQrInfo> build() {
    return ref.watch(getVehicleQrUseCaseProvider).call(vehicleId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading<VehicleQrInfo>();
    final next = await AsyncValue.guard<VehicleQrInfo>(
      () => ref.read(getVehicleQrUseCaseProvider).call(vehicleId),
    );
    if (!ref.mounted) return;
    state = next;
  }
}
