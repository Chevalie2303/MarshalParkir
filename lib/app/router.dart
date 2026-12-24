import 'package:go_router/go_router.dart';

import '../core/constants/user_role.dart';

/// Guard berbasis role untuk [AppRouter] (`TASKS.md` Fase 1).
class RoleRouteGuard {
  const RoleRouteGuard._();

  /// Mengembalikan path redirect jika pengguna tidak terautentikasi atau
  /// tidak punya izin untuk [location]. Mengembalikan `null` bila diizinkan.
  static String? evaluate({
    required String location,
    required bool isAuthenticated,
    UserRole? role,
  }) {
    final isAuthPage =
        location == AppRouter.login || location == AppRouter.register;

    if (!isAuthenticated) {
      if (isAuthPage || location == AppRouter.splash) return null;
      return AppRouter.login;
    }

    final currentRole = role ?? UserRole.user;

    if (isAuthPage || location == AppRouter.splash) {
      return defaultHomeForRole(currentRole);
    }

    if (location.startsWith(AppRouter.admin) && !currentRole.canManage) {
      return defaultHomeForRole(currentRole);
    }

    if (location.startsWith(AppRouter.scan) && !currentRole.canScan) {
      return defaultHomeForRole(currentRole);
    }

    return null;
  }

  static String defaultHomeForRole(UserRole role) {
    return switch (role) {
      UserRole.admin => AppRouter.admin,
      UserRole.officer => AppRouter.scan,
      UserRole.user => AppRouter.home,
    };
  }
}

/// Konfigurasi routing global.
///
/// Route per fitur ditambahkan saat fitur dikerjakan.
/// Guard berdasarkan role dipasang di sini (lihat `TASKS.md` Fase 1).
class AppRouter {
  const AppRouter._();

  /// Path route — kumpulkan di satu tempat agar tidak ada typo antar fitur.
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String vehicleDetail = '/home/vehicle/:id';
  static const String scan = '/scan';
  static const String history = '/history';
  static const String admin = '/admin';

  static GoRouter get router => GoRouter(
        initialLocation: splash,
        routes: <RouteBase>[
          // Route diisi saat UI layar per fitur digabungkan.
        ],
        errorBuilder: (context, state) => throw UnimplementedError(
          'Route "${state.uri}" belum didefinisikan.',
        ),
      );
}
