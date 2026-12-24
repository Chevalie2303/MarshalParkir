import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../admin_view_data.dart';
import 'admin_shared.dart';

/// Konten menu `Admin/Riwayat Log` & filter `Akses Ditolak`.
class AdminLogsView extends StatefulWidget {
  const AdminLogsView({
    required this.logs,
    required this.searchQuery,
    this.onExportCsv,
    super.key,
  });

  final List<AdminLogRow> logs;
  final String searchQuery;
  final VoidCallback? onExportCsv;

  @override
  State<AdminLogsView> createState() => _AdminLogsViewState();
}

class _AdminLogsViewState extends State<AdminLogsView> {
  bool _onlyRejected = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final rejectedCount =
        widget.logs.where((l) => l.status == QParkirStatus.rejected).length;
    final q = widget.searchQuery.trim().toLowerCase();

    final rows = widget.logs.where((l) {
      if (_onlyRejected && l.status != QParkirStatus.rejected) return false;
      if (q.isEmpty) return true;
      return l.plateNumber.toLowerCase().contains(q) ||
          l.stnkName.toLowerCase().contains(q) ||
          l.officerName.toLowerCase().contains(q) ||
          l.gateLabel.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const AdminPageHeading(
          title: AppStrings.navLogs,
          subtitle: AppStrings.adminLogsSubtitle,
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
                            '${AppStrings.adminFilterAllLogs} (${widget.logs.length})',
                        selected: !_onlyRejected,
                        onTap: () => setState(() => _onlyRejected = false),
                      ),
                      AdminFilterPill(
                        label:
                            '${AppStrings.adminFilterRejectedLogs} ($rejectedCount)',
                        selected: _onlyRejected,
                        activeColor: AppColors.danger500,
                        onTap: () => setState(() => _onlyRejected = true),
                      ),
                    ],
                  ),
                  if (widget.onExportCsv != null)
                    OutlinedButton.icon(
                      onPressed: widget.onExportCsv,
                      icon: const Icon(Icons.download_outlined, size: 16),
                      label: const Text(AppStrings.adminExportCsvButton),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AdminScrollableTable(
                minWidth: 860,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const AdminTableHeader(
                      cells: <Widget>[
                        AdminColLabel('Waktu', width: 120),
                        AdminColLabel('Plat', width: 115),
                        AdminColLabel('Nama STNK', width: 135),
                        AdminColLabel('Jenis', width: 75),
                        Expanded(
                          child: AdminColLabel('Gerbang & Petugas', width: 180),
                        ),
                        AdminColLabel('Status', width: 125),
                        AdminColLabel('Tarif', width: 100),
                      ],
                    ),
                    for (var i = 0; i < rows.length; i++) ...<Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: <Widget>[
                            SizedBox(
                              width: 120,
                              child: Text(
                                rows[i].timestampLabel,
                                style: AppTypography.caption.copyWith(
                                  color: qp.secondaryText,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 115,
                              child: Text(
                                rows[i].plateNumber,
                                style: AppTypography.fieldLabel.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 135,
                              child: Text(
                                rows[i].stnkName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.small.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 75,
                              child: Text(
                                rows[i].typeLabel,
                                style: AppTypography.small.copyWith(
                                  color: qp.secondaryText,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                '${rows[i].gateLabel} · ${rows[i].officerName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.small.copyWith(
                                  color: qp.secondaryText,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 125,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: AppStatusBadge(
                                  status: rows[i].status,
                                  label: rows[i].statusLabel,
                                  showIcon: false,
                                  compact: true,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 100,
                              child: Text(
                                rows[i].feeIdr > 0
                                    ? '+ ${formatIdr(rows[i].feeIdr)}'
                                    : '—',
                                style: AppTypography.fieldLabel.copyWith(
                                  color: rows[i].feeIdr > 0
                                      ? qp.success
                                      : qp.mutedText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i < rows.length - 1) const Divider(height: 1),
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
