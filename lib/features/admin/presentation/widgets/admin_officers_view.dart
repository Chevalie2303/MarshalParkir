import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../admin_view_data.dart';
import 'admin_dialogs.dart';
import 'admin_shared.dart';

/// Konten menu `Admin/Petugas` sesuai `designs/exports/14-admin-petugas.png`.
class AdminOfficersView extends StatelessWidget {
  const AdminOfficersView({
    required this.officers,
    required this.searchQuery,
    this.onAddOfficer,
    super.key,
  });

  final List<AdminOfficerRow> officers;
  final String searchQuery;
  final ValueChanged<NewOfficerFormData>? onAddOfficer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;
    final q = searchQuery.trim().toLowerCase();

    final rows = officers.where((o) {
      if (q.isEmpty) return true;
      return o.fullName.toLowerCase().contains(q) ||
          o.email.toLowerCase().contains(q) ||
          o.gateLabel.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AdminPageHeading(
          title: 'Petugas Gerbang',
          subtitle: AppStrings.adminOfficersSubtitle,
          trailing: AppButton(
            label: AppStrings.adminAddOfficerCta,
            fullWidth: false,
            onPressed: () =>
                showAdminAddOfficerDialog(context, onSave: onAddOfficer),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          elevated: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                '${AppStrings.adminOfficersCardTitle} (${officers.length} Akun Officer)',
                style: AppTypography.subtitle.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AdminScrollableTable(
                minWidth: 760,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const AdminTableHeader(
                      cells: <Widget>[
                        Expanded(
                          child: AdminColLabel('Petugas', width: 200),
                        ),
                        AdminColLabel('Shift', width: 170),
                        AdminColLabel('Gerbang', width: 140),
                        AdminColLabel('Scan Hari Ini', width: 120),
                        AdminColLabel('Status', width: 110),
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
                            Expanded(
                              child: Row(
                                children: <Widget>[
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: qp.primarySoft,
                                    child: Text(
                                      rows[i].initials,
                                      style: AppTypography.caption.copyWith(
                                        color: isDark
                                            ? AppColors.blueSkySoft
                                            : AppColors.primary500,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Text(
                                          rows[i].fullName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              AppTypography.fieldLabel.copyWith(
                                            color: theme.colorScheme.onSurface,
                                          ),
                                        ),
                                        Text(
                                          rows[i].email,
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
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 170,
                              child: Text(
                                rows[i].shiftLabel,
                                style: AppTypography.small.copyWith(
                                  color: qp.secondaryText,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 140,
                              child: Text(
                                rows[i].gateLabel,
                                style: AppTypography.fieldLabel.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 120,
                              child: Text(
                                '${rows[i].scansToday} scan',
                                style: AppTypography.fieldLabel.copyWith(
                                  color: isDark
                                      ? AppColors.darkPrimary
                                      : AppColors.primary500,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 110,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: AppStatusBadge(
                                  status: rows[i].onDuty
                                      ? QParkirStatus.active
                                      : QParkirStatus.inactive,
                                  label: rows[i].onDuty
                                      ? AppStrings.adminOfficerOnDuty
                                      : AppStrings.adminOfficerScheduled,
                                  showIcon: false,
                                  compact: true,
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
