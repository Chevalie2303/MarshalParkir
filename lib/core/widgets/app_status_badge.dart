import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Status validasi gerbang dan status QR pada QParkir.
enum QParkirStatus { allowed, rejected, alreadyInside, active, inactive }

/// Badge status pill dengan ikon + teks agar tidak bergantung pada warna saja.
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    required this.status,
    this.label,
    this.showIcon = true,
    this.compact = false,
    super.key,
  });

  final QParkirStatus status;
  final String? label;
  final bool showIcon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final qp = context.qpColors;
    final spec = _resolveSpec(qp);
    final effectiveLabel = label ?? spec.defaultLabel;

    return Semantics(
      label: effectiveLabel,
      container: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpacing.sm : 12,
          vertical: compact ? AppSpacing.xs : AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: spec.background,
          borderRadius: AppRadius.pillAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showIcon) ...<Widget>[
              Icon(spec.icon, size: compact ? 14 : 16, color: spec.foreground),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text(
                effectiveLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.fieldLabel.copyWith(
                  fontSize: compact ? 12 : 13,
                  color: spec.foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _StatusVisual _resolveSpec(QParkirColors qp) {
    switch (status) {
      case QParkirStatus.allowed:
        return _StatusVisual(
          defaultLabel: AppStrings.statusAllowed,
          icon: Icons.check_circle_outline,
          foreground: qp.success,
          background: qp.successContainer,
        );
      case QParkirStatus.rejected:
        return _StatusVisual(
          defaultLabel: AppStrings.statusRejected,
          icon: Icons.cancel_outlined,
          foreground: qp.danger,
          background: qp.dangerContainer,
        );
      case QParkirStatus.alreadyInside:
        return _StatusVisual(
          defaultLabel: AppStrings.statusAlreadyInside,
          icon: Icons.schedule_outlined,
          foreground: qp.warning,
          background: qp.warningContainer,
        );
      case QParkirStatus.active:
        return _StatusVisual(
          defaultLabel: AppStrings.statusActive,
          icon: Icons.verified_outlined,
          foreground: qp.success,
          background: qp.successContainer,
        );
      case QParkirStatus.inactive:
        return _StatusVisual(
          defaultLabel: AppStrings.statusInactive,
          icon: Icons.block_outlined,
          foreground: qp.neutralBadgeFg,
          background: qp.neutralBadgeBg,
        );
    }
  }
}

class _StatusVisual {
  const _StatusVisual({
    required this.defaultLabel,
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final String defaultLabel;
  final IconData icon;
  final Color foreground;
  final Color background;
}
