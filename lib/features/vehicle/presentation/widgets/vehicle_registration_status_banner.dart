import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../domain/vehicle.dart';

/// Banner ringkas untuk menampilkan error pada form registrasi.
class VehicleErrorBanner extends StatelessWidget {
  const VehicleErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.error_outline, color: scheme.onErrorContainer, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu ringkasan saat motor berhasil didaftarkan.
class VehicleRegistrationSuccessCard extends StatelessWidget {
  const VehicleRegistrationSuccessCard({
    super.key,
    required this.vehicle,
    required this.onRegisterAnother,
  });

  final Vehicle vehicle;
  final VoidCallback onRegisterAnother;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: scheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.check_circle_outline,
              size: 48,
              color: scheme.onPrimaryContainer,
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.vehicleRegisterSuccessTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              vehicle.plateNumber,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              vehicle.stnkName,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.vehicleRegisterSuccessMessage,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRegisterAnother,
              icon: const Icon(Icons.add),
              label: const Text(AppStrings.vehicleRegisterAnotherButton),
            ),
          ],
        ),
      ),
    );
  }
}
