import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import 'profile_view_data.dart';
import 'widgets/privacy_uupdp_sheet.dart';

/// Layar Profil, Peran & Privasi UU PDP sesuai desain `Pengguna/Profil`.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    this.profile,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onOpenOfficerMode,
    this.onAddVehicle,
    this.onOpenAdminWeb,
    this.onOpenPrivacy,
    this.onNotificationsChanged,
    this.onSignOut,
    super.key,
  });

  final UserProfileViewData? profile;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenOfficerMode;
  final VoidCallback? onAddVehicle;
  final VoidCallback? onOpenAdminWeb;
  final VoidCallback? onOpenPrivacy;
  final ValueChanged<bool>? onNotificationsChanged;
  final VoidCallback? onSignOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late bool _notificationsEnabled;

  @override
  void initState() {
    super.initState();
    _notificationsEnabled = widget.profile?.notificationsEnabled ?? true;
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile?.notificationsEnabled !=
            widget.profile?.notificationsEnabled &&
        widget.profile != null) {
      _notificationsEnabled = widget.profile!.notificationsEnabled;
    }
  }

  void _toggleNotifications() {
    final next = !_notificationsEnabled;
    setState(() => _notificationsEnabled = next);
    widget.onNotificationsChanged?.call(next);
  }

  Widget _buildHeroHeader(UserProfileViewData profile) {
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
              top: -40,
              right: -30,
              child: IgnorePointer(
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.neutral0.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          AppStrings.profileTitle,
                          style: AppTypography.title.copyWith(
                            color: AppColors.neutral0,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: <Widget>[
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color:
                                    AppColors.neutral0.withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.neutral0
                                      .withValues(alpha: 0.45),
                                  width: 2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                profile.initials,
                                style: AppTypography.title.copyWith(
                                  color: AppColors.neutral0,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    profile.fullName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.subtitle.copyWith(
                                      color: AppColors.neutral0,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    profile.email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.small.copyWith(
                                      color: AppColors.blueSkySoft,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.neutral0
                                          .withValues(alpha: 0.18),
                                      borderRadius: AppRadius.pillAll,
                                    ),
                                    child: Text(
                                      profile.roleBadgeLabel ??
                                          AppStrings.profileVerifiedOwnerBadge,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.neutral0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return const Scaffold(body: SafeArea(child: AppLoadingView()));
    }
    if (widget.errorMessage != null && widget.errorMessage!.isNotEmpty) {
      return Scaffold(
        body: SafeArea(
          child: AppErrorView(
            message: widget.errorMessage!,
            onRetry: widget.onRetry,
          ),
        ),
      );
    }
    final profile = widget.profile;
    if (profile == null) {
      return const Scaffold(body: SafeArea(child: AppEmptyView()));
    }

    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _buildHeroHeader(profile),
            AdaptiveContentContainer(
              maxWidth: 720,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (widget.onOpenOfficerMode != null ||
                      widget.onAddVehicle != null ||
                      widget.onOpenAdminWeb != null) ...<Widget>[
                    Text(
                      AppStrings.profileRoleSectionHeader,
                      style: AppTypography.caption.copyWith(
                        color: qp.mutedText,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (widget.onOpenOfficerMode != null) ...<Widget>[
                      _ActionBannerCard(
                        icon: Icons.qr_code_scanner,
                        iconBg: AppColors.neutral900,
                        iconFg: AppColors.neutral0,
                        title: AppStrings.profileOfficerModeTitle,
                        subtitle: AppStrings.profileOfficerModeSubtitle,
                        highlighted: true,
                        onTap: widget.onOpenOfficerMode,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (widget.onAddVehicle != null) ...<Widget>[
                      _ActionBannerCard(
                        icon: Icons.add,
                        iconBg: isDark
                            ? AppColors.darkPrimarySoft
                            : AppColors.primary50,
                        iconFg: isDark
                            ? AppColors.blueSkySoft
                            : AppColors.primary500,
                        title: AppStrings.profileAddVehicleTitle,
                        subtitle: AppStrings.profileAddVehicleSubtitle,
                        onTap: widget.onAddVehicle,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    if (widget.onOpenAdminWeb != null) ...<Widget>[
                      _ActionBannerCard(
                        icon: Icons.shield_outlined,
                        iconBg: isDark
                            ? const Color(0xFF3B2475)
                            : AppColors.violetSoft,
                        iconFg: isDark
                            ? const Color(0xFFD8B4FE)
                            : AppColors.violet600,
                        title: AppStrings.profileAdminWebTitle,
                        subtitle: AppStrings.profileAdminWebSubtitle,
                        onTap: widget.onOpenAdminWeb,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  Text(
                    AppStrings.profileSettingsSectionHeader,
                    style: AppTypography.caption.copyWith(
                      color: qp.mutedText,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    elevated: true,
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        InkWell(
                          onTap: widget.onOpenPrivacy ??
                              () => showPrivacyUuPdpSheet(context),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    AppStrings.profilePrivacyTitle,
                                    style: AppTypography.fieldLabel.copyWith(
                                      color: theme.colorScheme.onSurface,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  color: qp.secondaryText,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        InkWell(
                          onTap: _toggleNotifications,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    AppStrings.profileNotifTitle,
                                    style: AppTypography.fieldLabel.copyWith(
                                      color: theme.colorScheme.onSurface,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                AppStatusBadge(
                                  status: _notificationsEnabled
                                      ? QParkirStatus.active
                                      : QParkirStatus.inactive,
                                  label: _notificationsEnabled
                                      ? AppStrings.statusActive
                                      : AppStrings.statusInactive,
                                  showIcon: false,
                                  compact: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Text(
                            AppStrings.profileVersionNote,
                            style: AppTypography.small.copyWith(
                              color: qp.mutedText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.onSignOut != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.lg),
                    Material(
                      color: qp.dangerContainer,
                      borderRadius: AppRadius.mdAll,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: widget.onSignOut,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 50),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: 12,
                          ),
                          child: Text(
                            AppStrings.profileSignOutCta,
                            style: AppTypography.buttonLabel.copyWith(
                              color: qp.danger,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBannerCard extends StatelessWidget {
  const _ActionBannerCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.title,
    required this.subtitle,
    this.highlighted = false,
    this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String title;
  final String subtitle;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return AppCard(
      elevated: true,
      highlighted: highlighted,
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: AppRadius.mdAll,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 22, color: iconFg),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.fieldLabel.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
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
          const SizedBox(width: AppSpacing.xs),
          Icon(
            Icons.chevron_right,
            color: highlighted
                ? (theme.brightness == Brightness.dark
                    ? AppColors.darkPrimary
                    : AppColors.primary500)
                : qp.mutedText,
          ),
        ],
      ),
    );
  }
}
