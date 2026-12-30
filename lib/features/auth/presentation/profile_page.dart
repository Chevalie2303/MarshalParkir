import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/user_role.dart';
import 'auth_controller.dart';
import 'auth_screens.dart';

/// Menghitung inisial maksimal 2 huruf dari nama pengguna.
String initialsFromName(String raw) {
  final parts =
      raw.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return 'QP';
  if (parts.length == 1) {
    return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
}

/// Halaman Profil terhubung ke sesi aktif Supabase & navigasi berbasis peran.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({
    this.onOpenOfficerMode,
    super.key,
  });

  final VoidCallback? onOpenOfficerMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final profile = session.profile;
    final role = profile?.role ?? UserRole.user;

    final badgeLabel = switch (role) {
      UserRole.admin => 'Administrator Aktif',
      UserRole.officer => 'Petugas Gerbang Aktif',
      UserRole.user => AppStrings.profileVerifiedOwnerBadge,
    };

    return ProfileScreen(
      isLoading: session.isLoading,
      profile: profile == null
          ? null
          : UserProfileViewData(
              fullName: profile.name.isNotEmpty
                  ? profile.name
                  : (profile.email ?? AppStrings.roleUser),
              email: profile.email ?? (profile.phone ?? '-'),
              initials: initialsFromName(
                profile.name.isNotEmpty ? profile.name : (profile.email ?? 'QP'),
              ),
              roleBadgeLabel: badgeLabel,
            ),
      onAddVehicle: role == UserRole.officer
          ? null
          : () => context.push(AppRouter.registerVehicle),
      onOpenOfficerMode: role.canScan
          ? (onOpenOfficerMode ?? () => context.go(AppRouter.scan))
          : null,
      onOpenAdminWeb: role.canManage ? () => context.go(AppRouter.admin) : null,
      onSignOut: () async {
        await ref.read(authSessionProvider.notifier).signOut();
        if (context.mounted) context.go(AppRouter.login);
      },
    );
  }
}
