import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';

/// Dialog konfirmasi reusable untuk aksi sensitif QR (nonaktifkan / buat ulang).
class QrConfirmDialog extends StatelessWidget {
  const QrConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.isDestructive = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(AppStrings.vehicleCancelButton),
        ),
        FilledButton(
          key: const Key('qr_confirm_dialog_button'),
          style: isDestructive
              ? FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                )
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}

/// Deretan tombol aksi untuk menyimpan, menonaktifkan/mengaktifkan, dan
/// membuat ulang QR kendaraan.
class QrActionButtons extends StatelessWidget {
  const QrActionButtons({
    super.key,
    required this.isQrActive,
    required this.isBusy,
    required this.onSave,
    required this.onToggleActive,
    required this.onRegenerate,
  });

  final bool isQrActive;
  final bool isBusy;
  final VoidCallback onSave;
  final VoidCallback onToggleActive;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.icon(
          key: const Key('qr_save_button'),
          onPressed: isBusy ? null : onSave,
          icon: const Icon(Icons.download_outlined),
          label: Text(
            isBusy ? AppStrings.qrSavingLabel : AppStrings.qrSaveButton,
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          key: const Key('qr_toggle_active_button'),
          onPressed: isBusy ? null : onToggleActive,
          icon: Icon(
            isQrActive ? Icons.pause_circle_outline : Icons.play_circle_outline,
          ),
          label: Text(
            isQrActive
                ? AppStrings.qrDeactivateButton
                : AppStrings.qrActivateButton,
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          key: const Key('qr_regenerate_button'),
          onPressed: isBusy ? null : onRegenerate,
          icon: const Icon(Icons.autorenew),
          label: const Text(AppStrings.qrRegenerateButton),
        ),
      ],
    );
  }
}
