import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/errors/app_failure.dart';
import 'auth_controller.dart';
import 'auth_screens.dart';

/// Halaman Login terhubung ke Supabase Auth & `authSessionProvider`.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  bool _isSubmitting = false;
  String? _errorMessage;

  Future<void> _handleSubmit(LoginFormData data) async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final profile = await ref.read(authSessionProvider.notifier).signIn(
            email: data.identifier,
            password: data.password,
          );
      if (!mounted) return;
      context.go(RoleRouteGuard.defaultHomeForRole(profile.role));
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Gagal masuk. Periksa koneksi lalu coba lagi.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoginScreen(
      isLoading: _isSubmitting,
      errorMessage: _errorMessage,
      onSubmit: _handleSubmit,
      onResetPassword: (email) =>
          ref.read(authSessionProvider.notifier).resetPassword(email),
      onNavigateToRegister: () => context.go(AppRouter.register),
    );
  }
}
