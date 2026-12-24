import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';

/// Nada warna semantik untuk banner informasi pada hasil scan atau form.
enum AppCalloutTone { info, success, warning, danger }

/// Tampilan state memuat dengan label jelas untuk pembaca layar.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({
    this.message = AppStrings.loadingDefault,
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    final qp = context.qpColors;

    return Semantics(
      liveRegion: true,
      label: message,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const CircularProgressIndicator(strokeWidth: 3),
              const SizedBox(height: AppSpacing.md),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.small.copyWith(color: qp.secondaryText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tampilan state kosong yang menjelaskan kondisi dan langkah berikutnya.
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({
    this.title = AppStrings.emptyDefaultTitle,
    this.subtitle = AppStrings.emptyDefaultSubtitle,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: qp.subtleSurface,
                  borderRadius: AppRadius.lgAll,
                ),
                child: Icon(icon, size: 28, color: qp.secondaryText),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.subtitle.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppTypography.small.copyWith(color: qp.mutedText),
              ),
              if (actionLabel != null && onAction != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  fullWidth: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Tampilan state error dengan penjelasan dan aksi coba lagi.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    this.title = AppStrings.errorDefaultTitle,
    this.message = AppStrings.errorDefaultMessage,
    this.retryLabel,
    this.onRetry,
    super.key,
  });

  final String title;
  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: qp.dangerContainer,
                  borderRadius: AppRadius.lgAll,
                ),
                child: Icon(
                  Icons.error_outline,
                  size: 28,
                  color: qp.danger,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.subtitle.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.small.copyWith(color: qp.secondaryText),
              ),
              if (onRetry != null) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: retryLabel ?? AppStrings.retryButton,
                  onPressed: onRetry,
                  variant: AppButtonVariant.secondary,
                  icon: Icons.refresh,
                  fullWidth: false,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Banner callout semantik untuk catatan hasil validasi atau informasi penting.
class AppCalloutBanner extends StatelessWidget {
  const AppCalloutBanner({
    required this.message,
    this.tone = AppCalloutTone.info,
    this.title,
    this.icon,
    super.key,
  });

  final String message;
  final AppCalloutTone tone;
  final String? title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;
    final spec = _resolveTone(qp, isDark);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: spec.background,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon ?? spec.icon, size: 20, color: spec.foreground),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (title != null) ...<Widget>[
                  Text(
                    title!,
                    style: AppTypography.fieldLabel.copyWith(
                      color: spec.foreground,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                Text(
                  message,
                  style: AppTypography.small.copyWith(
                    color: spec.foreground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _CalloutVisual _resolveTone(QParkirColors qp, bool isDark) {
    switch (tone) {
      case AppCalloutTone.info:
        return _CalloutVisual(
          icon: Icons.info_outline,
          foreground: isDark ? const Color(0xFFDBEAFE) : AppColors.primary600,
          background: qp.primarySoft,
        );
      case AppCalloutTone.success:
        return _CalloutVisual(
          icon: Icons.check_circle_outline,
          foreground: qp.success,
          background: qp.successContainer,
        );
      case AppCalloutTone.warning:
        return _CalloutVisual(
          icon: Icons.warning_amber_outlined,
          foreground: qp.warning,
          background: qp.warningContainer,
        );
      case AppCalloutTone.danger:
        return _CalloutVisual(
          icon: Icons.error_outline,
          foreground: qp.danger,
          background: qp.dangerContainer,
        );
    }
  }
}

class _CalloutVisual {
  const _CalloutVisual({
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final IconData icon;
  final Color foreground;
  final Color background;
}
