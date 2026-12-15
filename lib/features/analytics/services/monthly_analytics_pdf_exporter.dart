import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:personelapp2/core/theme/document_palette.dart';
import '../domain/team_analytics.dart';
import '../domain/x_day_summary.dart';

/// Generates a clean, presentation-ready PDF summary covering net X days,
/// team workload, duty distribution, and per-personnel X counts.
class MonthlyAnalyticsPdfExporter {
  const MonthlyAnalyticsPdfExporter._();

  static Future<Uint8List> generate({
    required TeamAnalytics data,
    required AnalyticsExecutiveSummary summary,
    DateTime? generatedAt,
  }) async {
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );
    final now = generatedAt ?? DateTime.now();
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final avgFmt = NumberFormat('0.0', 'tr_TR');
    final periodLabel = summary.start == summary.end
        ? DateFormat('dd.MM.yyyy').format(analyticsDate(summary.start))
        : '${DateFormat('dd.MM.yyyy').format(analyticsDate(summary.start))} - '
            '${DateFormat('dd.MM.yyyy').format(analyticsDate(summary.end))}';
    final teamScope = data.filter.teamId == null
        ? 'Tüm Timler'
        : (data.teams[data.filter.teamId] ?? 'Tim #${data.filter.teamId}');
    final dutyScope = data.filter.duty ?? 'Tüm Görevler';

    final document = pw.Document(
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
      title: 'Tim Görev ve Çarpı (X) Analiz Raporu',
    );

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Text(
              'GÖREV, TİM VE ÇARPI (X) ANALİZ RAPORU',
              textAlign: pw.TextAlign.center,
              style:
                  pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Dönem: $periodLabel  |  Kapsam: $teamScope · $dutyScope',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 9.5),
            ),
            pw.SizedBox(height: 8),
            pw.Divider(color: DocumentPalette.pdfGrid, thickness: 0.7),
            pw.SizedBox(height: 6),
          ],
        ),
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Oluşturma: ${DateFormat('dd.MM.yyyy HH:mm').format(now)}',
              style: const pw.TextStyle(fontSize: 8),
            ),
            pw.Text(
              'Sayfa ${context.pageNumber} / ${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 8),
            ),
          ],
        ),
        build: (_) => [
          _kpiRow(summary, countFmt, avgFmt),
          pw.SizedBox(height: 14),
          _sectionTitle('1. Tim Analizi'),
          if (summary.teams.isEmpty)
            pw.Text('Seçilen dönemde tim kaydı bulunamadı.',
                style: const pw.TextStyle(fontSize: 9.5))
          else
            _table(
              headers: const [
                'Tim',
                'Yapılan Görev',
                'Toplam X',
                'Ort. X / Kişi',
                'Katılan Kişi',
                'Aktif Gün',
              ],
              rows: [
                for (final t in summary.teams)
                  [
                    t.teamName,
                    countFmt.format(t.taskCount),
                    countFmt.format(t.totalXDays),
                    avgFmt.format(t.averageXPerPerson),
                    countFmt.format(t.uniquePersonnel),
                    countFmt.format(t.activeDays),
                  ],
              ],
            ),
          pw.SizedBox(height: 14),
          _sectionTitle('2. Görev Türü Dağılımı'),
          if (summary.duties.isEmpty)
            pw.Text('Seçilen dönemde görev kaydı bulunamadı.',
                style: const pw.TextStyle(fontSize: 9.5))
          else
            _table(
              headers: const [
                'Görev Türü',
                'Yapılan Görev',
                'Toplam X',
                'Aktif Gün',
                'Farklı Kişi',
                'Tim',
              ],
              rows: [
                for (final d in summary.duties)
                  [
                    d.duty,
                    countFmt.format(d.taskCount),
                    countFmt.format(d.totalXDays),
                    countFmt.format(d.activeDays),
                    countFmt.format(d.uniquePersonnel),
                    countFmt.format(d.teamCount),
                  ],
              ],
            ),
          pw.SizedBox(height: 14),
          _sectionTitle('3. Personel Net Çarpı (X) Dağılımı'),
          if (summary.personnel.isEmpty)
            pw.Text('Seçilen dönemde personel çarpı kaydı bulunamadı.',
                style: const pw.TextStyle(fontSize: 9.5))
          else
            _table(
              headers: const [
                'S.No',
                'Personel',
                'Tim',
                'Net X',
                'Görev',
                'Görev Kırılımı',
              ],
              rows: [
                for (var i = 0; i < summary.personnel.length; i++)
                  [
                    '${i + 1}',
                    summary.personnel[i].personnelName,
                    summary.personnel[i].teamName,
                    countFmt.format(summary.personnel[i].xDays),
                    countFmt.format(summary.personnel[i].taskCount),
                    summary.personnel[i].dutyDays.entries
                        .take(3)
                        .map((e) => '${e.key}:${e.value}')
                        .join(', '),
                  ],
              ],
            ),
        ],
      ),
    );
    return document.save();
  }

  static pw.Widget _kpiRow(
    AnalyticsExecutiveSummary s,
    NumberFormat countFmt,
    NumberFormat avgFmt,
  ) {
    pw.Widget box(String label, String value, String sub) => pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              color: DocumentPalette.pdfHeader,
              border: pw.Border.all(color: DocumentPalette.pdfGrid, width: 0.6),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(label, style: const pw.TextStyle(fontSize: 8)),
                pw.SizedBox(height: 3),
                pw.Text(value,
                    style: pw.TextStyle(
                        fontSize: 13, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 2),
                pw.Text(sub, style: const pw.TextStyle(fontSize: 7.5)),
              ],
            ),
          ),
        );

    return pw.Row(
      children: [
        box('Toplam Çarpı (X)', '${countFmt.format(s.totalXDays)} X',
            'Ort. ${avgFmt.format(s.averageXPerPerson)} X / kişi'),
        pw.SizedBox(width: 6),
        box('Yapılan Görev', countFmt.format(s.totalTasks),
            s.topDuty ?? 'Kayıt yok'),
        pw.SizedBox(width: 6),
        box('Aktif Tim / Kişi', '${s.teams.length} tim',
            '${countFmt.format(s.uniquePersonnel)} farklı kişi'),
        pw.SizedBox(width: 6),
        box('Faaliyet Günü', '${s.recordedDays} / ${s.totalDays}',
            'Kapsanan aktif gün'),
      ],
    );
  }

  static pw.Widget _sectionTitle(String title) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Text(
          title,
          style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
        ),
      );

  static pw.Widget _table({
    required List<String> headers,
    required List<List<String>> rows,
  }) =>
      pw.TableHelper.fromTextArray(
        headers: headers,
        data: rows,
        border: pw.TableBorder.all(color: DocumentPalette.pdfGrid, width: 0.5),
        headerStyle: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
        headerDecoration:
            const pw.BoxDecoration(color: DocumentPalette.pdfHeader),
        cellStyle: const pw.TextStyle(fontSize: 8.5),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      );
}
