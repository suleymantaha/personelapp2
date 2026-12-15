import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:personelapp2/core/theme/document_palette.dart';
import '../domain/team_analytics.dart';
import '../domain/x_day_summary.dart';

/// Generates a 16:9 landscape executive briefing PDF covering balance score,
/// effective duty rate, team Min-Avg-Max load, duty distribution, and net X.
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
      title: 'Aylık Görev, Tim ve Çarpı (X) Brifing Raporu',
    );

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        header: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Container(
              padding:
                  const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const pw.BoxDecoration(
                color: DocumentPalette.pdfHeader,
                borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'AYLIK GÖREV, TİM VE ÇARPI (X) BRİFİNG RAPORU',
                    style: pw.TextStyle(
                        fontSize: 13, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    '$periodLabel  |  $teamScope · $dutyScope',
                    style: const pw.TextStyle(fontSize: 9.5),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 8),
          ],
        ),
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'NİZAM · Oluşturma: ${DateFormat('dd.MM.yyyy HH:mm').format(now)}',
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
          if (summary.insights.isNotEmpty) ...[
            pw.SizedBox(height: 8),
            pw.Container(
              padding:
                  const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: pw.BoxDecoration(
                border:
                    pw.Border.all(color: DocumentPalette.pdfGrid, width: 0.7),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.Text(
                'Ay Sonu Tespitleri: ${summary.insights.join('  •  ')}',
                style:
                    pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
              ),
            ),
          ],
          pw.SizedBox(height: 12),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 55,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle('1. Tim Yük ve Denge Analizi'),
                    if (summary.teams.isEmpty)
                      pw.Text('Tim kaydı yok.',
                          style: const pw.TextStyle(fontSize: 9))
                    else
                      _table(
                        headers: const [
                          'Tim',
                          'Görev',
                          'Toplam X',
                          'Min–Ort–Max',
                          'İZ/RAP',
                          'Fiili %',
                        ],
                        rows: [
                          for (final t in summary.teams)
                            [
                              t.teamName,
                              countFmt.format(t.taskCount),
                              countFmt.format(t.totalXDays),
                              '${t.minX}–${avgFmt.format(t.averageXPerPerson)}–${t.maxX}',
                              '${t.leaveDays}g',
                              '%${(t.effectiveRate * 100).round()}',
                            ],
                        ],
                      ),
                  ],
                ),
              ),
              pw.SizedBox(width: 14),
              pw.Expanded(
                flex: 45,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    _sectionTitle('2. Görev Türü Dağılımı'),
                    if (summary.duties.isEmpty)
                      pw.Text('Görev kaydı yok.',
                          style: const pw.TextStyle(fontSize: 9))
                    else
                      _table(
                        headers: const [
                          'Görev Türü',
                          'Görev',
                          'Toplam X',
                          'Kişi',
                          'Tim',
                        ],
                        rows: [
                          for (final d in summary.duties)
                            [
                              d.duty,
                              countFmt.format(d.taskCount),
                              countFmt.format(d.totalXDays),
                              countFmt.format(d.uniquePersonnel),
                              countFmt.format(d.teamCount),
                            ],
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 14),
          _sectionTitle('3. Personel Net Çarpı (X) ve Görev Kırılımı'),
          if (summary.personnel.isEmpty)
            pw.Text('Seçilen dönemde personel çarpı kaydı bulunamadı.',
                style: const pw.TextStyle(fontSize: 9))
          else
            _table(
              headers: const [
                'S.No',
                'Personel',
                'Tim',
                'Net X',
                'İZ/RAP',
                'Fiili %',
                'Görev',
                'Görev Türü Gün Kırılımı',
              ],
              rows: [
                for (var i = 0; i < summary.personnel.length; i++)
                  [
                    '${i + 1}',
                    summary.personnel[i].personnelName,
                    summary.personnel[i].teamName,
                    countFmt.format(summary.personnel[i].xDays),
                    '${summary.personnel[i].leaveDays}g',
                    '%${(summary.personnel[i].effectiveRate * 100).round()}',
                    countFmt.format(summary.personnel[i].taskCount),
                    summary.personnel[i].dutyDays.entries
                        .take(4)
                        .map((e) => '${e.key}: ${e.value}g')
                        .join(' · '),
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
            padding: const pw.EdgeInsets.all(7),
            decoration: pw.BoxDecoration(
              color: DocumentPalette.pdfHeader,
              border: pw.Border.all(color: DocumentPalette.pdfGrid, width: 0.6),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(label, style: const pw.TextStyle(fontSize: 7.5)),
                pw.SizedBox(height: 2),
                pw.Text(value,
                    style: pw.TextStyle(
                        fontSize: 12.5, fontWeight: pw.FontWeight.bold)),
                pw.Text(sub, style: const pw.TextStyle(fontSize: 7.5)),
              ],
            ),
          ),
        );

    return pw.Row(
      children: [
        box('TOPLAM ÇARPI', '${countFmt.format(s.totalXDays)} X',
            'Ort. ${avgFmt.format(s.averageXPerPerson)} X / kişi'),
        pw.SizedBox(width: 6),
        box('YAPILAN GÖREV', countFmt.format(s.totalTasks),
            s.topDuty ?? 'Kayıt yok'),
        pw.SizedBox(width: 6),
        box('AKTİF TİM / KİŞİ', '${s.teams.length} tim',
            '${countFmt.format(s.uniquePersonnel)} farklı kişi'),
        pw.SizedBox(width: 6),
        box('FİİLİ ORAN', '%${(s.effectiveRate * 100).round()}',
            'Müsait güne oran'),
        pw.SizedBox(width: 6),
        box('DENGE SKORU', '${s.balanceScore} / 100', s.balanceLabel),
      ],
    );
  }

  static pw.Widget _sectionTitle(String title) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 5),
        child: pw.Text(
          title,
          style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold),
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
        headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
        headerDecoration:
            const pw.BoxDecoration(color: DocumentPalette.pdfHeader),
        cellStyle: const pw.TextStyle(fontSize: 8),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3.5),
      );
}
