import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';

/// Menampilkan dialog konfirmasi sebelum membuat ulang token QR.
Future<void> showRegenerateTokenDialog(
  BuildContext context, {
  required String currentToken,
  required Future<void> Function() onConfirm,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => RegenerateTokenDialog(
      currentToken: currentToken,
      onConfirm: onConfirm,
    ),
  );
}

/// Dialog konfirmasi buat ulang token QR sesuai frame `Overlay/Buat Ulang Token`.
class RegenerateTokenDialog extends StatefulWidget {
  const RegenerateTokenDialog({
    required this.currentToken,
    required this.onConfirm,
    super.key,
  });

  final String currentToken;
  final Future<void> Function() onConfirm;

  @override
  State<RegenerateTokenDialog> createState() => _RegenerateTokenDialogState();
}

class _RegenerateTokenDialogState extends State<RegenerateTokenDialog> {
  bool _submitting = false;
  String? _errorMessage;

  Future<void> _handleConfirm() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      await widget.onConfirm();
      if (!mounted) return;
      Navigator.of(context).pop();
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: qp.warningContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.warning_amber_outlined,
                      size: 30,
                      color: qp.warning,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.qrRegenDialogTitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.title.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${AppStrings.qrRegenDialogSubPrefix}${widget.currentToken}'
                  '${AppStrings.qrRegenDialogSubSuffix}',
                  textAlign: TextAlign.center,
                  style: AppTypography.small.copyWith(color: qp.secondaryText),
                ),
                if (_errorMessage != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  AppCalloutBanner(
                    tone: AppCalloutTone.danger,
                    message: _errorMessage!,
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: AppStrings.qrRegenConfirmCta,
                  variant: AppButtonVariant.danger,
                  isLoading: _submitting,
                  onPressed: _handleConfirm,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: AppStrings.qrCancelCta,
                  variant: AppButtonVariant.neutral,
                  onPressed:
                      _submitting ? null : () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Menampilkan dialog konfirmasi bahwa kartu QR telah disimpan.
Future<void> showQrSavedDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const QrSavedDialog(),
  );
}

/// Dialog konfirmasi simpan QR sesuai frame `Overlay/QR Tersimpan`.
class QrSavedDialog extends StatelessWidget {
  const QrSavedDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: qp.successContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_outline,
                    size: 30,
                    color: qp.success,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.qrSavedDialogTitle,
                textAlign: TextAlign.center,
                style: AppTypography.title.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                AppStrings.qrSavedDialogSubtitle,
                textAlign: TextAlign.center,
                style: AppTypography.small.copyWith(color: qp.secondaryText),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: AppStrings.qrDoneCta,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Menampilkan dialog konfirmasi untuk menonaktifkan / mengaktifkan kembali kartu QR.
Future<void> showQrToggleActiveDialog(
  BuildContext context, {
  required bool currentlyActive,
  required Future<void> Function() onConfirm,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => QrToggleActiveDialog(
      currentlyActive: currentlyActive,
      onConfirm: onConfirm,
    ),
  );
}

/// Dialog konfirmasi ubah status aktif QR milik pengguna.
class QrToggleActiveDialog extends StatefulWidget {
  const QrToggleActiveDialog({
    required this.currentlyActive,
    required this.onConfirm,
    super.key,
  });

  final bool currentlyActive;
  final Future<void> Function() onConfirm;

  @override
  State<QrToggleActiveDialog> createState() => _QrToggleActiveDialogState();
}

class _QrToggleActiveDialogState extends State<QrToggleActiveDialog> {
  bool _submitting = false;
  String? _errorMessage;

  Future<void> _handleConfirm() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      await widget.onConfirm();
      if (!mounted) return;
      Navigator.of(context).pop();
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
    final deactivating = widget.currentlyActive;

    return PopScope(
      canPop: !_submitting,
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: deactivating
                          ? qp.dangerContainer
                          : qp.successContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      deactivating
                          ? Icons.pause_circle_outline
                          : Icons.play_circle_outline,
                      size: 30,
                      color: deactivating ? qp.danger : qp.success,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  deactivating
                      ? AppStrings.qrDeactivateDialogTitle
                      : AppStrings.qrActivateDialogTitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.title.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  deactivating
                      ? AppStrings.qrDeactivateDialogMessage
                      : AppStrings.qrActivateDialogMessage,
                  textAlign: TextAlign.center,
                  style: AppTypography.small.copyWith(color: qp.secondaryText),
                ),
                if (_errorMessage != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  AppCalloutBanner(
                    tone: AppCalloutTone.danger,
                    message: _errorMessage!,
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: deactivating
                      ? AppStrings.qrDeactivateConfirmCta
                      : AppStrings.qrActivateConfirmCta,
                  variant: deactivating
                      ? AppButtonVariant.danger
                      : AppButtonVariant.primary,
                  isLoading: _submitting,
                  onPressed: _handleConfirm,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: AppStrings.qrCancelCta,
                  variant: AppButtonVariant.neutral,
                  onPressed:
                      _submitting ? null : () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
