import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'package:share_plus/share_plus.dart';
import '../../activity/services/roster_share_file.dart';
import '../domain/monthly_analytics_report.dart';
import '../domain/team_analytics.dart';
import '../services/monthly_analytics_excel_exporter.dart';
import 'monthly_daily_chart.dart';
import 'monthly_report_sections.dart';
import 'monthly_period_selector.dart';
import 'monthly_personnel_summary.dart';

class MonthlyAnalyticsView extends StatefulWidget {
  const MonthlyAnalyticsView(
      {super.key,
      required this.data,
      this.asOf,
      this.onFilterChanged,
      this.onExport});
  final TeamAnalytics data;
  final DateTime? asOf;
  final ValueChanged<AnalyticsFilter>? onFilterChanged;
  final Future<void> Function(MonthlyAnalyticsReport)? onExport;
  @override
  State<MonthlyAnalyticsView> createState() => _MonthlyAnalyticsViewState();
}

class _MonthlyAnalyticsViewState extends State<MonthlyAnalyticsView> {
  late MonthlyAnalyticsReport report;
  bool exporting = false;
  @override
  void initState() {
    super.initState();
    _buildReport();
  }

  void _buildReport() => report = MonthlyAnalyticsReport(
      data: widget.data, asOf: widget.asOf ?? DateTime.now());
  @override
  void didUpdateWidget(covariant MonthlyAnalyticsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.data, widget.data) ||
        oldWidget.asOf != widget.asOf) {
      _buildReport();
    }
  }

  Future<void> _export() async {
    if (exporting) return;
    final l10n = context.l10n;
    final snapshot = report;
    final box = context.findRenderObject() as RenderBox?;
    final origin =
        box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    setState(() => exporting = true);
    try {
      if (widget.onExport case final callback?) {
        await callback(snapshot);
      } else {
        final bytes = MonthlyAnalyticsExcelExporter.generate(snapshot);
        final file = await createRosterShareFile(
            'aylik_analiz_${snapshot.start}_${snapshot.end}.xlsx', bytes);
        await SharePlus.instance.share(ShareParams(
            files: [file],
            text: l10n.monthlyAnalyticsShareText,
            sharePositionOrigin: origin));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.monthlyAnalyticsExcelExportFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(l10n.monthlyAnalyticsTitle,
          style: Theme.of(context).textTheme.titleLarge),
      MonthlyPeriodSelector(
          filter: widget.data.filter, onChanged: widget.onFilterChanged),
      Text(
        l10n.monthlyAnalyticsSelectedPeriod(
          report.start,
          report.end,
          monthlyCount(report.totalDays),
        ),
      ),
      Text(
        l10n.monthlyAnalyticsScopeLine(
          report.teamLabel,
          report.dutyLabel,
          _statusLabel(l10n),
        ),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
          key: const ValueKey('monthly-export'),
          onPressed: exporting ? null : _export,
          icon: exporting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.download),
          label: Text(
            exporting
                ? l10n.monthlyAnalyticsPreparingExcel
                : l10n.monthlyAnalyticsExportExcel,
          )),
      const SizedBox(height: 12),
      MonthlyPersonnelSummary(report: report),
      if (report.assignmentCount == 0)
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(l10n.monthlyAnalyticsNoDutyInPeriod)),
      MonthlyDailyChart(report: report),
      MonthlyReportSections(report: report),
      const SizedBox(height: 12),
      Card(
          child: ExpansionTile(
              title: Text(l10n.monthlyAnalyticsDataScopeQualityTitle),
              subtitle: Text(
                l10n.monthlyAnalyticsDataScopeQualitySubtitle(
                  monthlyCount(report.unknownTeamAssignments),
                  monthlyCount(report.unclassifiedAssignments),
                ),
              ),
              childrenPadding: const EdgeInsets.all(12),
              children: [
            Text(
              l10n.monthlyAnalyticsQualityReferenceNote(
                DateFormat('dd.MM.yyyy').format(report.asOf),
              ),
            ),
            Text(
              l10n.monthlyAnalyticsQualityTeamCoverageNote(
                monthlyCount(report.knownTeamAssignments),
                monthlyCount(report.unknownTeamAssignments),
                monthlyCount(report.unclassifiedAssignments),
              ),
            ),
            Text(l10n.monthlyAnalyticsQualityCountingNote),
            if (widget.data.duplicateAssignments > 0 ||
                widget.data.possibleDuplicateActivities > 0)
              Text(
                l10n.monthlyAnalyticsQualityDuplicatesNote(
                  monthlyCount(widget.data.duplicateAssignments),
                  monthlyCount(widget.data.possibleDuplicateActivities),
                ),
              ),
          ])),
    ]);
  }

  String _statusLabel(AppLocalizations l10n) => switch (report.status) {
        'onaylandi' => l10n.analyticsStatusApprovedLong,
        'beklemede' => l10n.analyticsStatusPending,
        'reddedildi' => l10n.analyticsStatusRejected,
        _ => report.status,
      };
}
