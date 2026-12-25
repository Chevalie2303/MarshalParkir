import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_service.dart';
import '../../../core/errors/app_failure.dart';
import '../data/qr_image_saver_impl.dart';
import '../data/qr_repository_impl.dart';
import '../data/qr_supabase_data_source.dart';
import '../domain/get_vehicle_qr_use_case.dart';
import '../domain/qr_action_use_cases.dart';
import '../domain/qr_image_saver.dart';
import '../domain/qr_repository.dart';
import '../domain/qr_token.dart';

final qrDataSourceProvider = Provider<QrSupabaseDataSource>(
  (ref) => QrSupabaseDataSource(SupabaseService.supabaseClient),
);

final qrRepositoryProvider = Provider<QrRepository>(
  (ref) => QrRepositoryImpl(ref.watch(qrDataSourceProvider)),
);

final qrImageSaverProvider = Provider<QrImageSaver>(
  (ref) => const PlatformQrImageSaver(),
);

final getVehicleQrUseCaseProvider = Provider<GetVehicleQrUseCase>(
  (ref) => GetVehicleQrUseCase(ref.watch(qrRepositoryProvider)),
);

final saveQrImageUseCaseProvider = Provider<SaveQrImageUseCase>(
  (ref) => SaveQrImageUseCase(ref.watch(qrImageSaverProvider)),
);

final setQrActiveUseCaseProvider = Provider<SetQrActiveUseCase>(
  (ref) => SetQrActiveUseCase(ref.watch(qrRepositoryProvider)),
);

final regenerateQrTokenUseCaseProvider = Provider<RegenerateQrTokenUseCase>(
  (ref) => RegenerateQrTokenUseCase(ref.watch(qrRepositoryProvider)),
);

final qrDisplayControllerProvider = AsyncNotifierProvider.autoDispose
    .family<QrDisplayController, VehicleQrInfo, String>(
      QrDisplayController.new,
    );

/// Controller Riverpod untuk memuat, menyimpan gambar, menonaktifkan,
/// dan membuat ulang QR satu kendaraan.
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

  /// Mengaktifkan / menonaktifkan QR tanpa menghapus tampilan QR saat gagal.
  Future<AppFailure?> setQrActive(bool active) async {
    try {
      final updated = await ref
          .read(setQrActiveUseCaseProvider)
          .call(vehicleId: vehicleId, active: active);
      if (!ref.mounted) return null;
      state = AsyncData<VehicleQrInfo>(updated);
      return null;
    } on AppFailure catch (failure) {
      return failure;
    } catch (_) {
      return const UnknownFailure();
    }
  }

  /// Membuat ulang token QR acak (token lama langsung tidak berlaku).
  Future<AppFailure?> regenerateToken() async {
    try {
      final newToken = await ref
          .read(regenerateQrTokenUseCaseProvider)
          .call(vehicleId);
      if (!ref.mounted) return null;
      final current = state.value;
      if (current != null) {
        state = AsyncData<VehicleQrInfo>(
          current.copyWith(qrToken: newToken, qrActive: true, insideNow: false),
        );
      }
      return null;
    } on AppFailure catch (failure) {
      return failure;
    } catch (_) {
      return const UnknownFailure();
    }
  }

  /// Menyimpan gambar PNG QR ke perangkat melalui [SaveQrImageUseCase].
  Future<({String? savedPath, AppFailure? failure})> saveQrPng({
    required Uint8List bytes,
    required String plateNumber,
  }) async {
    try {
      final savedPath = await ref
          .read(saveQrImageUseCaseProvider)
          .call(bytes: bytes, plateNumber: plateNumber);
      return (savedPath: savedPath, failure: null);
    } on AppFailure catch (failure) {
      return (savedPath: null, failure: failure);
    } catch (_) {
      return (savedPath: null, failure: const UnknownFailure());
    }
  }
}
