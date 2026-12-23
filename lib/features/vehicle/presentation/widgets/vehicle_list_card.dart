import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../domain/vehicle.dart';

/// Kartu ringkas untuk menampilkan satu motor pada daftar milik pengguna.
class VehicleListCard extends StatelessWidget {
  const VehicleListCard({
    super.key,
    required this.vehicle,
    required this.onEdit,
    required this.onDelete,
    this.onTap,
  });

  final Vehicle vehicle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      key: Key('vehicle_card_${vehicle.id}'),
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          vehicle.plateNumber,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          vehicle.stnkName,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: Key('vehicle_edit_${vehicle.id}'),
                    tooltip: AppStrings.vehicleEditAction,
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    key: Key('vehicle_delete_${vehicle.id}'),
                    tooltip: AppStrings.vehicleDeleteAction,
                    onPressed: onDelete,
                    icon: Icon(Icons.delete_outline, color: scheme.error),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  _StatusChip(
                    label: vehicle.insideNow
                        ? AppStrings.vehicleStatusInside
                        : AppStrings.vehicleStatusOutside,
                    backgroundColor: vehicle.insideNow
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    foregroundColor: vehicle.insideNow
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  _StatusChip(
                    label: vehicle.qrActive
                        ? AppStrings.vehicleQrActive
                        : AppStrings.vehicleQrInactive,
                    backgroundColor: vehicle.qrActive
                        ? scheme.secondaryContainer
                        : scheme.errorContainer,
                    foregroundColor: vehicle.qrActive
                        ? scheme.onSecondaryContainer
                        : scheme.onErrorContainer,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foregroundColor, fontWeight: FontWeight.w600),
      ),
    );
  }
}
