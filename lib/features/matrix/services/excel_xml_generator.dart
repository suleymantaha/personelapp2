import 'dart:io';
import 'dart:ui' show Locale, Rect;
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:personelapp2/core/database/database.dart';
import 'package:personelapp2/core/theme/document_palette.dart';
import 'package:personelapp2/features/activity/services/roster_share_file.dart';
import 'package:personelapp2/features/matrix/domain/matrix_day_cell.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

class ExcelXmlGenerator {
  /// XML special character escaping helper (for backward compatibility if needed)
  static String escapeXml(String value) {
    return value
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  /// Generates a native binary .xlsx document for the monthly activity matrix
  static List<int> generateExcelBytes({
    required List<PersonelTableData> personnel,
    required Map<int, Map<int, MatrixDayCell>> matrixData,
    required int year,
    required int month,
  }) {
    final l10n = lookupAppLocalizations(const Locale('tr'));
    final excel = Excel.createExcel();
    final sheetName = l10n.matrixExcelSheetName;
    final sheet = excel[sheetName];
    excel.setDefaultSheet(sheetName);
    if (excel.tables.containsKey('Sheet1')) {
      excel.delete('Sheet1');
    }

    final headerStyle = CellStyle(
      bold: true,
      fontFamily: getFontFamily(FontFamily.Calibri),
      fontSize: 10,
      fontColorHex: ExcelColor.fromHexString(DocumentPalette.paperHex),
      backgroundColorHex:
          ExcelColor.fromHexString(DocumentPalette.matrixHeaderHex),
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );

    final cellNormalStyle = CellStyle(
      fontFamily: getFontFamily(FontFamily.Calibri),
      fontSize: 10,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );

    final cellGorevliStyle = CellStyle(
      fontFamily: getFontFamily(FontFamily.Calibri),
      fontSize: 10,
      backgroundColorHex: ExcelColor.fromHexString(DocumentPalette.dutyHex),
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );

    final cellIzinliStyle = CellStyle(
      fontFamily: getFontFamily(FontFamily.Calibri),
      fontSize: 10,
      backgroundColorHex: ExcelColor.fromHexString(DocumentPalette.leaveHex),
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );

    final cellRaporluStyle = CellStyle(
      fontFamily: getFontFamily(FontFamily.Calibri),
      fontSize: 10,
      backgroundColorHex: ExcelColor.fromHexString(DocumentPalette.reportHex),
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );

    final cellBekleyenStyle = CellStyle(
      fontFamily: getFontFamily(FontFamily.Calibri),
      fontSize: 10,
      backgroundColorHex: ExcelColor.fromHexString(DocumentPalette.pendingHex),
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );

    // Headers
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0))
      ..value = TextCellValue(l10n.matrixExcelColSequence)
      ..cellStyle = headerStyle;

    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 0))
      ..value = TextCellValue(l10n.matrixExcelColRank)
      ..cellStyle = headerStyle;

    sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: 0))
      ..value = TextCellValue(l10n.matrixExcelColFullName)
      ..cellStyle = headerStyle;

    final daysInMonth = DateTime(year, month + 1, 0).day;
    for (var day = 1; day <= daysInMonth; day++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: day + 2, rowIndex: 0))
        ..value = IntCellValue(day)
        ..cellStyle = headerStyle;
    }
    final totalXCol = daysInMonth + 3;
    sheet.cell(CellIndex.indexByColumnRow(columnIndex: totalXCol, rowIndex: 0))
      ..value = TextCellValue(l10n.matrixExcelColTotalX)
      ..cellStyle = headerStyle;

    // Personnel Data Rows
    for (var i = 0; i < personnel.length; i++) {
      final p = personnel[i];
      final rowIndex = i + 1;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex))
        ..value = IntCellValue(i + 1)
        ..cellStyle = cellNormalStyle;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex))
        ..value = TextCellValue(p.rutbe)
        ..cellStyle = cellNormalStyle;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex))
        ..value = TextCellValue(p.adSoyad)
        ..cellStyle = cellNormalStyle;

      final pStatusMap = matrixData[p.id] ?? {};
      var totalX = 0;

      for (var day = 1; day <= daysInMonth; day++) {
        final status = pStatusMap[day]?.displayCode ?? '-';

        var cellText = '-';
        var styleToUse = cellNormalStyle;

        if (status == 'X') {
          cellText = 'X';
          styleToUse = cellGorevliStyle;
          totalX++;
        } else if (status == 'İZ') {
          cellText = 'İZ';
          styleToUse = cellIzinliStyle;
        } else if (status == 'İST') {
          cellText = 'İST';
          styleToUse = cellIzinliStyle;
        } else if (status == 'RAP') {
          cellText = 'RAP';
          styleToUse = cellRaporluStyle;
        } else if (status == 'SVK') {
          cellText = 'SVK';
          styleToUse = cellRaporluStyle;
        } else if (status == 'B') {
          cellText = 'B';
          styleToUse = cellBekleyenStyle;
        }

        sheet.cell(CellIndex.indexByColumnRow(
            columnIndex: day + 2, rowIndex: rowIndex))
          ..value = TextCellValue(cellText)
          ..cellStyle = styleToUse;
      }

      sheet.cell(CellIndex.indexByColumnRow(
          columnIndex: totalXCol, rowIndex: rowIndex))
        ..value = IntCellValue(totalX)
        ..cellStyle = cellNormalStyle;
    }

    sheet
      ..setColumnWidth(0, 8)
      ..setColumnWidth(1, 16)
      ..setColumnWidth(2, 24);
    for (var day = 1; day <= daysInMonth; day++) {
      sheet.setColumnWidth(day + 2, 5);
    }
    sheet.setColumnWidth(totalXCol, 12);

    final encoded = excel.encode();
    if (encoded == null) {
      throw StateError('Failed to encode matrix Excel workbook');
    }
    return encoded;
  }

  /// Cleans up old exported XML/XLSX files and roster_export_* temp folders
  /// older than 24 hours to prevent cache bloat.
  static Future<void> cleanOldExports() async {
    if (kIsWeb) return;
    try {
      final dir = await getTemporaryDirectory();
      if (!dir.existsSync()) return;
      final entities = dir.listSync();
      final now = DateTime.now();
      for (final entity in entities) {
        try {
          if (entity is Directory) {
            final name = entity.uri.pathSegments
                .where((segment) => segment.isNotEmpty)
                .lastOrNull;
            if (name != null && name.startsWith('roster_export_')) {
              final files =
                  entity.listSync(recursive: true).whereType<File>().toList();
              var newestModified = files.isEmpty
                  ? entity.statSync().modified
                  : files.first.statSync().modified;
              for (final file in files.skip(1)) {
                final m = file.statSync().modified;
                if (m.isAfter(newestModified)) newestModified = m;
              }
              if (now.difference(newestModified).inDays >= 1) {
                await entity.delete(recursive: true);
              }
            }
          } else if (entity is File &&
              (entity.path.endsWith('Faaliyet_Matrisi.xlsx') ||
                  entity.path.contains('Faaliyet_Matrisi_'))) {
            final stat = entity.statSync();
            if (now.difference(stat.modified).inDays >= 1) {
              await entity.delete();
            }
          }
        } on Exception catch (_) {
          // Skip individual locked/inaccessible temp files and continue cleanup.
        }
      }
    } on Exception catch (_) {}
  }

  /// Exports binary .xlsx content to a temporary file and launches native share intent
  static Future<void> exportAndShareXml({
    required List<PersonelTableData> personnel,
    required Map<int, Map<int, MatrixDayCell>> matrixData,
    required int year,
    required int month,
    Rect? sharePositionOrigin,
  }) async {
    await cleanOldExports();

    final bytes = generateExcelBytes(
      personnel: personnel,
      matrixData: matrixData,
      year: year,
      month: month,
    );

    final paddedMonth = month.toString().padLeft(2, '0');
    final file = await createRosterShareFile(
        'Faaliyet_Matrisi_${year}_$paddedMonth.xlsx', bytes);

    final l10n = lookupAppLocalizations(const Locale('tr'));
    await SharePlus.instance.share(
      ShareParams(
        files: [file],
        text: l10n.matrixExcelShareText,
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
  }
}
