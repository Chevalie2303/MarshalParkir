import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';

/// Menampilkan bottom sheet kepatuhan UU PDP sesuai `Overlay/Info Privasi UU PDP`.
Future<void> showPrivacyUuPdpSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const PrivacyUuPdpSheet(),
  );
}

/// Konten bottom sheet transparansi perlindungan data UU PDP & Supabase RLS.
class PrivacyUuPdpSheet extends StatelessWidget {
  const PrivacyUuPdpSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: qp.cardBorder,
                    borderRadius: AppRadius.pillAll,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: qp.primarySoft,
                      borderRadius: AppRadius.mdAll,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.shield_outlined,
                      color: isDark
                          ? AppColors.darkPrimary
                          : AppColors.primary500,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          AppStrings.privacySheetTitle,
                          style: AppTypography.subtitle.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          AppStrings.privacySheetSubtitle,
                          style: AppTypography.caption.copyWith(
                            color: qp.mutedText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _BulletLine(text: AppStrings.privacyPointQr, color: qp.secondaryText),
              const SizedBox(height: AppSpacing.sm),
              _BulletLine(
                text: AppStrings.privacyPointStorage,
                color: qp.secondaryText,
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: qp.successContainer,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.verified_user_outlined, size: 18, color: qp.success),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        AppStrings.privacyPointRls,
                        style: AppTypography.small.copyWith(
                          color: qp.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  backgroundColor: isDark
                      ? AppColors.darkPrimary
                      : AppColors.neutral900,
                  foregroundColor: isDark
                      ? AppColors.neutral900
                      : AppColors.neutral0,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.mdAll,
                  ),
                ),
                child: const Text(
                  AppStrings.privacySheetAcknowledge,
                  style: AppTypography.buttonLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  const _BulletLine({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Icon(Icons.circle, size: 6, color: AppColors.primary500),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppTypography.small.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
