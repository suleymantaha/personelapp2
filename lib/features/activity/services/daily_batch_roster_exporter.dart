import 'package:intl/intl.dart';
import 'package:personelapp2/core/utils/export_file_name_helper.dart';
import 'package:personelapp2/features/activity/services/daily_batch_roster_service.dart';
import 'package:personelapp2/features/activity/services/daily_output_group_preferences.dart';
import 'package:personelapp2/features/activity/services/exporter/excel_xlsx_generator.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/pdf_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_signature.dart';

class DailyBatchRosterExporter {
  const DailyBatchRosterExporter(this.service);

  final DailyBatchRosterService service;

  String _displayDate(String isoDate) {
    final parsed = DateTime.tryParse(isoDate);
    return parsed == null ? isoDate : DateFormat('dd.MM.yyyy').format(parsed);
  }

  String _sheetNameForRangeDay(String isoDate, {required bool spansMonths}) {
    final parsed = DateTime.tryParse(isoDate);
    if (parsed == null) return isoDate;
    final dd = parsed.day.toString().padLeft(2, '0');
    if (!spansMonths) return dd;
    final mm = parsed.month.toString().padLeft(2, '0');
    return '$dd.$mm';
  }

  String _uniqueSheetName(String rawName, Set<String> usedNames) {
    final base = DailyOutputGroupPreferences.sheetNameFor(rawName);
    if (usedNames.add(base.toLowerCase())) return base;
    for (var suffix = 2; suffix < 1000; suffix++) {
      final tag = ' ($suffix)';
      final maxBase = 31 - tag.length;
      final prefix =
          base.length <= maxBase ? base : base.substring(0, maxBase).trimRight();
      final candidate = '$prefix$tag';
      if (usedNames.add(candidate.toLowerCase())) return candidate;
    }
    return base;
  }

