import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/errors/app_failure.dart';
import '../../belongings/data/belonging_photo_service.dart';
import '../../vehicles/data/vehicle_repository.dart';
import 'vehicle_providers.dart';
import 'vehicle_screens.dart';

/// Halaman Registrasi Kendaraan terhubung ke Supabase, error 23505, & upload foto barang.
class VehicleRegistrationPage extends ConsumerStatefulWidget {
  const VehicleRegistrationPage({super.key});

  @override
  ConsumerState<VehicleRegistrationPage> createState() =>
      _VehicleRegistrationPageState();
}

class _VehicleRegistrationPageState
    extends ConsumerState<VehicleRegistrationPage> {
  final Map<String, PickedBelongingPhoto> _pickedById =
      <String, PickedBelongingPhoto>{};
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _plateError;
  String? _chassisError;

  Future<BelongingPhotoDraft?> _pickPhoto() async {
    final picked =
        await ref.read(belongingPhotoServiceProvider).pickAndCompress();
    if (picked == null) return null;
    _pickedById[picked.id] = picked;
    return BelongingPhotoDraft(
      id: picked.id,
      label: picked.label,
      sizeLabel: picked.sizeLabel,
    );
  }

  Future<void> _handleSubmit(VehicleRegistrationFormData data) async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
      _plateError = null;
      _chassisError = null;
    });

    try {
      final vehicle = await ref.read(vehicleRepositoryProvider).registerVehicle(
            plateNumber: data.plateNumber,
            stnkName: data.stnkName,
            chassisNumber: data.chassisNumber,
          );

      final selectedPhotos = data.photos
          .map((d) => _pickedById[d.id])
          .whereType<PickedBelongingPhoto>()
          .toList();
      if (selectedPhotos.isNotEmpty) {
        await ref.read(belongingPhotoServiceProvider).uploadSelectedPhotos(
              vehicleId: vehicle.id,
              photos: selectedPhotos,
            );
      }

      ref.invalidate(myVehiclesProvider);
      if (!mounted) return;
      await showRegistrationSuccessDialog(
        context,
        plateNumber: vehicle.plateNumber,
        onViewQr: () => context.go('/home/vehicle/${vehicle.id}'),
        onGoHome: () => context.go(AppRouter.home),
      );
    } on DuplicateFailure catch (e) {
      if (!mounted) return;
      final lower = e.message.toLowerCase();
      setState(() {
        if (lower.contains('rangka')) {
          _chassisError = e.message;
        } else if (lower.contains('polisi')) {
          _plateError = e.message;
        } else {
          _errorMessage = e.message;
        }
      });
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Registrasi motor gagal. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return VehicleRegistrationScreen(
      isLoading: _isSubmitting,
      errorMessage: _errorMessage,
      plateErrorText: _plateError,
      chassisErrorText: _chassisError,
      onPickPhoto: _pickPhoto,
      onSubmit: _handleSubmit,
      onBack: () => context.canPop() ? context.pop() : context.go(AppRouter.home),
    );
  }
}
