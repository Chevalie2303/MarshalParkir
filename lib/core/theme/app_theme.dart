import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

/// Tema utama aplikasi QParkir berdasarkan `designs/qparkir-app.figcraft`.
class AppTheme {
  const AppTheme._();

  static ThemeData get light => _buildLight();

  static ThemeData get dark => _buildDark();

  static ThemeData _buildLight() {
    const scheme = ColorScheme.light(
      primary: AppColors.primary500,
      onPrimary: AppColors.neutral0,
      primaryContainer: AppColors.primary50,
      onPrimaryContainer: AppColors.primary600,
      secondary: AppColors.neutral700,
      onSecondary: AppColors.neutral0,
      secondaryContainer: AppColors.neutral100,
      onSecondaryContainer: AppColors.neutral900,
      error: AppColors.danger500,
      onError: AppColors.neutral0,
      errorContainer: AppColors.dangerBg,
      onErrorContainer: AppColors.danger500,
      surface: AppColors.neutral0,
      onSurface: AppColors.neutral900,
      onSurfaceVariant: AppColors.neutral500,
      surfaceContainerLowest: AppColors.neutral0,
      surfaceContainerLow: AppColors.neutral50,
      surfaceContainer: AppColors.neutral100,
      surfaceContainerHigh: AppColors.neutral200,
      outline: AppColors.neutral300,
      outlineVariant: AppColors.neutral200,
    );

    return _buildThemeData(scheme: scheme, qpColors: QParkirColors.light);
  }

  static ThemeData _buildDark() {
    const scheme = ColorScheme.dark(
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkScaffold,
      primaryContainer: AppColors.darkPrimarySoft,
      onPrimaryContainer: AppColors.neutral0,
      secondary: AppColors.darkNeutralBadgeFg,
      onSecondary: AppColors.darkScaffold,
      secondaryContainer: AppColors.darkSurfaceAlt,
      onSecondaryContainer: AppColors.neutral50,
      error: AppColors.darkDangerFg,
      onError: AppColors.darkScaffold,
      errorContainer: AppColors.darkDangerBg,
      onErrorContainer: AppColors.darkDangerFg,
      surface: AppColors.darkSurface,
      onSurface: AppColors.neutral50,
      onSurfaceVariant: AppColors.darkNeutralBadgeFg,
      surfaceContainerLowest: AppColors.darkScaffold,
      surfaceContainerLow: AppColors.darkScaffold,
      surfaceContainer: AppColors.darkSurface,
      surfaceContainerHigh: AppColors.darkSurfaceAlt,
      outline: AppColors.neutral500,
      outlineVariant: AppColors.darkBorder,
    );

    return _buildThemeData(scheme: scheme, qpColors: QParkirColors.dark);
  }

  static ThemeData _buildThemeData({
    required ColorScheme scheme,
    required QParkirColors qpColors,
  }) {
    final isDark = scheme.brightness == Brightness.dark;
    final scaffoldBg = isDark ? AppColors.darkScaffold : AppColors.neutral50;
    final inputFill = isDark ? AppColors.darkSurface : AppColors.neutral100;
    final errorBorderColor =
        isDark ? AppColors.darkDangerFg : AppColors.danger500;
    final textTheme = AppTypography.buildTextTheme(
      scheme.onSurface,
      qpColors.secondaryText,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[qpColors],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        titleTextStyle: AppTypography.subtitle.copyWith(
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: qpColors.cardBorder),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: qpColors.cardBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        hintStyle: AppTypography.body.copyWith(color: qpColors.mutedText),
        errorStyle: AppTypography.caption.copyWith(
          color: errorBorderColor,
          fontWeight: FontWeight.w500,
        ),
        helperStyle: AppTypography.caption.copyWith(
          color: qpColors.mutedText,
          fontWeight: FontWeight.w400,
        ),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: errorBorderColor, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: errorBorderColor, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: qpColors.cardBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 12,
            ),
          ),
          shape: const WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          ),
          textStyle:
              const WidgetStatePropertyAll<TextStyle>(AppTypography.buttonLabel),
          backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.disabled)) {
              return qpColors.disabledBg;
            }
            if (states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.hovered)) {
              return qpColors.primaryHover;
            }
            return scheme.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.disabled)) {
              return qpColors.disabledFg;
            }
            return scheme.onPrimary;
          }),
          overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.focused)) {
              return scheme.onPrimary.withValues(alpha: 0.16);
            }
            return null;
          }),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
          foregroundColor: isDark ? const Color(0xFFDBEAFE) : scheme.primary,
          backgroundColor: qpColors.primarySoft,
          side: BorderSide(color: scheme.primary, width: 1.5),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          textStyle: AppTypography.buttonLabel,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 12,
          ),
          foregroundColor: scheme.primary,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          textStyle: AppTypography.buttonLabel.copyWith(fontSize: 14),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: qpColors.primarySoft,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          final selected = states.contains(WidgetState.selected);
          final selectedColor =
              isDark ? const Color(0xFFDBEAFE) : scheme.primary;
          return AppTypography.caption.copyWith(
            color: selected ? selectedColor : qpColors.mutedText,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          final selected = states.contains(WidgetState.selected);
          final selectedColor =
              isDark ? const Color(0xFFDBEAFE) : scheme.primary;
          return IconThemeData(
            color: selected ? selectedColor : qpColors.mutedText,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark ? AppColors.darkScaffold : AppColors.adminSidebar,
        indicatorColor: AppColors.primary500.withValues(alpha: 0.25),
        selectedIconTheme: const IconThemeData(color: AppColors.neutral0),
        unselectedIconTheme: const IconThemeData(color: AppColors.neutral300),
        selectedLabelTextStyle: AppTypography.caption.copyWith(
          color: AppColors.neutral0,
        ),
        unselectedLabelTextStyle: AppTypography.caption.copyWith(
          color: AppColors.neutral300,
          fontWeight: FontWeight.w500,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
        titleTextStyle: AppTypography.subtitle.copyWith(
          color: scheme.onSurface,
        ),
        contentTextStyle: AppTypography.small.copyWith(
          color: qpColors.secondaryText,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.neutral900,
        contentTextStyle: AppTypography.small.copyWith(
          color: AppColors.neutral0,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
    );
  }
}
