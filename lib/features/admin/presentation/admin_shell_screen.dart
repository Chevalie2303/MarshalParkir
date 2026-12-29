import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/user_role.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/widgets.dart';
import 'admin_view_data.dart';
import 'widgets/admin_csv_export_view.dart';
import 'widgets/admin_dashboard_view.dart';
import 'widgets/admin_dialogs.dart';
import 'widgets/admin_logs_view.dart';
import 'widgets/admin_officers_view.dart';
import 'widgets/admin_revenue_view.dart';
import 'widgets/admin_shared.dart';
import 'widgets/admin_users_view.dart';
import 'widgets/admin_vehicles_view.dart';

/// Shell utama `Panel Admin Web` dengan 7 menu sidebar sesuai `designs/qparkir-app.figcraft`.
class AdminShellScreen extends StatefulWidget {
  const AdminShellScreen({
    this.data,
    this.initialSection = AdminSection.dashboard,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onToggleQrActive,
    this.onAddOfficer,
    this.onDownloadCsv,
    this.onOpenScan,
    this.onOpenUserHome,
    this.onSignOut,
    super.key,
  });

  final AdminPanelViewData? data;
  final AdminSection initialSection;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final void Function(String vehicleId, bool nextActive)? onToggleQrActive;
  final ValueChanged<NewOfficerFormData>? onAddOfficer;
  final ValueChanged<AdminCsvPeriodOption>? onDownloadCsv;
  final VoidCallback? onOpenScan;
  final VoidCallback? onOpenUserHome;
  final VoidCallback? onSignOut;

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  final TextEditingController _searchController = TextEditingController();
  late AdminSection _section;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _section = widget.initialSection;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _breadcrumbFor(AdminSection section) {
    switch (section) {
      case AdminSection.dashboard:
        return AppStrings.adminDashboardBreadcrumb;
      case AdminSection.vehicles:
        return AppStrings.adminVehiclesBreadcrumb;
      case AdminSection.users:
        return AppStrings.adminUsersBreadcrumb;
      case AdminSection.officers:
        return AppStrings.adminOfficersBreadcrumb;
      case AdminSection.logs:
        return AppStrings.adminLogsBreadcrumb;
      case AdminSection.revenue:
        return AppStrings.adminRevenueBreadcrumb;
      case AdminSection.reports:
        return AppStrings.adminCsvBreadcrumb;
    }
  }

  void _triggerQuickCsv(AdminPanelViewData data) {
    if (data.csvOptions.isEmpty) return;
    final todayOption = data.csvOptions.first;
    widget.onDownloadCsv?.call(todayOption);
    showAdminCsvReadyDialog(
      context,
      fileName: todayOption.fileName,
      exitedCount: todayOption.exitedCount,
      totalRevenueIdr: todayOption.totalRevenueIdr,
    );
  }

