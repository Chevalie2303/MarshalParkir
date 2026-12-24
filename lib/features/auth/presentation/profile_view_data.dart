import 'package:material_ui/material_ui.dart';

/// Data tampilan untuk layar `Pengguna/Profil`.
@immutable
class UserProfileViewData {
  const UserProfileViewData({
    required this.fullName,
    required this.email,
    required this.initials,
    this.roleBadgeLabel,
    this.notificationsEnabled = true,
  });

  final String fullName;
  final String email;
  final String initials;
  final String? roleBadgeLabel;
  final bool notificationsEnabled;
}
