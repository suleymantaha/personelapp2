import 'package:intl/intl.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import '../domain/watch_roster.dart';

class WatchExportData {
  const WatchExportData({
    required this.title,
    required this.legend,
    required this.calendarLabel,
    required this.detailLabel,
    required this.weekdays,
    required this.headers,
    required this.weeks,
    required this.rows,
  });

  final String title, legend, calendarLabel, detailLabel;
  final List<String> weekdays, headers;
  final List<List<String>> weeks, rows;

  factory WatchExportData.fromRoster(
      DateTime month, WatchRoster roster, AppLocalizations l10n) {
    final first = DateTime.utc(month.year, month.month);
    final days = DateTime.utc(month.year, month.month + 1, 0).day;
    final offset = first.weekday - 1;
    final weeks =
        List.generate((days + offset + 6) ~/ 7, (_) => List.filled(7, ''));
    final dates = roster.dates.toSet();
    final rows = <List<String>>[];
    final locale = l10n.localeName;
    final dateFormat = DateFormat.yMd(locale);
    final dayFormat = NumberFormat.decimalPattern(locale);
    for (var day = 1; day <= days; day++) {
      final date = DateTime.utc(month.year, month.month, day);
      final key = date.toIso8601String().substring(0, 10);
      final index = day - 1 + offset;
      final marked = dates.contains(key);
      weeks[index ~/ 7][index % 7] =
          '${dayFormat.format(day)}${marked ? ' *' : ''}';
      if (!marked) continue;
      for (final duty in watchDuties.entries) {
        for (final record in roster.records(key, duty.key)) {
          for (final person in record.personnel) {
            rows.add([
              dateFormat.format(date),
              duty.value,
              record.activityName,
              person.personnelName,
              person.teamName.isEmpty
                  ? l10n.watchExportUnknownTeam
                  : person.teamName
            ]);
          }
        }
      }
    }
    final weekdayFormat = DateFormat.E(locale);
    return WatchExportData(
      title: l10n.watchExportTitle(DateFormat.yMMMM(locale).format(first)),
      legend: l10n.watchExportLegend,
      calendarLabel: l10n.watchExportCalendar,
      detailLabel: l10n.watchExportDetails,
      weekdays: List.generate(
          7, (i) => weekdayFormat.format(DateTime.utc(2024, 1, i + 1))),
      headers: [
        l10n.activityDate,
        l10n.watchExportDuty,
        l10n.commonActivity,
        l10n.watchExportPerson,
        l10n.watchExportTeam
      ],
      weeks: weeks,
      rows: rows,
    );
  }
}
