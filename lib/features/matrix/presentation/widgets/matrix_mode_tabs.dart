import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/analytics/domain/x_day_summary.dart';
import 'package:personelapp2/features/analytics/presentation/personnel_x_view.dart';
import 'package:personelapp2/features/analytics/presentation/team_analytics_provider.dart';

class MatrixModeTabsBar extends StatelessWidget {
  const MatrixModeTabsBar({
    super.key,
    required this.selectedTab,
    required this.onSelectTab,
  });

  final int selectedTab;
  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: Row(
          children: [
            for (final tab in [
              (
                0,
                'grid',
                context.l10n.monthlyMatrixTabGrid,
                Icons.grid_on_rounded,
              ),
              (
                1,
                'x',
                context.l10n.monthlyMatrixTabXTracking,
                Icons.bar_chart_rounded,
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  key: ValueKey('matrix-tab-${tab.$2}'),
                  avatar: Icon(
                    tab.$4,
                    size: 16,
                    color: selectedTab == tab.$1
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                  label: Text(tab.$3),
                  selected: selectedTab == tab.$1,
                  selectedColor: scheme.primaryContainer,
                  checkmarkColor: scheme.onPrimaryContainer,
                  labelStyle: TextStyle(
                    color: selectedTab == tab.$1
                        ? scheme.onPrimaryContainer
                        : scheme.onSurface,
                    fontWeight: selectedTab == tab.$1
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                  onSelected: (_) => onSelectTab(tab.$1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class MatrixXTrackingTab extends ConsumerWidget {
  const MatrixXTrackingTab({
    super.key,
    required this.selectedMonth,
    required this.personnel,
    required this.squads,
    this.searchQuery = '',
  });

  final DateTime selectedMonth;
  final List<PersonelTableData> personnel;
  final List<TimTableData> squads;
  final String searchQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final start = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final end = DateTime(selectedMonth.year, selectedMonth.month + 1, 0);
    final fmt = DateFormat('yyyy-MM-dd');
    final filter = AnalyticsFilter(
      start: fmt.format(start),
      end: fmt.format(end),
    );
    final analyticsAsync = ref.watch(teamAnalyticsProvider(filter));
    return analyticsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('${context.l10n.commonError}: $err'),
        ),
      ),
      data: (data) {
        final summary = AnalyticsExecutiveSummary.fromAnalytics(data);
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              children: [
                PersonnelXView(
                  summary: summary,
                  personnel: personnel,
                  squads: squads,
                  showMatrixButton: false,
                  searchQuery: searchQuery,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
