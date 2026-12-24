import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/widgets.dart';
import '../admin_view_data.dart';
import 'admin_shared.dart';

/// Konten menu `Admin/Dashboard` sesuai `designs/exports/10-admin-dashboard.png`.
class AdminDashboardView extends StatelessWidget {
  const AdminDashboardView({
    required this.data,
    required this.searchQuery,
    this.onExportCsv,
    super.key,
  });

  final AdminDashboardData data;
  final String searchQuery;
  final VoidCallback? onExportCsv;

  @override
  Widget build(BuildContext context) {
    final qp = context.qpColors;
    final q = searchQuery.trim().toLowerCase();
    final activities = data.recentActivities.where((row) {
      if (q.isEmpty) return true;
      return row.plateNumber.toLowerCase().contains(q) ||
          row.stnkName.toLowerCase().contains(q) ||
          row.officerName.toLowerCase().contains(q) ||
          row.gateLabel.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AdminPageHeading(
          title: AppStrings.navDashboard,
          subtitle: '${AppStrings.adminDashboardSubtitle} · ${data.dateLabel}',
        ),
        const SizedBox(height: AppSpacing.md),
        AdaptiveGrid(
          mobileColumns: 1,
          tabletColumns: 2,
          desktopColumns: 4,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: <Widget>[
            AdminKpiCard(
              label: AppStrings.adminKpiTotalVehicles,
              value: '${data.totalVehicles}',
              pillText: data.totalVehiclesDelta,
              accentColor: AppColors.primary500,
              pillBg: qp.successContainer,
              pillFg: qp.success,
            ),
            AdminKpiCard(
              label: AppStrings.adminKpiParkedNow,
              value: '${data.parkedNow}',
              pillText: data.parkedCapacityNote,
              accentColor: AppColors.indigo500,
              pillBg: qp.primarySoft,
              pillFg: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.blueSkySoft
                  : AppColors.primary500,
            ),
            AdminKpiCard(
              label: AppStrings.adminKpiRevenueToday,
              value: formatIdr(data.revenueTodayIdr),
              pillText: data.revenueTodayNote,
              accentColor: AppColors.success500,
              pillBg: qp.successContainer,
              pillFg: qp.success,
            ),
            AdminKpiCard(
              label: AppStrings.adminKpiRejected,
              value: '${data.rejectedCount}',
              pillText: data.rejectedDelta,
              accentColor: AppColors.danger500,
              pillBg: qp.dangerContainer,
              pillFg: qp.danger,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (context.isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(flex: 7, child: _TrafficChartCard(data: data)),
              const SizedBox(width: AppSpacing.md),
              Expanded(flex: 4, child: _StatusCapacityCard(data: data)),
            ],
          )
        else ...<Widget>[
          _TrafficChartCard(data: data),
          const SizedBox(height: AppSpacing.md),
          _StatusCapacityCard(data: data),
        ],
        const SizedBox(height: AppSpacing.md),
        AppCard(
          elevated: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  Text(
                    AppStrings.adminRecentActivityTitle,
                    style: AppTypography.subtitle.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (onExportCsv != null)
                    OutlinedButton.icon(
                      onPressed: onExportCsv,
                      icon: const Icon(Icons.download_outlined, size: 16),
                      label: const Text(AppStrings.adminExportCsvButton),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AdminScrollableTable(
                minWidth: 740,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const AdminTableHeader(
                      cells: <Widget>[
                        AdminColLabel('Nomor Polisi', width: 120),
                        Expanded(
                          child: AdminColLabel('Nama STNK', width: 140),
                        ),
                        AdminColLabel('Gerbang', width: 140),
                        AdminColLabel('Status Validasi', width: 130),
                        AdminColLabel('Tarif Keluar', width: 110),
                        AdminColLabel('Waktu', width: 80),
                      ],
                    ),
                    for (var i = 0; i < activities.length; i++) ...<Widget>[
                      _RecentActivityRow(row: activities[i]),
                      if (i < activities.length - 1) const Divider(height: 1),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrafficChartCard extends StatelessWidget {
  const _TrafficChartCard({required this.data});

  final AdminDashboardData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;
    final maxCount = data.trafficDays.fold<int>(
      1,
      (prev, d) => d.count > prev ? d.count : prev,
    );

    return AppCard(
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    AppStrings.adminTrafficChartTitle,
                    style: AppTypography.subtitle.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    AppStrings.adminTrafficChartSubtitle,
                    style: AppTypography.caption.copyWith(
                      color: qp.mutedText,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: qp.primarySoft,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  data.peakLabel,
                  style: AppTypography.caption.copyWith(
                    color: isDark ? AppColors.blueSkySoft : AppColors.primary500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 192,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: data.trafficDays.map((day) {
                final ratio = (day.count / maxCount).clamp(0.12, 1.0);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${day.count}',
                            maxLines: 1,
                            style: AppTypography.caption.copyWith(
                              color: day.isPeak
                                  ? (isDark
                                      ? AppColors.blueSkySoft
                                      : AppColors.primary500)
                                  : qp.secondaryText,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 124 * ratio,
                          decoration: BoxDecoration(
                            gradient: day.isPeak
                                ? AppGradients.primaryButton
                                : null,
                            color: day.isPeak
                                ? null
                                : (isDark
                                    ? AppColors.darkSurfaceAlt
                                    : AppColors.blueSkySoft),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                              bottom: Radius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            day.label,
                            maxLines: 1,
                            style: AppTypography.caption.copyWith(
                              color: day.isPeak
                                  ? theme.colorScheme.onSurface
                                  : qp.mutedText,
                              fontWeight: day.isPeak
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCapacityCard extends StatelessWidget {
  const _StatusCapacityCard({required this.data});

  final AdminDashboardData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final totalRegistered = data.totalVehicles == 0 ? 1 : data.totalVehicles;
    final insidePct = ((data.parkedNow / totalRegistered) * 100).round();
    final outsidePct = (100 - insidePct).clamp(0, 100);
    final remainingSlots =
        (data.capacityTotal - data.parkedNow).clamp(0, data.capacityTotal);

    return AppCard(
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            AppStrings.adminVehicleStatusTitle,
            style: AppTypography.subtitle.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            AppStrings.adminVehicleStatusSubtitle,
            style: AppTypography.caption.copyWith(
              color: qp.mutedText,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                '${data.totalVehicles}',
                style: AppTypography.display.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  AppStrings.adminVehiclesRegisteredSuffix,
                  style: AppTypography.small.copyWith(color: qp.secondaryText),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _ProgressStat(
            label: AppStrings.adminInsideAreaLabel,
            valueText: '${data.parkedNow} · $insidePct%',
            fraction: insidePct / 100,
            gradient: AppGradients.primaryButton,
          ),
          const SizedBox(height: AppSpacing.md),
          _ProgressStat(
            label: AppStrings.adminOutsideAreaLabel,
            valueText: '${data.outsideCount} · $outsidePct%',
            fraction: outsidePct / 100,
            color: AppColors.neutral300,
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: qp.successContainer,
              borderRadius: AppRadius.mdAll,
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.liveDot,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Kapasitas tersisa $remainingSlots dari ${data.capacityTotal} slot parkir',
                    style: AppTypography.caption.copyWith(color: qp.success),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressStat extends StatelessWidget {
  const _ProgressStat({
    required this.label,
    required this.valueText,
    required this.fraction,
    this.gradient,
    this.color,
  });

  final String label;
  final String valueText;
  final double fraction;
  final LinearGradient? gradient;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final qp = context.qpColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: qp.secondaryText,
                ),
              ),
            ),
            Text(
              valueText,
              style: AppTypography.caption.copyWith(
                color: gradient != null
                    ? (Theme.of(context).brightness == Brightness.dark
                        ? AppColors.blueSkySoft
                        : AppColors.primary500)
                    : qp.secondaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: AppRadius.pillAll,
          child: Container(
            height: 8,
            color: qp.subtleSurface,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: gradient,
                  color: color,
                  borderRadius: AppRadius.pillAll,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RecentActivityRow extends StatelessWidget {
  const _RecentActivityRow({required this.row});

  final AdminLogRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final shortTime = row.timestampLabel.contains('·')
        ? row.timestampLabel.split('·').last.trim()
        : row.timestampLabel;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 120,
            child: Text(
              row.plateNumber,
              style: AppTypography.fieldLabel.copyWith(
                color: theme.brightness == Brightness.dark
                    ? AppColors.darkPrimary
                    : AppColors.primary500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              row.stnkName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.small.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          SizedBox(
            width: 140,
            child: Text(
              row.gateLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.small.copyWith(color: qp.secondaryText),
            ),
          ),
          SizedBox(
            width: 130,
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppStatusBadge(
                status: row.status,
                label: row.statusLabel,
                showIcon: false,
                compact: true,
              ),
            ),
          ),
          SizedBox(
            width: 110,
            child: Text(
              row.feeIdr > 0 ? '+ ${formatIdr(row.feeIdr)}' : '—',
              style: AppTypography.fieldLabel.copyWith(
                color: row.feeIdr > 0 ? qp.success : qp.mutedText,
              ),
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(
              shortTime,
              style: AppTypography.small.copyWith(color: qp.secondaryText),
            ),
          ),
        ],
      ),
    );
  }
}
