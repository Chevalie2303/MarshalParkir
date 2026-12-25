import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/utils/responsive.dart';
import '../domain/qr_token.dart';
import 'qr_display_controller.dart';
import 'widgets/qr_action_dialogs.dart';
import 'widgets/qr_code_card.dart';

/// Layar QR parkir dengan aksi simpan gambar, nonaktifkan/aktifkan, dan buat
/// ulang token QR.
class QrDisplayScreen extends ConsumerStatefulWidget {
  const QrDisplayScreen({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  ConsumerState<QrDisplayScreen> createState() => _QrDisplayScreenState();
}

class _QrDisplayScreenState extends ConsumerState<QrDisplayScreen> {
  final _qrBoundaryKey = GlobalKey();
  bool _isBusy = false;
  String? _actionError;

  Future<void> _saveImage(VehicleQrInfo info) async {
    setState(() {
      _isBusy = true;
      _actionError = null;
    });

    try {
      final renderObject = _qrBoundaryKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        if (!mounted) return;
        setState(() {
          _isBusy = false;
          _actionError = AppStrings.qrSaveFailed;
        });
        return;
      }

      final image = await renderObject.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      final bytes = byteData?.buffer.asUint8List();
      if (bytes == null || bytes.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isBusy = false;
          _actionError = AppStrings.qrSaveFailed;
        });
        return;
      }

      final result = await ref
          .read(qrDisplayControllerProvider(widget.vehicleId).notifier)
          .saveQrPng(bytes: bytes, plateNumber: info.plateNumber);

      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _actionError = result.failure?.message;
      });

      if (result.savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${AppStrings.qrSaveSuccessPrefix}${result.savedPath}',
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _actionError = AppStrings.qrSaveFailed;
      });
    }
  }

  Future<void> _toggleActive(VehicleQrInfo info) async {
    final nextActive = !info.qrActive;
    if (!nextActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => const QrConfirmDialog(
          title: AppStrings.qrDeactivateDialogTitle,
          message: AppStrings.qrDeactivateDialogMessage,
          confirmLabel: AppStrings.qrDeactivateButton,
          isDestructive: true,
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    setState(() {
      _isBusy = true;
      _actionError = null;
    });

    final failure = await ref
        .read(qrDisplayControllerProvider(widget.vehicleId).notifier)
        .setQrActive(nextActive);

    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _actionError = failure?.message;
    });

    if (failure == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nextActive
                ? AppStrings.qrActivateSuccess
                : AppStrings.qrDeactivateSuccess,
          ),
        ),
      );
    }
  }

  Future<void> _regenerate() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const QrConfirmDialog(
        title: AppStrings.qrRegenerateDialogTitle,
        message: AppStrings.qrRegenerateDialogMessage,
        confirmLabel: AppStrings.qrRegenerateButton,
        isDestructive: true,
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _isBusy = true;
      _actionError = null;
    });

    final failure = await ref
        .read(qrDisplayControllerProvider(widget.vehicleId).notifier)
        .regenerateToken();

    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _actionError = failure?.message;
    });

    if (failure == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.qrRegenerateSuccess)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final qrAsync = ref.watch(qrDisplayControllerProvider(widget.vehicleId));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.qrScreenTitle),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.vehicleListRefreshTooltip,
            onPressed: _isBusy
                ? null
                : () => ref
                      .read(
                        qrDisplayControllerProvider(widget.vehicleId).notifier,
                      )
                      .refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: qrAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.error_outline, size: 48, color: scheme.error),
                    const SizedBox(height: 12),
                    Text(
                      error is AppFailure
                          ? error.message
                          : const UnknownFailure().message,
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      key: const Key('qr_retry_button'),
                      onPressed: () => ref
                          .read(
                            qrDisplayControllerProvider(widget.vehicleId)
                                .notifier,
                          )
                          .refresh(),
                      icon: const Icon(Icons.refresh),
                      label: const Text(AppStrings.vehicleListRetryButton),
                    ),
                  ],
                ),
              ),
            ),
          ),
          data: (info) => Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(context.isMobile ? 16 : 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      AppStrings.qrSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    if (_actionError != null) ...<Widget>[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.errorContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _actionError!,
                          style: TextStyle(color: scheme.onErrorContainer),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    QrCodeCard(info: info, qrBoundaryKey: _qrBoundaryKey),
                    const SizedBox(height: 16),
                    QrActionButtons(
                      isQrActive: info.qrActive,
                      isBusy: _isBusy,
                      onSave: () => _saveImage(info),
                      onToggleActive: () => _toggleActive(info),
                      onRegenerate: _regenerate,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
