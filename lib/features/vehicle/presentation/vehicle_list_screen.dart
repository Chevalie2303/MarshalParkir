import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/utils/responsive.dart';
import '../domain/vehicle.dart';
import 'vehicle_list_controller.dart';
import 'vehicle_registration_screen.dart';
import 'widgets/vehicle_delete_dialog.dart';
import 'widgets/vehicle_edit_dialog.dart';
import 'widgets/vehicle_list_card.dart';

/// Layar sementara daftar motor milik pengguna (lihat, edit, hapus).
///
/// Menangani state loading, error, empty, dan data secara responsif.
class VehicleListScreen extends ConsumerWidget {
  const VehicleListScreen({super.key, this.onAddVehicle, this.onSelectVehicle});

  /// Callback opsional saat pengguna menekan tombol tambah motor.
  /// Bila `null`, membuka [VehicleRegistrationScreen].
  final VoidCallback? onAddVehicle;

  /// Callback opsional saat pengguna memilih kartu motor (mis. ke detail/QR).
  final ValueChanged<Vehicle>? onSelectVehicle;

  Future<void> _openRegister(BuildContext context, WidgetRef ref) async {
    if (onAddVehicle != null) {
      onAddVehicle!();
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => VehicleRegistrationScreen(
          onRegistered: (vehicle) {
            ref
                .read(vehicleListControllerProvider.notifier)
                .prependRegistered(vehicle);
          },
        ),
      ),
    );
  }

  Future<void> _openEdit(
    BuildContext context,
    WidgetRef ref,
    Vehicle vehicle,
  ) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => VehicleEditDialog(
        vehicle: vehicle,
        onSubmit:
            ({
              required String plateNumber,
              required String stnkName,
              required String chassisNumber,
            }) {
              return ref
                  .read(vehicleListControllerProvider.notifier)
                  .updateVehicle(
                    id: vehicle.id,
                    plateNumber: plateNumber,
                    stnkName: stnkName,
                    chassisNumber: chassisNumber,
                  );
            },
      ),
    );

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.vehicleUpdateSuccess)),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Vehicle vehicle,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => VehicleDeleteDialog(vehicle: vehicle),
    );
    if (confirmed != true || !context.mounted) return;

    final failure = await ref
        .read(vehicleListControllerProvider.notifier)
        .deleteVehicle(vehicle.id);

    if (!context.mounted) return;

    final message = failure == null
        ? AppStrings.vehicleDeleteSuccess
        : failure.message;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(vehicleListControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.vehicleListTitle),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.vehicleListRefreshTooltip,
            onPressed: () =>
                ref.read(vehicleListControllerProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: vehiclesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _ErrorState(
            message: error is AppFailure
                ? error.message
                : const UnknownFailure().message,
            onRetry: () =>
                ref.read(vehicleListControllerProvider.notifier).refresh(),
          ),
          data: (vehicles) {
            if (vehicles.isEmpty) {
              return _EmptyState(onAdd: () => _openRegister(context, ref));
            }

            return RefreshIndicator(
              onRefresh: () =>
                  ref.read(vehicleListControllerProvider.notifier).refresh(),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final padding = context.isMobile ? 16.0 : 24.0;
                  final maxWidth = constraints.maxWidth > 960
                      ? 960.0
                      : constraints.maxWidth;
                  final innerWidth = maxWidth - (padding * 2);
                  final useTwoColumns = !context.isMobile && innerWidth >= 600;
                  const gap = 12.0;
                  final cardWidth = useTwoColumns
                      ? (innerWidth - gap) / 2
                      : innerWidth;

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      padding,
                      padding,
                      padding,
                      padding + 72,
                    ),
                    child: Center(
                      child: SizedBox(
                        width: innerWidth,
                        child: Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: <Widget>[
                            for (final vehicle in vehicles)
                              SizedBox(
                                width: cardWidth,
                                child: VehicleListCard(
                                  vehicle: vehicle,
                                  onTap: onSelectVehicle == null
                                      ? null
                                      : () => onSelectVehicle!(vehicle),
                                  onEdit: () =>
                                      _openEdit(context, ref, vehicle),
                                  onDelete: () =>
                                      _confirmDelete(context, ref, vehicle),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('vehicle_list_add_button'),
        onPressed: () => _openRegister(context, ref),
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.vehicleSubmitButton),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.two_wheeler_outlined, size: 56, color: scheme.primary),
              const SizedBox(height: 16),
              Text(
                AppStrings.vehicleListEmptyTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.vehicleListEmptySubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text(AppStrings.vehicleSubmitButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.error_outline, size: 48, color: scheme.error),
              const SizedBox(height: 12),
              Text(
                message,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('vehicle_list_retry_button'),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text(AppStrings.vehicleListRetryButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
