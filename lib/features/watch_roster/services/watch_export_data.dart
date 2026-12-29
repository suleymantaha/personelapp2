import 'package:intl/intl.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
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
    final labels = {
      DutyOrLeaveType.nobSb: l10n.watchOfficer,
      DutyOrLeaveType.mebsNob: l10n.watchMebs,
      DutyOrLeaveType.garajNob: l10n.watchGarage,
      DutyOrLeaveType.ttzaNob: l10n.watchTtza,
    };
    final duties = labels.keys
        .where((duty) =>
            dates.any((date) => roster.records(date, duty).isNotEmpty))
        .toList();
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
      final columns = [
        for (final duty in duties)
          [
            for (final record in roster.records(key, duty))
              for (final person in record.personnel) person.personnelName,
          ],
      ];
      final week = weeks[index ~/ 7];
      final weekday = index % 7;
      week[weekday] = [
        week[weekday],
        for (var column = 0; column < duties.length; column++)
          if (columns[column].isNotEmpty) ...[
            labels[duties[column]]!,
            ...columns[column],
          ],
      ].join('\n');
      final count = columns.fold<int>(0, (n, c) => c.length > n ? c.length : n);
      for (var i = 0; i < count; i++) {
        rows.add([
          dateFormat.format(date),
          for (final column in columns) i < column.length ? column[i] : ''
        ]);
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
      headers: [l10n.activityDate, for (final duty in duties) labels[duty]!],
      weeks: weeks,
      rows: rows,
    );
  }
}
