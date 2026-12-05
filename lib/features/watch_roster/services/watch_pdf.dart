import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:personelapp2/core/theme/document_palette.dart';

import 'watch_export_data.dart';

/// A monthly calendar followed by independently paginated assignment details.
Future<Uint8List> generateWatchPdf(WatchExportData data) async {
  final regular = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
  );
  final bold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
  );
  final document = pw.Document(
    theme: pw.ThemeData.withFont(base: regular, bold: bold),
    title: data.title,
  );
  final format = PdfPageFormat.a4.landscape;
  const margin = pw.EdgeInsets.all(28);
  document.addPage(pw.Page(
    pageFormat: format,
    margin: margin,
    build: (_) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _heading(data.title),
        pw.SizedBox(height: 12),
        _heading(data.calendarLabel, size: 12),
        pw.SizedBox(height: 12),
        pw.Table(
          border: pw.TableBorder.all(color: DocumentPalette.pdfGrid, width: .5),
          columnWidths: {
            for (var i = 0; i < data.weekdays.length; i++)
              i: const pw.FlexColumnWidth(),
          },
          children: [
            _tableRow(data.weekdays, header: true),
            for (final week in data.weeks)
              pw.TableRow(children: [
                for (final day in week)
                  pw.Container(
                    height: 52,
                    alignment: pw.Alignment.center,
                    color: day.contains('*')
                        ? DocumentPalette.pdfStripe
                        : DocumentPalette.pdfPaper,
                    child: pw.Text(day,
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: day.contains('*')
                              ? pw.FontWeight.bold
                              : pw.FontWeight.normal,
                        )),
                  ),
              ]),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Text(data.legend, style: const pw.TextStyle(fontSize: 10)),
      ],
    ),
  ));
  document.addPage(pw.MultiPage(
    pageFormat: format,
    margin: margin,
    maxPages: data.rows.length + 2,
    header: (_) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _heading(data.title),
        pw.SizedBox(height: 5),
        _heading(data.detailLabel, size: 12),
        pw.SizedBox(height: 12),
      ],
    ),
    footer: (context) => pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text('${context.pageNumber} / ${context.pagesCount}',
          style: const pw.TextStyle(fontSize: 8)),
    ),
    build: (_) => [
      pw.Table(
        border: pw.TableBorder.all(color: DocumentPalette.pdfGrid, width: .5),
        columnWidths: const {
          0: pw.FlexColumnWidth(1),
          1: pw.FlexColumnWidth(1.2),
          2: pw.FlexColumnWidth(2.5),
          3: pw.FlexColumnWidth(2),
          4: pw.FlexColumnWidth(1.5),
        },
        children: [
          _tableRow(data.headers, header: true),
          for (final row in data.rows) _tableRow(row),
        ],
      ),
    ],
  ));
  return document.save();
}

pw.Widget _heading(String text, {double size = 16}) => pw.Text(
      text,
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(fontSize: size, fontWeight: pw.FontWeight.bold),
    );

pw.TableRow _tableRow(List<String> values, {bool header = false}) =>
    pw.TableRow(
      repeat: header,
      decoration: header
          ? const pw.BoxDecoration(color: DocumentPalette.pdfHeader)
          : null,
      children: [
        for (final value in values)
          pw.Padding(
            padding: const pw.EdgeInsets.all(5),
            child: pw.Text(value,
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight:
                      header ? pw.FontWeight.bold : pw.FontWeight.normal,
                )),
          ),
      ],
    );
