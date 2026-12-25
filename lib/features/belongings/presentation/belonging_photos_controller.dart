import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_service.dart';
import '../../../core/errors/app_failure.dart';
import '../data/belonging_image_services_impl.dart';
import '../data/belonging_repository_impl.dart';
import '../data/belonging_supabase_data_source.dart';
import '../domain/belonging_image_service.dart';
import '../domain/belonging_photo.dart';
import '../domain/belonging_repository.dart';
import '../domain/belonging_use_cases.dart';

final belongingDataSourceProvider = Provider<BelongingSupabaseDataSource>(
  (ref) => BelongingSupabaseDataSource(SupabaseService.supabaseClient),
);

final belongingRepositoryProvider = Provider<BelongingRepository>(
  (ref) => BelongingRepositoryImpl(ref.watch(belongingDataSourceProvider)),
);

final belongingImagePickerProvider = Provider<BelongingImagePicker>(
  (ref) => ImagePickerBelongingService(),
);

final belongingImageCompressorProvider = Provider<BelongingImageCompressor>(
  (ref) => const FlutterImageCompressService(),
);

final getBelongingPhotosUseCaseProvider = Provider<GetBelongingPhotosUseCase>(
  (ref) => GetBelongingPhotosUseCase(ref.watch(belongingRepositoryProvider)),
);

final uploadBelongingPhotoUseCaseProvider =
    Provider<UploadBelongingPhotoUseCase>(
      (ref) => UploadBelongingPhotoUseCase(
        repository: ref.watch(belongingRepositoryProvider),
        compressor: ref.watch(belongingImageCompressorProvider),
      ),
    );

final deleteBelongingPhotoUseCaseProvider =
    Provider<DeleteBelongingPhotoUseCase>(
      (ref) =>
          DeleteBelongingPhotoUseCase(ref.watch(belongingRepositoryProvider)),
    );

final belongingPhotosControllerProvider = AsyncNotifierProvider.autoDispose
    .family<BelongingPhotosController, List<BelongingPhoto>, String>(
      BelongingPhotosController.new,
    );

/// Controller Riverpod untuk mengambil, mengunggah, dan menghapus foto barang
/// bawaan pada satu kendaraan (`vehicleId`).
class BelongingPhotosController extends AsyncNotifier<List<BelongingPhoto>> {
  BelongingPhotosController(this.vehicleId);

  final String vehicleId;

  @override
  Future<List<BelongingPhoto>> build() {
    return ref.watch(getBelongingPhotosUseCaseProvider).call(vehicleId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading<List<BelongingPhoto>>();
    final next = await AsyncValue.guard<List<BelongingPhoto>>(
      () => ref.read(getBelongingPhotosUseCaseProvider).call(vehicleId),
    );
    if (!ref.mounted) return;
    state = next;
  }

  /// Memilih, mengompres, dan mengunggah satu foto.
  ///
  /// Mengembalikan `(uploaded: true, failure: null)` bila berhasil,
  /// `(uploaded: false, failure: null)` bila pengguna membatalkan pemilihan,
  /// atau `(uploaded: false, failure: AppFailure)` bila terjadi kesalahan.
  Future<({bool uploaded, AppFailure? failure})> pickAndUpload(
    BelongingImageSource source,
  ) async {
    try {
      final rawBytes = await ref
          .read(belongingImagePickerProvider)
          .pickImage(source);
      if (rawBytes == null) {
        return (uploaded: false, failure: null);
      }

      final current = state.value ?? const <BelongingPhoto>[];
      final photo = await ref
          .read(uploadBelongingPhotoUseCaseProvider)
          .call(
            vehicleId: vehicleId,
            rawBytes: rawBytes,
            currentPhotoCount: current.length,
          );
      if (!ref.mounted) return (uploaded: true, failure: null);

      final updated = state.value ?? const <BelongingPhoto>[];
      state = AsyncData<List<BelongingPhoto>>(<BelongingPhoto>[
        ...updated,
        photo,
      ]);
      return (uploaded: true, failure: null);
    } on AppFailure catch (failure) {
      return (uploaded: false, failure: failure);
    } catch (_) {
      return (uploaded: false, failure: const UnknownFailure());
    }
  }

  /// Menghapus satu foto; mengembalikan `null` bila berhasil.
  Future<AppFailure?> deletePhoto(BelongingPhoto photo) async {
    try {
      await ref.read(deleteBelongingPhotoUseCaseProvider).call(photo);
      if (!ref.mounted) return null;

      final current = state.value ?? const <BelongingPhoto>[];
      state = AsyncData<List<BelongingPhoto>>(
        current.where((item) => item.id != photo.id).toList(),
      );
      return null;
    } on AppFailure catch (failure) {
      return failure;
    } catch (_) {
      return const UnknownFailure();
    }
  }
}