  Widget _buildSidebarQuickAction(AdminPanelViewData data) {
    return Material(
      color: AppColors.neutral0.withValues(alpha: 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: BorderSide(color: AppColors.neutral0.withValues(alpha: 0.14)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _triggerQuickCsv(data),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.download_outlined,
                size: 18,
                color: AppColors.brandBluePale,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  AppStrings.adminDownloadCsvToday,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.neutral0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarFooter(AdminPanelViewData data) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.neutral0.withValues(alpha: 0.05),
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.neutral0.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.indigo500,
            child: Text(
              data.adminInitials,
              style: AppTypography.caption.copyWith(color: AppColors.neutral0),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  data.adminName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.neutral0,
                  ),
                ),
                Text(
                  data.adminSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.neutral300,
                  ),
                ),
              ],
            ),
          ),
          if (widget.onSignOut != null)
            IconButton(
              key: const Key('admin_sidebar_sign_out'),
              tooltip: AppStrings.profileSignOutCta,
              onPressed: widget.onSignOut,
              icon: const Icon(
                Icons.logout,
                size: 18,
                color: AppColors.neutral300,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(AdminPanelViewData data) {
    if (widget.isLoading) return const AppLoadingView();
    if (widget.errorMessage != null && widget.errorMessage!.isNotEmpty) {
      return AppErrorView(
        message: widget.errorMessage!,
        onRetry: widget.onRetry,
      );
    }

    final Widget sectionView = switch (_section) {
      AdminSection.dashboard => AdminDashboardView(
          data: data.dashboard,
          searchQuery: _searchQuery,
          onExportCsv: () => setState(() => _section = AdminSection.reports),
        ),
      AdminSection.vehicles => AdminVehiclesView(
          vehicles: data.vehicles,
          searchQuery: _searchQuery,
          onToggleQrActive: widget.onToggleQrActive,
          onExportCsv: () => setState(() => _section = AdminSection.reports),
        ),
      AdminSection.users => AdminUsersView(
          users: data.users,
          totalUsersCount: data.totalUsersCount,
          searchQuery: _searchQuery,
        ),
      AdminSection.officers => AdminOfficersView(
          officers: data.officers,
          searchQuery: _searchQuery,
          onAddOfficer: widget.onAddOfficer,
        ),
      AdminSection.logs => AdminLogsView(
          logs: data.logs,
          searchQuery: _searchQuery,
          onExportCsv: () => setState(() => _section = AdminSection.reports),
        ),
      AdminSection.revenue => AdminRevenueView(
          data: data.revenue,
          searchQuery: _searchQuery,
          onExportCsv: () => setState(() => _section = AdminSection.reports),
        ),
      AdminSection.reports => AdminCsvExportView(
          options: data.csvOptions,
          onDownloadCsv: widget.onDownloadCsv,
        ),
    };

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 1320,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (context.isMobile) ...<Widget>[
              TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: AppStrings.adminSearchHint,
                  prefixIcon: const Icon(Icons.search, size: 18),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.mdAll,
                    borderSide: BorderSide(color: context.qpColors.cardBorder),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            sectionView,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data ?? AdminPanelViewData.demo();
    final qp = context.qpColors;
    final theme = Theme.of(context);
    final isWide = !context.isMobile;

    return AdaptiveScaffold(
      destinations: AppNavPresets.forRole(UserRole.admin),
      selectedIndex: _section.index,
      onDestinationSelected: (index) {
        setState(() => _section = AdminSection.values[index]);
      },
      roleLabel: AppStrings.roleAdmin,
      sectionTitle: AppStrings.navSectionMain,
      quickActionHeader: AppStrings.adminQuickActionHeader,
      quickAction: _buildSidebarQuickAction(data),
      sidebarFooter: _buildSidebarFooter(data),
      collapsedSidebarFooter: Center(
        child: CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.indigo500,
          child: Text(
            data.adminInitials,
            style: AppTypography.caption.copyWith(color: AppColors.neutral0),
          ),
        ),
      ),
      showDesktopAppBar: true,
      titleWidget: Text(
        '${AppStrings.appName}  /  ${_breadcrumbFor(_section)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.small.copyWith(
          color: qp.secondaryText,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: <Widget>[
        if (isWide)
          Center(
            child: SizedBox(
              width: 240,
              height: 38,
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                style: AppTypography.small.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                decoration: InputDecoration(
                  hintText: AppStrings.adminSearchHint,
                  hintStyle: AppTypography.caption.copyWith(
                    color: qp.mutedText,
                    fontWeight: FontWeight.w400,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    size: 18,
                    color: qp.mutedText,
                  ),
                  filled: true,
                  fillColor: qp.subtleSurface,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.pillAll,
                    borderSide: BorderSide(color: qp.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadius.pillAll,
                    borderSide: BorderSide(color: qp.cardBorder),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(width: AppSpacing.sm),
        if (isWide)
          const Center(child: AdminLivePill(label: AppStrings.adminLiveLabel)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Center(
            child: (widget.onOpenScan != null ||
                    widget.onOpenUserHome != null ||
                    widget.onSignOut != null)
                ? PopupMenuButton<String>(
                    key: const Key('admin_account_menu'),
                    tooltip: data.adminName,
                    onSelected: (value) {
                      switch (value) {
                        case 'scan':
                          widget.onOpenScan?.call();
                        case 'home':
                          widget.onOpenUserHome?.call();
                        case 'signout':
                          widget.onSignOut?.call();
                      }
                    },
                    itemBuilder: (menuContext) => <PopupMenuEntry<String>>[
                      if (widget.onOpenScan != null)
                        const PopupMenuItem<String>(
                          value: 'scan',
                          child: Row(
                            children: <Widget>[
                              Icon(Icons.qr_code_scanner, size: 18),
                              SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  AppStrings.adminSwitchToScan,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (widget.onOpenUserHome != null)
                        const PopupMenuItem<String>(
                          value: 'home',
                          child: Row(
                            children: <Widget>[
                              Icon(Icons.two_wheeler_outlined, size: 18),
                              SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  AppStrings.adminSwitchToHome,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if ((widget.onOpenScan != null ||
                              widget.onOpenUserHome != null) &&
                          widget.onSignOut != null)
                        const PopupMenuDivider(),
                      if (widget.onSignOut != null)
                        PopupMenuItem<String>(
                          value: 'signout',
                          child: Row(
                            children: <Widget>[
                              Icon(
                                Icons.logout,
                                size: 18,
                                color: qp.danger,
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  AppStrings.profileSignOutCta,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: qp.danger),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: qp.primarySoft,
                      child: Text(
                        data.adminInitials,
                        style: AppTypography.caption.copyWith(
                          color: theme.brightness == Brightness.dark
                              ? AppColors.blueSkySoft
                              : AppColors.primary500,
                        ),
                      ),
                    ),
                  )
                : CircleAvatar(
                    radius: 17,
                    backgroundColor: qp.primarySoft,
                    child: Text(
                      data.adminInitials,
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
      body: _buildBody(data),
    );
  }
}
