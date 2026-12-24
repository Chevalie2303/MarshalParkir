import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../admin_view_data.dart';
import 'admin_dialogs.dart';
import 'admin_shared.dart';

/// Konten menu `Admin/Data Motor` & filter `QR Nonaktif`.
class AdminVehiclesView extends StatefulWidget {
  const AdminVehiclesView({
    required this.vehicles,
    required this.searchQuery,
    this.onToggleQrActive,
    this.onExportCsv,
    super.key,
  });

  final List<AdminVehicleRow> vehicles;
  final String searchQuery;
  final void Function(String vehicleId, bool nextActive)? onToggleQrActive;
  final VoidCallback? onExportCsv;

  @override
  State<AdminVehiclesView> createState() => _AdminVehiclesViewState();
}

class _AdminVehiclesViewState extends State<AdminVehiclesView> {
  bool _onlyInactive = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final inactiveCount = widget.vehicles.where((v) => !v.qrActive).length;
    final q = widget.searchQuery.trim().toLowerCase();

    final rows = widget.vehicles.where((v) {
      if (_onlyInactive && v.qrActive) return false;
      if (q.isEmpty) return true;
      return v.plateNumber.toLowerCase().contains(q) ||
          v.stnkName.toLowerCase().contains(q) ||
          v.chassisNumber.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const AdminPageHeading(
          title: AppStrings.navVehicles,
          subtitle: AppStrings.adminVehiclesSubtitle,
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
                            '${AppStrings.adminFilterAllVehicles} (${widget.vehicles.length})',
                        selected: !_onlyInactive,
                        onTap: () => setState(() => _onlyInactive = false),
                      ),
                      AdminFilterPill(
                        label:
                            '${AppStrings.adminFilterInactiveQr} ($inactiveCount)',
                        selected: _onlyInactive,
                        activeColor: AppColors.danger500,
                        onTap: () => setState(() => _onlyInactive = true),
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
                minWidth: 820,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const AdminTableHeader(
                      cells: <Widget>[
                        AdminColLabel('Nomor Polisi', width: 120),
                        AdminColLabel('Pemilik STNK', width: 140),
                        Expanded(
                          child: AdminColLabel('Nomor Rangka', width: 180),
                        ),
                        AdminColLabel('Posisi', width: 100),
                        AdminColLabel('Status QR', width: 100),
                        AdminColLabel('Aksi', width: 120),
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
                                rows[i].plateNumber,
                                style: AppTypography.fieldLabel.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 140,
                              child: Text(
                                rows[i].stnkName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.small.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                rows[i].chassisNumber,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption.copyWith(
                                  color: qp.secondaryText,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 100,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: AppStatusBadge(
                                  status: rows[i].insideNow
                                      ? QParkirStatus.allowed
                                      : QParkirStatus.inactive,
                                  label: rows[i].insideNow
                                      ? AppStrings.homeVehicleInside
                                      : AppStrings.homeVehicleOutside,
                                  showIcon: false,
                                  compact: true,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 100,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: AppStatusBadge(
                                  status: rows[i].qrActive
                                      ? QParkirStatus.active
                                      : QParkirStatus.rejected,
                                  label: rows[i].qrActive
                                      ? AppStrings.statusActive
                                      : AppStrings.statusInactive,
                                  showIcon: false,
                                  compact: true,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 120,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                  onPressed: () => showAdminVehicleDetailDialog(
                                    context,
                                    vehicle: rows[i],
                                    onToggleQrActive: (next) => widget
                                        .onToggleQrActive
                                        ?.call(rows[i].id, next),
                                  ),
                                  style: TextButton.styleFrom(
                                    backgroundColor: qp.primarySoft,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                  ),
                                  child: Text(
                                    AppStrings.adminViewDetailCta,
                                    style: AppTypography.caption.copyWith(
                                      color: theme.brightness == Brightness.dark
                                          ? AppColors.blueSkySoft
                                          : AppColors.primary500,
                                    ),
                                  ),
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
              if (_onlyInactive) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                const AppCalloutBanner(
                  tone: AppCalloutTone.danger,
                  message: AppStrings.adminInactiveQrWarning,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
