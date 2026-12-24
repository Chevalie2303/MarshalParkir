import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import 'home_view_data.dart';

/// Layar Beranda Pemilik Motor sesuai desain `Pengguna/Beranda` di FigCraft.
class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({
    this.data,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onAvatarTap,
    this.onOpenQrBanner,
    this.onAddVehicle,
    this.onOpenQuickQr,
    this.onOpenOfficerMode,
    this.onVehicleTap,
    this.onActivityTap,
    super.key,
  });

  final UserHomeViewData? data;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onOpenQrBanner;
  final VoidCallback? onAddVehicle;
  final VoidCallback? onOpenQuickQr;
  final VoidCallback? onOpenOfficerMode;
  final ValueChanged<HomeVehicleItem>? onVehicleTap;
  final VoidCallback? onActivityTap;

  Widget _buildHeroHeader(BuildContext context, UserHomeViewData home) {
    final insideCount = home.insideCount;
    final totalCount = home.vehicles.length;

    return Container(
      decoration: const BoxDecoration(
        gradient: AppGradients.heroHeader,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -54,
              right: -32,
              child: IgnorePointer(
                child: Container(
                  width: 196,
                  height: 196,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.neutral0.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -60,
              left: -28,
              child: IgnorePointer(
                child: Container(
                  width: 152,
                  height: 152,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.brandBlueLight.withValues(alpha: 0.16),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    home.greetingLabel ??
                                        AppStrings.homeGreetingPrefix,
                                    style: AppTypography.small.copyWith(
                                      color: AppColors.blueSkySoft,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    home.userName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.title.copyWith(
                                      color: AppColors.neutral0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Semantics(
                              button: true,
                              label: AppStrings.navProfile,
                              child: InkWell(
                                onTap: onAvatarTap,
                                customBorder: const CircleBorder(),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.neutral0
                                        .withValues(alpha: 0.18),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.neutral0
                                          .withValues(alpha: 0.35),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    home.userInitials,
                                    style: AppTypography.fieldLabel.copyWith(
                                      color: AppColors.neutral0,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Kartu kaca status parkir aktif & pintasan QR gerbang.
                        Material(
                          color: AppColors.neutral0.withValues(alpha: 0.14),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.xlAll,
                            side: BorderSide(
                              color: AppColors.neutral0.withValues(alpha: 0.28),
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: onOpenQrBanner,
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Row(
                                children: <Widget>[
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: AppColors.neutral0,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.qr_code_2,
                                      size: 28,
                                      color: AppColors.primary500,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.emerald50
                                                .withValues(alpha: 0.22),
                                            borderRadius: AppRadius.pillAll,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              const _MiniDot(
                                                color: Color(0xFF34D399),
                                              ),
                                              const SizedBox(width: 6),
                                              Flexible(
                                                child: Text(
                                                  '$insideCount ${AppStrings.homeInsideCountSuffix}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.emerald50,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          AppStrings.homeBannerTitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.neutral0,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '$totalCount ${AppStrings.homeBannerSubtitleSuffix}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.blueIce,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: AppColors.neutral0,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: <Widget>[
        Expanded(
          child: _QuickActionTile(
            label: AppStrings.homeQuickRegister,
            icon: Icons.add,
            iconBg: isDark ? AppColors.darkPrimarySoft : AppColors.primary50,
            iconFg: isDark ? AppColors.blueSkySoft : AppColors.primary500,
            onTap: onAddVehicle,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _QuickActionTile(
            label: AppStrings.homeQuickQr,
            icon: Icons.qr_code_2,
            iconBg: isDark ? const Color(0xFF3B2475) : AppColors.violetSoft,
            iconFg: isDark ? const Color(0xFFD8B4FE) : AppColors.violet600,
            onTap: onOpenQuickQr,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _QuickActionTile(
            label: AppStrings.homeQuickOfficer,
            icon: Icons.shield_outlined,
            iconBg: isDark ? AppColors.darkSuccessBg : AppColors.successBg,
            iconFg: isDark ? AppColors.darkSuccessFg : AppColors.success500,
            onTap: onOpenOfficerMode,
          ),
        ),
      ],
    );
  }

  Widget _buildVehicleCard(BuildContext context, HomeVehicleItem vehicle) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.darkPrimary : AppColors.primary500;

    return AppCard(
      elevated: true,
      highlighted: vehicle.insideNow,
      padding: EdgeInsets.zero,
      onTap: onVehicleTap == null ? null : () => onVehicleTap!(vehicle),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (vehicle.insideNow)
              Container(
                width: 4,
                margin: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: AppRadius.pillAll,
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            vehicle.plateNumber,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.plateNumber.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        AppStatusBadge(
                          status: vehicle.insideNow
                              ? QParkirStatus.allowed
                              : QParkirStatus.inactive,
                          label: vehicle.insideNow
                              ? AppStrings.homeVehicleInside
                              : AppStrings.homeVehicleOutside,
                          showIcon: false,
                          compact: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vehicle.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.small.copyWith(
                        color: qp.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Divider(height: 1),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            vehicle.statusNote,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: vehicle.insideNow
                                  ? qp.success
                                  : qp.secondaryText,
                              fontWeight: vehicle.insideNow
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          width: 36,
                          height: 30,
                          decoration: BoxDecoration(
                            color: vehicle.insideNow
                                ? qp.primarySoft
                                : qp.subtleSurface,
                            borderRadius: AppRadius.smAll,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.qr_code_2,
                            size: 18,
                            color: vehicle.insideNow
                                ? accentColor
                                : qp.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLastActivityCard(
    BuildContext context,
    HomeLastActivity activity,
  ) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isAllowed = activity.status == QParkirStatus.allowed;
    final iconBg = isAllowed ? qp.successContainer : qp.dangerContainer;
    final iconFg = isAllowed ? qp.success : qp.danger;

    return AppCard(
      elevated: true,
      onTap: onActivityTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: AppRadius.mdAll,
            ),
            alignment: Alignment.center,
            child: Icon(
              isAllowed
                  ? (activity.isEntry
                      ? Icons.arrow_downward
                      : Icons.arrow_upward)
                  : Icons.close,
              size: 20,
              color: iconFg,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  activity.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.fieldLabel.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  activity.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: qp.secondaryText,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppStatusBadge(
            status: activity.status,
            showIcon: false,
            compact: true,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: SafeArea(child: AppLoadingView()));
    }
    if (errorMessage != null && errorMessage!.isNotEmpty) {
      return Scaffold(
        body: SafeArea(
          child: AppErrorView(message: errorMessage!, onRetry: onRetry),
        ),
      );
    }
    final home = data;
    if (home == null) {
      return Scaffold(
        body: SafeArea(
          child: AppEmptyView(
            title: AppStrings.homeEmptyVehiclesTitle,
            subtitle: AppStrings.homeEmptyVehiclesSubtitle,
            icon: Icons.two_wheeler_outlined,
            actionLabel: onAddVehicle != null
                ? AppStrings.homeEmptyVehiclesCta
                : null,
            onAction: onAddVehicle,
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final qp = context.qpColors;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _buildHeroHeader(context, home),
            AdaptiveContentContainer(
              maxWidth: 960,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _buildQuickActions(context),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          AppStrings.homeMyVehiclesTitle,
                          style: AppTypography.subtitle.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (onAddVehicle != null)
                        TextButton(
                          onPressed: onAddVehicle,
                          child: Text(
                            AppStrings.homeAddVehicleLink,
                            style: AppTypography.fieldLabel.copyWith(
                              color: theme.brightness == Brightness.dark
                                  ? AppColors.darkPrimary
                                  : AppColors.primary500,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (home.vehicles.isEmpty)
                    AppCard(
                      child: AppEmptyView(
                        title: AppStrings.homeEmptyVehiclesTitle,
                        subtitle: AppStrings.homeEmptyVehiclesSubtitle,
                        icon: Icons.two_wheeler_outlined,
                        actionLabel: onAddVehicle != null
                            ? AppStrings.homeEmptyVehiclesCta
                            : null,
                        onAction: onAddVehicle,
                      ),
                    )
                  else
                    AdaptiveGrid(
                      mobileColumns: 1,
                      tabletColumns: 2,
                      desktopColumns: 2,
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.sm,
                      children: home.vehicles
                          .map((v) => _buildVehicleCard(context, v))
                          .toList(),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    AppStrings.homeLastActivityTitle,
                    style: AppTypography.subtitle.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (home.lastActivity != null)
                    _buildLastActivityCard(context, home.lastActivity!)
                  else
                    AppCard(
                      child: Text(
                        AppStrings.homeNoActivityText,
                        style: AppTypography.small.copyWith(
                          color: qp.mutedText,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.label,
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      elevated: true,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 12,
      ),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 18, color: iconFg),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniDot extends StatelessWidget {
  const _MiniDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
