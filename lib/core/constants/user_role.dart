/// Enum role pengguna. Disimpan di tabel `users.role` (text) di Supabase.
enum UserRole {
  user,
  officer,
  admin;

  /// Nilai yang dipakai di kolom `users.role`.
  String get value => name;

  static UserRole fromString(String? raw) {
    return UserRole.values.firstWhere(
      (r) => r.name == raw,
      orElse: () => UserRole.user,
    );
  }

  bool get canScan => this == UserRole.officer || this == UserRole.admin;

  bool get canManage => this == UserRole.admin;
}
