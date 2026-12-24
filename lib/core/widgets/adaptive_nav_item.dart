import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../constants/user_role.dart';

/// Definisi satu tujuan navigasi untuk bottom nav dan side rail.
@immutable
class AppNavItem {
  const AppNavItem({
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.route,
    this.badgeCount,
    this.semanticLabel,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
  final String? route;
  final int? badgeCount;
  final String? semanticLabel;
}

/// Daftar navigasi bawaan per peran sesuai desain `qparkir-app.figcraft`.
class AppNavPresets {
  const AppNavPresets._();

  static List<AppNavItem> forRole(UserRole role) {
    switch (role) {
      case UserRole.user:
        return const <AppNavItem>[
          AppNavItem(
            label: AppStrings.navHome,
            icon: Icons.home_outlined,
            selectedIcon: Icons.home,
            route: '/home',
          ),
          AppNavItem(
            label: AppStrings.navHistory,
            icon: Icons.history_outlined,
            selectedIcon: Icons.history,
            route: '/history',
          ),
          AppNavItem(
            label: AppStrings.navQr,
            icon: Icons.qr_code_2_outlined,
            selectedIcon: Icons.qr_code_2,
            route: '/qr',
          ),
          AppNavItem(
            label: AppStrings.navProfile,
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            route: '/profile',
          ),
        ];
      case UserRole.officer:
        return const <AppNavItem>[
          AppNavItem(
            label: AppStrings.navScanQr,
            icon: Icons.qr_code_scanner_outlined,
            selectedIcon: Icons.qr_code_scanner,
            route: '/scan',
          ),
          AppNavItem(
            label: AppStrings.navHistory,
            icon: Icons.history_outlined,
            selectedIcon: Icons.history,
            route: '/history',
          ),
          AppNavItem(
            label: AppStrings.navProfile,
            icon: Icons.person_outline,
            selectedIcon: Icons.person,
            route: '/profile',
          ),
        ];
      case UserRole.admin:
        return const <AppNavItem>[
          AppNavItem(
            label: AppStrings.navDashboard,
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard,
            route: '/admin',
          ),
          AppNavItem(
            label: AppStrings.navVehicles,
            icon: Icons.two_wheeler_outlined,
            selectedIcon: Icons.two_wheeler,
            route: '/admin/vehicles',
          ),
          AppNavItem(
            label: AppStrings.navUsers,
            icon: Icons.people_outline,
            selectedIcon: Icons.people,
            route: '/admin/users',
          ),
          AppNavItem(
            label: AppStrings.navOfficers,
            icon: Icons.badge_outlined,
            selectedIcon: Icons.badge,
            route: '/admin/officers',
          ),
          AppNavItem(
            label: AppStrings.navLogs,
            icon: Icons.receipt_long_outlined,
            selectedIcon: Icons.receipt_long,
            route: '/admin/logs',
          ),
          AppNavItem(
            label: AppStrings.navRevenue,
            icon: Icons.account_balance_wallet_outlined,
            selectedIcon: Icons.account_balance_wallet,
            route: '/admin/revenue',
          ),
          AppNavItem(
            label: AppStrings.navCsvReport,
            icon: Icons.download_outlined,
            selectedIcon: Icons.download,
            route: '/admin/reports',
          ),
        ];
    }
  }

  static String roleLabel(UserRole role) {
    switch (role) {
      case UserRole.user:
        return AppStrings.roleUser;
      case UserRole.officer:
        return AppStrings.roleOfficer;
      case UserRole.admin:
        return AppStrings.roleAdmin;
    }
  }
}
