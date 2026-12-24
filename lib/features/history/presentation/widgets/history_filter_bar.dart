import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/widgets.dart';
import '../history_view_data.dart';

/// Bar filter status dan kolom pencarian opsional pada layar riwayat parkir.
class HistoryFilterBar extends StatelessWidget {
  const HistoryFilterBar({
    required this.selectedFilter,
    required this.onFilterChanged,
    this.showSearch = false,
    this.searchController,
    this.onSearchChanged,
    super.key,
  });

  final ParkingHistoryFilter selectedFilter;
  final ValueChanged<ParkingHistoryFilter> onFilterChanged;
  final bool showSearch;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;

  static const List<MapEntry<ParkingHistoryFilter, String>> _filters =
      <MapEntry<ParkingHistoryFilter, String>>[
    MapEntry<ParkingHistoryFilter, String>(
      ParkingHistoryFilter.all,
      AppStrings.historyFilterAll,
    ),
    MapEntry<ParkingHistoryFilter, String>(
      ParkingHistoryFilter.entry,
      AppStrings.historyFilterEntry,
    ),
    MapEntry<ParkingHistoryFilter, String>(
      ParkingHistoryFilter.exit,
      AppStrings.historyFilterExit,
    ),
    MapEntry<ParkingHistoryFilter, String>(
      ParkingHistoryFilter.rejected,
      AppStrings.historyFilterRejected,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qp = context.qpColors;
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showSearch) ...<Widget>[
          AppTextField(
            label: AppStrings.historySearchLabel,
            hintText: AppStrings.historySearchHint,
            controller: searchController,
            onChanged: onSearchChanged,
            prefixIcon: const Icon(Icons.search),
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.search,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: _filters.map((entry) {
            final isSelected = selectedFilter == entry.key;
            final bg = isSelected
                ? (isDark ? AppColors.darkPrimary : AppColors.primary500)
                : theme.colorScheme.surface;
            final fg = isSelected
                ? (isDark ? AppColors.neutral900 : AppColors.neutral0)
                : qp.secondaryText;
            final border = isSelected
                ? (isDark ? AppColors.darkPrimary : AppColors.primary500)
                : qp.cardBorder;

            return Semantics(
              button: true,
              selected: isSelected,
              label: entry.value,
              child: Material(
                color: bg,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.pillAll,
                  side: BorderSide(color: border, width: isSelected ? 1.4 : 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onFilterChanged(entry.key),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (isSelected) ...<Widget>[
                            Icon(Icons.check, size: 16, color: fg),
                            const SizedBox(width: AppSpacing.xs),
                          ],
                          Text(
                            entry.value,
                            style: AppTypography.fieldLabel.copyWith(
                              color: fg,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
