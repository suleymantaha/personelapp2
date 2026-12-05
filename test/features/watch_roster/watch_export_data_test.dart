import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/watch_roster/domain/watch_roster.dart';
import 'package:personelapp2/features/watch_roster/services/watch_export_data.dart';
import 'package:personelapp2/l10n/generated/app_localizations_tr.dart';
import 'watch_roster_test.dart' show entry;

void main() {
  test('calendar and details reflect selected month and same visible roster',
      () async {
    await initializeDateFormatting('tr');
    final roster = WatchRoster(TeamAnalytics(
      filter: AnalyticsFilter(start: '2024-02-01', end: '2024-02-29'),
      entries: [
        entry(1, 1, '2024-02-29'),
        entry(3, 4, '2024-02-29', duty: 'NÖB. SB.'),
        entry(4, 5, '2024-02-28', duty: 'KAZANCI'),
        entry(1, 1, '2024-02-29'),
        entry(2, 2, '2024-03-01')
      ],
      unknownEntries: [entry(1, 3, '2024-02-29', team: null)],
    ));
    final data = WatchExportData.fromRoster(
        DateTime(2024, 2), roster, AppLocalizationsTr());
    expect(data.title, contains('Şubat 2024'));
    expect(data.weekdays.first, 'Pzt');
    expect(data.weeks.first, ['', '', '', '1', '2', '3', '4']);
    expect(data.weeks.last, [
      '26',
      '27',
      '28',
      '29 *\nNÖB. SB.\nPersonel 4\nMEBS NÖB.\nPersonel 1\nPersonel 3',
      '',
      '',
      ''
    ]);
    expect(data.headers, ['Tarih', 'NÖB. SB.', 'MEBS NÖB.']);
    expect(data.rows.map((row) => row.last), ['Personel 1', 'Personel 3']);
    expect(data.rows.every((row) => row.first == '29.02.2024'), isTrue);
  });
}
