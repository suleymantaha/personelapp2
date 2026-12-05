import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/features/watch_roster/services/watch_export_data.dart';
import 'package:personelapp2/features/watch_roster/services/watch_png.dart';

WatchExportData data(List<List<String>> rows) => WatchExportData(
      title: 'Ekim 2026',
      legend: '* Timi bilinmiyor',
      calendarLabel: 'Aylık takvim',
      detailLabel: 'Ayrıntılar',
      weekdays: const ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
      headers: const ['Tarih', 'Görev', 'Faaliyet', 'Personel', 'Tim'],
      weeks: const [
        ['', '', '', '1*', '2', '3', '4'],
        ['5', '6', '7', '8', '9', '10', '11'],
      ],
      rows: rows,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('empty roster still produces a readable calendar PNG', () async {
    final pages = await generateWatchPng(data([]));
    expect(pages, hasLength(1));
    final codec = await ui.instantiateImageCodec(pages.single);
    final frame = await codec.getNextFrame();
    expect(frame.image.width, 1400);
    expect(frame.image.height, inInclusiveRange(400, 4096));
    frame.image.dispose();
    codec.dispose();
  });

  test('large rosters split into bounded PNGs without scaling text', () async {
    final pages = await generateWatchPng(data(List.generate(
        120, (i) => ['2026-10-01', 'Gece', 'Faaliyet $i', 'Kişi $i', 'A'])));
    expect(pages.length, greaterThan(1));
    for (final bytes in pages) {
      expect(bytes.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
      final codec = await ui.instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;
      expect(image.width, 1400);
      expect(image.height, lessThanOrEqualTo(4096));
      image.dispose();
      codec.dispose();
    }
  });

  test('one oversized cell continues over images and preserves its tail',
      () async {
    final long = List.filled(140, 'uzun personel açıklaması\n').join();
    final pages = await generateWatchPng(data([
      ['2026-10-01', 'Gece', 'Faaliyet', '${long}SON KAYIT', 'A']
    ]));
    final changed = await generateWatchPng(data([
      ['2026-10-01', 'Gece', 'Faaliyet', '${long}FARKLI SON', 'A']
    ]));
    expect(pages.length, greaterThan(1));
    expect(pages.length, changed.length);
    expect(pages.last, isNot(orderedEquals(changed.last)));
  });
}
