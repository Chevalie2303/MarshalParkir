import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../qr_view_data.dart';

/// Kartu visual utama kode QR berbasis token acak (tanpa data pribadi).
class QrAccessCard extends StatelessWidget {
  const QrAccessCard({
    required this.data,
    super.key,
  });

  final VehicleQrViewData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return AppCard(
      elevated: true,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              AppStatusBadge(
                status: data.qrActive
                    ? QParkirStatus.active
                    : QParkirStatus.inactive,
                label: data.qrActive
                    ? AppStrings.qrStatusActive
                    : AppStrings.qrStatusInactive,
                compact: true,
              ),
              AppStatusBadge(
                status: data.insideNow
                    ? QParkirStatus.alreadyInside
                    : QParkirStatus.inactive,
                label: data.insideNow
                    ? AppStrings.qrParkingInside
                    : AppStrings.qrParkingOutside,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // Latar putih konstan agar QR selalu mudah dipindai di mode gelap.
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.neutral0,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: AppColors.neutral200),
            ),
            child: QrImageView(
              data: data.qrToken,
              size: 200,
              backgroundColor: AppColors.neutral0,
              semanticsLabel: '${AppStrings.qrScreenTitle} ${data.plateNumber}',
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppColors.neutral900,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AppColors.neutral900,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            data.qrToken,
            textAlign: TextAlign.center,
            style: AppTypography.subtitle.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppStrings.qrTokenPrivacyTag,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              color: qp.mutedText,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          Text(
            data.plateNumber,
            textAlign: TextAlign.center,
            style: AppTypography.title.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          if (data.vehicleSubtitle != null &&
              data.vehicleSubtitle!.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              data.vehicleSubtitle!,
              textAlign: TextAlign.center,
              style: AppTypography.small.copyWith(color: qp.secondaryText),
            ),
          ],
        ],
      ),
    );
  }
}
