import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';

/// Area pratinjau kamera scanner QR bergaya FigCraft dengan sudut neon & garis laser.
class ScanViewfinder extends StatelessWidget {
  const ScanViewfinder({
    this.cameraView,
    this.cameraUnavailable = false,
    this.flashEnabled = false,
    super.key,
  });

  final Widget? cameraView;
  final bool cameraUnavailable;
  final bool flashEnabled;

  @override
  Widget build(BuildContext context) {
    final showFallback = cameraUnavailable || cameraView == null;
    final bracketColor =
        flashEnabled ? AppColors.flashActive : AppColors.brandBlueLight;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300, maxHeight: 300),
          child: AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: flashEnabled
                    ? const Color(0xFF172038)
                    : AppColors.neutral900,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: bracketColor.withValues(alpha: 0.35),
                  width: 1.5,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: bracketColor.withValues(
                      alpha: flashEnabled ? 0.24 : 0.14,
                    ),
                    blurRadius: 28,
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (showFallback)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.videocam_off_outlined,
                            size: 36,
                            color: flashEnabled
                                ? AppColors.flashActive
                                : AppColors.brandBluePale,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Text(
                            AppStrings.scanCameraFallbackTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.neutral0,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          const Text(
                            AppStrings.scanCameraFallbackSubtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.neutral300,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    cameraView!,
                  // Sudut L-bracket neon sesuai `Petugas/Scan QR`.
                  IgnorePointer(
                    child: CustomPaint(
                      painter: _CornerBracketsPainter(color: bracketColor),
                    ),
                  ),
                  // Garis laser horizontal di tengah viewfinder.
                  if (!showFallback)
                    IgnorePointer(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: <Widget>[
                              Container(
                                height: 18,
                                decoration: const BoxDecoration(
                                  gradient: AppGradients.scanLaserGlow,
                                ),
                              ),
                              Container(
                                height: 3,
                                decoration: const BoxDecoration(
                                  gradient: AppGradients.scanLaserCore,
                                  borderRadius: AppRadius.pillAll,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          AppStrings.scanGuidePrimary,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.neutral0,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        const Text(
          AppStrings.scanGuideSecondary,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.neutral300),
        ),
      ],
    );
  }
}

class _CornerBracketsPainter extends CustomPainter {
  const _CornerBracketsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const inset = 18.0;
    const len = 34.0;
    const r = 12.0;

    const left = inset;
    const top = inset;
    final right = size.width - inset;
    final bottom = size.height - inset;

    // Kiri atas
    canvas.drawPath(
      Path()
        ..moveTo(left, top + len)
        ..lineTo(left, top + r)
        ..quadraticBezierTo(left, top, left + r, top)
        ..lineTo(left + len, top),
      paint,
    );
    // Kanan atas
    canvas.drawPath(
      Path()
        ..moveTo(right - len, top)
        ..lineTo(right - r, top)
        ..quadraticBezierTo(right, top, right, top + r)
        ..lineTo(right, top + len),
      paint,
    );
    // Kiri bawah
    canvas.drawPath(
      Path()
        ..moveTo(left, bottom - len)
        ..lineTo(left, bottom - r)
        ..quadraticBezierTo(left, bottom, left + r, bottom)
        ..lineTo(left + len, bottom),
      paint,
    );
    // Kanan bawah
    canvas.drawPath(
      Path()
        ..moveTo(right - len, bottom)
        ..lineTo(right - r, bottom)
        ..quadraticBezierTo(right, bottom, right, bottom - r)
        ..lineTo(right, bottom - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerBracketsPainter oldDelegate) =>
      oldDelegate.color != color;
}
