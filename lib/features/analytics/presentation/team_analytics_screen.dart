import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import '../../activity/services/roster_share_file.dart';
import '../domain/team_analytics.dart';
import '../domain/x_day_summary.dart';
import '../services/monthly_analytics_pdf_exporter.dart';
import 'analytics_balance_hero.dart';
import 'analytics_details.dart';
import 'monthly_analytics_view.dart';
import 'monthly_period_selector.dart';
import 'team_analytics_notice.dart';
import 'team_analytics_provider.dart';
import 'team_analytics_settings.dart';
import 'team_duty_report_view.dart';
import 'team_load_range_card.dart';
import 'team_monthly_duty_view.dart';

class TeamAnalyticsScreen extends ConsumerStatefulWidget {
  const TeamAnalyticsScreen({
    super.key,
    this.initialFilter,
    this.initialTab = 0,
  });

  final AnalyticsFilter? initialFilter;
  final int initialTab;

  @override
  ConsumerState<TeamAnalyticsScreen> createState() =>
      _TeamAnalyticsScreenState();
}

class _TeamAnalyticsScreenState extends ConsumerState<TeamAnalyticsScreen> {
  late AnalyticsFilter filter;
  late int selectedTab;
  AnalyticsFilter? dailyReturnFilter;
  bool _exportingPdf = false;

  @override
  void initState() {
    super.initState();
    selectedTab = widget.initialTab.clamp(0, 2);
    final now = DateTime.now();
    final format = DateFormat('yyyy-MM-dd');
    filter = widget.initialFilter ??
        AnalyticsFilter(
          start: format.format(DateTime(now.year, now.month)),
          end: format.format(DateTime(now.year, now.month + 1, 0)),
        );
  }

  void _change(AnalyticsFilter value) => setState(() {
        final previousDay = dailyReturnFilter;
        dailyReturnFilter = previousDay != null &&
                value.start == filter.start &&
                value.end == filter.end
            ? AnalyticsFilter(
                start: previousDay.start,
                end: previousDay.end,
                teamId: value.teamId,
                duty: value.duty,
                status: value.status,
              )
            : null;
        filter = value;
      });

  void _selectTab(int tab) => setState(() {
        if (tab == 1 && filter.start == filter.end) {
          dailyReturnFilter = filter;
          final date = analyticsDate(filter.start);
          filter = AnalyticsFilter(
            start: DateFormat('yyyy-MM-dd')
                .format(DateTime(date.year, date.month)),
            end: DateFormat('yyyy-MM-dd')
                .format(DateTime(date.year, date.month + 1, 0)),
            teamId: filter.teamId,
            duty: filter.duty,
            status: filter.status,
          );
        } else if (tab == 0 && dailyReturnFilter != null) {
          filter = dailyReturnFilter!;
          dailyReturnFilter = null;
        }
        selectedTab = tab;
      });

