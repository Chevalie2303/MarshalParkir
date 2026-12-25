import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/constants/app_strings.dart';
import '../domain/qr_token.dart';

/// Kartu tampilan QR kendaraan yang kontras tinggi agar mudah dipindai.
///
/// Menyediakan [qrBoundaryKey] opsional agar fitur simpan gambar dapat
/// menangkap area QR lewat `RepaintBoundary`.
class QrCodeCard extends StatelessWidget {
  const QrCodeCard({
    super.key,
    required this.info,
    this.qrBoundaryKey,
    this.qrSize = 220,
  });

  final VehicleQrInfo info;
  final GlobalKey? qrBoundaryKey;
  final double qrSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final qrBox = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Opacity(
        opacity: info.qrActive ? 1 : 0.25,
        child: QrImageView(
          key: const Key('qr_image_view'),
          data: info.qrToken,
          version: QrVersions.auto,
          size: qrSize,
          gapless: true,
          backgroundColor: Colors.white,
          errorCorrectionLevel: QrErrorCorrectLevel.M,
          semanticsLabel: AppStrings.qrSemanticsLabel,
        ),
      ),
    );

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              info.plateNumber,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              info.stnkName,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: <Widget>[
                _QrStatusBadge(
                  label: info.qrActive
                      ? AppStrings.vehicleQrActive
                      : AppStrings.vehicleQrInactive,
                  backgroundColor: info.qrActive
                      ? scheme.secondaryContainer
                      : scheme.errorContainer,
                  foregroundColor: info.qrActive
                      ? scheme.onSecondaryContainer
                      : scheme.onErrorContainer,
                ),
                _QrStatusBadge(
                  label: info.insideNow
                      ? AppStrings.vehicleStatusInside
                      : AppStrings.vehicleStatusOutside,
                  backgroundColor: info.insideNow
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHighest,
                  foregroundColor: info.insideNow
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (qrBoundaryKey != null)
              RepaintBoundary(key: qrBoundaryKey, child: qrBox)
            else
              qrBox,
            if (!info.qrActive) ...<Widget>[
              const SizedBox(height: 16),
              Container(
                key: const Key('qr_inactive_warning'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.block_outlined,
                      color: scheme.onErrorContainer,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppStrings.qrInactiveBanner,
                        style: TextStyle(color: scheme.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              AppStrings.qrPrivacyNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _QrStatusBadge extends StatelessWidget {
  const _QrStatusBadge({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foregroundColor, fontWeight: FontWeight.w600),
      ),
    );
  }
}
