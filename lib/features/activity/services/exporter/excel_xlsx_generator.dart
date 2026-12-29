import 'package:personelapp2/core/theme/document_palette.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show Locale;

import 'package:personelapp2/features/activity/services/roster_signature.dart';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:personelapp2/core/utils/official_roster_title.dart';
import 'package:personelapp2/core/utils/rank_helper.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_rank_summary_formatter.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';

/// Helper module for generating native binary .xlsx spreadsheets with OpenXML page setup
part 'excel_xlsx_military_generator.dart';
part 'excel_xlsx_multi_sheet_generator.dart';
part 'excel_xlsx_master_generator.dart';
part 'excel_xlsx_support.dart';
part 'excel_xlsx_layout.dart';
part 'excel_xlsx_pagination.dart';

/// Generates native XLSX workbooks for military activity rosters.
class ExcelXlsxGenerator {
  static List<int> generateMilitaryExcelBytes({
    required String faaliyetAdi,
    required String tarih,
    required List<MilitaryRosterRow> rows,
    bool mergeCells = true,
    bool includeSignatures = false,
    List<RosterSigner> signers = heybetRosterSigners,
    String? timeRange,
    bool paginateForPrint = true,
  }) =>
      _generateMilitaryExcelBytes(
        faaliyetAdi: faaliyetAdi,
        tarih: tarih,
        rows: rows,
        mergeCells: mergeCells,
        includeSignatures: includeSignatures,
        signers: signers,
        timeRange: timeRange,
        paginateForPrint: paginateForPrint,
      );

  static List<int> generateMasterDailyExcelBytes({
    required String title,
    required List<MasterActivityData> activities,
  }) =>
      _generateMasterDailyExcelBytes(title: title, activities: activities);

  static List<int> generateMultiSheetMilitaryExcelBytes({
    required List<MultiSheetRosterDay> days,
    bool mergeCells = false,
    bool includeSignatures = true,
    List<RosterSigner> signers = heybetRosterSigners,
    bool paginateForPrint = true,
  }) =>
      _generateMultiSheetMilitaryExcelBytes(
        days: days,
        mergeCells: mergeCells,
        includeSignatures: includeSignatures,
        signers: signers,
        paginateForPrint: paginateForPrint,
      );
}
