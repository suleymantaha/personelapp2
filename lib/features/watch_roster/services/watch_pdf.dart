import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:personelapp2/core/theme/document_palette.dart';

import 'watch_export_data.dart';

const _fontSize = 10.0;
const _linesPerFragment = 12;

/// Prints the calendar once, continuing crowded weeks on subsequent pages.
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
  const margin = 24.0;
  final cellWidth = (format.width - margin * 2) / 7 - 10;
  document.addPage(pw.MultiPage(
    pageFormat: format,
    margin: const pw.EdgeInsets.all(margin),
    // Each fragment fits a page; input length is a conservative upper bound.
    maxPages: data.weeks.fold<int>(2,
        (count, week) => count + week.fold<int>(0, (n, day) => n + day.length)),
    header: (_) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Text(data.title,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 5),
        pw.Text(data.calendarLabel,
            textAlign: pw.TextAlign.center,
            style: const pw.TextStyle(fontSize: 10)),
        if (data.legend.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text(data.legend,
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 9)),
        ],
        pw.SizedBox(height: 8),
      ],
    ),
    footer: (context) => pw.Padding(
      padding: const pw.EdgeInsets.only(top: 6),
      child: pw.Text('${context.pageNumber} / ${context.pagesCount}',
          textAlign: pw.TextAlign.right,
          style: const pw.TextStyle(fontSize: 8)),
    ),
    build: (context) {
      final font = regular.getFont(context);
      final weeks = [
        for (final week in data.weeks) ..._weekFragments(week, font, cellWidth),
      ];
      return [
        pw.Table(
          border: pw.TableBorder.all(color: DocumentPalette.pdfGrid, width: .5),
          columnWidths: {
            for (var i = 0; i < 7; i++) i: const pw.FlexColumnWidth(),
          },
          children: [
            pw.TableRow(
              repeat: true,
              decoration:
                  const pw.BoxDecoration(color: DocumentPalette.pdfHeader),
              children: [
                for (final label in data.weekdays)
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(5),
                    child: pw.Text(label,
                        style: pw.TextStyle(
                            fontSize: 9, fontWeight: pw.FontWeight.bold)),
                  ),
              ],
            ),
            for (final week in weeks)
              pw.TableRow(children: [
                for (final day in week)
                  pw.Container(
                    constraints: const pw.BoxConstraints(minHeight: 50),
                    padding: const pw.EdgeInsets.all(4),
                    alignment: pw.Alignment.topLeft,
                    child: pw.Text(day,
                        style: const pw.TextStyle(fontSize: _fontSize)),
                  ),
              ]),
          ],
        ),
      ];
    },
  ));
  return document.save();
}

/// A PDF table can split between rows, but cannot split an oversized row.
/// Wrap with the embedded font's real metrics before slicing dense weeks.
List<List<String>> _weekFragments(
    List<String> week, PdfFont font, double width) {
  final cells = [for (final day in week) _cellFragments(day, font, width)];
  final count =
      cells.fold<int>(1, (n, fragments) => math.max(n, fragments.length));
  return [
    for (var fragment = 0; fragment < count; fragment++)
      [
        for (final fragments in cells)
          fragment < fragments.length ? fragments[fragment] : '',
      ],
  ];
}

List<String> _cellFragments(String text, PdfFont font, double width) {
  final source = text.split('\n');
  final fragments = <String>[];
  var lines = <String>[];
  void flush() {
    fragments.add([source.first, ...lines].join('\n'));
    lines = [];
  }

  for (final value in source.skip(1)) {
    final wrapped = _wrap(value, font, width);
    // Keep an ordinary name together, even when it wraps inside the cell.
    if (lines.isNotEmpty && lines.length + wrapped.length > _linesPerFragment) {
      flush();
    }
    for (final line in wrapped) {
      if (lines.length == _linesPerFragment) flush();
      lines.add(line);
    }
  }
  if (lines.isNotEmpty || fragments.isEmpty) flush();
  return fragments;
}

List<String> _wrap(String text, PdfFont font, double width) {
  final result = <String>[];
  for (final source in text.split('\n')) {
    var line = '';
    for (final rune in source.runes) {
      final character = String.fromCharCode(rune);
      if (line.isNotEmpty &&
          font.stringMetrics('$line$character').width * _fontSize > width) {
        final space = line.lastIndexOf(' ');
        if (space > 0) {
          result.add(line.substring(0, space));
          line = line.substring(space + 1);
        } else {
          result.add(line);
          line = '';
        }
      }
      line += character;
    }
    result.add(line);
  }
  return result;
}
