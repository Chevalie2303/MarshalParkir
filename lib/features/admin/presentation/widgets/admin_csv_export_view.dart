import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../admin_view_data.dart';
import 'admin_dialogs.dart';
import 'admin_shared.dart';

/// Konten menu `Admin/Laporan CSV` sesuai `designs/exports/15-admin-laporan.png`.
class AdminCsvExportView extends StatefulWidget {
  const AdminCsvExportView({
    required this.options,
    this.onDownloadCsv,
    super.key,
  });

  final List<AdminCsvPeriodOption> options;
  final ValueChanged<AdminCsvPeriodOption>? onDownloadCsv;

  @override
  State<AdminCsvExportView> createState() => _AdminCsvExportViewState();
}

class _AdminCsvExportViewState extends State<AdminCsvExportView> {
  int _selectedIndex = 1;

  @override
  void initState() {
    super.initState();
    if (_selectedIndex >= widget.options.length) _selectedIndex = 0;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.options.isEmpty) {
      return const AppEmptyView();
    }
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;
    final active = widget.options[_selectedIndex.clamp(0, widget.options.length - 1)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const AdminPageHeading(
          title: AppStrings.adminCsvTitle,
          subtitle: AppStrings.adminCsvSubtitle,
        ),
        const SizedBox(height: AppSpacing.md),
        AdaptiveGrid(
          mobileColumns: 1,
          tabletColumns: 3,
          desktopColumns: 3,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: List<Widget>.generate(widget.options.length, (index) {
            final opt = widget.options[index];
            final selected = index == _selectedIndex;
            return AppCard(
              elevated: true,
              highlighted: selected,
              backgroundColor: selected ? qp.primarySoft : null,
              onTap: () => setState(() => _selectedIndex = index),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    opt.title,
                    style: AppTypography.subtitle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? (isDark
                              ? AppColors.blueSkySoft
                              : AppColors.primary500)
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    opt.subtitle,
                    style: AppTypography.caption.copyWith(
                      color: qp.secondaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary500 : qp.subtleSurface,
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Text(
                      selected
                          ? AppStrings.adminCsvSelectedPick
                          : AppStrings.adminCsvReadyPick,
                      style: AppTypography.caption.copyWith(
                        color: selected
                            ? AppColors.neutral0
                            : qp.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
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
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        AppStrings.adminCsvPreviewTitle,
                        style: AppTypography.subtitle.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.adminCsvPreviewSubtitle,
                        style: AppTypography.caption.copyWith(
                          color: qp.mutedText,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  AppButton(
                    label: AppStrings.adminCsvDownloadCta,
                    fullWidth: false,
                    onPressed: () {
                      widget.onDownloadCsv?.call(active);
                      showAdminCsvReadyDialog(
                        context,
                        fileName: active.fileName,
                        exitedCount: active.exitedCount,
                        totalRevenueIdr: active.totalRevenueIdr,
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: const BoxDecoration(
                  color: AppColors.neutral900,
                  borderRadius: AppRadius.mdAll,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SelectableText(
                    active.previewCsv,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      height: 1.7,
                      color: AppColors.neutral200,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AdaptiveGrid(
                mobileColumns: 1,
                tabletColumns: 3,
                desktopColumns: 3,
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  _CsvSummaryBox(
                    label: AppStrings.adminCsvSummaryExited,
                    value: '${active.exitedCount} motor',
                    note: active.estimatedSizeLabel,
                    valueColor: theme.colorScheme.onSurface,
                  ),
                  _CsvSummaryBox(
                    label: AppStrings.adminCsvSummaryTotal,
                    value: formatIdr(active.totalRevenueIdr),
                    note: '${active.exitedCount} sesi keluar × Rp 2.000 tetap',
                    valueColor: qp.success,
                    background: qp.successContainer,
                    borderColor: qp.success.withValues(alpha: 0.35),
                  ),
                  _CsvSummaryBox(
                    label: AppStrings.adminCsvSummaryAnomaly,
                    value: '${active.anomalyCount} kejadian',
                    note: 'Rp 0 (tidak dihitung pendapatan)',
                    valueColor: qp.danger,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CsvSummaryBox extends StatelessWidget {
  const _CsvSummaryBox({
    required this.label,
    required this.value,
    required this.note,
    required this.valueColor,
    this.background,
    this.borderColor,
  });

  final String label;
  final String value;
  final String note;
  final Color valueColor;
  final Color? background;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final qp = context.qpColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: background ?? Theme.of(context).colorScheme.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: borderColor ?? qp.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: qp.secondaryText,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.title.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            note,
            style: AppTypography.caption.copyWith(
              color: qp.mutedText,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
