import 'package:material_ui/material_ui.dart';

import '../constants/breakpoints.dart';
import '../theme/app_tokens.dart';
import '../utils/responsive.dart';

/// Wadah konten terpusat dengan padding adaptif mobile/tablet/desktop.
class AdaptiveContentContainer extends StatelessWidget {
  const AdaptiveContentContainer({
    required this.child,
    this.maxWidth = 1200,
    this.padding,
    super.key,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final effectivePadding = padding ??
        EdgeInsets.all(
          context.isMobile
              ? AppSpacing.md
              : context.isTablet
                  ? AppSpacing.lg
                  : AppSpacing.xl,
        );

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: effectivePadding,
          child: child,
        ),
      ),
    );
  }
}

/// Grid adaptif yang mengikuti lebar ruang tersedia tanpa rasio kaku.
class AdaptiveGrid extends StatelessWidget {
  const AdaptiveGrid({
    required this.children,
    this.mobileColumns = 1,
    this.tabletColumns = 2,
    this.desktopColumns = 3,
    this.spacing = AppSpacing.md,
    this.runSpacing = AppSpacing.md,
    super.key,
  });

  final List<Widget> children;
  final int mobileColumns;
  final int tabletColumns;
  final int desktopColumns;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final rawColumns = width < AppBreakpoints.mobile
            ? mobileColumns
            : width <= AppBreakpoints.desktop
                ? tabletColumns
                : desktopColumns;
        final columns = rawColumns < 1 ? 1 : rawColumns;
        final rowCount = (children.length / columns).ceil();

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (var row = 0; row < rowCount; row++) ...<Widget>[
              if (row > 0) SizedBox(height: runSpacing),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (var col = 0; col < columns; col++) ...<Widget>[
                    if (col > 0) SizedBox(width: spacing),
                    Expanded(
                      child: (row * columns + col) < children.length
                          ? children[row * columns + col]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
