import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../domain/x_day_summary.dart';

class AnalyticsExecutiveStrip extends StatelessWidget {
  const AnalyticsExecutiveStrip({super.key, required this.summary});

  final AnalyticsExecutiveSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final countFmt = NumberFormat.decimalPattern('tr_TR');
    final avgFmt = NumberFormat('0.0', 'tr_TR');
    final peopleLabel = summary.currentHeadcount == null
        ? '${countFmt.format(summary.uniquePersonnel)} kişi'
        : '${countFmt.format(summary.uniquePersonnel)} / '
            '${countFmt.format(summary.currentHeadcount!)} kişi';

    final cards = [
      (
        key: 'kpi-total-x',
        icon: Icons.close_rounded,
        title: 'Toplam Çarpı (X)',
        value: '${countFmt.format(summary.totalXDays)} X',
        subtitle: 'Ort. ${avgFmt.format(summary.averageXPerPerson)} X / kişi',
      ),
      (
        key: 'kpi-total-tasks',
        icon: Icons.task_alt_rounded,
        title: 'Yapılan Görev',
        value: '${countFmt.format(summary.totalTasks)} görev',
        subtitle: summary.topDuty == null
            ? 'Kayıt yok'
            : 'En yoğun: ${summary.topDuty}',
      ),
      (
        key: 'kpi-active-teams',
        icon: Icons.groups_2_outlined,
        title: 'Aktif Tim',
        value: '${countFmt.format(summary.teams.length)} tim',
        subtitle: peopleLabel,
      ),
      (
        key: 'kpi-recorded-days',
        icon: Icons.calendar_today_outlined,
        title: 'Faaliyet Günü',
        value: '${countFmt.format(summary.recordedDays)} / '
            '${countFmt.format(summary.totalDays)}',
        subtitle: 'Seçili aralıkta aktif gün',
      ),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
      final columns = largeText
          ? 1
          : constraints.maxWidth >= 880
              ? 4
              : constraints.maxWidth >= 240
                  ? 2
                  : 1;
      final width = (constraints.maxWidth - (columns - 1) * 8) / columns;

      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final item in cards)
            SizedBox(
              width: width,
              child: Card(
                key: ValueKey(item.key),
                margin: EdgeInsets.zero,
                color: theme.colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(item.icon,
                              size: 14, color: theme.colorScheme.primary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }
}
