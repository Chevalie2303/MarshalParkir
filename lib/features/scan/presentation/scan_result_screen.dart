import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/widgets.dart';
import 'scan_view_data.dart';

/// Layar hasil validasi pemindaian gerbang (Diizinkan, Ditolak, Sudah di Dalam).
class ScanResultScreen extends StatelessWidget {
  const ScanResultScreen({
    required this.result,
    this.isProcessing = false,
    this.onScanNext,
    this.onReportIncident,
    this.onProcessExit,
    super.key,
  });

  final ScanResultViewData result;
  final bool isProcessing;
  final VoidCallback? onScanNext;
  final VoidCallback? onReportIncident;
  final VoidCallback? onProcessExit;

  _OutcomeSpec _resolveSpec() {
    switch (result.outcome) {
      case ScanOutcome.allowed:
        final isExit = result.actionType == ScanActionType.exit;
        return _OutcomeSpec(
          gradient: const <Color>[Color(0xFF047857), AppColors.success500],
          icon: Icons.check_circle_outline,
          title: isExit
              ? AppStrings.scanResAllowedExitTitle
              : AppStrings.scanResAllowedEntryTitle,
          subtitle: isExit
              ? AppStrings.scanResAllowedExitSub
              : AppStrings.scanResAllowedEntrySub,
          badgeStatus: QParkirStatus.allowed,
          calloutTone: AppCalloutTone.success,
          calloutMessage: AppStrings.scanResAllowedCallout,
          primaryLabel: AppStrings.scanResFieldPlate,
        );
      case ScanOutcome.rejected:
        return const _OutcomeSpec(
          gradient: <Color>[Color(0xFF991B1B), AppColors.danger500],
          icon: Icons.cancel_outlined,
          title: AppStrings.scanResRejectedTitle,
          subtitle: AppStrings.scanResRejectedSub,
          badgeStatus: QParkirStatus.rejected,
          calloutTone: AppCalloutTone.danger,
          calloutMessage: AppStrings.scanResRejectedCallout,
          primaryLabel: AppStrings.scanResFieldToken,
        );
      case ScanOutcome.alreadyInside:
        return const _OutcomeSpec(
          gradient: <Color>[Color(0xFF92400E), AppColors.warning500],
          icon: Icons.schedule_outlined,
          title: AppStrings.scanResInsideTitle,
          subtitle: AppStrings.scanResInsideSub,
          badgeStatus: QParkirStatus.alreadyInside,
          calloutTone: AppCalloutTone.warning,
          calloutMessage: AppStrings.scanResInsideCallout,
          primaryLabel: AppStrings.scanResFieldPlate,
        );
    }
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    final qp = context.qpColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: 2,
            child: Text(label, style: AppTypography.small.copyWith(color: qp.secondaryText)),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.small.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(_OutcomeSpec spec, {required bool roundedAll}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: spec.gradient,
        ),
        borderRadius: roundedAll
            ? AppRadius.xlAll
            : const BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.neutral0.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.neutral0.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: Icon(spec.icon, size: 38, color: AppColors.neutral0),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              spec.title,
              textAlign: TextAlign.center,
              style: AppTypography.title.copyWith(color: AppColors.neutral0),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              spec.subtitle,
              textAlign: TextAlign.center,
              style: AppTypography.small.copyWith(color: AppColors.neutral0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetails(BuildContext context, _OutcomeSpec spec) {
    final qp = context.qpColors;
    final rows = <MapEntry<String, String>>[
      if (result.stnkName != null && result.stnkName!.isNotEmpty)
        MapEntry<String, String>(AppStrings.qrFieldStnkName, result.stnkName!),
      if (result.reasonLabel != null && result.reasonLabel!.isNotEmpty)
        MapEntry<String, String>(AppStrings.scanResFieldStatus, result.reasonLabel!),
      MapEntry<String, String>(AppStrings.scanResFieldTime, result.timestampLabel),
      if (result.durationLabel != null && result.durationLabel!.isNotEmpty)
        MapEntry<String, String>(AppStrings.scanResFieldDuration, result.durationLabel!),
      if (result.outcome == ScanOutcome.allowed)
        MapEntry<String, String>(
          AppStrings.scanResFieldBelongings,
          (result.belongingSummary?.isNotEmpty ?? false)
              ? result.belongingSummary!
              : AppStrings.scanResNoBelongings,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppCard(
          elevated: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(spec.primaryLabel, style: AppTypography.caption.copyWith(color: qp.mutedText)),
                        const SizedBox(height: 2),
                        Text(
                          result.plateOrToken,
                          style: AppTypography.title.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppStatusBadge(status: spec.badgeStatus, compact: true),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              const Divider(),
              for (var i = 0; i < rows.length; i++) ...<Widget>[
                _buildDetailRow(context, rows[i].key, rows[i].value),
                if (i < rows.length - 1) const Divider(),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCalloutBanner(tone: spec.calloutTone, message: spec.calloutMessage),
        const SizedBox(height: AppSpacing.md),
        Text(
          '${result.officerContext.gateLabel} · ${result.officerContext.officerName}',
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(color: qp.mutedText, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: AppSpacing.md),
        _buildActions(),
      ],
    );
  }

  Widget _buildActions() {
    if (result.outcome == ScanOutcome.allowed) {
      return AppButton(label: AppStrings.scanResNextCta, onPressed: onScanNext);
    }
    final isRejected = result.outcome == ScanOutcome.rejected;
    return Row(
      children: <Widget>[
        Expanded(
          child: AppButton(
            label: isRejected ? AppStrings.authClose : AppStrings.scanResBackCta,
            variant: AppButtonVariant.neutral,
            onPressed: isProcessing ? null : onScanNext,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppButton(
            label: isRejected
                ? AppStrings.scanResReportCta
                : AppStrings.scanResProcessExitCta,
            variant:
                isRejected ? AppButtonVariant.danger : AppButtonVariant.primary,
            isLoading: isProcessing,
            onPressed: isRejected ? onReportIncident : onProcessExit,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = _resolveSpec();
    return Scaffold(
      body: SafeArea(
        top: !context.isMobile,
        child: SingleChildScrollView(
          child: context.isDesktop
              ? AdaptiveContentContainer(
                  maxWidth: 960,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: 5, child: _buildHero(spec, roundedAll: true)),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(flex: 6, child: _buildDetails(context, spec)),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _buildHero(spec, roundedAll: false),
                    AdaptiveContentContainer(
                      maxWidth: context.isTablet ? 620 : 600,
                      child: _buildDetails(context, spec),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _OutcomeSpec {
  const _OutcomeSpec({
    required this.gradient, required this.icon, required this.title,
    required this.subtitle, required this.badgeStatus,
    required this.calloutTone, required this.calloutMessage,
    required this.primaryLabel,
  });
  final List<Color> gradient;
  final IconData icon;
  final String title, subtitle, calloutMessage, primaryLabel;
  final QParkirStatus badgeStatus;
  final AppCalloutTone calloutTone;
}
