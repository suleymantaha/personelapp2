import 'dart:ui' show Locale;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:personelapp2/core/theme/document_palette.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import '../domain/team_analytics.dart';
import '../domain/x_day_summary.dart';

/// Generates a 16:9 landscape executive briefing PDF covering balance score,
/// effective duty rate, team Min-Avg-Max load, duty distribution, and net X.
class MonthlyAnalyticsPdfExporter {
  const MonthlyAnalyticsPdfExporter._();

  static Future<Uint8List> generate({
    required TeamAnalytics data,
    required AnalyticsExecutiveSummary summary,
    DateTime? generatedAt,
  }) async {
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );
    final l10n = lookupAppLocalizations(const Locale('tr'));
    final now = generatedAt ?? DateTime.now();
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final avgFmt = NumberFormat('0.0', 'tr_TR');
    final periodLabel = summary.start == summary.end
        ? DateFormat('dd.MM.yyyy').format(analyticsDate(summary.start))
        : '${DateFormat('dd.MM.yyyy').format(analyticsDate(summary.start))} - '
            '${DateFormat('dd.MM.yyyy').format(analyticsDate(summary.end))}';
    final teamScope = data.filter.teamId == null
        ? l10n.analyticsPdfAllTeams
        : (data.teams[data.filter.teamId] ??
            l10n.analyticsTeamFallbackName(data.filter.teamId!));
    final dutyScope = data.filter.duty ?? l10n.analyticsPdfAllDuties;

