import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import 'history_view_data.dart';
import 'widgets/history_entry_card.dart';
import 'widgets/history_filter_bar.dart';

/// Layar riwayat parkir dengan ringkasan hitungan nyata, filter status, dan cari.
class ParkingHistoryScreen extends StatefulWidget {
  const ParkingHistoryScreen({
    required this.entries,
    this.isLoading = false,
    this.errorMessage,
    this.showSearch = false,
    this.averageDurationLabel,
    this.initialFilter = ParkingHistoryFilter.all,
    this.onRetry,
    this.onEntryTap,
    this.onBack,
    super.key,
  });

  final List<ParkingHistoryEntry> entries;
  final bool isLoading;
  final String? errorMessage;
  final bool showSearch;
  final String? averageDurationLabel;
  final ParkingHistoryFilter initialFilter;
  final VoidCallback? onRetry;
  final ValueChanged<ParkingHistoryEntry>? onEntryTap;
  final VoidCallback? onBack;

  @override
  State<ParkingHistoryScreen> createState() => _ParkingHistoryScreenState();
}

class _ParkingHistoryScreenState extends State<ParkingHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  late ParkingHistoryFilter _selectedFilter;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.initialFilter;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _selectedFilter = ParkingHistoryFilter.all;
      _searchQuery = '';
    });
  }

  List<ParkingHistoryEntry> get _filteredEntries {
    final q = _searchQuery.trim().toLowerCase();
    return widget.entries.where((entry) {
      final matchesFilter = switch (_selectedFilter) {
        ParkingHistoryFilter.all => true,
        ParkingHistoryFilter.entry => entry.type == ParkingLogType.entry,
        ParkingHistoryFilter.exit => entry.type == ParkingLogType.exit,
        ParkingHistoryFilter.rejected => entry.type == ParkingLogType.rejected,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return entry.plateNumber.toLowerCase().contains(q) ||
          entry.gateLabel.toLowerCase().contains(q);
    }).toList();
  }

  Map<String, List<ParkingHistoryEntry>> _groupByLabel(
    List<ParkingHistoryEntry> items,
  ) {
    final grouped = <String, List<ParkingHistoryEntry>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.groupLabel, () => <ParkingHistoryEntry>[]).add(
            item,
          );
    }
    return grouped;
  }

  Widget _buildSummaryGrid(BuildContext context) {
    final total = widget.entries.length;
    final entryCount =
        widget.entries.where((e) => e.type == ParkingLogType.entry).length;
    final exitCount =
        widget.entries.where((e) => e.type == ParkingLogType.exit).length;
    final rejectedCount =
        widget.entries.where((e) => e.type == ParkingLogType.rejected).length;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        gradient: AppGradients.heroHeader,
        borderRadius: AppRadius.lgAll,
        boxShadow: AppShadows.cardElevation(Theme.of(context).brightness),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '$total',
                    style: AppTypography.title.copyWith(
                      color: AppColors.neutral0,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    AppStrings.historySummaryTotal,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.blueSkySoft,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              color: AppColors.neutral0.withValues(alpha: 0.28),
            ),
            Expanded(
              child: widget.averageDurationLabel != null &&
                      widget.averageDurationLabel!.isNotEmpty
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          widget.averageDurationLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.title.copyWith(
                            color: AppColors.neutral0,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          AppStrings.historyAvgDurationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.blueSkySoft,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    )
                  : Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.xs,
                      children: <Widget>[
                        _StripMiniStat(
                          label: AppStrings.historySummaryEntry,
                          count: entryCount,
                        ),
                        _StripMiniStat(
                          label: AppStrings.historySummaryExit,
                          count: exitCount,
                        ),
                        _StripMiniStat(
                          label: AppStrings.historySummaryRejected,
                          count: rejectedCount,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (widget.isLoading) return const AppLoadingView();
    if (widget.errorMessage != null && widget.errorMessage!.isNotEmpty) {
      return AppErrorView(
        message: widget.errorMessage!,
        onRetry: widget.onRetry,
      );
    }
    if (widget.entries.isEmpty) {
      return const AppEmptyView(
        title: AppStrings.historyEmptyTitle,
        subtitle: AppStrings.historyEmptySubtitle,
        icon: Icons.history_outlined,
      );
    }

    final filtered = _filteredEntries;
    final grouped = _groupByLabel(filtered);
    final qp = context.qpColors;

    return SingleChildScrollView(
      child: AdaptiveContentContainer(
        maxWidth: 960,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              AppStrings.historyScreenSubtitle,
              style: AppTypography.small.copyWith(color: qp.secondaryText),
            ),
            const SizedBox(height: AppSpacing.md),
            _buildSummaryGrid(context),
            const SizedBox(height: AppSpacing.md),
            HistoryFilterBar(
              selectedFilter: _selectedFilter,
              onFilterChanged: (filter) =>
                  setState(() => _selectedFilter = filter),
              showSearch: widget.showSearch,
              searchController: _searchController,
              onSearchChanged: (value) => setState(() => _searchQuery = value),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (filtered.isEmpty)
              AppEmptyView(
                title: AppStrings.historyFilterEmptyTitle,
                subtitle: AppStrings.historyFilterEmptySubtitle,
                icon: Icons.filter_alt_off_outlined,
                actionLabel: AppStrings.historyResetFilterCta,
                onAction: _resetFilters,
              )
            else
              for (final group in grouped.entries) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(
                    group.key,
                    style: AppTypography.fieldLabel.copyWith(
                      color: qp.secondaryText,
                    ),
                  ),
                ),
                for (var i = 0; i < group.value.length; i++) ...<Widget>[
                  HistoryEntryCard(
                    entry: group.value[i],
                    onTap: widget.onEntryTap == null
                        ? null
                        : () => widget.onEntryTap!(group.value[i]),
                  ),
                  SizedBox(
                    height: i < group.value.length - 1
                        ? AppSpacing.sm
                        : AppSpacing.md,
                  ),
                ],
              ],
            if (_selectedFilter == ParkingHistoryFilter.rejected &&
                filtered.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              const AppCalloutBanner(
                tone: AppCalloutTone.danger,
                message: AppStrings.historyRejectedNotice,
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: widget.onBack == null
            ? null
            : BackButton(onPressed: widget.onBack),
        title: const Text(AppStrings.historyScreenTitle),
      ),
      body: SafeArea(child: _buildBody(context)),
    );
  }
}

class _StripMiniStat extends StatelessWidget {
  const _StripMiniStat({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          '$count',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.neutral0,
            height: 1.2,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.blueSkySoft,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
