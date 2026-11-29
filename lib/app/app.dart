import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

/// Root widget aplikasi.
///
/// Diberi `const` sehingga tidak perlu `ConsumerWidget`.
/// Bila nanti butuh membaca provider global, ubah menjadi `ConsumerWidget`.
class QParkirApp extends StatelessWidget {
  const QParkirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: AppRouter.router,
    );
  }
}
