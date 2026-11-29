import 'package:go_router/go_router.dart';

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
          // Route diisi saat Fase 1 dikerjakan.
        ],
        errorBuilder: (context, state) => throw UnimplementedError(
          'Route "${state.uri}" belum didefinisikan.',
        ),
      );
}
