import 'package:personelapp2/core/theme/document_palette.dart';
import 'roster_share_file.dart';
import 'roster_signature.dart';
import 'roster_print_gateway.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:personelapp2/core/extensions/l10n_extension.dart';
import 'package:personelapp2/core/utils/export_file_name_helper.dart';
import 'package:personelapp2/core/utils/official_roster_title.dart';
import 'package:personelapp2/core/utils/rank_helper.dart';
import 'package:personelapp2/features/activity/services/military_roster_exporter.dart';
import 'package:personelapp2/features/activity/services/roster_rank_summary_formatter.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

part 'pdf_roster_styles.dart';
part 'pdf_roster_document.dart';
part 'pdf_roster_pagination.dart';
part 'pdf_roster_actions.dart';

enum PdfRosterStyle {
  /// Stil 1: Birlik ve özel görev hücrelerini kesintisiz blok olarak gösterir.
  verticalBlock,

  /// Stil 2: Her satırı tam çizgili klasik tablo biçiminde gösterir.
  smartPageChunk,

  /// Stil 3: Her tim/grubun ilk satırını gri bantla vurgular.
  headerBand,
}

class PdfRosterExporter {
  static String formatOfficialTitle(
    String faaliyetAdi,
    String rawDate, {
    String? timeRange,
  }) =>
      pdfFormatOfficialTitle(faaliyetAdi, rawDate, timeRange: timeRange);

  static pw.Widget builderSummaryBox(List<MilitaryRosterRow> rows) =>
      pdfBuilderSummaryBox(rows);

  static pw.Widget buildPdfTable(
    List<MilitaryRosterRow> rows, {
    PdfRosterStyle style = PdfRosterStyle.verticalBlock,
  }) =>
      pdfBuildTable(rows, style: style);

  static Future<pw.Document> generateRosterPdf({
    required String faaliyetAdi,
    required String tarih,
    required List<MilitaryRosterRow> rows,
    PdfRosterStyle style = PdfRosterStyle.verticalBlock,
    bool includeSignatures = false,
    List<RosterSigner> signers = heybetRosterSigners,
    String? timeRange,
  }) =>
      pdfGenerateRoster(
        faaliyetAdi: faaliyetAdi,
        tarih: tarih,
        rows: rows,
        style: style,
        includeSignatures: includeSignatures,
        signers: signers,
        timeRange: timeRange,
      );

  static Future<void> sharePdfRoster({
    required String faaliyetAdi,
    required String tarih,
    required List<MilitaryRosterRow> rows,
    PdfRosterStyle style = PdfRosterStyle.verticalBlock,
    bool includeSignatures = false,
    List<RosterSigner> signers = heybetRosterSigners,
    String? timeRange,
  }) =>
      pdfShareRoster(
        faaliyetAdi: faaliyetAdi,
        tarih: tarih,
        rows: rows,
        style: style,
        includeSignatures: includeSignatures,
        signers: signers,
        timeRange: timeRange,
      );

  static Future<void> printPdfRoster({
    required String faaliyetAdi,
    required String tarih,
    required List<MilitaryRosterRow> rows,
    PdfRosterStyle style = PdfRosterStyle.verticalBlock,
    bool includeSignatures = false,
    List<RosterSigner> signers = heybetRosterSigners,
    String? timeRange,
  }) =>
      pdfPrintRoster(
        faaliyetAdi: faaliyetAdi,
        tarih: tarih,
        rows: rows,
        style: style,
        includeSignatures: includeSignatures,
        signers: signers,
        timeRange: timeRange,
      );

  static Future<void> showStylePickerAndSharePdf(
    BuildContext context, {
    required String faaliyetAdi,
    required String tarih,
    required List<MilitaryRosterRow> rows,
    Future<List<MilitaryRosterRow>> Function()? loadRows,
    bool includeSignatures = false,
    List<RosterSigner> signers = heybetRosterSigners,
    bool printDirectly = false,
    String? timeRange,
  }) =>
      pdfShowStylePickerAndShare(
        context,
        faaliyetAdi: faaliyetAdi,
        tarih: tarih,
        rows: rows,
        loadRows: loadRows,
        includeSignatures: includeSignatures,
        signers: signers,
        printDirectly: printDirectly,
        timeRange: timeRange,
      );

  static Future<void> showStylePickerAndPrintPdf(
    BuildContext context, {
    required String faaliyetAdi,
    required String tarih,
    required List<MilitaryRosterRow> rows,
    Future<List<MilitaryRosterRow>> Function()? loadRows,
    bool includeSignatures = false,
    List<RosterSigner> signers = heybetRosterSigners,
    String? timeRange,
  }) =>
      pdfShowStylePickerAndPrint(
        context,
        faaliyetAdi: faaliyetAdi,
        tarih: tarih,
        rows: rows,
        loadRows: loadRows,
        includeSignatures: includeSignatures,
        signers: signers,
        timeRange: timeRange,
      );
}
