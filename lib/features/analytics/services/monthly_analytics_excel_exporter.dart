import 'dart:ui' show Locale;
import 'package:excel/excel.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import '../domain/monthly_analytics_report.dart';
import 'monthly_excel_chart_package.dart';
import 'monthly_excel_cell_style.dart';

/// Exports the same immutable, authorized snapshot displayed by the dashboard.
class MonthlyAnalyticsExcelExporter {
  const MonthlyAnalyticsExcelExporter._();

  static List<int> generate(MonthlyAnalyticsReport report) {
    final l10n = lookupAppLocalizations(const Locale('tr'));
    final excel = Excel.createExcel();
    _summary(excel, report, l10n);
    _daily(excel, report, l10n);
    _duties(excel, report, l10n);
    _teams(excel, report, l10n);
    _quality(excel, report, l10n);
    _personnelX(excel, report, l10n);
    excel.setDefaultSheet(l10n.analyticsExcelSheetSummary);
    excel.delete('Sheet1');
    return addMonthlyExcelCharts(excel.encode()!, report);
  }

  static void _summary(
    Excel excel,
    MonthlyAnalyticsReport r,
    AppLocalizations l10n,
  ) {
    _sheet(excel, l10n.analyticsExcelSheetSummary, [
      [l10n.analyticsExcelSummaryColMetric, l10n.analyticsExcelSummaryColValue],
      [l10n.analyticsExcelStartInclusive, r.start],
      [l10n.analyticsExcelEndInclusive, r.end],
      [l10n.analyticsExcelReferenceDate, r.asOf.toIso8601String().substring(0, 10)],
      [l10n.analyticsExcelTeamScope, r.teamLabel],
      [l10n.analyticsExcelDutyScope, r.dutyLabel],
      [
        l10n.analyticsExcelStatusScope,
        switch (r.status) {
          AssignmentStatus.onaylandi => l10n.analyticsStatusApprovedLong,
          AssignmentStatus.beklemede => l10n.analyticsStatusPending,
          AssignmentStatus.reddedildi => l10n.analyticsStatusRejected,
          _ => r.status,
        }
      ],
      [l10n.analyticsExcelTotalAssignmentsNotPeople, r.assignmentCount],
      [l10n.monthlyDetailUniquePersonnelTitle, r.uniquePersonnel],
      [l10n.analyticsExcelRecordedDays, r.recordedDays],
      [l10n.analyticsExcelSelectedDays, r.totalDays],
      [l10n.analyticsExcelKnownTeamAssignments, r.knownTeamAssignments],
      [l10n.analyticsExcelUnknownTeamAssignments, r.unknownTeamAssignments],
      [l10n.analyticsExcelTeamCoveragePct, r.teamCoverage * 100],
      [l10n.analyticsExcelUnrecordedDays, r.totalDays - r.recordedDays],
      [
        l10n.analyticsExcelPlannedAssignments,
        r.days
            .where((d) => d.isPlanned)
            .fold<int>(0, (sum, day) => sum + day.assignments)
      ],
      [l10n.monthlySummaryHeadcountTitle, r.currentHeadcount ?? l10n.commonUnknown],
      [
        l10n.analyticsExcelHeadcountDate,
        r.headcountAsOf?.toIso8601String().substring(0, 10) ?? l10n.commonUnknown
      ],
    ]);
  }

  static void _daily(
    Excel excel,
    MonthlyAnalyticsReport r,
    AppLocalizations l10n,
  ) {
    _sheet(excel, l10n.analyticsExcelSheetDaily, [
      [
        l10n.analyticsExcelColDate,
        l10n.analyticsExcelColAssignment,
        l10n.analyticsExcelColDateNature,
        l10n.analyticsExcelColRecordedAssignment,
        l10n.analyticsExcelColPlannedAssignment,
      ],
      for (final day in r.days)
        [
          day.date,
          day.assignments,
          day.assignments == 0
              ? l10n.commonNoRecord
              : day.isPlanned
                  ? l10n.monthlyDailyPlanned
                  : l10n.analyticsExcelPastOrToday,
          day.isPlanned ? 0 : day.assignments,
          day.isPlanned ? day.assignments : 0,
        ],
    ]);
  }

  static void _duties(
    Excel excel,
    MonthlyAnalyticsReport r,
    AppLocalizations l10n,
  ) {
    _sheet(excel, l10n.analyticsExcelSheetDuties, [
      [
        l10n.analyticsDutyFieldLabel,
        l10n.analyticsExcelColAssignment,
        l10n.analyticsExcelColSharePct,
      ],
      for (final duty in r.duties)
        [
          duty.duty,
          duty.count,
          r.assignmentCount == 0 ? 0.0 : duty.count / r.assignmentCount * 100
        ],
      if (r.duties.isEmpty) [l10n.commonNoRecord, 0, 0.0],
    ]);
  }

