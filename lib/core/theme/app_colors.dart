import 'package:material_ui/material_ui.dart';

/// Palet warna resmi QParkir berdasarkan `designs/qparkir-app.figcraft`.
class AppColors {
  const AppColors._();

  // Brand / Primary
  static const Color primary500 = Color(0xFF1D4ED8);
  static const Color primary600 = Color(0xFF1E40AF);
  static const Color primary50 = Color(0xFFEFF6FF);
  static const Color primary200 = Color(0xFFBFDBFE);
  static const Color primary900 = Color(0xFF1E3A8A);

  // FigCraft Accent Tokens (`designs/qparkir-app.figcraft`)
  static const Color indigo500 = Color(0xFF4F46E5);
  static const Color violet600 = Color(0xFF6D28D9);
  static const Color brandViolet = Color(0xFF5B3DF5);
  static const Color teal600 = Color(0xFF0D9488);
  static const Color danger600 = Color(0xFFDC2626);
  static const Color warning400 = Color(0xFFD97706);
  static const Color flashActive = Color(0xFFFACC15);
  static const Color liveDot = Color(0xFF22C55E);
  static const Color violetSoft = Color(0xFFF3E8FF);
  static const Color indigoSoft = Color(0xFFEEF2FF);
  static const Color blueSkySoft = Color(0xFFDBEAFE);
  static const Color blueIce = Color(0xFFE0E7FF);
  static const Color emerald50 = Color(0xFFECFDF5);
  static const Color emerald700 = Color(0xFF047857);
  static const Color danger800 = Color(0xFF991B1B);
  static const Color warning800 = Color(0xFF92400E);
  static const Color brandBlueLight = Color(0xFF60A5FA);
  static const Color brandBlueMid = Color(0xFF3B82F6);
  static const Color brandBluePale = Color(0xFF93C5FD);

  // Semantic Status (Light)
  static const Color success500 = Color(0xFF15803D);
  static const Color successBg = Color(0xFFDCFCE7);
  static const Color danger500 = Color(0xFFB91C1C);
  static const Color dangerBg = Color(0xFFFEE2E2);
  static const Color warning500 = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFEF3C7);

  // Neutral (Slate scale)
  static const Color neutral900 = Color(0xFF0F172A);
  static const Color neutral700 = Color(0xFF334155);
  static const Color neutral500 = Color(0xFF64748B);
  static const Color neutral300 = Color(0xFFCBD5E1);
  static const Color neutral200 = Color(0xFFE2E8F0);
  static const Color neutral100 = Color(0xFFF1F5F9);
  static const Color neutral50 = Color(0xFFF8FAFC);
  static const Color neutral0 = Color(0xFFFFFFFF);

  // Operational Surfaces
  static const Color scannerCanvas = Color(0xFF080E1E);
  static const Color adminSidebar = Color(0xFF0B1224);

  // Dark Theme Equivalents (WCAG AA)
  static const Color darkScaffold = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceAlt = Color(0xFF273449);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkPrimary = Color(0xFF60A5FA);
  static const Color darkPrimaryHover = Color(0xFF93C5FD);
  static const Color darkPrimarySoft = Color(0xFF1E3A8A);
  static const Color darkSuccessFg = Color(0xFF86EFAC);
  static const Color darkSuccessBg = Color(0xFF14532D);
  static const Color darkDangerFg = Color(0xFFFCA5A5);
  static const Color darkDangerBg = Color(0xFF7F1D1D);
  static const Color darkWarningFg = Color(0xFFFDE68A);
  static const Color darkWarningBg = Color(0xFF78350F);
  static const Color darkNeutralBadgeFg = Color(0xFFCBD5E1);
  static const Color darkNeutralBadgeBg = Color(0xFF334155);
}

