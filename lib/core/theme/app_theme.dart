import 'package:material_ui/material_ui.dart';

/// Tema dasar aplikasi.
///
/// Nilai warna/ tipografi final menunggu design system dari Iqbal.
/// Struktur ini sengaja dipisah agar penggantian tema tidak menyentuh
/// widget lain.
class AppTheme {
  const AppTheme._();

  /// Warna seed sementara — ganti sesuai brand QParkir.
  static const Color _seedColor = Color(0xFF1E6F5C);

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
