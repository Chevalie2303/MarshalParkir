import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import 'auth_form_data.dart';
import 'widgets/auth_shell_layout.dart';

/// Layar pendaftaran akun pemilik motor baru.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    this.isLoading = false,
    this.errorMessage,
    this.onSubmit,
    this.onNavigateToLogin,
    super.key,
  });

  final bool isLoading;
  final String? errorMessage;
  final ValueChanged<RegisterFormData>? onSubmit;
  final VoidCallback? onNavigateToLogin;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (widget.isLoading || widget.onSubmit == null) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final phoneText = _phoneController.text.trim();
    widget.onSubmit!(
      RegisterFormData(
        fullName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: phoneText.isEmpty ? null : phoneText,
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return AuthShellLayout(
      heroTitle: AppStrings.authRegisterHeroTitle,
      heroSubtitle: AppStrings.authRegisterHeroSubtitle,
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
            Text(
              AppStrings.authRegisterTitle,
              style: AppTypography.title.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.authRegisterSubtitle,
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
              label: AppStrings.authFullNameLabel,
              hintText: AppStrings.authFullNameHint,
              isRequired: true,
              enabled: !widget.isLoading,
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.name],
              validator: AuthValidators.validateFullName,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: AppStrings.authEmailLabel,
              hintText: AppStrings.authEmailHint,
              isRequired: true,
              enabled: !widget.isLoading,
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.email],
              validator: AuthValidators.validateEmail,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: AppStrings.authPhoneOptionalLabel,
              hintText: AppStrings.authPhoneHint,
              enabled: !widget.isLoading,
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.telephoneNumber],
              validator: AuthValidators.validateOptionalPhone,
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
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.newPassword],
              validator: AuthValidators.validateRegisterPassword,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: AppStrings.authConfirmPasswordLabel,
              hintText: AppStrings.authConfirmPasswordHint,
              isRequired: true,
              enabled: !widget.isLoading,
              controller: _confirmController,
              obscureText: true,
              enableVisibilityToggle: true,
              textInputAction: TextInputAction.done,
              validator: (value) => AuthValidators.validateConfirmPassword(
                value,
                _passwordController.text,
              ),
              onFieldSubmitted: (_) => _handleSubmit(),
            ),
            const SizedBox(height: AppSpacing.md),
            const AppCalloutBanner(
              tone: AppCalloutTone.info,
              message: AppStrings.authRegisterPrivacyNote,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: AppStrings.authRegisterCta,
              isLoading: widget.isLoading,
              onPressed: widget.onSubmit == null ? null : _handleSubmit,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  AppStrings.authHaveAccountPrompt,
                  style: AppTypography.small.copyWith(color: qp.secondaryText),
                ),
                TextButton(
                  onPressed:
                      widget.isLoading ? null : widget.onNavigateToLogin,
                  child: const Text(AppStrings.authLoginLink),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
