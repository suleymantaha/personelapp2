import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:personelapp2/features/watch_roster/services/watch_export_data.dart';
import 'package:personelapp2/features/watch_roster/services/watch_png.dart';

WatchExportData data(List<List<String>> rows, {List<List<String>>? weeks}) =>
    WatchExportData(
      title: 'Ekim 2026',
      legend: '* Timi bilinmiyor',
      calendarLabel: 'Aylık takvim',
      detailLabel: 'Ayrıntılar',
      weekdays: const ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
      headers: const ['Tarih', 'Görev', 'Faaliyet', 'Personel', 'Tim'],
      weeks: weeks ??
          const [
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
    expect(frame.image.height, inInclusiveRange(300, 4096));
    frame.image.dispose();
    codec.dispose();
  });

  test('large weeks split into bounded PNGs without scaling text', () async {
    final pages = await generateWatchPng(data([],
        weeks: List.generate(
            6,
            (i) => List.filled(
                7, '$i *\nGece\n${List.filled(40, 'Kişi $i').join('\n')}'))));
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

  test('one oversized day continues over images and preserves its tail',
      () async {
    final long = List.filled(140, 'uzun personel açıklaması\n').join();
    final pages = await generateWatchPng(data([], weeks: [
      ['1 *\nGece\n${long}SON KAYIT', '', '', '', '', '', '']
    ]));
    final changed = await generateWatchPng(data([], weeks: [
      ['1 *\nGece\n${long}FARKLI SON', '', '', '', '', '', '']
    ]));
    expect(pages.length, greaterThan(1));
    expect(pages.length, changed.length);
    expect(pages.last, isNot(orderedEquals(changed.last)));
    for (final page in pages) {
      final codec = await ui.instantiateImageCodec(page);
      final image = (await codec.getNextFrame()).image;
      expect(image.width, 1400);
      expect(image.height, lessThanOrEqualTo(4096));
      image.dispose();
      codec.dispose();
    }
  });

  test('calendar names are not duplicated in a details section', () async {
    final calendar = await generateWatchPng(data([]));
    final withDetails = await generateWatchPng(data([
      ['2026-10-01', 'Gece', 'Faaliyet', 'AYRINTI İSMİ', 'A']
    ]));
    expect(withDetails.length, calendar.length);
    for (var i = 0; i < calendar.length; i++) {
      expect(withDetails[i], orderedEquals(calendar[i]));
    }
  });
}
