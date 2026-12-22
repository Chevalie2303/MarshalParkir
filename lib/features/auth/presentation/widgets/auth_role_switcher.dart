import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/user_role.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';

/// Pemilih peran Pemilik Motor vs Petugas Gerbang pada layar login.
class AuthRoleSwitcher extends StatelessWidget {
  const AuthRoleSwitcher({
    required this.selectedRole,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  final UserRole selectedRole;
  final ValueChanged<UserRole> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final trackColor = theme.brightness == Brightness.dark
        ? AppColors.darkScaffold
        : qp.subtleSurface;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _RoleOption(
              label: AppStrings.authRoleOwner,
              icon: Icons.two_wheeler_outlined,
              isSelected: selectedRole == UserRole.user,
              enabled: enabled,
              onTap: () => onChanged(UserRole.user),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _RoleOption(
              label: AppStrings.authRoleOfficer,
              icon: Icons.qr_code_scanner_outlined,
              isSelected: selectedRole == UserRole.officer,
              enabled: enabled,
              onTap: () => onChanged(UserRole.officer),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final fg = isSelected ? theme.colorScheme.onSurface : qp.secondaryText;

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: enabled,
      label: label,
      child: Material(
        color: isSelected ? theme.colorScheme.surface : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.smAll,
          side: BorderSide(
            color: isSelected ? qp.cardBorder : Colors.transparent,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: 10,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.fieldLabel.copyWith(
                        color: fg,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
