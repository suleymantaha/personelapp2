import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:personelapp2/core/theme/document_palette.dart';
import 'package:personelapp2/l10n/generated/app_localizations.dart';
import 'watch_export_data.dart';

Future<void>? _fonts;
const _width = 1400;
const _maxHeight = 4096;
const _pageSplitThresholdHeight = 3000;
const _margin = 32.0;
const _line = 32.0;

ui.Color _hexColor(String hex) =>
    ui.Color(int.parse(hex.replaceFirst('#', ''), radix: 16) | 0xFF000000);

final _ink = _hexColor(DocumentPalette.titleTextHex);
final _grid = _hexColor(DocumentPalette.analyticsBorderHex);
const _paper = DocumentPalette.paper;
final _header = _hexColor(DocumentPalette.titleBackgroundHex);
final _markedCell = _hexColor(DocumentPalette.dutyHex);

Future<void> _loadFonts() async {
  final loader = FontLoader('WatchExport')
    ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Roboto-Bold.ttf'));
  await loader.load();
}

TextPainter _text(String value, double width, {bool bold = false}) =>
    TextPainter(
      text: TextSpan(
          text: value,
          style: TextStyle(
              fontFamily: 'WatchExport',
              fontSize: 24,
              height: 4 / 3,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: _ink)),
      strutStyle: const StrutStyle(
          fontFamily: 'WatchExport',
          fontSize: 24,
          height: 4 / 3,
          forceStrutHeight: true),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);

/// Complete calendar day/duty/personnel cells at a fixed readable font size.
/// Images are bounded to 5.8 megapixels; even a single tall week is continued.
Future<List<Uint8List>> generateWatchPng(WatchExportData data) async {
  try {
    await (_fonts ??= _loadFonts());
  } catch (_) {
    _fonts = null;
    rethrow;
  }
  final result = <Uint8List>[];
  late ui.PictureRecorder recorder;
  late ui.Canvas canvas;
  var y = _margin;
  const contentWidth = _width - 2 * _margin;
  final widths = List.filled(7, contentWidth / 7);

  void label(String value, {bool bold = false}) {
    final painter = _text(value, contentWidth, bold: bold);
    painter.paint(canvas, ui.Offset(_margin, y));
    y += painter.height + 16;
    painter.dispose();
  }

  void weekdayHeader() {
    final painters = [
      for (final weekday in data.weekdays)
        _text(weekday, widths.first - 24, bold: true)
    ];
    final height = painters.fold(0.0, (h, p) => math.max(h, p.height)) + 24;
    var x = _margin;
    for (var i = 0; i < painters.length; i++) {
      final rect = ui.Rect.fromLTWH(x, y, widths[i], height);
      canvas.drawRect(rect, ui.Paint()..color = _header);
      canvas.drawRect(
          rect,
          ui.Paint()
            ..color = _grid
            ..style = ui.PaintingStyle.stroke);
      painters[i].paint(canvas, ui.Offset(x + 12, y + 12));
      painters[i].dispose();
      x += widths[i];
    }
    y += height;
  }

  var hasContentOnPage = false;

  void start() {
    recorder = ui.PictureRecorder();
    canvas = ui.Canvas(recorder);
    canvas.drawColor(_paper, ui.BlendMode.src);
    y = _margin;
    label(data.title, bold: true);
    label(data.calendarLabel, bold: true);
    label(data.legend);
    weekdayHeader();
    hasContentOnPage = false;
  }

  Future<void> finish() async {
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(_width, (y + _margin).ceil());
      try {
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        if (bytes == null) {
          throw StateError(
            lookupAppLocalizations(const ui.Locale('tr')).watchPngEncodeError,
          );
        }
        result.add(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  start();
  for (final row in data.weeks) {
    final painters = [
      for (var i = 0; i < widths.length; i++)
        _text(i < row.length ? row[i] : '', widths[i] - 24)
    ];
    try {
      final height = painters.fold(_line, (h, p) => math.max(h, p.height));
      var offset = 0.0;
      while (offset < height) {
        final room = ((_maxHeight - _margin - y - 24) / _line).floor() * _line;
        if (hasContentOnPage &&
            (room < _line ||
                (offset == 0 &&
                    height > room &&
                    height < _pageSplitThresholdHeight))) {
          await finish();
          start();
          continue;
        }
        final effectiveRoom = math.max(room, _line);
        final slice = math.min(height - offset, effectiveRoom);
        hasContentOnPage = true;
        var x = _margin;
        for (var i = 0; i < widths.length; i++) {
          canvas.drawRect(
              ui.Rect.fromLTWH(x, y, widths[i], slice + 24),
              ui.Paint()
                ..color = i < row.length && row[i].contains('*')
                    ? _markedCell
                    : _paper);
          canvas.drawRect(
              ui.Rect.fromLTWH(x, y, widths[i], slice + 24),
              ui.Paint()
                ..color = _grid
                ..style = ui.PaintingStyle.stroke);
          canvas.save();
          canvas.clipRect(
              ui.Rect.fromLTWH(x + 12, y + 12, widths[i] - 24, slice));
          painters[i].paint(canvas, ui.Offset(x + 12, y + 12 - offset));
          canvas.restore();
          x += widths[i];
        }
        y += slice + 24;
        offset += slice;
      }
    } finally {
      for (final painter in painters) {
        painter.dispose();
      }
    }
  }
  await finish();
  return result;
}
