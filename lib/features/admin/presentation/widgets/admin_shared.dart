import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';

/// Kartu KPI Panel Admin dengan garis aksen atas & pil delta/keterangan.
class AdminKpiCard extends StatelessWidget {
  const AdminKpiCard({
    required this.label,
    required this.value,
    required this.pillText,
    required this.accentColor,
    required this.pillBg,
    required this.pillFg,
    super.key,
  });

  final String label;
  final String value;
  final String pillText;
  final Color accentColor;
  final Color pillBg;
  final Color pillFg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;

    return AppCard(
      elevated: true,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: AppRadius.lgAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(height: 4, color: accentColor),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: qp.secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.title.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Text(
                      pillText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: pillFg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pil filter yang dipakai di Data Motor, Riwayat Log, dan Pendapatan Admin.
class AdminFilterPill extends StatelessWidget {
  const AdminFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.activeColor,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;
    final fill = selected
        ? (activeColor ?? (isDark ? AppColors.darkPrimary : AppColors.primary500))
        : theme.colorScheme.surface;
    final fg = selected
        ? (isDark && activeColor == null
            ? AppColors.neutral900
            : AppColors.neutral0)
        : qp.secondaryText;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.pillAll,
          side: BorderSide(
            color: selected ? fill : qp.cardBorder,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Judul halaman standar untuk tiap sub-menu `Panel Admin Web`.
class AdminPageHeading extends StatelessWidget {
  const AdminPageHeading({
    required this.title,
    required this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          title,
          style: AppTypography.title.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: AppTypography.small.copyWith(color: qp.secondaryText),
        ),
      ],
    );

    if (trailing == null) return heading;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: AppSpacing.sm,
      spacing: AppSpacing.md,
      children: <Widget>[heading, trailing!],
    );
  }
}

/// Header tabel admin yang ringan dan konsisten di mode terang/gelap.
class AdminTableHeader extends StatelessWidget {
  const AdminTableHeader({required this.cells, super.key});

  final List<Widget> cells;

  @override
  Widget build(BuildContext context) {
    final qp = context.qpColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: qp.subtleSurface,
        borderRadius: AppRadius.smAll,
      ),
      child: Row(children: cells),
    );
  }
}

/// Label header kolom tabel huruf besar.
class AdminColLabel extends StatelessWidget {
  const AdminColLabel(this.text, {required this.width, super.key});

  final String text;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(
        text.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: context.qpColors.mutedText,
        ),
      ),
    );
  }
}

/// Pembungkus scroll horizontal agar tabel admin tidak pernah overflow di mobile.
class AdminScrollableTable extends StatelessWidget {
  const AdminScrollableTable({
    required this.minWidth,
    required this.child,
    super.key,
  });

  final double minWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth =
            constraints.maxWidth > minWidth ? constraints.maxWidth : minWidth;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: effectiveWidth, child: child),
        );
      },
    );
  }
}

/// Pil hijau kecil status tarif tetap atau indikator `Live`.
class AdminLivePill extends StatelessWidget {
  const AdminLivePill({
    required this.label,
    super.key,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    final qp = context.qpColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: qp.successContainer,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: qp.success.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.liveDot,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.caption.copyWith(color: qp.success),
          ),
        ],
      ),
    );
  }
}
