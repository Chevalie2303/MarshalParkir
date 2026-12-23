import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../domain/vehicle.dart';

/// Dialog konfirmasi sebelum menghapus kendaraan.
class VehicleDeleteDialog extends StatelessWidget {
  const VehicleDeleteDialog({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: const Text(AppStrings.vehicleDeleteDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            vehicle.plateNumber,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(AppStrings.vehicleDeleteDialogMessage),
        ],
      ),
      actions: <Widget>[
        TextButton(
          key: const Key('vehicle_delete_cancel_button'),
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(AppStrings.vehicleCancelButton),
        ),
        FilledButton(
          key: const Key('vehicle_delete_confirm_button'),
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text(AppStrings.vehicleDeleteConfirmButton),
        ),
      ],
    );
  }
}
