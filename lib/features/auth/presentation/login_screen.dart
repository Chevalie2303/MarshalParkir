import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/user_role.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import 'auth_form_data.dart';
import 'widgets/auth_role_switcher.dart';
import 'widgets/auth_shell_layout.dart';
import 'widgets/reset_password_dialog.dart';

/// Layar masuk akun Pemilik Motor dan Petugas Gerbang sesuai desain QParkir.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    this.initialRole = UserRole.user,
    this.isLoading = false,
    this.errorMessage,
    this.onSubmit,
    this.onResetPassword,
    this.onNavigateToRegister,
    super.key,
  });

  final UserRole initialRole;
  final bool isLoading;
  final String? errorMessage;
  final ValueChanged<LoginFormData>? onSubmit;
  final Future<void> Function(String email)? onResetPassword;
  final VoidCallback? onNavigateToRegister;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  late UserRole _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole =
        widget.initialRole == UserRole.admin ? UserRole.officer : widget.initialRole;
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (widget.isLoading || widget.onSubmit == null) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    widget.onSubmit!(
      LoginFormData(
        identifier: _identifierController.text.trim(),
        password: _passwordController.text,
        role: _selectedRole,
      ),
    );
  }

  void _openResetDialog() {
    final current = _identifierController.text.trim();
    showResetPasswordDialog(
      context,
      initialEmail: AuthValidators.isValidEmail(current) ? current : null,
      onSubmit: widget.onResetPassword,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isOfficer = _selectedRole == UserRole.officer;

    return AuthShellLayout(
      heroTitle: isOfficer
          ? AppStrings.authOfficerHeroTitle
          : AppStrings.authOwnerHeroTitle,
      heroSubtitle: isOfficer
          ? AppStrings.authOfficerHeroSubtitle
          : AppStrings.authOwnerHeroSubtitle,
      highlights: const <String>[
        AppStrings.authHighlightQr,
        AppStrings.authHighlightStnk,
        AppStrings.authHighlightMulti,
      ],
      formContent: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AuthRoleSwitcher(
              selectedRole: _selectedRole,
              enabled: !widget.isLoading,
              onChanged: (role) => setState(() => _selectedRole = role),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              isOfficer
                  ? AppStrings.authLoginOfficerTitle
                  : AppStrings.authLoginOwnerTitle,
              style: AppTypography.title.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              isOfficer
                  ? AppStrings.authLoginOfficerSubtitle
                  : AppStrings.authLoginOwnerSubtitle,
              style: AppTypography.small.copyWith(color: qp.secondaryText),
            ),
            const SizedBox(height: AppSpacing.md),
            if (widget.errorMessage != null &&
                widget.errorMessage!.isNotEmpty) ...<Widget>[
              AppCalloutBanner(
                tone: AppCalloutTone.danger,
                message: widget.errorMessage!,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            AppTextField(
              label: AppStrings.authIdentifierLabel,
              hintText: AppStrings.authIdentifierHint,
              isRequired: true,
              enabled: !widget.isLoading,
              controller: _identifierController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[
                AutofillHints.username,
                AutofillHints.email,
              ],
              validator: AuthValidators.validateIdentifier,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: AppStrings.authPasswordLabel,
              hintText: AppStrings.authPasswordHint,
              isRequired: true,
              enabled: !widget.isLoading,
              controller: _passwordController,
              obscureText: true,
              enableVisibilityToggle: true,
              textInputAction: TextInputAction.done,
              autofillHints: const <String>[AutofillHints.password],
              validator: AuthValidators.validateLoginPassword,
              onFieldSubmitted: (_) => _handleSubmit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: widget.isLoading ? null : _openResetDialog,
                child: const Text(AppStrings.authForgotPassword),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: isOfficer
                  ? AppStrings.authLoginOfficerCta
                  : AppStrings.authLoginOwnerCta,
              isLoading: widget.isLoading,
              onPressed: widget.onSubmit == null ? null : _handleSubmit,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  AppStrings.authNoAccountPrompt,
                  style: AppTypography.small.copyWith(color: qp.secondaryText),
                ),
                TextButton(
                  onPressed:
                      widget.isLoading ? null : widget.onNavigateToRegister,
                  child: const Text(AppStrings.authRegisterLink),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
