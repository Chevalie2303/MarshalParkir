import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../../vehicles/data/vehicle_repository.dart';

/// Daftar motor milik pengguna yang sedang login.
final myVehiclesProvider = FutureProvider<List<VehicleRecord>>((ref) {
  final uid = ref.watch(authSessionProvider.select((s) => s.profile?.id));
  if (uid == null) return const <VehicleRecord>[];
  return ref.watch(vehicleRepositoryProvider).fetchMyVehicles();
});

/// Detail satu kendaraan berdasarkan `id`.
final vehicleByIdProvider =
    FutureProvider.family<VehicleRecord?, String>((ref, vehicleId) {
  return ref.watch(vehicleRepositoryProvider).fetchVehicleById(vehicleId);
});

/// Daftar foto barang bawaan beserta signed URL sementara.
final belongingPhotosProvider =
    FutureProvider.family<List<BelongingPhotoRecord>, String>((ref, vehicleId) {
  return ref.watch(vehicleRepositoryProvider).fetchBelongingPhotos(vehicleId);
});
