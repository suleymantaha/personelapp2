import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/activity/domain/conflict_checker.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/watch_roster/domain/watch_roster.dart';
import 'package:personelapp2/features/watch_roster/presentation/watch_export_action.dart';
import 'package:personelapp2/features/watch_roster/services/watch_export_data.dart';
import 'package:personelapp2/features/watch_roster/services/watch_png.dart';

import 'watch_roster_test.dart' show entry;

void main() {
  test('watchDuties keys align with DutyOrLeaveType constants', () {
    expect(watchDuties.keys.toList(), [
      DutyOrLeaveType.mebsNob,
      DutyOrLeaveType.garajNob,
      DutyOrLeaveType.ttzaNob,
      DutyOrLeaveType.nobSb,
    ]);
  });

  test('generateWatchPng paints marked cells with DocumentPalette.dutyHex green (#C8E6C9)',
      () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    const data = WatchExportData(
      title: 'Ekim 2026',
      legend: '* Görevli',
      calendarLabel: 'Takvim',
      detailLabel: 'Ayrıntılar',
      weekdays: ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
      headers: ['Tarih', 'MEBS NÖB.'],
      weeks: [
        ['1 *\nMEBS NÖB.\nAli', '2', '3', '4', '5', '6', '7'],
      ],
      rows: [],
    );

    final pages = await generateWatchPng(data);
    final codec = await ui.instantiateImageCodec(pages.single);
    final image = (await codec.getNextFrame()).image;
    final byteData =
        await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    codec.dispose();

    final bytes = byteData!.buffer.asUint8List();
    var hasDutyGreen = false;
    var hasLegacyYellow = false;
    for (var i = 0; i + 3 < bytes.length; i += 4) {
      final r = bytes[i];
      final g = bytes[i + 1];
      final b = bytes[i + 2];
      // DocumentPalette.dutyHex = #C8E6C9 (200, 230, 201)
      if (r == 0xC8 && g == 0xE6 && b == 0xC9) hasDutyGreen = true;
      // Legacy hardcoded yellow = #FFF9C4 (255, 249, 196)
      if (r == 0xFF && g == 0xF9 && b == 0xC4) hasLegacyYellow = true;
    }

    expect(hasDutyGreen, isTrue);
    expect(hasLegacyYellow, isFalse);
  });

  testWidgets('WatchExportAction cleans stale roster_export_* temp folders before exporting',
      (tester) async {
    await initializeDateFormatting('tr');
    final root = Directory.systemTemp.createTempSync('watch_clean_tdd_');
    final staleDir = Directory('${root.path}/roster_export_stale')
      ..createSync();
    final staleFile = File('${staleDir.path}/old.pdf')
      ..writeAsBytesSync([1, 2, 3]);
    staleFile.setLastModifiedSync(
      DateTime.now().subtract(const Duration(days: 2)),
    );

    final messenger = tester.binding.defaultBinaryMessenger;
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    const share = MethodChannel('dev.fluttercommunity.plus/share');
    var shared = false;
    messenger.setMockMethodCallHandler(paths, (_) async => root.path);
    messenger.setMockMethodCallHandler(share, (_) async {
      shared = true;
      return 'dev.fluttercommunity.plus/share/unavailable';
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(paths, null);
      messenger.setMockMethodCallHandler(share, null);
      if (root.existsSync()) root.deleteSync(recursive: true);
    });

    final roster = WatchRoster(TeamAnalytics(
      filter: AnalyticsFilter(start: '2026-12-01', end: '2026-12-31'),
      entries: [entry(7, 1, '2026-12-12')],
    ));

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          actions: [
            WatchExportAction(month: DateTime(2026, 12), roster: roster),
          ],
        ),
      ),
    ));

    await tester.tap(find.byTooltip('Dışa aktar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excel'));
    await tester.pump();
    final sw = Stopwatch()..start();
    while (!shared && sw.elapsed < const Duration(seconds: 10)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(shared, isTrue);
    expect(staleDir.existsSync(), isFalse);
  });
}
