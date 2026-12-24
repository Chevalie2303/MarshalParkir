import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';

/// Menampilkan dialog konfirmasi setelah motor berhasil didaftarkan.
Future<void> showRegistrationSuccessDialog(
  BuildContext context, {
  required String plateNumber,
  VoidCallback? onViewQr,
  VoidCallback? onGoHome,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => RegistrationSuccessDialog(
      plateNumber: plateNumber,
      onViewQr: () {
        Navigator.of(dialogContext).pop();
        onViewQr?.call();
      },
      onGoHome: () {
        Navigator.of(dialogContext).pop();
        onGoHome?.call();
      },
    ),
  );
}

/// Dialog sukses pendaftaran sesuai frame `Overlay/Registrasi Berhasil`.
class RegistrationSuccessDialog extends StatelessWidget {
  const RegistrationSuccessDialog({
    required this.plateNumber,
    this.onViewQr,
    this.onGoHome,
    super.key,
  });

  final String plateNumber;
  final VoidCallback? onViewQr;
  final VoidCallback? onGoHome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: qp.successContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_outline,
                    size: 32,
                    color: qp.success,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.vehicleRegSuccessTitle,
                textAlign: TextAlign.center,
                style: AppTypography.title.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${AppStrings.vehicleRegSuccessSubPrefix}$plateNumber'
                '${AppStrings.vehicleRegSuccessSubSuffix}',
                textAlign: TextAlign.center,
                style: AppTypography.small.copyWith(color: qp.secondaryText),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: AppStrings.vehicleRegSuccessCtaQr,
                onPressed: onViewQr,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: AppStrings.vehicleRegSuccessCtaHome,
                variant: AppButtonVariant.neutral,
                onPressed: onGoHome,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
