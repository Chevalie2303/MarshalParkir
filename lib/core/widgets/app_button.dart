import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Varian tombol utama dalam design system QParkir.
enum AppButtonVariant { primary, secondary, neutral, danger }

/// Tombol reusable dengan tinggi minimal 48px dan dukungan state loading.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;
    final effectiveOnPressed = isLoading ? null : onPressed;
    final style = _resolveStyle(scheme, qp, isDark);

    final Widget content = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (isLoading) ...<Widget>[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(
                _spinnerColor(scheme, qp, isDark),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ] else if (icon != null) ...<Widget>[
          Icon(icon, size: 18),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );

    final usePrimaryGradient = variant == AppButtonVariant.primary &&
        !isDark &&
        effectiveOnPressed != null;

    final Widget button = switch (variant) {
      AppButtonVariant.primary => usePrimaryGradient
          ? DecoratedBox(
              decoration: const BoxDecoration(
                gradient: AppGradients.primaryButton,
                borderRadius: AppRadius.mdAll,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Color(0x384F46E5),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: effectiveOnPressed,
                style: style.copyWith(
                  backgroundColor:
                      const WidgetStatePropertyAll<Color>(Colors.transparent),
                  shadowColor:
                      const WidgetStatePropertyAll<Color>(Colors.transparent),
                  overlayColor: WidgetStateProperty.resolveWith<Color?>(
                    (states) {
                      if (states.contains(WidgetState.pressed)) {
                        return AppColors.neutral0.withValues(alpha: 0.16);
                      }
                      if (states.contains(WidgetState.hovered)) {
                        return AppColors.neutral0.withValues(alpha: 0.08);
                      }
                      return null;
                    },
                  ),
                ),
                child: content,
              ),
            )
          : FilledButton(
              onPressed: effectiveOnPressed,
              style: style,
              child: content,
            ),
      AppButtonVariant.danger => FilledButton(
          onPressed: effectiveOnPressed,
          style: style,
          child: content,
        ),
      AppButtonVariant.secondary || AppButtonVariant.neutral => OutlinedButton(
          onPressed: effectiveOnPressed,
          style: style,
          child: content,
        ),
    };

    return Semantics(
      button: true,
      enabled: effectiveOnPressed != null,
      label: semanticLabel ?? label,
      child: fullWidth
          ? SizedBox(width: double.infinity, child: button)
          : button,
    );
  }

  Color _spinnerColor(ColorScheme scheme, QParkirColors qp, bool isDark) {
    if (variant == AppButtonVariant.secondary ||
        variant == AppButtonVariant.neutral) {
      return isDark ? AppColors.neutral50 : scheme.primary;
    }
    return qp.disabledFg;
  }

  ButtonStyle _resolveStyle(
    ColorScheme scheme,
    QParkirColors qp,
    bool isDark,
  ) {
    const basePadding = WidgetStatePropertyAll<EdgeInsetsGeometry>(
      EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
    );
    const baseShape = WidgetStatePropertyAll<OutlinedBorder>(
      RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
    );
    const baseSize = WidgetStatePropertyAll<Size>(Size(48, 48));
    const baseTextStyle =
        WidgetStatePropertyAll<TextStyle>(AppTypography.buttonLabel);

    switch (variant) {
      case AppButtonVariant.primary:
        return ButtonStyle(
          minimumSize: baseSize,
          padding: basePadding,
          shape: baseShape,
          textStyle: baseTextStyle,
          backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.disabled)) return qp.disabledBg;
            if (states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.hovered)) {
              return qp.primaryHover;
            }
            return scheme.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.disabled)) return qp.disabledFg;
            return scheme.onPrimary;
          }),
        );
      case AppButtonVariant.secondary:
        final activeFg = isDark ? const Color(0xFFDBEAFE) : AppColors.primary500;
        final borderColor = isDark ? AppColors.darkPrimary : AppColors.primary500;
        return ButtonStyle(
          minimumSize: baseSize,
          padding: basePadding,
          shape: baseShape,
          textStyle: baseTextStyle,
          backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.disabled)) return qp.disabledBg;
            if (states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.hovered)) {
              return qp.primarySoft.withValues(alpha: isDark ? 0.85 : 0.7);
            }
            return qp.primarySoft;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.disabled)) return qp.disabledFg;
            return activeFg;
          }),
          side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
            if (states.contains(WidgetState.disabled)) {
              return BorderSide(color: qp.disabledBg);
            }
            return BorderSide(color: borderColor, width: 1.5);
          }),
        );
      case AppButtonVariant.neutral:
        final fillColor = isDark ? AppColors.darkSurface : AppColors.neutral0;
        final fgColor = isDark ? AppColors.neutral50 : AppColors.neutral900;
        final borderColor = isDark ? AppColors.neutral500 : AppColors.neutral300;
        return ButtonStyle(
          minimumSize: baseSize,
          padding: basePadding,
          shape: baseShape,
          textStyle: baseTextStyle,
          backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.disabled)) return qp.disabledBg;
            if (states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.hovered)) {
              return qp.subtleSurface;
            }
            return fillColor;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.disabled)) return qp.disabledFg;
            return fgColor;
          }),
          side: WidgetStateProperty.resolveWith<BorderSide?>((states) {
            if (states.contains(WidgetState.disabled)) {
              return BorderSide(color: qp.disabledBg);
            }
            return BorderSide(color: borderColor, width: 1.2);
          }),
        );
      case AppButtonVariant.danger:
        return ButtonStyle(
          minimumSize: baseSize,
          padding: basePadding,
          shape: baseShape,
          textStyle: baseTextStyle,
          backgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.disabled)) return qp.disabledBg;
            if (states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.hovered)) {
              return const Color(0xFF991B1B);
            }
            return AppColors.danger500;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
            if (states.contains(WidgetState.disabled)) return qp.disabledFg;
            return AppColors.neutral0;
          }),
        );
    }
  }
}
