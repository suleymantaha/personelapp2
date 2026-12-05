import 'dart:ui' as ui;
import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';

/// Stable paper and report colors, independent of the screen brightness.
abstract final class DocumentPalette {
  static const paperHex = '#FFFFFF';
  static const inkHex = '#000000';
  static const matrixHeaderHex = '#4A5D36';
  static const dutyHex = '#C8E6C9';
  static const leaveHex = '#E0E0E0';
  static const reportHex = '#FFCDD2';
  static const pendingHex = '#FFF9C4';
  static const analyticsBorderHex = '#A7B8CE';
  static const analyticsHeaderHex = '#17365D';
  static const analyticsStripeHex = '#EDF3F8';
  static const titleTextHex = '#1B365D';
  static const titleBackgroundHex = '#E8EEF5';
  static const sectionTextHex = '#2D5A27';
  static const sectionBackgroundHex = '#E2EFCB';
  static const tableHeaderHex = '#D9D9D9';
  static const summaryBackgroundHex = '#F2F2F2';
  static const sectionMutedBackgroundHex = '#F0F4EF';
  static const gridHex = '#B0B0B0';
  static const pdfGrid = PdfColors.grey800;
  static const pdfHeader = PdfColors.grey300;
  static const pdfStripe = PdfColors.grey200;
  static const pdfMutedText = PdfColors.grey700;
  static const pdfPaper = PdfColors.white;
  static const paper = ui.Color(0xFFFFFFFF);
  static const ink = ui.Color(0xFF000000);
  static final excelPaper = ExcelColor.white;
  static final excelInk = ExcelColor.black;
}
