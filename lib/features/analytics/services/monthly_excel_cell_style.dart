import 'package:personelapp2/core/theme/document_palette.dart';
import 'package:excel/excel.dart';

/// Keep counts numeric; Excel renders grouping using the reader's locale.
CellStyle monthlyExcelCellStyle(int row, Object value) => CellStyle(
      numberFormat:
          NumFormat.custom(formatCode: value is double ? '0.00' : '#,##0'),
      rightBorder: row == 0
          ? Border(
              borderStyle: BorderStyle.Thin,
              borderColorHex:
                  ExcelColor.fromHexString(DocumentPalette.analyticsBorderHex))
          : null,
      bold: row == 0,
      fontColorHex:
          row == 0 ? DocumentPalette.excelPaper : DocumentPalette.excelInk,
      backgroundColorHex: ExcelColor.fromHexString(row == 0
          ? DocumentPalette.analyticsHeaderHex
          : (row.isEven
              ? DocumentPalette.analyticsStripeHex
              : DocumentPalette.paperHex)),
      textWrapping: TextWrapping.WrapText,
      verticalAlign: VerticalAlign.Center,
    );
