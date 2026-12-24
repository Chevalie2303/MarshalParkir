import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qparkir/core/theme/app_colors.dart';
import 'package:qparkir/core/theme/app_theme.dart';
import 'package:qparkir/core/theme/app_tokens.dart';

void main() {
  group('AppTheme tokens', () {
    test('light theme menyimpan warna persis dari desain QParkir', () {
      final theme = AppTheme.light;
      final qp = theme.extension<QParkirColors>();

      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, const Color(0xFF1D4ED8));
      expect(theme.colorScheme.onSurface, const Color(0xFF0F172A));
      expect(theme.scaffoldBackgroundColor, const Color(0xFFF8FAFC));
      expect(qp, isNotNull);
      expect(qp!.success, const Color(0xFF15803D));
      expect(qp.danger, const Color(0xFFB91C1C));
      expect(qp.warning, const Color(0xFFB45309));
      expect(qp.primarySoft, const Color(0xFFEFF6FF));
      expect(qp.primaryHover, const Color(0xFF1E40AF));
    });

    test('dark theme melampirkan QParkirColors dan warna permukaan gelap', () {
      final theme = AppTheme.dark;
      final qp = theme.extension<QParkirColors>();

      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.darkScaffold);
      expect(theme.colorScheme.primary, AppColors.darkPrimary);
      expect(theme.colorScheme.surface, AppColors.darkSurface);
      expect(qp, isNotNull);
      expect(qp!.success, AppColors.darkSuccessFg);
      expect(qp.danger, AppColors.darkDangerFg);
      expect(qp.warning, AppColors.darkWarningFg);
    });

    test('skala spasi, radius, dan tipografi sesuai desain', () {
      expect(AppSpacing.xs, 4.0);
      expect(AppSpacing.sm, 8.0);
      expect(AppSpacing.md, 16.0);
      expect(AppSpacing.lg, 24.0);
      expect(AppSpacing.xl, 32.0);
      expect(AppSpacing.xxl, 48.0);

      expect(AppRadius.sm, 8.0);
      expect(AppRadius.md, 12.0);
      expect(AppRadius.lg, 16.0);
      expect(AppRadius.xl, 20.0);
      expect(AppRadius.pill, 999.0);

      expect(AppTypography.display.fontSize, 32);
      expect(AppTypography.title.fontSize, 24);
      expect(AppTypography.subtitle.fontSize, 18);
      expect(AppTypography.body.fontSize, 16);
      expect(AppTypography.small.fontSize, 14);
      expect(AppTypography.caption.fontSize, 12);
    });

    test('QParkirColors copyWith dan lerp bekerja', () {
      const overrideColor = Color(0xFF123456);
      final copied = QParkirColors.light.copyWith(success: overrideColor);
      expect(copied.success, overrideColor);
      expect(copied.danger, QParkirColors.light.danger);

      final start = QParkirColors.light.lerp(QParkirColors.dark, 0);
      final end = QParkirColors.light.lerp(QParkirColors.dark, 1);
      final mid = QParkirColors.light.lerp(QParkirColors.dark, 0.5);
      final same = QParkirColors.light.lerp(null, 0.5);

      expect(start.success, QParkirColors.light.success);
      expect(end.success, QParkirColors.dark.success);
      expect(
        mid.success,
        Color.lerp(AppColors.success500, AppColors.darkSuccessFg, 0.5),
      );
      expect(same.success, QParkirColors.light.success);
    });

    test('AppGradients menyimpan gradien persis dari desain FigCraft', () {
      expect(
        AppGradients.primaryButton.colors,
        const <Color>[
          Color(0xFF1D4ED8),
          Color(0xFF4F46E5),
          Color(0xFF6D28D9),
        ],
      );
      expect(
        AppGradients.heroHeader.colors,
        const <Color>[
          Color(0xFF1E3A8A),
          Color(0xFF1D4ED8),
          Color(0xFF5B3DF5),
        ],
      );
      expect(
        AppGradients.loginHero.colors,
        const <Color>[
          Color(0xFF0F172A),
          Color(0xFF1D4ED8),
          Color(0xFF5B3DF5),
        ],
      );
      expect(AppGradients.resultAllowed.colors.length, 3);
      expect(AppGradients.resultRejected.colors.length, 3);
      expect(AppGradients.resultInside.colors.length, 3);
      expect(AppGradients.scanLaserGlow.colors.length, 3);
      expect(AppGradients.scanLaserCore.colors.length, 5);
    });
  });
}
