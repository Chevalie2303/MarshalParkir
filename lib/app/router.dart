import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/user_role.dart';
import '../core/widgets/widgets.dart';
import '../features/admin/presentation/admin_panel_page.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/register_page.dart';
import '../features/history/presentation/parking_history_page.dart';
import '../features/qr/presentation/vehicle_qr_page.dart';
import '../features/scan/presentation/officer_shell_page.dart';
import '../features/vehicle/presentation/user_shell_page.dart';
import '../features/vehicle/presentation/vehicle_registration_page.dart';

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

    if (currentRole == UserRole.officer &&
        (location == AppRouter.home ||
            location.startsWith('${AppRouter.home}/'))) {
      return AppRouter.scan;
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

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen<AuthSessionState>(authSessionProvider, (_, _) {
      notifyListeners();
    });
  }
}

/// Konfigurasi routing global QParkir.
class AppRouter {
  const AppRouter._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String registerVehicle = '/home/register-vehicle';
  static const String vehicleDetail = '/home/vehicle/:id';
  static const String scan = '/scan';
  static const String history = '/history';
  static const String admin = '/admin';

  static List<RouteBase> buildRoutes() => <RouteBase>[
        GoRoute(
          path: splash,
          builder: (context, state) => const Scaffold(
            body: SafeArea(child: AppLoadingView()),
          ),
        ),
        GoRoute(
          path: login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: register,
          builder: (context, state) => const RegisterPage(),
        ),
        GoRoute(
          path: home,
          builder: (context, state) => const UserShellPage(),
        ),
        GoRoute(
          path: registerVehicle,
          builder: (context, state) => const VehicleRegistrationPage(),
        ),
        GoRoute(
          path: vehicleDetail,
          builder: (context, state) => VehicleQrPage(
            vehicleId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: scan,
          builder: (context, state) => const OfficerShellPage(),
        ),
        GoRoute(
          path: history,
          builder: (context, state) => Consumer(
            builder: (context, ref, _) => ParkingHistoryPage(
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  final role =
                      ref.read(authSessionProvider).role ?? UserRole.user;
                  context.go(RoleRouteGuard.defaultHomeForRole(role));
                }
              },
            ),
          ),
        ),
        GoRoute(
          path: admin,
          builder: (context, state) => const AdminPanelPage(),
        ),
      ];

  static GoRouter get router => GoRouter(
        initialLocation: splash,
        routes: buildRoutes(),
      );
}

/// Provider `GoRouter` yang terintegrasi dengan [authSessionProvider] & [RoleRouteGuard].
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    initialLocation: AppRouter.splash,
    refreshListenable: refreshNotifier,
    routes: AppRouter.buildRoutes(),
    redirect: (context, state) {
      final session = ref.read(authSessionProvider);
      if (session.isLoading) {
        return state.matchedLocation == AppRouter.splash
            ? null
            : AppRouter.splash;
      }
      if (!session.isAuthenticated &&
          state.matchedLocation == AppRouter.splash) {
        return AppRouter.login;
      }
      return RoleRouteGuard.evaluate(
        location: state.matchedLocation,
        isAuthenticated: session.isAuthenticated,
        role: session.role,
      );
    },
  );
  ref.onDispose(router.dispose);
  return router;
});
