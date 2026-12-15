part of 'excel_xlsx_generator.dart';

// A4 portrait has ~791.5 pt printable height with 0.35 in top/bottom margins.
// Keep ~19.5 pt margin for Excel rounding and printer hardware limits.
// At 90% the table fits A4 width; single-page exports allow down to 75%
// (8.25 pt on 11 pt body, 7.5 pt on 10 pt signed body) via fitToPage 1x1.
const _printableHeight = 772.0;
const _normalPrintScale = 90;
const _minimumPrintScale = 84;
const _singlePageMinScale = 75;
const _rosterHeaderHeight = 24.0;

typedef _RosterPrint = ({int? scale, List<int> breaks});

// Excel snaps row heights to 96-DPI pixel boundaries (0.75 pt steps).
double _printedRowHeight(double height) => (height / 0.75).ceil() * 0.75;

bool _needsCompactRosterRows(
  List<MilitaryRosterRow> rows,
  double titleHeight, {
  double sectionHeight = 0,
}) {
  var height = _printedRowHeight(titleHeight) +
      _printedRowHeight(_rosterHeaderHeight) +
      sectionHeight;
  final onePage = _printableHeight * 100 / _normalPrintScale;
  for (final row in rows) {
    height += _printedRowHeight(_rosterRowHeight(row, compact: false));
    if (height > onePage) return true;
  }
  return height > onePage;
}

_RosterPrint _planRosterPrint(
  Sheet sheet, {
  required int endRow,
  required bool fixedScale,
  int? lastBreakRow,
  Set<int> keepWithPrevious = const {},
}) {
  if (!fixedScale) return (scale: null, breaks: const []);
  final headerHeight =
      _printedRowHeight(sheet.getRowHeight(0)) +
      _printedRowHeight(sheet.getRowHeight(1));
  final heights = List.filled(endRow + 1, 0.0);
  for (var row = 2; row < endRow; row++) {
    heights[row + 1] = heights[row] + _printedRowHeight(sheet.getRowHeight(row));
  }
  final totalHeight = heights.last;
  double capacity(int scale) => _printableHeight * 100 / scale - headerHeight;
  if (totalHeight <= capacity(_singlePageMinScale)) {
    return (scale: null, breaks: const []);
  }

  final candidates = [
    for (var row = 3; row <= (lastBreakRow ?? endRow - 1); row++)
      if (!keepWithPrevious.contains(row)) row,
  ];
  // Avoid breaking unit and duty merges where a reasonably filled boundary
  // is available. Horizontal spans cannot constrain a row break.
  final insideMerge = <int>{};
  for (final range in sheet.spannedItems) {
    final ends = range.split(':');
    final start = CellIndex.indexByString(ends.first).rowIndex;
    final end = CellIndex.indexByString(ends.last).rowIndex;
    for (var row = start + 1; row <= end; row++) {
      insideMerge.add(row);
    }
  }

  _RosterPrint? bestTwoPages;
  for (var scale = _normalPrintScale; scale >= _minimumPrintScale; scale--) {
    final available = capacity(scale);
    if (totalHeight > 2 * available) continue;
    int? bestFill;
    int? boundaryFill;
    var bestFirstPage = -1.0;
    var boundaryFirstPage = -1.0;
    for (final row in candidates) {
      final firstPage = heights[row];
      final lastPage = totalHeight - firstPage;
      if (math.max(firstPage, lastPage) > available) continue;
      if (firstPage > bestFirstPage) {
        bestFirstPage = firstPage;
        bestFill = row;
      }
      if (!insideMerge.contains(row) && firstPage > boundaryFirstPage) {
        boundaryFirstPage = firstPage;
        boundaryFill = row;
      }
    }
    if (boundaryFill != null && boundaryFirstPage >= available * 0.85) {
      return (scale: scale, breaks: [boundaryFill]);
    }
    if (bestFill != null) bestTwoPages ??= (scale: scale, breaks: [bestFill]);
  }
  if (bestTwoPages != null) return bestTwoPages;

  // When two pages are infeasible, keep full type size and fill more pages.
  return (
    scale: _normalPrintScale,
    breaks: _fillRosterPages(
      [2, ...candidates, endRow],
      heights,
      insideMerge,
      capacity(_normalPrintScale),
    ),
  );
}

List<int> _fillRosterPages(
  List<int> cuts,
  List<double> heights,
  Set<int> insideMerge,
  double available,
) {
  // Find the farthest fitting cut and the minimum number of remaining pages
  // from each candidate. Favor a nearby unit boundary if page count is equal.
  final last = cuts.length - 1;
  final furthest = List.filled(cuts.length, last);
  final remainingPages = List.filled(cuts.length, 0);
  var end = last;
  for (var start = last - 1; start >= 0; start--) {
    while (end > start + 1 &&
        heights[cuts[end]] - heights[cuts[start]] > available) {
      end--;
    }
    furthest[start] = end;
    remainingPages[start] = remainingPages[end] + 1;
  }

  final breaks = <int>[];
  var start = 0;
  while (furthest[start] < last) {
    final limit = furthest[start];
    var cut = limit;
    for (var candidate = limit; candidate > start; candidate--) {
      if (heights[cuts[limit]] - heights[cuts[candidate]] > 42) break;
      if (remainingPages[candidate] == remainingPages[limit] &&
          !insideMerge.contains(cuts[candidate])) {
        cut = candidate;
        break;
      }
    }
    breaks.add(cuts[cut]);
    start = cut;
  }
  return breaks;
}
