import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/utils/responsive.dart';
import 'qr_display_controller.dart';
import 'widgets/qr_code_card.dart';

/// Layar untuk menampilkan QR parkir satu kendaraan.
class QrDisplayScreen extends ConsumerWidget {
  const QrDisplayScreen({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final qrAsync = ref.watch(qrDisplayControllerProvider(vehicleId));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.qrScreenTitle),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.vehicleListRefreshTooltip,
            onPressed: () => ref
                .read(qrDisplayControllerProvider(vehicleId).notifier)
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
                          .read(qrDisplayControllerProvider(vehicleId).notifier)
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
                    QrCodeCard(info: info),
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
