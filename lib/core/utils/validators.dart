/// Normalisasi dan validasi nomor polisi Indonesia.
///
/// Aturan (`AGENT.md`): huruf besar, tanpa spasi berlebih, dan unik.
class PlateUtils {
  const PlateUtils._();

  /// "  b 1234   xyz " → "B 1234 XYZ"
  static String normalize(String raw) {
    return raw.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Dipakai untuk pencarian/indeks: "B 1234 XYZ" → "B1234XYZ".
  static String compact(String raw) => normalize(raw).replaceAll(' ', '');

  /// Validasi kasar format plat Indonesia, mis. "B 1234 XYZ".
  /// Tidak terlalu ketat agar tidak menolak plat lama/daerah khusus.
  static bool isValid(String raw) {
    final value = compact(raw);
    return RegExp(r'^[A-Z]{1,2}\d{1,4}[A-Z]{0,3}$').hasMatch(value);
  }
}

/// Normalisasi dan validasi nomor rangka (VIN).
class ChassisUtils {
  const ChassisUtils._();

  /// Huruf besar, tanpa spasi/pemisah. VIN tidak memakai I, O, Q.
  static String normalize(String raw) {
    return raw.trim().toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
  }

  static bool isValid(String raw) {
    return RegExp(r'^[A-HJ-NPR-Z0-9]{5,17}$').hasMatch(normalize(raw));
  }
}
