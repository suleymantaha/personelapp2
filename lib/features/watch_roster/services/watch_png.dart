import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'watch_export_data.dart';

Future<void>? _fonts;
const _width = 1400;
const _maxHeight = 4096;
const _margin = 32.0;
const _line = 32.0;
const _ink = ui.Color(0xFF1B365D);
const _grid = ui.Color(0xFFA7B8CE);
const _paper = ui.Color(0xFFFFFFFF);
const _header = ui.Color(0xFFE8EEF5);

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

/// Calendar first, then complete detail rows at a fixed readable font size.
/// Images are bounded to 5.8 megapixels; even a single tall row is continued.
Future<List<Uint8List>> generateWatchPng(WatchExportData data) async {
  await (_fonts ??= _loadFonts());
  final result = <Uint8List>[];
  late ui.PictureRecorder recorder;
  late ui.Canvas canvas;
  var y = _margin;
  const contentWidth = _width - 2 * _margin;
  const widths = [192.0, 180.0, 328.0, 408.0, 228.0];

  void label(String value, {bool bold = false}) {
    final painter = _text(value, contentWidth, bold: bold);
    painter.paint(canvas, ui.Offset(_margin, y));
    y += painter.height + 16;
    painter.dispose();
  }

  void cells(List<String> values, List<double> columns,
      {bool heading = false, bool calendar = false}) {
    final painters = [
      for (var i = 0; i < columns.length; i++)
        _text(i < values.length ? values[i] : '', columns[i] - 24,
            bold: heading)
    ];
    final height = painters.fold(0.0, (h, p) => math.max(h, p.height)) + 24;
    var x = _margin;
    for (var i = 0; i < columns.length; i++) {
      final rect = ui.Rect.fromLTWH(x, y, columns[i], height);
      canvas.drawRect(
          rect,
          ui.Paint()
            ..color = heading
                ? _header
                : calendar && i < values.length && values[i].contains('*')
                    ? const ui.Color(0xFFFFF9C4)
                    : _paper);
      canvas.drawRect(
          rect,
          ui.Paint()
            ..color = _grid
            ..style = ui.PaintingStyle.stroke);
      painters[i].paint(canvas, ui.Offset(x + 12, y + 12));
      painters[i].dispose();
      x += columns[i];
    }
    y += height;
  }

  void start({required bool first}) {
    recorder = ui.PictureRecorder();
    canvas = ui.Canvas(recorder);
    canvas.drawColor(_paper, ui.BlendMode.src);
    y = _margin;
    label(data.title, bold: true);
    if (first) {
      label(data.calendarLabel, bold: true);
      final columns = List.filled(7, contentWidth / 7);
      cells(data.weekdays, columns, heading: true);
      for (final week in data.weeks) {
        cells(week, columns, calendar: true);
      }
      y += 16;
      label(data.legend);
    }
    label(data.detailLabel, bold: true);
    cells(data.headers, widths, heading: true);
  }

  Future<void> finish() async {
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(_width, (y + _margin).ceil());
      try {
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        if (bytes == null) throw StateError('PNG encoding failed');
        result.add(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  start(first: true);
  for (final row in data.rows) {
    final painters = [
      for (var i = 0; i < widths.length; i++)
        _text(i < row.length ? row[i] : '', widths[i] - 24)
    ];
    try {
      final height = painters.fold(_line, (h, p) => math.max(h, p.height));
      var offset = 0.0;
      while (offset < height) {
        final room = ((_maxHeight - _margin - y - 24) / _line).floor() * _line;
        if (room < _line || (offset == 0 && height > room && height < 3000)) {
          await finish();
          start(first: false);
          continue;
        }
        final slice = math.min(height - offset, room);
        var x = _margin;
        for (var i = 0; i < widths.length; i++) {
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
