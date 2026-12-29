import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_strings.dart';
import '../../belongings/data/belonging_photo_service.dart';
import '../../vehicle/presentation/vehicle_providers.dart';
import '../../vehicles/data/vehicle_repository.dart';
import '../data/qr_image_exporter.dart';
import 'qr_screens.dart';

/// Halaman Kartu Akses QR terhubung ke Supabase, simpan PNG, manajemen motor,
/// galeri foto barang bawaan, toggle status QR, & RPC `regenerate_qr_token`.
class VehicleQrPage extends ConsumerStatefulWidget {
  const VehicleQrPage({
    required this.vehicleId,
    this.showBackButton = true,
    super.key,
  });

  final String vehicleId;
  final bool showBackButton;

  @override
  ConsumerState<VehicleQrPage> createState() => _VehicleQrPageState();
}

class _VehicleQrPageState extends ConsumerState<VehicleQrPage> {
  bool _isSaving = false;
  bool _isManagingPhotos = false;
  bool _tokenRefreshed = false;

  Future<void> _handleSaveQr(VehicleRecord vehicle) async {
    setState(() => _isSaving = true);
    try {
      await ref.read(qrImageExporterProvider).exportQrPng(
            qrToken: vehicle.qrToken,
            plateNumber: vehicle.plateNumber,
          );
      if (!mounted) return;
      await showQrSavedDialog(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan gambar QR: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleRegenerate() async {
    await ref.read(vehicleRepositoryProvider).regenerateQrToken(widget.vehicleId);
    ref.invalidate(vehicleByIdProvider(widget.vehicleId));
    ref.invalidate(myVehiclesProvider);
    if (mounted) setState(() => _tokenRefreshed = true);
  }

  Future<void> _handleToggleQrActive(bool active) async {
    await ref.read(vehicleRepositoryProvider).setQrActive(
          vehicleId: widget.vehicleId,
          active: active,
        );
    ref.invalidate(vehicleByIdProvider(widget.vehicleId));
    ref.invalidate(myVehiclesProvider);
  }

  Future<void> _handleEditVehicle({
    required String plateNumber,
    required String stnkName,
    required String chassisNumber,
  }) async {
    await ref.read(vehicleRepositoryProvider).updateVehicle(
          vehicleId: widget.vehicleId,
          plateNumber: plateNumber,
          stnkName: stnkName,
          chassisNumber: chassisNumber,
        );
    ref.invalidate(vehicleByIdProvider(widget.vehicleId));
    ref.invalidate(myVehiclesProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.vehicleEditSuccessMessage)),
    );
  }

  Future<void> _handleDeleteVehicle() async {
    await ref.read(vehicleRepositoryProvider).deleteVehicle(widget.vehicleId);
    ref.invalidate(myVehiclesProvider);
    ref.invalidate(vehicleByIdProvider(widget.vehicleId));
    ref.invalidate(belongingPhotosProvider(widget.vehicleId));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.vehicleDeleteSuccessMessage)),
    );
    if (widget.showBackButton) {
      context.canPop() ? context.pop() : context.go(AppRouter.home);
    }
  }

  Future<void> _handleAddBelongingPhoto(BelongingPhotoPickSource source) async {
    setState(() => _isManagingPhotos = true);
    try {
      final imageSource = source == BelongingPhotoPickSource.camera
          ? ImageSource.camera
          : ImageSource.gallery;
      final picked = await ref
          .read(belongingPhotoServiceProvider)
          .pickAndCompress(source: imageSource);
      if (picked == null) return;

      await ref.read(vehicleRepositoryProvider).uploadBelongingPhoto(
            vehicleId: widget.vehicleId,
            bytes: picked.bytes,
            extension: picked.extension,
          );
      ref.invalidate(belongingPhotosProvider(widget.vehicleId));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengunggah foto barang: $e')),
      );
    } finally {
      if (mounted) setState(() => _isManagingPhotos = false);
    }
  }

  Future<void> _handleDeleteBelongingPhoto(BelongingPhotoViewItem photo) async {
    setState(() => _isManagingPhotos = true);
    try {
      await ref.read(vehicleRepositoryProvider).deleteBelongingPhoto(
            photoId: photo.id,
            storagePath: photo.storagePath,
          );
      ref.invalidate(belongingPhotosProvider(widget.vehicleId));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus foto barang: $e')),
      );
    } finally {
      if (mounted) setState(() => _isManagingPhotos = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicleAsync = ref.watch(vehicleByIdProvider(widget.vehicleId));
    final photosAsync = ref.watch(belongingPhotosProvider(widget.vehicleId));

    return vehicleAsync.when(
      loading: () => VehicleQrScreen(
        isLoading: true,
        onBack: widget.showBackButton
            ? () => context.canPop() ? context.pop() : context.go(AppRouter.home)
            : null,
      ),
      error: (err, _) => VehicleQrScreen(
        errorMessage: err.toString(),
        onRetry: () => ref.invalidate(vehicleByIdProvider(widget.vehicleId)),
        onBack: widget.showBackButton
            ? () => context.canPop() ? context.pop() : context.go(AppRouter.home)
            : null,
      ),
      data: (vehicle) {
        if (vehicle == null) {
          return VehicleQrScreen(
            onBack: widget.showBackButton
                ? () =>
                    context.canPop() ? context.pop() : context.go(AppRouter.home)
                : null,
          );
        }

        final photoItems = (photosAsync.asData?.value ?? const [])
            .map(
              (photo) => BelongingPhotoViewItem(
                id: photo.id,
                storagePath: photo.storagePath,
                signedUrl: photo.signedUrl,
              ),
            )
            .toList();
        final created = vehicle.createdAt.toLocal();
        final dateLabel =
            '${created.day.toString().padLeft(2, '0')}/${created.month.toString().padLeft(2, '0')}/${created.year}';

        return VehicleQrScreen(
          data: VehicleQrViewData(
            vehicleId: vehicle.id,
            plateNumber: vehicle.plateNumber,
            stnkName: vehicle.stnkName,
            chassisNumber: vehicle.chassisNumber,
            qrToken: vehicle.qrToken,
            qrActive: vehicle.qrActive,
            insideNow: vehicle.insideNow,
            registeredSinceLabel: dateLabel,
            belongingPhotos: photoItems,
          ),
          isSavingQr: _isSaving,
          isManagingPhotos: _isManagingPhotos,
          tokenRefreshed: _tokenRefreshed,
          onSaveQr: () => _handleSaveQr(vehicle),
          onOpenHistory: () => context.push(AppRouter.history),
          onRegenerateToken: _handleRegenerate,
          onToggleQrActive: _handleToggleQrActive,
          onEditVehicle: _handleEditVehicle,
          onDeleteVehicle: _handleDeleteVehicle,
          onAddBelongingPhoto: _handleAddBelongingPhoto,
          onDeleteBelongingPhoto: _handleDeleteBelongingPhoto,
          onBack: widget.showBackButton
              ? () =>
                  context.canPop() ? context.pop() : context.go(AppRouter.home)
              : null,
        );
      },
    );
  }
}
