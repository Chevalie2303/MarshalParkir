import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_status_badge.dart';

/// Permukaan kartu reusable dengan dukungan border highlight dan aksi tekan.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.highlighted = false,
    this.elevated = false,
    this.backgroundColor,
    this.borderRadius = AppRadius.lgAll,
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool highlighted;
  final bool elevated;
  final Color? backgroundColor;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final bgColor = backgroundColor ?? theme.colorScheme.surface;
    final borderColor =
        highlighted ? qp.cardHighlightBorder : qp.cardBorder;

    final Widget body = Padding(padding: padding, child: child);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: borderRadius,
        border: Border.all(
          color: borderColor,
          width: highlighted ? 1.4 : 1.0,
        ),
        boxShadow:
            elevated ? AppShadows.cardElevation(theme.brightness) : null,
      ),
      child: onTap == null
          ? body
          : Material(
              color: Colors.transparent,
              borderRadius: borderRadius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                borderRadius: borderRadius,
                child: body,
              ),
            ),
    );
  }
}

/// Ringkasan motor sesuai komponen `Kartu/Motor` pada desain QParkir.
class VehicleSummaryCard extends StatelessWidget {
  const VehicleSummaryCard({
    required this.plateNumber,
    required this.ownerName,
    this.status,
    this.statusText,
    this.highlighted = false,
    this.trailing,
    this.onTap,
    super.key,
  });

  final String plateNumber;
  final String ownerName;
  final QParkirStatus? status;
  final String? statusText;
  final bool highlighted;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return AppCard(
      highlighted: highlighted,
      elevated: highlighted,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  plateNumber,
                  style: AppTypography.plateNumber.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  ownerName,
                  style: AppTypography.small.copyWith(
                    color: qp.mutedText,
                  ),
                ),
                if (status != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  AppStatusBadge(
                    status: status!,
                    label: statusText,
                    compact: true,
                  ),
                ] else if (statusText != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    statusText!,
                    style: AppTypography.fieldLabel.copyWith(
                      color: qp.secondaryText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: AppSpacing.sm),
            trailing!,
          ],
        ],
      ),
    );
  }
}
