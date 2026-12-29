import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/navigation/app_navigator.dart';
import 'package:share_plus/share_plus.dart';
import '../../activity/services/roster_share_file.dart';
import '../domain/analytics_command_cockpit.dart';
import '../domain/monthly_analytics_report.dart';
import '../domain/period_duty_ledger.dart';
import '../domain/team_analytics.dart';
import '../services/monthly_analytics_excel_exporter.dart';
import '../services/monthly_analytics_pdf_exporter.dart';
import 'personnel_workload_tab.dart';
import 'team_analytics_notice.dart';
import 'team_analytics_provider.dart';
import 'team_analytics_settings.dart';
import 'team_comparison_tab.dart';
import 'team_duty_matrix_tab.dart';
import 'widgets/analytics_control_bar.dart';
import 'widgets/analytics_kpi_strip.dart';

enum _AnalyticsExportFormat { pdf, excel }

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
  late AnalyticsFilter _filter;
  late int _selectedTab;
  DutyScaleFilter _scaleFilter = DutyScaleFilter.all;
  WorkloadSortMode _personnelMode = WorkloadSortMode.highLoad;
  int _warningsTrigger = 0;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, 2);
    final now = DateTime.now();
    final fmt = DateFormat('yyyy-MM-dd');
    _filter = widget.initialFilter ??
        AnalyticsFilter(
          start: fmt.format(DateTime(now.year, now.month)),
          end: fmt.format(DateTime(now.year, now.month + 1, 0)),
        );
  }

  void _changeFilter(AnalyticsFilter value) => setState(() => _filter = value);

  void _openSettings() => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => TeamAnalyticsSettings(
          initialFilter: _filter,
          onChanged: _changeFilter,
        ),
      );

  void _jumpToPersonnelWarnings(AnalyticsCommandCockpit cockpit) {
    setState(() {
      _selectedTab = 2;
      _warningsTrigger++;
      if (cockpit.exceptions.near20XCount > 0) {
        _personnelMode = WorkloadSortMode.near20X;
      } else if (cockpit.exceptions.streak4PlusCount > 0) {
        _personnelMode = WorkloadSortMode.streak;
      } else if (cockpit.exceptions.zeroDutyCount > 0) {
        _personnelMode = WorkloadSortMode.lowOrZero;
      }
    });
  }

  Future<void> _export(
    _AnalyticsExportFormat format,
    TeamAnalytics data,
    PeriodDutyLedger ledger,
  ) async {
    if (_exporting) return;
    final l10n = context.l10n;
    final box = context.findRenderObject() as RenderBox?;
    final origin =
        box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    setState(() => _exporting = true);
    try {
      switch (format) {
        case _AnalyticsExportFormat.pdf:
          final summary = AnalyticsExecutiveSummary.fromLedger(ledger);
          final bytes = await MonthlyAnalyticsPdfExporter.generate(
            data: data,
            summary: summary,
          );
          final file = await createRosterShareFile(
            'rapor_${summary.start}_${summary.end}.pdf',
            bytes,
          );
          await SharePlus.instance.share(
            ShareParams(
              files: [file],
              text: l10n.analyticsPdfShareText,
              sharePositionOrigin: origin,
            ),
          );
        case _AnalyticsExportFormat.excel:
          final report = MonthlyAnalyticsReport(
            data: data,
            asOf: DateTime.now(),
            ledger: ledger,
          );
          final bytes = MonthlyAnalyticsExcelExporter.generate(report);
          final file = await createRosterShareFile(
            'aylik_analiz_${report.start}_${report.end}.xlsx',
            bytes,
          );
          await SharePlus.instance.share(
            ShareParams(
              files: [file],
              text: l10n.monthlyAnalyticsShareText,
              sharePositionOrigin: origin,
            ),
          );
      }
    } catch (error) {
      debugPrint('TeamAnalyticsScreen export failed: ${error.runtimeType}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              format == _AnalyticsExportFormat.pdf
                  ? l10n.analyticsPdfExportFailed
                  : l10n.monthlyAnalyticsExcelExportFailed,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asyncData = ref.watch(teamAnalyticsProvider(_filter));
    final loadedData = asyncData.valueOrNull;
    final loadedLedger = loadedData == null
        ? null
        : PeriodDutyLedger.fromAnalytics(
            loadedData,
            scaleFilter: _scaleFilter,
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboardTeamAnalyticsTitle),
        actions: [
          IconButton(
            key: const ValueKey('analytics-watch-roster'),
            tooltip: l10n.analyticsWatchRosterTooltip,
            onPressed: () => AppNavigator.toWatchRoster(
              context,
              initialMonth: analyticsDate(_filter.start),
            ),
            icon: const Icon(Icons.schedule_outlined),
          ),
          if (loadedData != null && loadedLedger != null)
            PopupMenuButton<_AnalyticsExportFormat>(
              key: const ValueKey('analytics-export-menu'),
              tooltip: l10n.analyticsExportMenuTooltip,
              enabled: !_exporting,
              onSelected: (fmt) => _export(fmt, loadedData, loadedLedger),
              icon: _exporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.ios_share_rounded),
              itemBuilder: (context) => [
                PopupMenuItem(
                  key: const ValueKey('analytics-pdf-export'),
                  value: _AnalyticsExportFormat.pdf,
                  child: Row(
                    children: [
                      const Icon(Icons.picture_as_pdf_outlined, size: 19),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.analyticsExportPdfMenuItem)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  key: const ValueKey('analytics-excel-export'),
                  value: _AnalyticsExportFormat.excel,
                  child: Row(
                    children: [
                      const Icon(Icons.table_view_outlined, size: 19),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.analyticsExportExcelMenuItem)),
                    ],
                  ),
                ),
              ],
            ),
          IconButton(
            key: const ValueKey('analytics-settings'),
            tooltip: l10n.analyticsSettingsTooltip,
            onPressed: _openSettings,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: asyncData.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.analyticsLoadFailed),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: () =>
                    ref.invalidate(teamAnalyticsProvider(_filter)),
                child: Text(l10n.commonTryAgain),
              ),
            ],
          ),
        ),
        data: (data) {
          final ledger =
              loadedLedger ??
              PeriodDutyLedger.fromAnalytics(data, scaleFilter: _scaleFilter);
          final cockpit = AnalyticsCommandCockpit.fromLedger(ledger);
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: ListView(
                key: const ValueKey('analytics-main-scroll'),
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 24),
                children: [
                  AnalyticsControlBar(
                    data: data,
                    scaleFilter: _scaleFilter,
                    onFilterChanged: _changeFilter,
                    onScaleChanged: (scale) =>
                        setState(() => _scaleFilter = scale),
                  ),
                  const SizedBox(height: 8),
                  _buildUnderlineTabBar(context),
                  const SizedBox(height: 10),
                  AnalyticsKpiStrip(
                    ledger: ledger,
                    cockpit: cockpit,
                    onInspectPersonnelWarnings: () =>
                        _jumpToPersonnelWarnings(cockpit),
                  ),
                  TeamAnalyticsNotice(data: data),
                  const SizedBox(height: 10),
                  switch (_selectedTab) {
                    0 => TeamComparisonTab(ledger: ledger, cockpit: cockpit),
                    1 => TeamDutyMatrixTab(ledger: ledger, cockpit: cockpit),
                    _ => PersonnelWorkloadTab(
                        ledger: ledger,
                        initialMode: _personnelMode,
                        modeTrigger: _warningsTrigger,
                      ),
                  },
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUnderlineTabBar(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tabs = [
      (0, 'tab-teams', l10n.analyticsUi1TabTeamBalance),
      (1, 'tab-matrix', l10n.analyticsUi1TabDutyMatrix),
      (2, 'tab-personnel', l10n.analyticsUi1TabPersonnel20X),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          for (final tab in tabs)
            Expanded(
              child: InkWell(
                key: ValueKey(tab.$2),
                onTap: () => setState(() => _selectedTab = tab.$1),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: _selectedTab == tab.$1
                            ? scheme.primary
                            : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                  child: Text(
                    tab.$3,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: _selectedTab == tab.$1
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                      fontWeight: _selectedTab == tab.$1
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
