import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../admin_view_data.dart';
import 'admin_shared.dart';

/// Konten menu `Admin/Pengguna`.
class AdminUsersView extends StatelessWidget {
  const AdminUsersView({
    required this.users,
    required this.totalUsersCount,
    required this.searchQuery,
    super.key,
  });

  final List<AdminUserRow> users;
  final int totalUsersCount;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;
    final q = searchQuery.trim().toLowerCase();

    final rows = users.where((u) {
      if (q.isEmpty) return true;
      return u.fullName.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const AdminPageHeading(
          title: AppStrings.navUsers,
          subtitle: AppStrings.adminUsersSubtitle,
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          elevated: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                '${AppStrings.adminUsersCardTitle} ($totalUsersCount Akun Aktif)',
                style: AppTypography.subtitle.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AdminScrollableTable(
                minWidth: 720,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const AdminTableHeader(
                      cells: <Widget>[
                        Expanded(
                          child: AdminColLabel('Pengguna', width: 180),
                        ),
                        Expanded(
                          child: AdminColLabel('Email / Kontak', width: 200),
                        ),
                        AdminColLabel('Jumlah Motor', width: 120),
                        AdminColLabel('Status Akun', width: 130),
                        AdminColLabel('Terdaftar', width: 110),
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
                                    radius: 16,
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
                                    child: Text(
                                      rows[i].fullName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.fieldLabel.copyWith(
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Text(
                                rows[i].email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.small.copyWith(
                                  color: qp.secondaryText,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 120,
                              child: Text(
                                '${rows[i].vehicleCount} Motor',
                                style: AppTypography.fieldLabel.copyWith(
                                  color: isDark
                                      ? AppColors.darkPrimary
                                      : AppColors.primary500,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 130,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: AppStatusBadge(
                                  status: rows[i].verified
                                      ? QParkirStatus.active
                                      : QParkirStatus.inactive,
                                  label: rows[i].verified
                                      ? AppStrings.adminUserVerified
                                      : AppStrings.statusInactive,
                                  showIcon: false,
                                  compact: true,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 110,
                              child: Text(
                                rows[i].registeredDate,
                                style: AppTypography.small.copyWith(
                                  color: qp.secondaryText,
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
