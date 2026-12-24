import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/widgets.dart';
import 'qr_view_data.dart';
import 'widgets/qr_access_card.dart';
import 'widgets/qr_dialogs.dart';

/// Layar Kartu Akses QR dan detail kendaraan dengan hero gradien & sensor anti-intip.
class VehicleQrScreen extends StatelessWidget {
  const VehicleQrScreen({
    this.data,
    this.isLoading = false,
    this.isSavingQr = false,
    this.tokenRefreshed = false,
    this.errorMessage,
    this.onRetry,
    this.onSaveQr,
    this.onOpenHistory,
    this.onRegenerateToken,
    this.onBack,
    super.key,
  });

  final VehicleQrViewData? data;
  final bool isLoading;
  final bool isSavingQr;
  final bool tokenRefreshed;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onSaveQr;
  final VoidCallback? onOpenHistory;
  final Future<void> Function()? onRegenerateToken;
  final VoidCallback? onBack;

  Widget _buildHeroBar(BuildContext context, VehicleQrViewData vehicle) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppGradients.heroHeader,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -40,
              right: -30,
              child: IgnorePointer(
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.brandBlueLight.withValues(alpha: 0.18),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  88,
                ),
                child: Row(
                  children: <Widget>[
                    if (onBack != null) ...<Widget>[
                      IconButton(
                        constraints:
                            const BoxConstraints(minWidth: 44, minHeight: 44),
                        tooltip: AppStrings.scanResBackCta,
                        onPressed: onBack,
                        style: IconButton.styleFrom(
                          backgroundColor:
                              AppColors.neutral0.withValues(alpha: 0.18),
                          shape: const CircleBorder(),
                        ),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.neutral0,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Expanded(
                      child: Text(
                        AppStrings.qrScreenTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle.copyWith(
                          color: AppColors.neutral0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: vehicle.qrActive
                            ? AppColors.success500
                            : AppColors.danger500,
                        borderRadius: AppRadius.pillAll,
                      ),
                      child: Text(
                        vehicle.qrActive
                            ? AppStrings.qrStatusActive
                            : AppStrings.qrStatusInactive,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.neutral0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, VehicleQrViewData vehicle) {
    final qp = context.qpColors;
    final items = <SensitiveInfoItem>[
      SensitiveInfoItem(
        label: AppStrings.qrFieldStnkName,
        value: vehicle.stnkName,
        maskedLength: 10,
      ),
      SensitiveInfoItem(
        label: AppStrings.qrFieldChassis,
        value: vehicle.chassisNumber,
        maskedLength: 17,
      ),
      if (vehicle.registeredSinceLabel != null &&
          vehicle.registeredSinceLabel!.isNotEmpty)
        SensitiveInfoItem(
          label: AppStrings.qrFieldRegisteredSince,
          value: vehicle.registeredSinceLabel!,
          isSensitive: false,
        ),
    ];

    final hasFooter =
        vehicle.belongingLabels.isNotEmpty || onRegenerateToken != null;

    return SensitiveInfoCard(
      title: AppStrings.qrVerifiedInfoTitle,
      items: items,
      initialMasked: true,
      footer: hasFooter
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (vehicle.belongingLabels.isNotEmpty) ...<Widget>[
                  Text(
                    AppStrings.qrFieldBelongings,
                    style: AppTypography.caption.copyWith(color: qp.mutedText),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: vehicle.belongingLabels
                        .map(
                          (item) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: qp.subtleSurface,
                              borderRadius: AppRadius.pillAll,
                            ),
                            child: Text(
                              item,
                              style: AppTypography.caption.copyWith(
                                color: qp.secondaryText,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
                if (onRegenerateToken != null) ...<Widget>[
                  if (vehicle.belongingLabels.isNotEmpty)
                    const SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => showRegenerateTokenDialog(
                        context,
                        currentToken: vehicle.qrToken,
                        onConfirm: onRegenerateToken!,
                      ),
                      icon: Icon(Icons.refresh, size: 18, color: qp.danger),
                      label: Text(
                        AppStrings.qrRegenerateLink,
                        style: AppTypography.fieldLabel.copyWith(
                          color: qp.danger,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            )
          : null,
    );
  }

  Widget _buildActions() {
    return Row(
      children: <Widget>[
        Expanded(
          child: AppButton(
            label: AppStrings.qrSaveButton,
            variant: AppButtonVariant.neutral,
            icon: Icons.download_outlined,
            isLoading: isSavingQr,
            onPressed: onSaveQr,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppButton(
            label: AppStrings.qrHistoryButton,
            icon: Icons.history,
            onPressed: onOpenHistory,
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, VehicleQrViewData vehicle) {
    final qrCard = QrAccessCard(data: vehicle, tokenRefreshed: tokenRefreshed);
    final infoCard = _buildInfoCard(context, vehicle);
    final actions = _buildActions();

    if (context.isDesktop) {
      return SingleChildScrollView(
        child: AdaptiveContentContainer(
          maxWidth: 1080,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(flex: 5, child: qrCard),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    infoCard,
                    const SizedBox(height: AppSpacing.md),
                    actions,
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Stack(
        children: <Widget>[
          _buildHeroBar(context, vehicle),
          Padding(
            padding: const EdgeInsets.only(top: 104),
            child: AdaptiveContentContainer(
              maxWidth: context.isTablet ? 680 : 600,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  qrCard,
                  const SizedBox(height: AppSpacing.md),
                  infoCard,
                  const SizedBox(height: AppSpacing.md),
                  actions,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = data;
    final showPlainAppBar = isLoading ||
        (errorMessage != null && errorMessage!.isNotEmpty) ||
        vehicle == null ||
        context.isDesktop;

    return Scaffold(
      appBar: showPlainAppBar
          ? AppBar(
              leading: onBack == null ? null : BackButton(onPressed: onBack),
              title: const Text(AppStrings.qrScreenTitle),
            )
          : null,
      body: isLoading
          ? const SafeArea(child: AppLoadingView())
          : (errorMessage != null && errorMessage!.isNotEmpty)
              ? SafeArea(
                  child: AppErrorView(message: errorMessage!, onRetry: onRetry),
                )
              : vehicle == null
                  ? const SafeArea(
                      child: AppEmptyView(
                        title: AppStrings.qrEmptyTitle,
                        subtitle: AppStrings.qrEmptySubtitle,
                        icon: Icons.qr_code_2_outlined,
                      ),
                    )
                  : SafeArea(
                      top: showPlainAppBar,
                      child: _buildContent(context, vehicle),
                    ),
    );
  }
}
