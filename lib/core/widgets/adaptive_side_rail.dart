import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'adaptive_nav_item.dart';

/// Navigasi samping untuk tablet/desktop (dan drawer mobile > 5 menu)
/// sesuai desain `Sidebar` pada `Admin/Dashboard`.
class AdaptiveSideRail extends StatelessWidget {
  const AdaptiveSideRail({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.isCollapsed = false,
    this.onToggleCollapse,
    this.onCloseDrawer,
    this.roleLabel,
    this.sectionTitle = AppStrings.navSectionMain,
    this.quickActionHeader,
    this.quickAction,
    this.footer,
    this.collapsedFooter,
    super.key,
  });

  static const double expandedWidth = 248.0;
  static const double collapsedWidth = 80.0;
  static const Color _borderColor = Color(0xFF1E293B);
  static const Color _activeFill = Color(0xFF10204C);
  static const Color _activeBorder = Color(0xFF3B82F6);
  static const Color _activeIcon = Color(0xFF60A5FA);
  static const Color _mutedInk = Color(0xFF94A3B8);
  static const Color _rolePillText = Color(0xFF93C5FD);

  final List<AppNavItem> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool isCollapsed;
  final VoidCallback? onToggleCollapse, onCloseDrawer;
  final String? roleLabel;
  final String sectionTitle;
  final String? quickActionHeader;
  final Widget? quickAction;
  final Widget? footer, collapsedFooter;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedContainer(
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: isCollapsed ? collapsedWidth : expandedWidth,
      decoration: const BoxDecoration(
        color: AppColors.adminSidebar,
        border: Border(right: BorderSide(color: _borderColor)),
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        final showExpanded = !isCollapsed && constraints.maxWidth >= 180;
        final activeFooter = showExpanded ? footer : collapsedFooter;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _buildHeader(showExpanded),
            const SizedBox(height: AppSpacing.sm),
            if (showExpanded)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.xs,
                ),
                child: Text(
                  sectionTitle.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w700,
                    letterSpacing: 0.4, color: _mutedInk,
                  ),
                ),
              ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(
                  horizontal: showExpanded ? 12 : AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                itemCount: destinations.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                itemBuilder: (_, index) => _SideRailItem(
                  item: destinations[index],
                  isSelected: index == selectedIndex,
                  isCollapsed: !showExpanded,
                  onTap: () => onSelected(index),
                ),
              ),
            ),
            if (showExpanded && quickAction != null) ...<Widget>[
              if (quickActionHeader != null && quickActionHeader!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  child: Text(
                    quickActionHeader!.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: _mutedInk,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, AppSpacing.md),
                child: quickAction!,
              ),
            ],
            if (activeFooter != null) ...<Widget>[
              const Divider(color: _borderColor, height: 1, thickness: 1),
              Padding(
                padding: EdgeInsets.all(showExpanded ? AppSpacing.md : AppSpacing.sm),
                child: activeFooter,
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildHeader(bool showExpanded) {
    final logoMark = Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        color: AppColors.primary500,
        borderRadius: AppRadius.mdAll,
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.qr_code_2, size: 20, color: AppColors.neutral0),
    );

    if (!showExpanded) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            logoMark,
            if (onToggleCollapse != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              _buildCollapseButton(),
            ],
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 8, 8),
      child: Row(
        children: <Widget>[
          logoMark,
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text(
                  AppStrings.appName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800,
                    color: AppColors.neutral0, height: 1.2,
                  ),
                ),
                if (roleLabel != null && roleLabel!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary500.withValues(alpha: 0.24),
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Text(
                      roleLabel!.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w700,
                        color: _rolePillText, height: 1.2,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onCloseDrawer != null)
            IconButton(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              tooltip: AppStrings.navCloseMenu,
              onPressed: onCloseDrawer,
              icon: const Icon(Icons.close, color: AppColors.neutral300),
            )
          else if (onToggleCollapse != null)
            _buildCollapseButton(),
        ],
      ),
    );
  }

  Widget _buildCollapseButton() {
    final tip = isCollapsed ? AppStrings.navExpandSidebar : AppStrings.navCollapseSidebar;
    return Semantics(
      button: true,
      toggled: isCollapsed,
      label: tip,
      child: IconButton(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        tooltip: tip,
        onPressed: onToggleCollapse,
        icon: Icon(
          isCollapsed ? Icons.chevron_right : Icons.chevron_left,
          color: AppColors.neutral300,
        ),
      ),
    );
  }
}

class _SideRailItem extends StatelessWidget {
  const _SideRailItem({
    required this.item, required this.isSelected,
    required this.isCollapsed, required this.onTap,
  });

  final AppNavItem item;
  final bool isSelected;
  final bool isCollapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = isSelected
        ? AdaptiveSideRail._activeIcon
        : AdaptiveSideRail._mutedInk;
    final textColor = isSelected ? AppColors.neutral0 : AppColors.neutral300;
    final iconData = isSelected ? (item.selectedIcon ?? item.icon) : item.icon;
    final badgeCount = item.badgeCount;
    final hasBadge = badgeCount != null && badgeCount > 0;
    final rowChild = isCollapsed
        ? Center(child: Icon(iconData, size: 22, color: iconColor))
        : Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: <Widget>[
                Icon(iconData, size: 20, color: iconColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14, height: 18 / 14,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                ),
                if (hasBadge) _buildBadge(badgeCount),
              ],
            ),
          );

    final Widget tile = Semantics(
      button: true,
      selected: isSelected,
      label: item.semanticLabel ?? item.label,
      child: Material(
        color: isSelected ? AdaptiveSideRail._activeFill : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(
            color: isSelected ? AdaptiveSideRail._activeBorder : Colors.transparent,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          hoverColor: const Color(0x14FFFFFF),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: rowChild,
          ),
        ),
      ),
    );
    return isCollapsed ? Tooltip(message: item.label, child: tile) : tile;
  }

  Widget _buildBadge(int count) => Container(
        margin: const EdgeInsets.only(left: AppSpacing.xs),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: const BoxDecoration(
          color: AppColors.danger500,
          borderRadius: AppRadius.pillAll,
        ),
        child: Text(
          count > 99 ? '99+' : '$count',
          style: const TextStyle(
            fontSize: 11, fontWeight: FontWeight.w700,
            color: AppColors.neutral0, height: 1.2,
          ),
        ),
      );
}