  static void _teams(
    Excel excel,
    MonthlyAnalyticsReport r,
    AppLocalizations l10n,
  ) {
    final sheetName = l10n.analyticsExcelSheetTeamMatrix;
    _sheet(excel, sheetName, [
      [
        l10n.monthlyReportColTeam,
        for (final duty in r.duties) ...[
          l10n.analyticsExcelDutyUniquePeopleCol(duty.duty),
          l10n.analyticsExcelDutyAssignmentCol(duty.duty),
        ],
        l10n.analyticsExcelTotalUniquePeople,
        l10n.monthlyDetailTotalAssignmentsTitle,
      ],
      for (final team in r.teams)
        [
          team.name,
          for (final duty in r.duties) ...[
            team.uniquePersonnelByDuty[duty.duty] ?? 0,
            team.duties[duty.duty] ?? 0
          ],
          team.uniquePersonnel,
          team.total
        ],
    ]);
    excel[sheetName].setRowHeight(0, 64);
  }

  static void _quality(
    Excel excel,
    MonthlyAnalyticsReport r,
    AppLocalizations l10n,
  ) {
    _sheet(
        excel,
        l10n.analyticsExcelSheetQuality,
        [
          [
            l10n.analyticsExcelQualityColCheck,
            l10n.analyticsExcelQualityColExplanation,
          ],
          [l10n.analyticsExcelUnknownTeamAssignments, r.unknownTeamAssignments],
          [l10n.analyticsExcelUnclassifiedDuty, r.unclassifiedAssignments],
          [
            l10n.analyticsExcelQualityCountingUnit,
            l10n.analyticsExcelQualityCountingUnitDesc,
          ],
          [
            l10n.analyticsExcelColDate,
            l10n.analyticsExcelQualityDateDesc,
          ],
          [
            l10n.analyticsExcelQualityTeamMatrix,
            l10n.analyticsExcelQualityTeamMatrixDesc,
          ],
          [
            l10n.monthlyDailyPlanned,
            l10n.analyticsExcelQualityPlannedDesc,
          ],
          [
            l10n.analyticsExcelQualityCompletion,
            l10n.analyticsExcelQualityCompletionDesc,
          ],
          [
            l10n.analyticsExcelQualityEmptyDay,
            l10n.analyticsExcelQualityEmptyDayDesc,
          ],
          [
            l10n.analyticsExcelQualityDutyNames,
            l10n.analyticsExcelQualityDutyNamesDesc,
          ],
          [
            l10n.analyticsExcelQualityScope,
            l10n.analyticsExcelQualityScopeDesc,
          ],
          [
            l10n.analyticsExcelQualityTeamCoverage,
            l10n.analyticsExcelQualityTeamCoverageDesc,
          ],
          [
            l10n.monthlySummaryHeadcountTitle,
            l10n.analyticsExcelQualityHeadcountDesc,
          ],
          [
            l10n.monthlyDetailUniquePersonnelTitle,
            l10n.analyticsExcelQualityUniquePeopleDesc,
          ],
          [
            l10n.analyticsExcelQualityMatrixPeople,
            l10n.analyticsExcelQualityMatrixPeopleDesc,
          ],
        ],
        wide: true);
  }

  static void _personnelX(
    Excel excel,
    MonthlyAnalyticsReport r,
    AppLocalizations l10n,
  ) {
    final people = r.executiveSummary.personnel;
    _sheet(excel, l10n.analyticsExcelSheetPersonnelX, [
      [
        l10n.matrixExcelColSequence,
        l10n.watchExportPerson,
        l10n.monthlyReportColTeam,
        l10n.analyticsExcelColNetXDays,
        l10n.analyticsHeroCompactCompletedTasks,
        l10n.analyticsExcelColDutyBreakdown,
      ],
      for (var i = 0; i < people.length; i++)
        [
          i + 1,
          people[i].personnelName,
          people[i].teamName,
          people[i].xDays,
          people[i].taskCount,
          people[i]
              .dutyDays
              .entries
              .map((e) => '${e.key}: ${l10n.analyticsXCountValue('${e.value}')}')
              .join(', '),
        ],
      if (people.isEmpty) ['-', l10n.commonNoRecord, '-', 0, 0, '-'],
    ]);
  }

  static void _sheet(Excel excel, String name, List<List<Object>> rows,
      {bool wide = false}) {
    final sheet = excel[name];
    for (var row = 0; row < rows.length; row++) {
      sheet.setRowHeight(row, row == 0 ? 30 : (wide ? 48 : 28));
      for (var col = 0; col < rows[row].length; col++) {
        final value = rows[row][col];
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row))
          ..value = switch (value) {
            int n => IntCellValue(n),
            double n => DoubleCellValue(n),
            _ => TextCellValue(value.toString()),
          }
          ..cellStyle = monthlyExcelCellStyle(row, value);
        sheet.setColumnWidth(col, col == 0 ? 36 : (wide ? 92 : 24));
      }
    }
  }
}
