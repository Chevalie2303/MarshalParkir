import 'package:material_ui/material_ui.dart';

import '../constants/breakpoints.dart';

/// Helper singkat untuk layout adaptif.
extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  bool get isMobile => screenWidth < AppBreakpoints.mobile;

  bool get isTablet =>
      screenWidth >= AppBreakpoints.mobile &&
      screenWidth <= AppBreakpoints.tablet;

  bool get isDesktop => screenWidth > AppBreakpoints.desktop;

  /// Mobile → bottom nav; tablet/desktop → side rail.
  bool get useSideRail => !isMobile;
}
