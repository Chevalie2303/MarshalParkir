/// Breakpoint layout adaptif sesuai `AGENT.md` aturan #7.
class AppBreakpoints {
  const AppBreakpoints._();

  /// < 600 → mobile (bottom navigation)
  static const double mobile = 600;

  /// 600–1024 → tablet
  static const double tablet = 1024;

  /// > 1024 → desktop (side rail)
  static const double desktop = 1024;
}
