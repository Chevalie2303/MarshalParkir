import 'package:material_ui/material_ui.dart';

/// Skala spasi 4px sesuai variabel `Spasi & Radius` pada desain QParkir.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

/// Skala radius sudut sesuai variabel `Spasi & Radius` pada desain QParkir.
class AppRadius {
  const AppRadius._();

  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double pill = 999.0;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Skala tipografi sesuai halaman `Token -> Tipografi` pada desain QParkir.
class AppTypography {
  const AppTypography._();

  static const TextStyle display = TextStyle(
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle title = TextStyle(
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 18,
    height: 28 / 18,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle small = TextStyle(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle plateNumber = TextStyle(
    fontSize: 20,
    height: 24 / 20,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle buttonLabel = TextStyle(
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle fieldLabel = TextStyle(
    fontSize: 13,
    height: 16 / 13,
    fontWeight: FontWeight.w700,
  );

  static TextTheme buildTextTheme(Color primaryColor, Color secondaryColor) {
    return TextTheme(
      displaySmall: display.copyWith(color: primaryColor),
      headlineMedium: title.copyWith(color: primaryColor),
      headlineSmall: plateNumber.copyWith(color: primaryColor),
      titleLarge: title.copyWith(color: primaryColor),
      titleMedium: subtitle.copyWith(color: primaryColor),
      titleSmall: fieldLabel.copyWith(color: primaryColor),
      bodyLarge: body.copyWith(color: primaryColor),
      bodyMedium: small.copyWith(color: secondaryColor),
      bodySmall: caption.copyWith(
        color: secondaryColor,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: buttonLabel.copyWith(color: primaryColor),
      labelMedium: fieldLabel.copyWith(color: secondaryColor),
      labelSmall: caption.copyWith(color: secondaryColor),
    );
  }
}

/// Bayangan elevasi selektif untuk kartu yang memang perlu terangkat dari kanvas.
class AppShadows {
  const AppShadows._();

  static List<BoxShadow> cardElevation(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const <BoxShadow>[
        BoxShadow(
          color: Color(0x3D000000),
          offset: Offset(0, 6),
          blurRadius: 16,
        ),
      ];
    }
    return const <BoxShadow>[
      BoxShadow(
        color: Color(0x140F172A),
        offset: Offset(0, 8),
        blurRadius: 20,
      ),
    ];
  }
}
