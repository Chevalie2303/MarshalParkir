import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../admin_view_data.dart';
import 'admin_shared.dart';

/// Konten menu `Admin/Pendapatan` (Hari Ini & Rekap 7 Hari).
class AdminRevenueView extends StatefulWidget {
  const AdminRevenueView({
    required this.data,
    required this.searchQuery,
    this.onExportCsv,
    super.key,
  });

  final AdminRevenueData data;
  final String searchQuery;
  final VoidCallback? onExportCsv;

  @override
  State<AdminRevenueView> createState() => _AdminRevenueViewState();
}

class _AdminRevenueViewState extends State<AdminRevenueView> {
  bool _showWeekSummary = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;
    final d = widget.data;
    final q = widget.searchQuery.trim().toLowerCase();

    final txRows = d.todayTransactions.where((tx) {
      if (q.isEmpty) return true;
      return tx.plateNumber.toLowerCase().contains(q) ||
          tx.stnkName.toLowerCase().contains(q) ||
          tx.gateOfficerLabel.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const AdminPageHeading(
          title: AppStrings.adminRevenueTitle,
          subtitle: AppStrings.adminRevenueSubtitle,
          trailing: AdminLivePill(label: AppStrings.adminFlatFeeBadge),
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
              label: AppStrings.adminRevenueKpiToday,
              value: formatIdr(d.todayRevenueIdr),
              pillText: '${d.todayCount} motor selesai × ${formatIdr(d.flatFeeIdr)}',
              accentColor: AppColors.success500,
              pillBg: qp.successContainer,
              pillFg: qp.success,
            ),
            AdminKpiCard(
              label: AppStrings.adminRevenueKpiWeek,
              value: formatIdr(d.weekRevenueIdr),
              pillText: '${d.weekCount} motor selesai parkir',
              accentColor: AppColors.primary500,
              pillBg: qp.primarySoft,
              pillFg: isDark ? AppColors.blueSkySoft : AppColors.primary500,
            ),
            AdminKpiCard(
              label: AppStrings.adminRevenueKpiMonth,
              value: formatIdr(d.monthRevenueIdr),
              pillText: '${d.monthCount} motor selesai parkir',
              accentColor: AppColors.indigo500,
              pillBg: isDark ? const Color(0xFF312E81) : AppColors.indigoSoft,
              pillFg: isDark ? const Color(0xFFC7D2FE) : AppColors.indigo500,
            ),
            AdminKpiCard(
              label: AppStrings.adminRevenueKpiFlatFee,
              value: formatIdr(d.flatFeeIdr),
              pillText: AppStrings.adminRevenueAutoOnExit,
              accentColor: AppColors.neutral900,
              pillBg: qp.successContainer,
              pillFg: qp.success,
            ),
          ],
        ),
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
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      AdminFilterPill(
                        label:
                            '${AppStrings.adminRevenueTabToday} · ${d.todayCount} Motor',
                        selected: !_showWeekSummary,
                        onTap: () => setState(() => _showWeekSummary = false),
                      ),
                      AdminFilterPill(
                        label:
                            '${AppStrings.adminRevenueTabWeek} · ${d.weekCount} Motor',
                        selected: _showWeekSummary,
                        onTap: () => setState(() => _showWeekSummary = true),
                      ),
                    ],
                  ),
                  if (widget.onExportCsv != null)
                    OutlinedButton.icon(
                      onPressed: widget.onExportCsv,
                      icon: const Icon(Icons.download_outlined, size: 16),
                      label: const Text(AppStrings.adminRevenueExportRecap),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (!_showWeekSummary)
                AdminScrollableTable(
                  minWidth: 820,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const AdminTableHeader(
                        cells: <Widget>[
                          AdminColLabel('Waktu Keluar', width: 130),
                          AdminColLabel('Nomor Polisi', width: 120),
                          AdminColLabel('Nama STNK', width: 140),
                          AdminColLabel('Durasi Parkir', width: 120),
                          Expanded(
                            child: AdminColLabel('Gerbang & Petugas', width: 190),
                          ),
                          AdminColLabel('Nominal', width: 110),
                        ],
                      ),
                      for (var i = 0; i < txRows.length; i++) ...<Widget>[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: <Widget>[
                              SizedBox(
                                width: 130,
                                child: Text(
                                  txRows[i].exitedAtLabel,
                                  style: AppTypography.caption.copyWith(
                                    color: qp.secondaryText,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 120,
                                child: Text(
                                  txRows[i].plateNumber,
                                  style: AppTypography.fieldLabel.copyWith(
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 140,
                                child: Text(
                                  txRows[i].stnkName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.small.copyWith(
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 120,
                                child: Text(
                                  txRows[i].durationLabel,
                                  style: AppTypography.small.copyWith(
                                    color: qp.secondaryText,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  txRows[i].gateOfficerLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.small.copyWith(
                                    color: qp.secondaryText,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 110,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: AppStatusBadge(
                                    status: QParkirStatus.allowed,
                                    label: '+ ${formatIdr(txRows[i].feeIdr)}',
                                    showIcon: false,
                                    compact: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i < txRows.length - 1) const Divider(height: 1),
                      ],
                    ],
                  ),
                )
              else
                AdminScrollableTable(
                  minWidth: 640,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const AdminTableHeader(
                        cells: <Widget>[
                          Expanded(child: AdminColLabel('Tanggal', width: 220)),
                          AdminColLabel('Motor Selesai Parkir', width: 170),
                          AdminColLabel('Tarif Tetap', width: 120),
                          AdminColLabel('Subtotal Harian', width: 130),
                        ],
                      ),
                      for (var i = 0; i < d.weekSummaries.length; i++) ...<Widget>[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  d.weekSummaries[i].dateLabel,
                                  style: AppTypography.fieldLabel.copyWith(
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 170,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: d.weekSummaries[i].isHighlight
                                          ? qp.primarySoft
                                          : qp.subtleSurface,
                                      borderRadius: AppRadius.pillAll,
                                    ),
                                    child: Text(
                                      '${d.weekSummaries[i].completedCount} motor selesai',
                                      style: AppTypography.caption.copyWith(
                                        color: d.weekSummaries[i].isHighlight
                                            ? (isDark
                                                ? AppColors.blueSkySoft
                                                : AppColors.primary500)
                                            : qp.secondaryText,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 120,
                                child: Text(
                                  formatIdr(d.weekSummaries[i].flatFeeIdr),
                                  style: AppTypography.small.copyWith(
                                    color: qp.secondaryText,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 130,
                                child: Text(
                                  formatIdr(d.weekSummaries[i].subtotalIdr),
                                  style: AppTypography.fieldLabel.copyWith(
                                    color: qp.success,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i < d.weekSummaries.length - 1)
                          const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              // Bar total bawah gelap sesuai `Admin/Pendapatan`.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.neutral900,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          _showWeekSummary
                              ? AppStrings.adminRevenueFooterWeek
                              : AppStrings.adminRevenueFooterToday,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.neutral300,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _showWeekSummary
                              ? '${d.weekCount} motor selesai parkir × ${formatIdr(d.flatFeeIdr)} tarif tetap'
                              : '${d.todayCount} motor selesai parkir × ${formatIdr(d.flatFeeIdr)} tarif tetap',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.neutral0,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      formatIdr(
                        _showWeekSummary
                            ? d.weekRevenueIdr
                            : d.todayRevenueIdr,
                      ),
                      style: AppTypography.title.copyWith(
                        color: AppColors.darkSuccessFg,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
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
