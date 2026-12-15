import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/core/theme/duty_color_palette.dart';
import '../domain/monthly_analytics_report.dart';
import 'monthly_personnel_summary.dart';

class MonthlyReportSections extends StatelessWidget {
  const MonthlyReportSections({super.key, required this.report});
  final MonthlyAnalyticsReport report;

  Color _dutyBarColor(String duty, bool isDark) =>
      DutyColorPalette.colorFor(duty, isDark: isDark);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Card(
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Görev dağılımı',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(
              'Yüzdeler, seçili dönemdeki tüm görevlendirmelerin payıdır.',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            for (final duty in report.duties) _dutyRow(context, duty),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      Card(
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Tim × görev matrisi',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(
              'Her hücre farklı kişi / atama sayısıdır. Satır toplamındaki kişiler görevler arasında tekilleştirilir. Yana kaydırın.',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            if (report.teams.isEmpty)
              const Text('Yetkili tim kaydı bulunamadı.')
            else
              SingleChildScrollView(
                  scrollDirection: Axis.horizontal, child: _matrix(context)),
          ]),
        ),
      ),
    ]);
  }

  Widget _dutyRow(BuildContext context, MonthlyDutyCount duty) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratio =
        report.assignmentCount == 0 ? 0.0 : duty.count / report.assignmentCount;
    final color = _dutyBarColor(duty.duty, theme.brightness == Brightness.dark);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(
          '${duty.duty} · ${monthlyCount(duty.count)} atama · %${monthlyPercent(ratio)}',
          style: theme.textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            minHeight: 8,
            value: ratio,
            color: color,
            backgroundColor: scheme.surfaceContainerHighest,
            semanticsLabel: duty.duty,
          ),
        ),
      ]),
    );
  }

  Widget _matrix(BuildContext context) {
    final maxCell = report.teams
        .expand((team) => team.duties.values)
        .fold<int>(1, (max, value) => value > max ? value : max);
    return DataTable(
        dataRowMinHeight: 48,
        dataRowMaxHeight: double.infinity,
        columns: [
          const DataColumn(label: Text('Tim')),
          for (final duty in report.duties)
            DataColumn(label: SizedBox(width: 150, child: Text(duty.duty))),
          const DataColumn(label: Text('Toplam'), numeric: true)
        ],
        rows: [
          for (final team in report.teams)
            DataRow(cells: [
              DataCell(SizedBox(width: 120, child: Text(team.name))),
              for (final duty in report.duties)
                DataCell(Container(
                    width: 150,
                    padding: const EdgeInsets.all(8),
                    color: Theme.of(context).colorScheme.primary.withValues(
                        alpha: (team.duties[duty.duty] ?? 0) / maxCell * 0.3),
                    child: Text(
                        '${monthlyCount(team.uniquePersonnelByDuty[duty.duty] ?? 0)} kişi / ${monthlyCount(team.duties[duty.duty] ?? 0)} atama'))),
              DataCell(Text(
                  '${monthlyCount(team.uniquePersonnel)} kişi / ${monthlyCount(team.total)} atama')),
            ])
        ]);
  }
}
