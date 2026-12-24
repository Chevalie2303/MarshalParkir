import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/widgets.dart';
import 'scan_view_data.dart';
import 'widgets/manual_scan_sheet.dart';
import 'widgets/scan_viewfinder.dart';

/// Layar pemindaian QR petugas mode gelap sesuai `Petugas/Scan QR` di FigCraft.
class ScanQrScreen extends StatelessWidget {
  const ScanQrScreen({
    required this.officer,
    this.cameraView,
    this.cameraUnavailable = false,
    this.flashEnabled = false,
    this.isValidating = false,
    this.errorMessage,
    this.onToggleFlash,
    this.onSubmitManual,
    this.onBack,
    super.key,
  });

  final ScanOfficerContext officer;
  final Widget? cameraView;
  final bool cameraUnavailable;
  final bool flashEnabled;
  final bool isValidating;
  final String? errorMessage;
  final VoidCallback? onToggleFlash;
  final Future<void> Function(String codeOrPlate)? onSubmitManual;
  final VoidCallback? onBack;

  Widget _buildTopBar() {
    final flashTooltip =
        flashEnabled ? AppStrings.scanFlashOn : AppStrings.scanFlashOff;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          if (onBack != null)
            IconButton(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              tooltip: AppStrings.scanResBackCta,
              onPressed: onBack,
              style: IconButton.styleFrom(
                backgroundColor: AppColors.neutral0.withValues(alpha: 0.12),
                shape: const CircleBorder(),
              ),
              icon: const Icon(Icons.close, color: AppColors.neutral0),
            )
          else
            const SizedBox(width: AppSpacing.sm),
          const Expanded(
            child: Text(
              AppStrings.scanScreenTitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.neutral0,
              ),
            ),
          ),
          Semantics(
            button: true,
            toggled: flashEnabled,
            label: flashTooltip,
            child: IconButton(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              tooltip: flashTooltip,
              onPressed: (cameraUnavailable || onToggleFlash == null)
                  ? null
                  : onToggleFlash,
              style: IconButton.styleFrom(
                backgroundColor: flashEnabled
                    ? AppColors.flashActive
                    : AppColors.neutral0.withValues(alpha: 0.14),
                disabledBackgroundColor:
                    AppColors.neutral0.withValues(alpha: 0.08),
                shape: const CircleBorder(),
              ),
              icon: Icon(
                flashEnabled ? Icons.flash_on : Icons.flash_off,
                color: flashEnabled
                    ? AppColors.neutral900
                    : (cameraUnavailable
                        ? AppColors.neutral500
                        : AppColors.neutral0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveBadge() {
    final badgeDot =
        flashEnabled ? AppColors.flashActive : AppColors.liveDot;
    final prefix = flashEnabled
        ? AppStrings.scanFlashActivePrefix
        : AppStrings.scanLiveBadgePrefix;

    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.neutral0.withValues(alpha: 0.1),
          borderRadius: AppRadius.pillAll,
          border: Border.all(
            color: flashEnabled
                ? AppColors.flashActive.withValues(alpha: 0.45)
                : AppColors.neutral0.withValues(alpha: 0.18),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: badgeDot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '$prefix${officer.gateLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: flashEnabled
                      ? AppColors.flashActive
                      : AppColors.neutral200,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlPanel(BuildContext context, {required bool roundedTop}) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final meta = officer.shiftLabel != null && officer.shiftLabel!.isNotEmpty
        ? '${officer.shiftLabel} · ${officer.gateLabel}'
        : officer.gateLabel;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        roundedTop ? 12 : AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: roundedTop
            ? const BorderRadius.vertical(top: Radius.circular(28))
            : AppRadius.xlAll,
        border: roundedTop ? null : Border.all(color: qp.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (roundedTop) ...<Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: qp.cardBorder,
                  borderRadius: AppRadius.pillAll,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (isValidating)
            const AppLoadingView(message: AppStrings.scanValidatingMessage)
          else ...<Widget>[
            Text(
              AppStrings.scanReadyTitle,
              style: AppTypography.subtitle.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.scanReadySubtitle,
              style: AppTypography.small.copyWith(color: qp.secondaryText),
            ),
          ],
          if (errorMessage != null && errorMessage!.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            AppCalloutBanner(
              tone: AppCalloutTone.danger,
              message: errorMessage!,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: qp.subtleSurface,
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: qp.cardBorder),
            ),
            child: Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 20,
                  backgroundColor: qp.primarySoft,
                  child: Text(
                    officer.officerInitials,
                    style: AppTypography.fieldLabel.copyWith(
                      color: theme.brightness == Brightness.dark
                          ? AppColors.blueSkySoft
                          : AppColors.primary500,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        officer.officerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.fieldLabel.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: qp.mutedText,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.liveDot,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: AppStrings.scanManualButton,
            variant: AppButtonVariant.neutral,
            icon: Icons.keyboard_alt_outlined,
            onPressed: (isValidating || onSubmitManual == null)
                ? null
                : () => showManualScanSheet(context, onSubmit: onSubmitManual),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewfinder = ScanViewfinder(
      cameraView: cameraView,
      cameraUnavailable: cameraUnavailable,
      flashEnabled: flashEnabled,
    );
    return Scaffold(
      backgroundColor: AppColors.scannerCanvas,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _buildTopBar(),
              const SizedBox(height: AppSpacing.xs),
              _buildLiveBadge(),
              if (!context.isMobile)
                AdaptiveContentContainer(
                  maxWidth: 1040,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(flex: 6, child: viewfinder),
                      const SizedBox(width: AppSpacing.xl),
                      Expanded(
                        flex: 5,
                        child: _buildControlPanel(context, roundedTop: false),
                      ),
                    ],
                  ),
                )
              else ...<Widget>[
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: viewfinder,
                ),
                _buildControlPanel(context, roundedTop: true),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
