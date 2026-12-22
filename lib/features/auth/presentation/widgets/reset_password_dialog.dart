import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../auth_form_data.dart';

/// Membuka dialog permintaan tautan reset kata sandi.
Future<void> showResetPasswordDialog(
  BuildContext context, {
  String? initialEmail,
  Future<void> Function(String email)? onSubmit,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => ResetPasswordDialog(
      initialEmail: initialEmail,
      onSubmit: onSubmit,
    ),
  );
}

/// Dialog reset kata sandi sesuai frame `Overlay/Reset Sandi`.
class ResetPasswordDialog extends StatefulWidget {
  const ResetPasswordDialog({
    this.initialEmail,
    this.onSubmit,
    super.key,
  });

  final String? initialEmail;
  final Future<void> Function(String email)? onSubmit;

  @override
  State<ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<ResetPasswordDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  bool _submitting = false;
  bool _sent = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final callback = widget.onSubmit;
    if (callback == null || _submitting || _sent) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      await callback(_emailController.text.trim());
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _sent = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return PopScope(
      canPop: !_submitting,
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    AppStrings.authResetTitle,
                    style: AppTypography.title.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppStrings.authResetSubtitle,
                    style: AppTypography.small.copyWith(
                      color: qp.secondaryText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (_errorMessage != null) ...<Widget>[
                    AppCalloutBanner(
                      tone: AppCalloutTone.danger,
                      message: _errorMessage!,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (_sent) ...<Widget>[
                    const AppCalloutBanner(
                      tone: AppCalloutTone.success,
                      message: AppStrings.authResetSentMessage,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  AppTextField(
                    label: AppStrings.authEmailLabel,
                    hintText: AppStrings.authEmailHint,
                    isRequired: true,
                    enabled: !_submitting && !_sent,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.email],
                    validator: AuthValidators.validateEmail,
                    onFieldSubmitted: (_) => _handleSubmit(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: AppStrings.authResetCta,
                    isLoading: _submitting,
                    onPressed:
                        (widget.onSubmit == null || _sent) ? null : _handleSubmit,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: AppStrings.authClose,
                    variant: AppButtonVariant.neutral,
                    onPressed:
                        _submitting ? null : () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
