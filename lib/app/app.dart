import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/realtime/qparkir_realtime_sync.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/auth_controller.dart';
import 'router.dart';

/// Root widget aplikasi QParkir terhubung dengan Riverpod, `appRouterProvider`,
/// dan sinkronisasi status parkir real-time via Supabase Realtime.
class QParkirApp extends ConsumerStatefulWidget {
  const QParkirApp({super.key});

  @override
  ConsumerState<QParkirApp> createState() => _QParkirAppState();
}

class _QParkirAppState extends ConsumerState<QParkirApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        ref.read(authSessionProvider).isAuthenticated) {
      refreshActiveQParkirData(ref);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(qparkirRealtimeSyncProvider);
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