  Future<List<MonthlyBatchGeneratedFile>> generateRangeMultiSheetWorkbooks({
    required List<ArchiveRangeGroupPlan> rangePlans,
    required List<RosterSigner> signers,
    bool rankOrdered = false,
    String? timeRange,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) async {
    final activeGroups =
        rangePlans.where((p) => p.group.enabled && p.hasSelection).toList();
    if (activeGroups.isEmpty) return const [];

    if (activeGroups.first.isSingleDay) {
      final single = await generateMultiSheetExcel(
        date: activeGroups.first.startDate,
        plans: [for (final g in activeGroups) g.dayPlans.single],
        signers: signers,
        rankOrdered: rankOrdered,
        timeRange: timeRange,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
      return single == null ? const [] : [single];
    }

    final db = service.db;
    final people = await db.select(db.personelTable).get();
    final squads = await db.select(db.timTable).get();
    final personnelById = {for (final p in people) p.id: p};
    final squadNames = {for (final s in squads) s.id: s.timAdi};
    final squadOrders = {for (final s in squads) s.id: s.sortOrder};

    final workbooks = <MonthlyBatchGeneratedFile>[];
    for (final groupPlan in activeGroups) {
      final activeDays = groupPlan.activeDayPlans;
      if (activeDays.isEmpty) continue;
      final spansMonths = groupPlan.startDate.substring(0, 7) !=
          groupPlan.endDate.substring(0, 7);

      final sheetDays = <MultiSheetRosterDay>[];
      var totalRows = 0;
      for (final dayPlan in activeDays) {
        final rows = await service.buildArchiveRowsForPlan(
          plan: dayPlan,
          personnelById: personnelById,
          squadNames: squadNames,
          squadOrders: squadOrders,
          rankOrdered: rankOrdered,
          authorizedTeamId: authorizedTeamId,
          selectedSquadId: selectedSquadId,
        );
        if (rows.isEmpty) continue;
        totalRows += rows.length;
        final title = dayPlan.selectedSources.length == 1
            ? dayPlan.selectedSources.single.faaliyetAdi
            : groupPlan.group.name;
        sheetDays.add(
          MultiSheetRosterDay(
            sheetName: _sheetNameForRangeDay(
              dayPlan.date,
              spansMonths: spansMonths,
            ),
            faaliyetAdi: title,
            tarih: _displayDate(dayPlan.date),
            rows: rows,
            timeRange: timeRange,
          ),
        );
      }
      if (sheetDays.isEmpty) continue;

      final bytes = ExcelXlsxGenerator.generateMultiSheetMilitaryExcelBytes(
        days: sheetDays,
        mergeCells: true,
        includeSignatures: false,
        signers: signers,
      );
      final fileName = formatExportFileName(
        title: groupPlan.group.name,
        date: '${groupPlan.startDate}_${groupPlan.endDate}',
        extension: 'xlsx',
      );
      workbooks.add(
        MonthlyBatchGeneratedFile(
          date: '${groupPlan.startDate}_${groupPlan.endDate}',
          fileName: fileName,
          bytes: bytes,
          rowCount: totalRows,
          excludedByXRule: 0,
        ),
      );
    }
    return workbooks;
  }

  Future<MonthlyBatchGeneratedFile?> generateMultiSheetExcel({
    required String date,
    required List<DailyBatchGroupPlan> plans,
    required List<RosterSigner> signers,
    bool rankOrdered = false,
    String? timeRange,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) async {
    final active =
        plans.where((p) => p.group.enabled && p.hasSelection).toList();
    if (active.isEmpty) return null;

    final db = service.db;
    final people = await db.select(db.personelTable).get();
    final squads = await db.select(db.timTable).get();
    final personnelById = {for (final p in people) p.id: p};
    final squadNames = {for (final s in squads) s.id: s.timAdi};
    final squadOrders = {for (final s in squads) s.id: s.sortOrder};
    final dateTitle = _displayDate(date);

    final sheetDays = <MultiSheetRosterDay>[];
    final usedSheetNames = <String>{};
    var totalRows = 0;
    for (final plan in active) {
      final rows = await service.buildArchiveRowsForPlan(
        plan: plan,
        personnelById: personnelById,
        squadNames: squadNames,
        squadOrders: squadOrders,
        rankOrdered: rankOrdered,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
      if (rows.isEmpty) continue;
      totalRows += rows.length;
      final title = plan.selectedSources.length == 1
          ? plan.selectedSources.single.faaliyetAdi
          : plan.group.name;
      sheetDays.add(
        MultiSheetRosterDay(
          sheetName: _uniqueSheetName(plan.group.name, usedSheetNames),
          faaliyetAdi: title,
          tarih: dateTitle,
          rows: rows,
          timeRange: timeRange,
        ),
      );
    }
    if (sheetDays.isEmpty) return null;

    final bytes = ExcelXlsxGenerator.generateMultiSheetMilitaryExcelBytes(
      days: sheetDays,
      mergeCells: true,
      includeSignatures: false,
      signers: signers,
    );
    return MonthlyBatchGeneratedFile(
      date: date,
      fileName: '${date}_Gunluk_Faaliyet_Ciktilari.xlsx',
      bytes: bytes,
      rowCount: totalRows,
      excludedByXRule: 0,
    );
  }

  Future<MonthlyBatchExportResult> generateRangeSeparateFiles({
    required List<ArchiveRangeGroupPlan> rangePlans,
    required MonthlyBatchExportFormat format,
    required List<RosterSigner> signers,
    PdfRosterStyle pdfStyle = PdfRosterStyle.verticalBlock,
    bool rankOrdered = false,
    String? timeRange,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) async {
    final dayPlans = <DailyBatchGroupPlan>[
      for (final gp in rangePlans)
        if (gp.group.enabled) ...gp.activeDayPlans,
    ];
    if (dayPlans.isEmpty) {
      return MonthlyBatchExportResult(
        files: const [],
        skippedDays: rangePlans.length,
        totalExcludedByXRule: 0,
      );
    }

    final db = service.db;
    final people = await db.select(db.personelTable).get();
    final squads = await db.select(db.timTable).get();
    final personnelById = {for (final p in people) p.id: p};
    final squadNames = {for (final s in squads) s.id: s.timAdi};
    final squadOrders = {for (final s in squads) s.id: s.sortOrder};

    final files = <MonthlyBatchGeneratedFile>[];
    var skipped = 0;

    for (final plan in dayPlans) {
      final rows = await service.buildArchiveRowsForPlan(
        plan: plan,
        personnelById: personnelById,
        squadNames: squadNames,
        squadOrders: squadOrders,
        rankOrdered: rankOrdered,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
      if (rows.isEmpty) {
        skipped++;
        continue;
      }

      final title = plan.selectedSources.length == 1
          ? plan.selectedSources.single.faaliyetAdi
          : plan.group.name;
      final dateTitle = _displayDate(plan.date);
      final ext = format == MonthlyBatchExportFormat.pdf ? 'pdf' : 'xlsx';
      final fileName = formatExportFileName(
        title: plan.group.name,
        date: plan.date,
        extension: ext,
      );
      final List<int> bytes;
      if (format == MonthlyBatchExportFormat.pdf) {
        final doc = await PdfRosterExporter.generateRosterPdf(
          faaliyetAdi: title,
          tarih: dateTitle,
          rows: rows,
          style: pdfStyle,
          includeSignatures: false,
          signers: signers,
          timeRange: timeRange,
        );
        bytes = await doc.save();
      } else {
        bytes = MilitaryRosterExporter.generateMilitaryExcelBytes(
          faaliyetAdi: title,
          tarih: dateTitle,
          rows: rows,
          mergeCells: true,
          includeSignatures: false,
          signers: signers,
          timeRange: timeRange,
        );
      }

      files.add(
        MonthlyBatchGeneratedFile(
          date: plan.date,
          fileName: fileName,
          bytes: bytes,
          rowCount: rows.length,
          excludedByXRule: 0,
        ),
      );
    }

    return MonthlyBatchExportResult(
      files: List.unmodifiable(files),
      skippedDays: skipped,
      totalExcludedByXRule: 0,
    );
  }

  Future<MonthlyBatchExportResult> generateSeparateFiles({
    required String date,
    required List<DailyBatchGroupPlan> plans,
    required MonthlyBatchExportFormat format,
    required List<RosterSigner> signers,
    PdfRosterStyle pdfStyle = PdfRosterStyle.verticalBlock,
    bool rankOrdered = false,
    String? timeRange,
    int? authorizedTeamId,
    int? selectedSquadId,
  }) =>
      generateRangeSeparateFiles(
        rangePlans: [
          for (final p in plans)
            ArchiveRangeGroupPlan(
              group: p.group,
              startDate: date,
              endDate: date,
              dayPlans: [p],
            ),
        ],
        format: format,
        signers: signers,
        pdfStyle: pdfStyle,
        rankOrdered: rankOrdered,
        timeRange: timeRange,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
}