    final document = pw.Document(
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
      title: l10n.analyticsPdfDocTitle,
    );

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        header: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Container(
              padding:
                  const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const pw.BoxDecoration(
                color: DocumentPalette.pdfHeader,
                borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    l10n.analyticsPdfHeaderTitle,
                    style: pw.TextStyle(
                        fontSize: 13, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    '$periodLabel  |  $teamScope · $dutyScope',
                    style: const pw.TextStyle(fontSize: 9.5),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 8),
          ],
        ),
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              l10n.analyticsPdfFooterGenerated(
                DateFormat('dd.MM.yyyy HH:mm').format(now),
              ),
              style: const pw.TextStyle(fontSize: 8),
            ),
            pw.Text(
              l10n.analyticsPdfFooterPage(
                context.pageNumber,
                context.pagesCount,
              ),
              style: const pw.TextStyle(fontSize: 8),
            ),
          ],
        ),
        build: (_) => [
          _kpiRow(summary, countFmt, avgFmt, l10n),
          if (summary.insights.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            pw.Container(
              padding:
                  const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: pw.BoxDecoration(
                border:
                    pw.Border.all(color: DocumentPalette.pdfGrid, width: 0.7),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.Text(
                l10n.analyticsPdfEndOfMonthInsights(
                  summary.insights.join('  •  '),
                ),
                style:
                    pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
              ),
            ),
          ],
          pw.SizedBox(height: 12),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 55,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle(l10n.analyticsPdfSection1Title),
                    if (summary.teams.isEmpty)
                      pw.Text(l10n.analyticsPdfNoTeamRecords,
                          style: const pw.TextStyle(fontSize: 9))
                    else
                      _table(
                        headers: [
                          l10n.monthlyReportColTeam,
                          l10n.analyticsDutyFieldLabel,
                          l10n.matrixExcelColTotalX,
                          l10n.analyticsPdfColMinAvgMax,
                          l10n.personnelXLeaveReportLegend,
                          l10n.analyticsPdfColEffectivePct,
                        ],
                        rows: [
                          for (final t in summary.teams)
                            [
                              t.teamName,
                              countFmt.format(t.taskCount),
                              countFmt.format(t.totalXDays),
                              '${t.minX}–${avgFmt.format(t.averageXPerPerson)}–${t.maxX}',
                              l10n.analyticsDaysShortValue(t.leaveDays),
                              '%${(t.effectiveRate * 100).round()}',
                            ],
                        ],
                      ),
                  ],
                ),
              ),
              pw.SizedBox(width: 14),
              pw.Expanded(
                flex: 45,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle(l10n.analyticsPdfSection2Title),
                    if (summary.duties.isEmpty)
                      pw.Text(l10n.analyticsPdfNoDutyRecords,
                          style: const pw.TextStyle(fontSize: 9))
                    else
                      _table(
                        headers: [
                          l10n.analyticsPdfColDutyType,
                          l10n.analyticsDutyFieldLabel,
                          l10n.matrixExcelColTotalX,
                          l10n.analyticsPdfColPerson,
                          l10n.monthlyReportColTeam,
                        ],
                        rows: [
                          for (final d in summary.duties)
                            [
                              d.duty,
                              countFmt.format(d.taskCount),
                              countFmt.format(d.totalXDays),
                              countFmt.format(d.uniquePersonnel),
                              countFmt.format(d.teamCount),
                            ],
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 14),
          _sectionTitle(l10n.analyticsPdfSection3Title),
          if (summary.personnel.isEmpty)
            pw.Text(l10n.analyticsPdfNoPersonnelXRecords,
                style: const pw.TextStyle(fontSize: 9))
          else
            _table(
              headers: [
                l10n.matrixExcelColSequence,
                l10n.watchExportPerson,
                l10n.monthlyReportColTeam,
                l10n.analyticsPdfColNetX,
                l10n.personnelXLeaveReportLegend,
                l10n.analyticsPdfColEffectivePct,
                l10n.analyticsDutyFieldLabel,
                l10n.analyticsPdfColDutyDayBreakdown,
              ],
              rows: [
                for (var i = 0; i < summary.personnel.length; i++)
                  [
                    '${i + 1}',
                    summary.personnel[i].personnelName,
                    summary.personnel[i].teamName,
                    countFmt.format(summary.personnel[i].xDays),
                    l10n.analyticsDaysShortValue(
                      summary.personnel[i].leaveDays,
                    ),
                    '%${(summary.personnel[i].effectiveRate * 100).round()}',
                    countFmt.format(summary.personnel[i].taskCount),
                    summary.personnel[i].dutyDays.entries
                        .take(4)
                        .map((e) => l10n.personnelXBreakdownDayItem(e.key, e.value))
                        .join(' · '),
                  ],
              ],
            ),
        ],
      ),
    );
    return document.save();
  }

  static pw.Widget _kpiRow(
    AnalyticsExecutiveSummary s,
    NumberFormat countFmt,
    NumberFormat avgFmt,
    AppLocalizations l10n,
  ) {
    pw.Widget box(String label, String value, String sub) => pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(7),
            decoration: pw.BoxDecoration(
              color: DocumentPalette.pdfHeader,
              border: pw.Border.all(color: DocumentPalette.pdfGrid, width: 0.6),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(label, style: const pw.TextStyle(fontSize: 7.5)),
                pw.SizedBox(height: 2),
                pw.Text(value,
                    style: pw.TextStyle(
                        fontSize: 12.5, fontWeight: pw.FontWeight.bold)),
                pw.Text(sub, style: const pw.TextStyle(fontSize: 7.5)),
              ],
            ),
          ),
        );

    return pw.Row(
      children: [
        box(
          l10n.analyticsPdfKpiTotalX,
          l10n.analyticsXCountValue(countFmt.format(s.totalXDays)),
          l10n.analyticsAvgXPerPerson(avgFmt.format(s.averageXPerPerson)),
        ),
        pw.SizedBox(width: 6),
        box(
          l10n.analyticsPdfKpiCompletedTasks,
          countFmt.format(s.totalTasks),
          s.topDuty ?? l10n.commonNoRecord,
        ),
        pw.SizedBox(width: 6),
        box(
          l10n.analyticsPdfKpiActiveTeamPerson,
          l10n.analyticsTeamsFormattedCount('${s.teams.length}'),
          l10n.monthlyDetailUniquePeoplePill(
            countFmt.format(s.uniquePersonnel),
          ),
        ),
        pw.SizedBox(width: 6),
        box(
          l10n.analyticsPdfKpiEffectiveRate,
          '%${(s.effectiveRate * 100).round()}',
          l10n.analyticsPdfKpiAvailableDayRatio,
        ),
        pw.SizedBox(width: 6),
        box(
          l10n.analyticsPdfKpiBalanceScore,
          l10n.analyticsScoreOutOf100(s.balanceScore),
          s.balanceLabel,
        ),
      ],
    );
  }

  static pw.Widget _sectionTitle(String title) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 5),
        child: pw.Text(
          title,
          style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold),
        ),
      );

  static pw.Widget _table({
    required List<String> headers,
    required List<List<String>> rows,
  }) =>
      pw.TableHelper.fromTextArray(
        headers: headers,
        data: rows,
        border: pw.TableBorder.all(color: DocumentPalette.pdfGrid, width: 0.5),
        headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
        headerDecoration:
            const pw.BoxDecoration(color: DocumentPalette.pdfHeader),
        cellStyle: const pw.TextStyle(fontSize: 8),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3.5),
      );
}