  void _settings() => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) =>
            TeamAnalyticsSettings(initialFilter: filter, onChanged: _change),
      );

  Future<void> _exportPdf(
    TeamAnalytics data,
    AnalyticsExecutiveSummary summary,
  ) async {
    if (_exportingPdf) return;
    final l10n = context.l10n;
    final box = context.findRenderObject() as RenderBox?;
    final origin =
        box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    setState(() => _exportingPdf = true);
    try {
      final bytes = await MonthlyAnalyticsPdfExporter.generate(
        data: data,
        summary: summary,
      );
      final file = await createRosterShareFile(
        'rapor_${summary.start}_${summary.end}.pdf',
        bytes,
      );
      await SharePlus.instance.share(ShareParams(
        files: [file],
        text: l10n.analyticsPdfShareText,
        sharePositionOrigin: origin,
      ));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.analyticsPdfExportFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _exportingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(teamAnalyticsProvider(filter));
    final loadedData = async.valueOrNull;
    final loadedSummary = loadedData == null
        ? null
        : AnalyticsExecutiveSummary.fromAnalytics(loadedData);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboardTeamAnalyticsTitle),
        actions: [
          IconButton(
            key: const ValueKey('analytics-watch-roster'),
            tooltip: l10n.analyticsWatchRosterTooltip,
            onPressed: () => AppNavigator.toWatchRoster(
              context,
              initialMonth: analyticsDate(filter.start),
            ),
            icon: const Icon(Icons.schedule_outlined),
          ),
          if (loadedData != null && loadedSummary != null)
            IconButton(
              key: const ValueKey('analytics-pdf-export'),
              tooltip: l10n.analyticsPdfSummaryTooltip,
              onPressed: _exportingPdf
                  ? null
                  : () => _exportPdf(loadedData, loadedSummary),
              icon: _exportingPdf
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf_outlined),
            ),
          IconButton(
            key: const ValueKey('analytics-settings'),
            tooltip: l10n.analyticsSettingsTooltip,
            onPressed: _settings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.analyticsLoadFailed),
              FilledButton.tonal(
                onPressed: () => ref.invalidate(teamAnalyticsProvider(filter)),
                child: Text(l10n.commonTryAgain),
              ),
            ],
          ),
        ),
        data: (data) {
          final summary =
              loadedSummary ?? AnalyticsExecutiveSummary.fromAnalytics(data);
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  _periodHeader(context, data),
                  const SizedBox(height: 10),
                  AnalyticsBalanceHero(summary: summary),
                  const SizedBox(height: 12),
                  _tabs(),
                  const SizedBox(height: 14),
                  if (selectedTab == 0) ...[
                    if (summary.teams.length > 1) ...[
                      TeamLoadRangeCard(summary: summary),
                      const SizedBox(height: 12),
                    ],
                    TeamDutyReportView(data: data),
                    TeamAnalyticsNotice(data: data),
                    Card(
                      child: ExpansionTile(
                        key: const ValueKey('report-advanced-charts'),
                        title: Text(l10n.analyticsAdvancedChartsTitle),
                        childrenPadding: const EdgeInsets.all(12),
                        children: [
                          MonthlyAnalyticsView(
                            data: data,
                            onFilterChanged: _change,
                          ),
                        ],
                      ),
                    ),
                  ] else if (selectedTab == 1) ...[
                    MonthlyAnalyticsView(data: data, onFilterChanged: _change),
                    Card(
                      child: ExpansionTile(
                        key: const ValueKey('monthly-legacy-detail'),
                        title: Text(l10n.analyticsTeamActivityDetailsTitle),
                        childrenPadding: const EdgeInsets.all(12),
                        children: [TeamMonthlyDutyView(data: data)],
                      ),
                    ),
                  ] else
                    AnalyticsDetails(data: data),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _periodHeader(BuildContext context, TeamAnalytics data) {
    final l10n = context.l10n;
    final periodText = filter.start == filter.end
        ? DateFormat('dd.MM.yyyy').format(analyticsDate(filter.start))
        : '${filter.start} — ${filter.end}';
    final hasActiveFilters = filter.teamId != null ||
        filter.duty != null ||
        filter.status != 'onaylandi';
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  periodText,
                  key: const ValueKey('analytics-selected-period'),
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (hasActiveFilters)
                  Text(
                    [
                      if (filter.teamId != null)
                        data.teams[filter.teamId] ??
                            l10n.analyticsSelectedTeamFallback,
                      if (filter.duty != null) filter.duty!,
                      if (filter.status != 'onaylandi')
                        filter.status == 'beklemede'
                            ? l10n.analyticsStatusPending
                            : l10n.analyticsStatusRejected,
                    ].join(' · '),
                    key: const ValueKey('analytics-active-filters'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            MonthlyPeriodSelector(filter: filter, onChanged: _change),
          ],
        ),
      ),
    );
  }

  Widget _tabs() {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final tab in [
            (0, 'overview', l10n.analyticsTabTeams),
            (1, 'monthly', l10n.analyticsTabMonthlyBreakdown),
            (2, 'details', l10n.analyticsTabRecordDetails),
          ])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                key: ValueKey('tab-${tab.$2}'),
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
                onSelected: (_) => _selectTab(tab.$1),
              ),
            ),
        ],
      ),
    );
  }
}
