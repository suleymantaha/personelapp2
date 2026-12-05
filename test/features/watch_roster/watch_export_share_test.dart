import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personelapp2/features/analytics/domain/team_analytics.dart';
import 'package:personelapp2/features/watch_roster/domain/watch_roster.dart';
import 'package:personelapp2/features/watch_roster/presentation/watch_export_action.dart';

import 'watch_roster_test.dart' show entry;

void main() {
  testWidgets('each menu choice hands a real selected-month file to sharing',
      (tester) async {
    await initializeDateFormatting('tr');
    final root = Directory.systemTemp.createTempSync('watch_share_test_');
    final messenger = tester.binding.defaultBinaryMessenger;
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    const share = MethodChannel('dev.fluttercommunity.plus/share');
    Map<dynamic, dynamic>? received;
    messenger.setMockMethodCallHandler(paths, (_) async => root.path);
    messenger.setMockMethodCallHandler(share, (call) async {
      received = call.arguments as Map;
      return 'dev.fluttercommunity.plus/share/unavailable';
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(paths, null);
      messenger.setMockMethodCallHandler(share, null);
      root.deleteSync(recursive: true);
    });
    final roster = WatchRoster(TeamAnalytics(
      filter: AnalyticsFilter(start: '2026-12-01', end: '2026-12-31'),
      entries: [entry(7, 1, '2026-12-12')],
    ));
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            appBar: AppBar(
      actions: [WatchExportAction(month: DateTime(2026, 12), roster: roster)],
    ))));
    for (final (label, extension, magic) in [
      ('Excel', 'xlsx', [0x50, 0x4b]),
      ('PDF', 'pdf', [0x25, 0x50, 0x44, 0x46]),
      ('Uzun görsel (PNG)', 'png', [0x89, 0x50, 0x4e, 0x47]),
    ]) {
      received = null;
      await tester.tap(find.byTooltip('Dışa aktar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pump();
      final timer = Stopwatch()..start();
      while (received == null && timer.elapsed < const Duration(seconds: 10)) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(received, isNotNull, reason: label);
      final file = File((received!['paths'] as List).single as String);
      expect(file.uri.pathSegments.last, startsWith('nobet_cizelgesi_2026-12'));
      expect(file.path, endsWith('.$extension'));
      expect(file.readAsBytesSync().take(magic.length), magic);
      await tester.pumpAndSettle();
    }
  });
}
