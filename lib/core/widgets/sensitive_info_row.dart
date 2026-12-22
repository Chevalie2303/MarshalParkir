import 'package:material_ui/material_ui.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_card.dart';

/// Item baris informasi yang dapat disensor untuk mencegah pengintipan layar.
@immutable
class SensitiveInfoItem {
  const SensitiveInfoItem({
    required this.label,
    required this.value,
    this.maskedLength = 10,
    this.isSensitive = true,
  });

  final String label;
  final String value;
  final int maskedLength;
  final bool isSensitive;
}

/// Kartu informasi terverifikasi dengan tombol toggle ikon mata (default tersensor).
class SensitiveInfoCard extends StatefulWidget {
  const SensitiveInfoCard({
    required this.title,
    required this.items,
    this.initialMasked = true,
    this.footer,
    super.key,
  });

  final String title;
  final List<SensitiveInfoItem> items;
  final bool initialMasked;
  final Widget? footer;

  @override
  State<SensitiveInfoCard> createState() => _SensitiveInfoCardState();
}

class _SensitiveInfoCardState extends State<SensitiveInfoCard> {
  late bool _isMasked;

  @override
  void initState() {
    super.initState();
    _isMasked = widget.initialMasked;
  }

  void _toggleVisibility() {
    setState(() => _isMasked = !_isMasked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;
    final hasSensitive = widget.items.any((item) => item.isSensitive);
    final tooltip =
        _isMasked ? AppStrings.showSensitiveData : AppStrings.hideSensitiveData;

    final toggleBg = _isMasked ? qp.primarySoft : scheme.primary;
    final toggleFg = _isMasked
        ? (isDark ? const Color(0xFFDBEAFE) : AppColors.primary500)
        : scheme.onPrimary;
    final toggleBorder = _isMasked ? qp.cardHighlightBorder : scheme.primary;

    return AppCard(
      elevated: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  widget.title,
                  style: AppTypography.fieldLabel.copyWith(
                    color: scheme.onSurface,
                    fontSize: 14,
                  ),
                ),
              ),
              if (hasSensitive)
                Semantics(
                  button: true,
                  toggled: !_isMasked,
                  label: tooltip,
                  child: Tooltip(
                    message: tooltip,
                    child: Material(
                      color: toggleBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.smAll,
                        side: BorderSide(color: toggleBorder),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _toggleVisibility,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: 44,
                          ),
                          child: Icon(
                            _isMasked
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: toggleFg,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < widget.items.length; i++) ...<Widget>[
            _SensitiveInfoRow(
              item: widget.items[i],
              isMasked: _isMasked,
            ),
            if (i < widget.items.length - 1) const Divider(),
          ],
          if (widget.footer != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            widget.footer!,
          ],
        ],
      ),
    );
  }
}

class _SensitiveInfoRow extends StatelessWidget {
  const _SensitiveInfoRow({
    required this.item,
    required this.isMasked,
  });

  final SensitiveInfoItem item;
  final bool isMasked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final displayValue =
        (isMasked && item.isSensitive) ? ('*' * item.maskedLength) : item.value;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: 2,
            child: Text(
              item.label,
              style: AppTypography.small.copyWith(color: qp.secondaryText),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 3,
            child: Text(
              displayValue,
              textAlign: TextAlign.end,
              style: AppTypography.small.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
