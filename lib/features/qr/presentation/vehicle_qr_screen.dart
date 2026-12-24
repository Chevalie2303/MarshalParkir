import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/widgets.dart';
import 'qr_view_data.dart';
import 'widgets/qr_access_card.dart';
import 'widgets/qr_dialogs.dart';

/// Layar Kartu Akses QR dan detail kendaraan dengan sensor anti-intip STNK/rangka.
class VehicleQrScreen extends StatelessWidget {
  const VehicleQrScreen({
    this.data,
    this.isLoading = false,
    this.isSavingQr = false,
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
  final String? errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onSaveQr;
  final VoidCallback? onOpenHistory;
  final Future<void> Function()? onRegenerateToken;
  final VoidCallback? onBack;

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

  Widget _buildBody(BuildContext context) {
    if (isLoading) return const AppLoadingView();
    if (errorMessage != null && errorMessage!.isNotEmpty) {
      return AppErrorView(message: errorMessage!, onRetry: onRetry);
    }
    final vehicle = data;
    if (vehicle == null) {
      return const AppEmptyView(
        title: AppStrings.qrEmptyTitle,
        subtitle: AppStrings.qrEmptySubtitle,
        icon: Icons.qr_code_2_outlined,
      );
    }

    final qrCard = QrAccessCard(data: vehicle);
    final infoCard = _buildInfoCard(context, vehicle);
    final actions = _buildActions();

    return SingleChildScrollView(
      child: context.isDesktop
          ? AdaptiveContentContainer(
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
            )
          : AdaptiveContentContainer(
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: onBack == null ? null : BackButton(onPressed: onBack),
        title: const Text(AppStrings.qrScreenTitle),
      ),
      body: SafeArea(child: _buildBody(context)),
    );
  }
}
