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
    super.key,
  });

  final String heroTitle;
  final String heroSubtitle;
  final Widget formContent;
  final List<String> highlights;

  static const LinearGradient _brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[AppColors.primary900, AppColors.primary500],
  );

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
            color: const Color(0xFFDBEAFE),
          ),
        ),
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
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: _brandGradient),
          child: Column(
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
                      DecoratedBox(
                        decoration:
                            const BoxDecoration(gradient: _brandGradient),
                        child: Padding(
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
                          child: DecoratedBox(
                            decoration:
                                const BoxDecoration(gradient: _brandGradient),
                            child: Padding(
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
