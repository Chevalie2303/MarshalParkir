import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../utils/responsive.dart';
import 'adaptive_bottom_nav.dart';
import 'adaptive_nav_item.dart';
import 'adaptive_side_rail.dart';

/// Shell halaman adaptif untuk mobile (< 600), tablet (600-1024), dan desktop (> 1024).
class AdaptiveScaffold extends StatefulWidget {
  const AdaptiveScaffold({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.title,
    this.titleWidget,
    this.roleLabel,
    this.sectionTitle = AppStrings.navSectionMain,
    this.quickActionHeader,
    this.quickAction,
    this.actions,
    this.floatingActionButton,
    this.sidebarFooter,
    this.collapsedSidebarFooter,
    this.showMobileAppBar = true,
    this.showDesktopAppBar = false,
    this.initialRailCollapsed,
    super.key,
  }) : assert(destinations.length > 0, 'destinations tidak boleh kosong');

  final List<AppNavItem> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final String? title;
  final Widget? titleWidget;
  final String? roleLabel;
  final String sectionTitle;
  final String? quickActionHeader;
  final Widget? quickAction;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? sidebarFooter;
  final Widget? collapsedSidebarFooter;
  final bool showMobileAppBar;
  final bool showDesktopAppBar;
  final bool? initialRailCollapsed;

  @override
  State<AdaptiveScaffold> createState() => _AdaptiveScaffoldState();
}

class _AdaptiveScaffoldState extends State<AdaptiveScaffold> {
  bool? _userCollapsedOverride;

  @override
  void initState() {
    super.initState();
    _userCollapsedOverride = widget.initialRailCollapsed;
  }

  bool _effectiveCollapsed(BuildContext context) {
    return _userCollapsedOverride ?? context.isTablet;
  }

  void _toggleRailCollapse(BuildContext context) {
    final current = _effectiveCollapsed(context);
    setState(() => _userCollapsedOverride = !current);
  }

  @override
  Widget build(BuildContext context) {
    final safeIndex =
        widget.selectedIndex.clamp(0, widget.destinations.length - 1);

    if (context.isMobile) {
      return _buildMobileShell(context, safeIndex);
    }
    return _buildWideShell(context, safeIndex);
  }

  Widget _buildMobileShell(BuildContext context, int safeIndex) {
    final useDrawer = widget.destinations.length > 5;
    final hasHeaderContent =
        widget.title != null || (widget.actions?.isNotEmpty ?? false);

    if (useDrawer) {
      return Scaffold(
        appBar: AppBar(
          leadingWidth: 108,
          leading: Builder(
            builder: (scaffoldContext) => _LabeledMenuButton(
              onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
            ),
          ),
          title: widget.titleWidget ??
              (widget.title != null ? Text(widget.title!) : null),
          actions: widget.actions,
        ),
        drawer: Drawer(
          width: AdaptiveSideRail.expandedWidth,
          backgroundColor: AppColors.adminSidebar,
          child: SafeArea(
            child: Builder(
              builder: (drawerContext) => AdaptiveSideRail(
                destinations: widget.destinations,
                selectedIndex: safeIndex,
                roleLabel: widget.roleLabel,
                sectionTitle: widget.sectionTitle,
                quickActionHeader: widget.quickActionHeader,
                quickAction: widget.quickAction,
                footer: widget.sidebarFooter,
                onCloseDrawer: () => Navigator.of(drawerContext).pop(),
                onSelected: (index) {
                  Navigator.of(drawerContext).pop();
                  widget.onDestinationSelected(index);
                },
              ),
            ),
          ),
        ),
        body: widget.body,
        floatingActionButton: widget.floatingActionButton,
      );
    }

    return Scaffold(
      appBar: (widget.showMobileAppBar && hasHeaderContent)
          ? AppBar(
              title: widget.title != null ? Text(widget.title!) : null,
              actions: widget.actions,
            )
          : null,
      body: widget.body,
      floatingActionButton: widget.floatingActionButton,
      bottomNavigationBar: AdaptiveBottomNav(
        destinations: widget.destinations,
        selectedIndex: safeIndex,
        onSelected: widget.onDestinationSelected,
      ),
    );
  }

  Widget _buildWideShell(BuildContext context, int safeIndex) {
    final collapsed = _effectiveCollapsed(context);
    final showTopBar = widget.showDesktopAppBar ||
        widget.titleWidget != null ||
        widget.title != null ||
        (widget.actions?.isNotEmpty ?? false);

    return Scaffold(
      floatingActionButton: widget.floatingActionButton,
      body: Row(
        children: <Widget>[
          SafeArea(
            right: false,
            child: AdaptiveSideRail(
              destinations: widget.destinations,
              selectedIndex: safeIndex,
              isCollapsed: collapsed,
              roleLabel: widget.roleLabel,
              sectionTitle: widget.sectionTitle,
              quickActionHeader: widget.quickActionHeader,
              quickAction: widget.quickAction,
              footer: widget.sidebarFooter,
              collapsedFooter: widget.collapsedSidebarFooter,
              onToggleCollapse: () => _toggleRailCollapse(context),
              onSelected: widget.onDestinationSelected,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (showTopBar)
                  AppBar(
                    automaticallyImplyLeading: false,
                    title: widget.titleWidget ??
                        (widget.title != null ? Text(widget.title!) : null),
                    actions: widget.actions,
                  ),
                Expanded(child: widget.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LabeledMenuButton extends StatelessWidget {
  const _LabeledMenuButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Semantics(
      button: true,
      label: AppStrings.navOpenMenu,
      child: Tooltip(
        message: AppStrings.navOpenMenu,
        child: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs),
          child: InkWell(
            onTap: onPressed,
            borderRadius: AppRadius.mdAll,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 88),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.menu, size: 22, color: color),
                    const SizedBox(width: 6),
                    Text(
                      AppStrings.navMenuButton,
                      style: AppTypography.fieldLabel.copyWith(
                        color: color,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
