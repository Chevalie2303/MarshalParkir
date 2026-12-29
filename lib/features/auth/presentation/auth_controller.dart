import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/user_role.dart';
import '../data/auth_repository.dart';

/// Status sesi autentikasi & peran pengguna aktif di aplikasi QParkir.
class AuthSessionState {
  const AuthSessionState({
    this.isLoading = true,
    this.profile,
  });

  final bool isLoading;
  final AppUserProfile? profile;

  bool get isAuthenticated => profile != null;
  UserRole? get role => profile?.role;

  AuthSessionState copyWith({
    bool? isLoading,
    AppUserProfile? profile,
    bool clearProfile = false,
  }) {
    return AuthSessionState(
      isLoading: isLoading ?? this.isLoading,
      profile: clearProfile ? null : (profile ?? this.profile),
    );
  }
}

/// Controller Riverpod 3 untuk sinkronisasi sesi Supabase Auth & profil `public.users`.
class AuthSessionNotifier extends Notifier<AuthSessionState> {
  StreamSubscription<AuthState>? _subscription;

  @override
  AuthSessionState build() {
    final repo = ref.watch(authRepositoryProvider);
    _subscription?.cancel();
    _subscription = repo.authStateChanges.listen((event) {
      if (event.session == null) {
        state = const AuthSessionState(isLoading: false);
      } else {
        refreshProfile();
      }
    });
    ref.onDispose(() => _subscription?.cancel());

    Future.microtask(refreshProfile);
    return const AuthSessionState(isLoading: true);
  }

  Future<void> refreshProfile() async {
    final repo = ref.read(authRepositoryProvider);
    try {
      final profile = await repo.getCurrentProfile();
      state = AuthSessionState(isLoading: false, profile: profile);
    } catch (_) {
      state = const AuthSessionState(isLoading: false);
    }
  }

  Future<AppUserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final profile = await ref.read(authRepositoryProvider).signInWithEmail(
          email: email,
          password: password,
        );
    state = AuthSessionState(isLoading: false, profile: profile);
    return profile;
  }

  Future<SignUpResult> signUp({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final result = await ref.read(authRepositoryProvider).signUp(
          name: name,
          email: email,
          password: password,
          phone: phone,
        );
    if (!result.requiresEmailConfirmation && result.profile != null) {
      state = AuthSessionState(isLoading: false, profile: result.profile);
    } else {
      state = const AuthSessionState(isLoading: false);
    }
    return result;
  }

  Future<void> resetPassword(String email) {
    return ref.read(authRepositoryProvider).resetPassword(email);
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AuthSessionState(isLoading: false);
  }
}

final authSessionProvider =
    NotifierProvider<AuthSessionNotifier, AuthSessionState>(
  AuthSessionNotifier.new,
);
