import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/responsive.dart';

/// Kerangka responsif untuk layar autentikasi (mobile, tablet, desktop).
class AuthShellLayout extends StatelessWidget {
  const AuthShellLayout({
    required this.heroTitle,
    required this.heroSubtitle,
    required this.formContent,
    this.highlights = const <String>[],
    this.heroBadgeLabel = AppStrings.authHeroBadge,
    super.key,
  });

  final String heroTitle;
  final String heroSubtitle;
  final Widget formContent;
  final List<String> highlights;
  final String? heroBadgeLabel;

  Widget _wrapHeroBackdrop(Widget child) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.loginHero),
      child: ClipRect(
        child: Stack(
          children: <Widget>[
            Positioned(
              top: -54,
              right: -46,
              child: IgnorePointer(
                child: Container(
                  width: 196,
                  height: 196,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.neutral0.withValues(alpha: 0.08),
                    border: Border.all(
                      color: AppColors.neutral0.withValues(alpha: 0.16),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -64,
              left: -38,
              child: IgnorePointer(
                child: Container(
                  width: 164,
                  height: 164,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.brandBlueLight.withValues(alpha: 0.16),
                  ),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (context.isMobile) return _buildMobile(context);
    if (context.isTablet) return _buildTablet(context);
    return _buildDesktop(context);
  }

  Widget _buildHeroContent({
    required bool large,
    required bool showHighlights,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.neutral0.withValues(alpha: 0.16),
                borderRadius: AppRadius.mdAll,
                border: Border.all(
                  color: AppColors.neutral0.withValues(alpha: 0.35),
                ),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.qr_code_2,
                size: 22,
                color: AppColors.neutral0,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              AppStrings.appName,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.neutral0,
              ),
            ),
          ],
        ),
        SizedBox(height: large ? AppSpacing.lg : AppSpacing.md),
        Text(
          heroTitle,
          style: (large ? AppTypography.display : AppTypography.title).copyWith(
            color: AppColors.neutral0,
          ),
        ),
        SizedBox(height: large ? AppSpacing.md : AppSpacing.sm),
        Text(
          heroSubtitle,
          style: (large ? AppTypography.body : AppTypography.small).copyWith(
            color: AppColors.blueSkySoft,
          ),
        ),
        if (heroBadgeLabel != null && heroBadgeLabel!.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.neutral0.withValues(alpha: 0.14),
              borderRadius: AppRadius.pillAll,
              border: Border.all(
                color: AppColors.neutral0.withValues(alpha: 0.28),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF34D399),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    heroBadgeLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.neutral0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (showHighlights && highlights.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          for (final item in highlights)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: Color(0xFFDBEAFE),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTypography.small.copyWith(
                        color: AppColors.neutral0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildMobile(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return Scaffold(
      backgroundColor: surface,
      body: SingleChildScrollView(
        child: _wrapHeroBackdrop(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _buildHeroContent(large: false, showHighlights: false),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: formContent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTablet(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: AppRadius.xlAll,
                  border: Border.all(color: qp.cardBorder),
                  boxShadow: AppShadows.cardElevation(theme.brightness),
                ),
                child: ClipRRect(
                  borderRadius: AppRadius.xlAll,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _wrapHeroBackdrop(
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: _buildHeroContent(
                            large: false,
                            showHighlights: false,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: formContent,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktop(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: AppRadius.xlAll,
                  border: Border.all(color: qp.cardBorder),
                  boxShadow: AppShadows.cardElevation(theme.brightness),
                ),
                child: ClipRRect(
                  borderRadius: AppRadius.xlAll,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(
                          flex: 5,
                          child: _wrapHeroBackdrop(
                            Padding(
                              padding: const EdgeInsets.all(AppSpacing.xl),
                              child: Center(
                                child: _buildHeroContent(
                                  large: true,
                                  showHighlights: true,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 6,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: formContent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
