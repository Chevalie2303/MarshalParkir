import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';

/// Menampilkan dialog konfirmasi bahwa insiden QR ditolak telah dilaporkan.
Future<void> showIncidentReportedDialog(
  BuildContext context, {
  required String plateOrToken,
  VoidCallback? onBackToScanner,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => IncidentReportedDialog(
      plateOrToken: plateOrToken,
      onBackToScanner: () {
        Navigator.of(dialogContext).pop();
        onBackToScanner?.call();
      },
    ),
  );
}

/// Dialog konfirmasi laporan insiden sesuai frame `Overlay/Laporan Terkirim`.
class IncidentReportedDialog extends StatelessWidget {
  const IncidentReportedDialog({
    required this.plateOrToken,
    this.onBackToScanner,
    super.key,
  });

  final String plateOrToken;
  final VoidCallback? onBackToScanner;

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
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: qp.successContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_outline,
                    size: 30,
                    color: qp.success,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.scanIncidentTitle,
                textAlign: TextAlign.center,
                style: AppTypography.title.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${AppStrings.scanIncidentSubPrefix}$plateOrToken'
                '${AppStrings.scanIncidentSubSuffix}',
                textAlign: TextAlign.center,
                style: AppTypography.small.copyWith(color: qp.secondaryText),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: AppStrings.scanIncidentBackCta,
                onPressed: onBackToScanner ?? () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