/// Token warna semantik tambahan untuk mode terang dan gelap.
@immutable
class QParkirColors extends ThemeExtension<QParkirColors> {
  const QParkirColors({
    required this.success,
    required this.successContainer,
    required this.danger,
    required this.dangerContainer,
    required this.warning,
    required this.warningContainer,
    required this.neutralBadgeFg,
    required this.neutralBadgeBg,
    required this.cardBorder,
    required this.cardHighlightBorder,
    required this.subtleSurface,
    required this.mutedText,
    required this.secondaryText,
    required this.primarySoft,
    required this.primaryHover,
    required this.disabledBg,
    required this.disabledFg,
  });

  final Color success;
  final Color successContainer;
  final Color danger;
  final Color dangerContainer;
  final Color warning;
  final Color warningContainer;
  final Color neutralBadgeFg;
  final Color neutralBadgeBg;
  final Color cardBorder;
  final Color cardHighlightBorder;
  final Color subtleSurface;
  final Color mutedText;
  final Color secondaryText;
  final Color primarySoft;
  final Color primaryHover;
  final Color disabledBg;
  final Color disabledFg;

  static const QParkirColors light = QParkirColors(
    success: AppColors.success500,
    successContainer: AppColors.successBg,
    danger: AppColors.danger500,
    dangerContainer: AppColors.dangerBg,
    warning: AppColors.warning500,
    warningContainer: AppColors.warningBg,
    neutralBadgeFg: AppColors.neutral700,
    neutralBadgeBg: AppColors.neutral100,
    cardBorder: AppColors.neutral200,
    cardHighlightBorder: AppColors.primary200,
    subtleSurface: AppColors.neutral100,
    mutedText: AppColors.neutral500,
    secondaryText: AppColors.neutral700,
    primarySoft: AppColors.primary50,
    primaryHover: AppColors.primary600,
    disabledBg: AppColors.neutral300,
    disabledFg: AppColors.neutral700,
  );

  static const QParkirColors dark = QParkirColors(
    success: AppColors.darkSuccessFg,
    successContainer: AppColors.darkSuccessBg,
    danger: AppColors.darkDangerFg,
    dangerContainer: AppColors.darkDangerBg,
    warning: AppColors.darkWarningFg,
    warningContainer: AppColors.darkWarningBg,
    neutralBadgeFg: AppColors.darkNeutralBadgeFg,
    neutralBadgeBg: AppColors.darkNeutralBadgeBg,
    cardBorder: AppColors.darkBorder,
    cardHighlightBorder: AppColors.darkPrimary,
    subtleSurface: AppColors.darkSurfaceAlt,
    mutedText: AppColors.darkNeutralBadgeFg,
    secondaryText: AppColors.neutral200,
    primarySoft: AppColors.darkPrimarySoft,
    primaryHover: AppColors.darkPrimaryHover,
    disabledBg: AppColors.darkBorder,
    disabledFg: AppColors.darkNeutralBadgeFg,
  );

