import 'package:archive/archive.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/utils/export_file_name_helper.dart';
import 'package:personelapp2/features/activity/services/exporter/excel_xlsx_generator.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/monthly_batch_roster_service.dart';
import 'package:personelapp2/features/activity/services/pdf_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_signature.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';

enum MonthlyBatchExportFormat { excelMultiSheet, pdf, excel }

class MonthlyBatchGeneratedFile {
  const MonthlyBatchGeneratedFile({
    required this.date,
    required this.fileName,
    required this.bytes,
    required this.rowCount,
    required this.excludedByXRule,
  });

  final String date;
  final String fileName;
  final List<int> bytes;
  final int rowCount;
  final int excludedByXRule;
}

class MonthlyBatchExportResult {
  const MonthlyBatchExportResult({
    required this.files,
    required this.skippedDays,
    required this.totalExcludedByXRule,
  });

  final List<MonthlyBatchGeneratedFile> files;
  final int skippedDays;
  final int totalExcludedByXRule;
}

class MonthlyBatchRosterExporter {
  const MonthlyBatchRosterExporter(this.db);
  final AppDatabase db;

  Future<MonthlyBatchExportResult> generateFiles({
    required List<MonthlyBatchDayPlan> plans,
    required MonthlyBatchExportFormat format,
    required String documentTitle,
    required List<RosterSigner> signers,
    PdfRosterStyle pdfStyle = PdfRosterStyle.verticalBlock,
    Map<int, Map<int, MatrixDayCell>>? matrixData,
    bool applyXRule = false,
    bool rankOrdered = false,
    int? authorizedTeamId,
    int? selectedSquadId,
    void Function(int completed, int total, String currentDate)? onProgress,
  }) async {
    final activePlans = plans.where((p) => p.hasSelection).toList();
    final skippedEmptyPlans = plans.length - activePlans.length;
    if (activePlans.isEmpty) {
      return MonthlyBatchExportResult(
        files: const [],
        skippedDays: skippedEmptyPlans,
        totalExcludedByXRule: 0,
      );
    }

    final people = await db.select(db.personelTable).get();
    final squads = await db.select(db.timTable).get();
    final personnelById = {for (final p in people) p.id: p};
    final squadNames = {for (final s in squads) s.id: s.timAdi};
    final service = MonthlyBatchRosterService(db);

    final files = <MonthlyBatchGeneratedFile>[];
    var skipped = skippedEmptyPlans;
    var totalExcluded = 0;

    for (var i = 0; i < activePlans.length; i++) {
      final plan = activePlans[i];
      onProgress?.call(i, activePlans.length, plan.date);

      final built = await service.buildDayRows(
        plan: plan,
        personnelById: personnelById,
        squadNames: squadNames,
        matrixData: matrixData,
        applyXRule: applyXRule,
        rankOrdered: rankOrdered,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
      totalExcluded += built.excludedByXRule;

      if (built.rows.isEmpty) {
        skipped++;
        continue;
      }

      final ext = format == MonthlyBatchExportFormat.pdf ? 'pdf' : 'xlsx';
      final fileName = formatExportFileName(
        title: documentTitle,
        date: plan.date,
        extension: ext,
      );

      final List<int> bytes;
      if (format == MonthlyBatchExportFormat.pdf) {
        final doc = await PdfRosterExporter.generateRosterPdf(
          faaliyetAdi: documentTitle,
          tarih: plan.date,
          rows: built.rows,
          style: pdfStyle,
          includeSignatures: true,
          signers: signers,
        );
        bytes = await doc.save();
      } else {
        bytes = MilitaryRosterExporter.generateMilitaryExcelBytes(
          faaliyetAdi: documentTitle,
          tarih: plan.date,
          rows: built.rows,
          mergeCells: false,
          includeSignatures: true,
          signers: signers,
        );
      }

      files.add(
        MonthlyBatchGeneratedFile(
          date: plan.date,
          fileName: fileName,
          bytes: bytes,
          rowCount: built.rows.length,
          excludedByXRule: built.excludedByXRule,
        ),
      );
    }

    onProgress?.call(activePlans.length, activePlans.length, '');
    return MonthlyBatchExportResult(
      files: List.unmodifiable(files),
      skippedDays: skipped,
      totalExcludedByXRule: totalExcluded,
    );
  }

  /// Generates a single .xlsx workbook where each active day is its own sheet
  /// named by zero-padded day number ('01', '02', ..., '31').
  Future<MonthlyBatchGeneratedFile?> generateMultiSheetExcel({
    required String yearMonth,
    required List<MonthlyBatchDayPlan> plans,
    required String documentTitle,
    required List<RosterSigner> signers,
    Map<int, Map<int, MatrixDayCell>>? matrixData,
    bool applyXRule = false,
    bool rankOrdered = false,
    int? authorizedTeamId,
    int? selectedSquadId,
    void Function(int completed, int total, String currentDate)? onProgress,
  }) async {
    final activePlans = plans.where((p) => p.hasSelection).toList();
    if (activePlans.isEmpty) return null;

    final people = await db.select(db.personelTable).get();
    final squads = await db.select(db.timTable).get();
    final personnelById = {for (final p in people) p.id: p};
    final squadNames = {for (final s in squads) s.id: s.timAdi};
    final service = MonthlyBatchRosterService(db);

    final sheetDays = <MultiSheetRosterDay>[];
    var totalRows = 0;
    var totalExcluded = 0;

    for (var i = 0; i < activePlans.length; i++) {
      final plan = activePlans[i];
      onProgress?.call(i, activePlans.length, plan.date);
      final built = await service.buildDayRows(
        plan: plan,
        personnelById: personnelById,
        squadNames: squadNames,
        matrixData: matrixData,
        applyXRule: applyXRule,
        rankOrdered: rankOrdered,
        authorizedTeamId: authorizedTeamId,
        selectedSquadId: selectedSquadId,
      );
      totalExcluded += built.excludedByXRule;
      if (built.rows.isEmpty) continue;
      totalRows += built.rows.length;
      sheetDays.add(
        MultiSheetRosterDay(
          sheetName: plan.dayNumber.toString().padLeft(2, '0'),
          faaliyetAdi: documentTitle,
          tarih: plan.date,
          rows: built.rows,
        ),
      );
    }

    onProgress?.call(activePlans.length, activePlans.length, '');
    if (sheetDays.isEmpty) return null;

    final bytes = ExcelXlsxGenerator.generateMultiSheetMilitaryExcelBytes(
      days: sheetDays,
      mergeCells: false,
      includeSignatures: true,
      signers: signers,
    );
    return MonthlyBatchGeneratedFile(
      date: yearMonth,
      fileName: '${yearMonth}_Birlesik_Listeler.xlsx',
      bytes: bytes,
      rowCount: totalRows,
      excludedByXRule: totalExcluded,
    );
  }

  /// Packs generated daily files into a single ZIP archive preserving
  /// each day as its own standalone file inside the archive.
  static List<int> buildZipBytes(List<MonthlyBatchGeneratedFile> files) {
    final archive = Archive();
    final usedLower = <String>{};
    for (final file in files) {
      var name = file.fileName.split(RegExp(r'[/\\]')).last;
      if (!usedLower.add(name.toLowerCase())) {
        final dot = name.lastIndexOf('.');
        final stem = dot < 0 ? name : name.substring(0, dot);
        final ext = dot < 0 ? '' : name.substring(dot);
        var suffix = 2;
        while (true) {
          final candidate = '${stem}_$suffix$ext';
          if (usedLower.add(candidate.toLowerCase())) {
            name = candidate;
            break;
          }
          suffix++;
        }
      }
      archive.addFile(
        ArchiveFile(name, file.bytes.length, file.bytes),
      );
    }
    final encoded = ZipEncoder().encode(archive);
    if (encoded == null) {
      throw StateError('Failed to encode ZIP archive');
    }
    return encoded;
  }
}
