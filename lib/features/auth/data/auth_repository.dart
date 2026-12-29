import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/supabase_service.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/user_role.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/supabase_error_mapper.dart';

/// Hasil pendaftaran akun baru (`requiresEmailConfirmation` saat Supabase memblokir sesi awal).
class SignUpResult {
  const SignUpResult({
    this.profile,
    required this.requiresEmailConfirmation,
  });

  final AppUserProfile? profile;
  final bool requiresEmailConfirmation;
}

/// Profil pengguna dari tabel `public.users`.
class AppUserProfile {
  const AppUserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.createdAt,
  });

  factory AppUserProfile.fromJson(Map<String, dynamic> json) {
    final createdRaw = json['created_at'] as String?;
    return AppUserProfile(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? '',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      role: UserRole.fromString(json['role'] as String?),
      createdAt: createdRaw != null ? DateTime.tryParse(createdRaw) : null,
    );
  }

  final String id;
  final String name;
  final String? email;
  final String? phone;
  final UserRole role;
  final DateTime? createdAt;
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
    final trimmed = email.trim();
    if (!trimmed.contains('@')) {
      throw const ValidationFailure(AppStrings.authErrPhoneLoginUnsupported);
    }
    try {
      await _client.auth.signInWithPassword(
        email: trimmed,
        password: password,
      );
      final profile = await getCurrentProfile();
      if (profile == null) throw const UnauthorizedFailure();
      return profile;
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  Future<SignUpResult> signUp({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final cleanPhone = phone?.trim();
    try {
      final res = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: <String, dynamic>{
          'name': name.trim(),
          if (cleanPhone != null && cleanPhone.isNotEmpty) 'phone': cleanPhone,
        },
      );
      final user = res.user;
      if (user == null) {
        throw const ValidationFailure('Pendaftaran gagal. Silakan coba lagi.');
      }
      if (res.session == null) {
        return const SignUpResult(requiresEmailConfirmation: true);
      }
      if (cleanPhone != null && cleanPhone.isNotEmpty) {
        try {
          await _client
              .from('users')
              .update(<String, dynamic>{'phone': cleanPhone})
              .eq('id', user.id);
        } catch (_) {
          // Best-effort agar pendaftaran tetap sukses bila kolom dikelola trigger server.
        }
      }
      final profile = await getCurrentProfile();
      final resolvedProfile = profile ??
          AppUserProfile(
            id: user.id,
            name: name.trim(),
            email: email.trim(),
            phone: (cleanPhone != null && cleanPhone.isNotEmpty)
                ? cleanPhone
                : null,
            role: UserRole.user,
          );
      return SignUpResult(
        profile: resolvedProfile,
        requiresEmailConfirmation: false,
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
          .select('id, name, email, phone, role, created_at')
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

  /// Ambil seluruh daftar pengguna (khusus `officer`/`admin` sesuai RLS).
  Future<List<AppUserProfile>> fetchAllUsers() async {
    try {
      final rows = await _client
          .from('users')
          .select('id, name, email, phone, role, created_at')
          .order('created_at', ascending: false);
      return rows.map(AppUserProfile.fromJson).toList();
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }

  /// Ubah peran pengguna (dilindungi trigger `guard_user_role` — hanya `admin`).
  Future<AppUserProfile> updateUserRole({
    required String userId,
    required UserRole role,
  }) async {
    try {
      final row = await _client
          .from('users')
          .update(<String, dynamic>{'role': role.name})
          .eq('id', userId)
          .select('id, name, email, phone, role, created_at')
          .single();
      return AppUserProfile.fromJson(row);
    } catch (e) {
      throw SupabaseErrorMapper.map(e);
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(SupabaseService.supabaseClient);
});

final currentUserProfileProvider = FutureProvider<AppUserProfile?>((ref) async {
  return ref.watch(authRepositoryProvider).getCurrentProfile();
});
