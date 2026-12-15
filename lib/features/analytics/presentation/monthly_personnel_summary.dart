import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../domain/monthly_analytics_report.dart';

String monthlyCount(num value) =>
    NumberFormat.decimalPattern('tr_TR').format(value);
String monthlyPercent(double value) =>
    NumberFormat('0.0', 'tr_TR').format(value * 100);

class MonthlyPersonnelSummary extends StatelessWidget {
  const MonthlyPersonnelSummary({super.key, required this.report});
  final MonthlyAnalyticsReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final totalX = report.executiveSummary.totalXDays;
    final stats = [
      (
        'Personel mevcudu (güncel)',
        report.currentHeadcount == null
            ? 'Bilinmiyor'
            : '${monthlyCount(report.currentHeadcount!)} kişi',
        Icons.groups_outlined,
        scheme.primary,
      ),
      (
        'Görev alan farklı kişi',
        '${monthlyCount(report.uniquePersonnel)} kişi',
        Icons.badge_outlined,
        scheme.secondary,
      ),
      (
        'Toplam çarpı (X)',
        '${monthlyCount(totalX)} X',
        Icons.grid_on_rounded,
        scheme.tertiary,
      ),
      (
        'Toplam görevlendirme',
        '${monthlyCount(report.assignmentCount)} atama',
        Icons.assignment_turned_in_outlined,
        scheme.primary,
      ),
    ];

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LayoutBuilder(builder: (context, constraints) {
        final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.4;
        final columns = largeText
            ? 1
            : constraints.maxWidth >= 800
                ? 4
                : constraints.maxWidth >= 340
                    ? 2
                    : 1;
        final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
        return Wrap(spacing: 8, runSpacing: 8, children: [
          for (final stat in stats)
            SizedBox(
              width: width,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(stat.$3, size: 15, color: stat.$4),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          stat.$1,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 6),
                    Text(
                      stat.$2,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: stat.$4,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ]);
      }),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kayıt bulunan gün: ${monthlyCount(report.recordedDays)} / '
              '${monthlyCount(report.totalDays)} · Tim bilgisi kapsaması: '
              '%${monthlyPercent(report.teamCoverage)}',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              report.currentHeadcount == null
                  ? 'Güncel personel mevcudu bilinmiyor; görev kayıtlarından türetilmez.'
                  : 'Güncel mevcut${report.headcountAsOf == null ? '' : ' (${DateFormat('dd.MM.yyyy').format(report.headcountAsOf!)})'}: yetkili aktif, demo olmayan personel. Ay, görev ve durum filtresinden bağımsızdır.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Bir kişinin atanması tam tim görevi anlamına gelmez.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ]);
  }
}
