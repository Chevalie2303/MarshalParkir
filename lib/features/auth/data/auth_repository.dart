import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_service.dart';
import '../../../core/constants/user_role.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/supabase_error_mapper.dart';

/// Profil pengguna dari tabel `public.users`.
class AppUserProfile {
  const AppUserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  factory AppUserProfile.fromJson(Map<String, dynamic> json) {
    return AppUserProfile(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? '',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      role: UserRole.fromString(json['role'] as String?),
    );
  }

  final String id;
  final String name;
  final String? email;
  final String? phone;
  final UserRole role;
}

/// Repository Autentikasi & Role (`public.users`).
class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AppUserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final profile = await getCurrentProfile();
      if (profile == null) throw const UnauthorizedFailure();
      return profile;
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<AppUserProfile> signUp({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      final res = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'name': name.trim(),
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        },
      );
      final user = res.user;
      if (user == null) {
        throw const ValidationFailure('Pendaftaran gagal. Silakan coba lagi.');
      }
      final profile = await getCurrentProfile();
      return profile ??
          AppUserProfile(
            id: user.id,
            name: name.trim(),
            email: email.trim(),
            phone: phone?.trim(),
            role: UserRole.user,
          );
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<AppUserProfile?> getCurrentProfile() async {
    final user = currentUser;
    if (user == null) return null;
    try {
      final row = await _client
          .from('users')
          .select('id, name, email, phone, role')
          .eq('id', user.id)
          .maybeSingle();
      if (row == null) return null;
      return AppUserProfile.fromJson(row);
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<UserRole?> getCurrentRole() async {
    final profile = await getCurrentProfile();
    return profile?.role;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(SupabaseService.supabaseClient);
});

final currentUserProfileProvider = FutureProvider<AppUserProfile?>((ref) async {
  return ref.watch(authRepositoryProvider).getCurrentProfile();
});
