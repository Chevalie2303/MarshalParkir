import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';

/// Area pratinjau kamera scanner QR dengan fallback saat kamera tidak tersedia.
class ScanViewfinder extends StatelessWidget {
  const ScanViewfinder({
    this.cameraView,
    this.cameraUnavailable = false,
    super.key,
  });

  final Widget? cameraView;
  final bool cameraUnavailable;

  @override
  Widget build(BuildContext context) {
    final showFallback = cameraUnavailable || cameraView == null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320, maxHeight: 320),
          child: AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF60A5FA), width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: showFallback
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.videocam_off_outlined,
                            size: 36,
                            color: Color(0xFF93C5FD),
                          ),
                          SizedBox(height: AppSpacing.sm),
                          Text(
                            AppStrings.scanCameraFallbackTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.neutral0,
                            ),
                          ),
                          SizedBox(height: AppSpacing.xs),
                          Text(
                            AppStrings.scanCameraFallbackSubtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFCBD5E1),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    )
                  : cameraView!,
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
          style: TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
        ),
      ],
    );
  }
}