  @override
  QParkirColors copyWith({
    Color? success,
    Color? successContainer,
    Color? danger,
    Color? dangerContainer,
    Color? warning,
    Color? warningContainer,
    Color? neutralBadgeFg,
    Color? neutralBadgeBg,
    Color? cardBorder,
    Color? cardHighlightBorder,
    Color? subtleSurface,
    Color? mutedText,
    Color? secondaryText,
    Color? primarySoft,
    Color? primaryHover,
    Color? disabledBg,
    Color? disabledFg,
  }) {
    return QParkirColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      neutralBadgeFg: neutralBadgeFg ?? this.neutralBadgeFg,
      neutralBadgeBg: neutralBadgeBg ?? this.neutralBadgeBg,
      cardBorder: cardBorder ?? this.cardBorder,
      cardHighlightBorder: cardHighlightBorder ?? this.cardHighlightBorder,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      mutedText: mutedText ?? this.mutedText,
      secondaryText: secondaryText ?? this.secondaryText,
      primarySoft: primarySoft ?? this.primarySoft,
      primaryHover: primaryHover ?? this.primaryHover,
      disabledBg: disabledBg ?? this.disabledBg,
      disabledFg: disabledFg ?? this.disabledFg,
    );
  }

  @override
  QParkirColors lerp(covariant ThemeExtension<QParkirColors>? other, double t) {
    if (other is! QParkirColors) return this;
    return QParkirColors(
      success: Color.lerp(success, other.success, t) ?? success,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t) ??
              successContainer,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      dangerContainer:
          Color.lerp(dangerContainer, other.dangerContainer, t) ??
              dangerContainer,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t) ??
              warningContainer,
      neutralBadgeFg:
          Color.lerp(neutralBadgeFg, other.neutralBadgeFg, t) ?? neutralBadgeFg,
      neutralBadgeBg:
          Color.lerp(neutralBadgeBg, other.neutralBadgeBg, t) ?? neutralBadgeBg,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t) ?? cardBorder,
      cardHighlightBorder:
          Color.lerp(cardHighlightBorder, other.cardHighlightBorder, t) ??
              cardHighlightBorder,
      subtleSurface:
          Color.lerp(subtleSurface, other.subtleSurface, t) ?? subtleSurface,
      mutedText: Color.lerp(mutedText, other.mutedText, t) ?? mutedText,
      secondaryText:
          Color.lerp(secondaryText, other.secondaryText, t) ?? secondaryText,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t) ?? primarySoft,
      primaryHover:
          Color.lerp(primaryHover, other.primaryHover, t) ?? primaryHover,
      disabledBg: Color.lerp(disabledBg, other.disabledBg, t) ?? disabledBg,
      disabledFg: Color.lerp(disabledFg, other.disabledFg, t) ?? disabledFg,
    );
  }
}

/// Akses singkat token warna semantik dari `BuildContext`.
extension QParkirColorsContext on BuildContext {
  QParkirColors get qpColors {
    final theme = Theme.of(this);
    return theme.extension<QParkirColors>() ??
        (theme.brightness == Brightness.dark
            ? QParkirColors.dark
            : QParkirColors.light);
  }
}

/// Gradien resmi QParkir yang diekstrak dari `designs/qparkir-app.figcraft`.
class AppGradients {
  const AppGradients._();

  static const LinearGradient primaryButton = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    stops: <double>[0.0, 0.5, 1.0],
    colors: <Color>[
      AppColors.primary500,
      AppColors.indigo500,
      AppColors.violet600,
    ],
  );

  static const LinearGradient heroHeader = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: <double>[0.0, 0.5, 1.0],
    colors: <Color>[
      AppColors.primary900,
      AppColors.primary500,
      AppColors.brandViolet,
    ],
  );

  static const LinearGradient loginHero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: <double>[0.0, 0.5, 1.0],
    colors: <Color>[
      AppColors.neutral900,
      AppColors.primary500,
      AppColors.brandViolet,
    ],
  );

  static const LinearGradient resultAllowed = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: <double>[0.0, 0.5, 1.0],
    colors: <Color>[
      AppColors.emerald700,
      AppColors.success500,
      AppColors.teal600,
    ],
  );

  static const LinearGradient resultRejected = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: <double>[0.0, 0.5, 1.0],
    colors: <Color>[
      AppColors.danger800,
      AppColors.danger500,
      AppColors.danger600,
    ],
  );

  static const LinearGradient resultInside = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: <double>[0.0, 0.5, 1.0],
    colors: <Color>[
      AppColors.warning800,
      AppColors.warning500,
      AppColors.warning400,
    ],
  );

  static const LinearGradient scanLaserGlow = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    stops: <double>[0.0, 0.5, 1.0],
    colors: <Color>[
      Color(0x0060A5FA),
      Color(0x993B82F6),
      Color(0x0060A5FA),
    ],
  );

  static const LinearGradient scanLaserCore = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    stops: <double>[0.0, 0.25, 0.5, 0.75, 1.0],
    colors: <Color>[
      Color(0x0093C5FD),
      Color(0xFF93C5FD),
      AppColors.neutral0,
      Color(0xFF93C5FD),
      Color(0x0093C5FD),
    ],
  );
}
