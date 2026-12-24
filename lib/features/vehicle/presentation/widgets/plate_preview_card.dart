import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';

/// Indikator progres 3 tahap pada alur pendaftaran kendaraan.
class RegistrationProgressBar extends StatelessWidget {
  const RegistrationProgressBar({
    required this.currentStep,
    required this.stepLabel,
    super.key,
  });

  final int currentStep;
  final String stepLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final clamped = currentStep.clamp(1, 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          stepLabel,
          style: AppTypography.small.copyWith(
            color: qp.secondaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: <Widget>[
            for (var i = 1; i <= 3; i++) ...<Widget>[
              if (i > 1) const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: i <= clamped
                        ? theme.colorScheme.primary
                        : qp.cardBorder,
                    borderRadius: AppRadius.pillAll,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Kartu pratinjau langsung hasil normalisasi nomor polisi.
class PlatePreviewCard extends StatelessWidget {
  const PlatePreviewCard({
    required this.rawPlate,
    super.key,
  });

  final String rawPlate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final normalized = PlateUtils.normalize(rawPlate);
    final hasInput = normalized.isNotEmpty;
    final isValid = hasInput && PlateUtils.isValid(normalized);

    return AppCard(
      highlighted: isValid,
      elevated: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  AppStrings.vehiclePlatePreviewLabel,
                  style: AppTypography.caption.copyWith(color: qp.mutedText),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  hasInput ? normalized : AppStrings.vehiclePlatePreviewEmpty,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.title.copyWith(
                    color: hasInput
                        ? theme.colorScheme.onSurface
                        : qp.mutedText,
                  ),
                ),
              ],
            ),
          ),
          if (hasInput) ...<Widget>[
            const SizedBox(width: AppSpacing.sm),
            AppStatusBadge(
              status:
                  isValid ? QParkirStatus.active : QParkirStatus.alreadyInside,
              label: isValid
                  ? AppStrings.vehiclePlateFormatValid
                  : AppStrings.vehiclePlateFormatInvalid,
              compact: true,
            ),
          ],
        ],
      ),
    );
  }
}
