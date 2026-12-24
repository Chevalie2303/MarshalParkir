import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/errors/app_failure.dart';
import 'auth_controller.dart';
import 'auth_screens.dart';

/// Halaman Daftar Akun terhubung ke Supabase Auth & `authSessionProvider`.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  bool _isSubmitting = false;
  String? _errorMessage;

  Future<void> _handleSubmit(RegisterFormData data) async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      final profile = await ref.read(authSessionProvider.notifier).signUp(
            name: data.fullName,
            email: data.email,
            phone: data.phone,
            password: data.password,
          );
      if (!mounted) return;
      context.go(RoleRouteGuard.defaultHomeForRole(profile.role));
    } on AppFailure catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Pendaftaran gagal. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RegisterScreen(
      isLoading: _isSubmitting,
      errorMessage: _errorMessage,
      onSubmit: _handleSubmit,
      onNavigateToLogin: () => context.go(AppRouter.login),
    );
  }
}
