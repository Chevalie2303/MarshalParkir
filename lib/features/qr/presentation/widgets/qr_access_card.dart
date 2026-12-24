import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../qr_view_data.dart';

/// Kartu visual utama kode QR berbasis token acak sesuai `Pengguna/Detail Motor`.
class QrAccessCard extends StatelessWidget {
  const QrAccessCard({
    required this.data,
    this.tokenRefreshed = false,
    super.key,
  });

  final VehicleQrViewData data;
  final bool tokenRefreshed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return AppCard(
      elevated: true,
      highlighted: tokenRefreshed,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Latar putih konstan agar QR selalu mudah dipindai di mode gelap.
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.neutral0,
              borderRadius: AppRadius.lgAll,
              border: Border.all(
                color: tokenRefreshed ? qp.success : AppColors.neutral200,
                width: tokenRefreshed ? 1.8 : 1.0,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                QrImageView(
                  data: data.qrToken,
                  size: 204,
                  errorCorrectionLevel: QrErrorCorrectLevel.H,
                  backgroundColor: AppColors.neutral0,
                  semanticsLabel:
                      '${AppStrings.qrScreenTitle} ${data.plateNumber}',
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: AppColors.neutral900,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppColors.neutral900,
                  ),
                ),
                // Emblem `Q` di tengah matriks sesuai desain FigCraft.
                IgnorePointer(
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: AppGradients.primaryButton,
                      borderRadius: AppRadius.smAll,
                      border: Border.all(color: AppColors.neutral0, width: 2.5),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'Q',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.neutral0,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            data.qrToken,
            textAlign: TextAlign.center,
            style: AppTypography.subtitle.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: tokenRefreshed ? qp.successContainer : qp.primarySoft,
              borderRadius: AppRadius.pillAll,
            ),
            child: Text(
              AppStrings.qrTokenPrivacyTag,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: tokenRefreshed
                    ? qp.success
                    : (theme.brightness == Brightness.dark
                        ? AppColors.blueSkySoft
                        : AppColors.primary500),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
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
          const SizedBox(height: AppSpacing.sm),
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
