import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../history_view_data.dart';

/// Kartu ringkasan satu baris aktivitas masuk/keluar/ditolak pada riwayat parkir.
class HistoryEntryCard extends StatelessWidget {
  const HistoryEntryCard({
    required this.entry,
    this.onTap,
    super.key,
  });

  final ParkingHistoryEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final (String typeLabel, IconData icon, Color iconColor, Color iconBg) =
        switch (entry.type) {
      ParkingLogType.entry => (
          AppStrings.historyTypeEntry,
          Icons.login,
          qp.success,
          qp.successContainer,
        ),
      ParkingLogType.exit => (
          AppStrings.historyTypeExit,
          Icons.logout,
          qp.secondaryText,
          qp.subtleSurface,
        ),
      ParkingLogType.rejected => (
          AppStrings.historyTypeRejected,
          Icons.block_outlined,
          qp.danger,
          qp.dangerContainer,
        ),
    };
    final meta = (entry.durationLabel?.isNotEmpty ?? false)
        ? '${entry.timeLabel} · ${entry.gateLabel} · ${entry.durationLabel}'
        : '${entry.timeLabel} · ${entry.gateLabel}';

    return AppCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: AppRadius.mdAll,
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  '$typeLabel · ${entry.plateNumber}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.fieldLabel.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: qp.mutedText,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                if (entry.note != null && entry.note!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    entry.note!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: qp.secondaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppStatusBadge(status: entry.status, compact: true),
        ],
      ),
    );
  }
}
