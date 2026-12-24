import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../vehicle/presentation/vehicle_providers.dart';
import '../../vehicles/data/vehicle_repository.dart';
import '../data/qr_image_exporter.dart';
import 'qr_screens.dart';

/// Halaman Kartu Akses QR terhubung ke Supabase, simpan PNG, & RPC `regenerate_qr_token`.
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

        final photoCount = photosAsync.asData?.value.length ?? 0;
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
            belongingLabels: photoCount > 0
                ? <String>['$photoCount Foto Barang']
                : const <String>[],
          ),
          isSavingQr: _isSaving,
          tokenRefreshed: _tokenRefreshed,
          onSaveQr: () => _handleSaveQr(vehicle),
          onOpenHistory: () => context.push(AppRouter.history),
          onRegenerateToken: _handleRegenerate,
          onBack: widget.showBackButton
              ? () =>
                  context.canPop() ? context.pop() : context.go(AppRouter.home)
              : null,
        );
      },
    );
  }
}
