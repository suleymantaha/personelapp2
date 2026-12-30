// Nizam Standalone v2 — Mobile-Parity Roster Metrics & Excel Pagination Planner
// Ported from excel_xlsx_support.dart & excel_xlsx_pagination.dart
(() => {
  const ROS = window.NizamRoster;

  const PRINTABLE_HEIGHT = 772.0; // A4 portrait ~791.5pt with 0.35in margins minus hardware safety
  const NORMAL_PRINT_SCALE = 90;
  const MINIMUM_PRINT_SCALE = 84;
  const SINGLE_PAGE_MIN_SCALE = 75;
  const ROSTER_HEADER_HEIGHT = 24.0;
  const TITLE_AVAILABLE_WIDTH = 553.0; // 760px at 96dpi less side margins
  const COL_W_BIRLIGI_PT = 114.0;
  const COL_W_RUTBE_PT = 90.0;
  const COL_W_ADSOYAD_PT = 153.0;
  const COL_W_DIGER_PT = 126.0;

  function printedRowHeight(height) {
    return Math.ceil(height / 0.75) * 0.75;
  }

  function titleGlyphWidth(c) {
    if ('ilI.,:;!| '.includes(c)) return 3.7;
    if ('MW@%ĞÖÜ'.includes(c)) return 12.6;
    if (c.toUpperCase() === c && c.toLowerCase() !== c) return 9.5;
    return 7.3;
  }

  function estimateTitleRowHeight(title) {
    const str = String(title ?? '');
    let lines = 0;
    for (const paragraph of str.split('\n')) {
      lines++;
      let used = 0;
      for (const word of paragraph.split(/\s+/)) {
        if (!word) continue;
        let width = 0;
        for (const ch of word) width += titleGlyphWidth(ch);
        if (used > 0 && used + 3.7 + width > TITLE_AVAILABLE_WIDTH) {
          lines++;
          used = 0;
        }
        if (width > TITLE_AVAILABLE_WIDTH) {
          lines += Math.ceil(width / TITLE_AVAILABLE_WIDTH) - 1;
          used = width % TITLE_AVAILABLE_WIDTH;
        } else {
          used += (used === 0 ? 0 : 3.7) + width;
        }
      }
    }
    const height = Math.max(1, lines) * 18.0 + 16.0;
    return height < 32 ? 32 : height;
  }

  function bodyGlyphWidth(c) {
    if ('ilI.,:;!| '.includes(c)) return 2.6;
    if ('MW@%ĞÖÜ'.includes(c)) return 9.0;
    if (c.toUpperCase() === c && c.toLowerCase() !== c) return 6.8;
    return 5.2;
  }

  function estimateTextLines(text, widthPt, fontRatio = 1) {
    const str = String(text ?? '');
    const space = 2.6 * fontRatio;
    let count = 0;
    for (const paragraph of str.split(/\r\n?|\n/)) {
      let used = 0;
      count++;
      for (const word of paragraph.split(' ')) {
        let wordWidth = 0;
        for (const ch of word) wordWidth += bodyGlyphWidth(ch);
        wordWidth *= fontRatio;
        if (used > 0 && used + space + wordWidth > widthPt) {
          count++;
          used = 0;
        }
        if (wordWidth > widthPt) {
          const extra = Math.ceil(wordWidth / widthPt) - 1;
          count += extra;
          used = wordWidth - extra * widthPt;
        } else {
          used += (used === 0 ? 0 : space) + wordWidth;
        }
      }
    }
    return Math.max(1, count);
  }

  function baseExcelRowHeight(row) {
    const longest = Math.max(
      String(row?.adSoyad ?? '').length,
      String(row?.diger ?? '').length,
      String(row?.rutbe ?? '').length
    );
    return longest > 32 ? 32 : 20;
  }

  function estimateRosterRowHeight(row, { compact = false, signed = false, includeBirligi = true, includeDiger = true } = {}) {
    const fontRatio = signed ? 1.0 : 1.1;
    const candidates = [
      estimateTextLines(row?.rutbe || '', COL_W_RUTBE_PT, fontRatio),
      estimateTextLines(row?.adSoyad || '', COL_W_ADSOYAD_PT, fontRatio),
    ];
    if (includeBirligi) candidates.push(estimateTextLines(row?.birligi || '', COL_W_BIRLIGI_PT, fontRatio));
    if (includeDiger) candidates.push(estimateTextLines(row?.diger || '', COL_W_DIGER_PT, fontRatio));
    const maxLines = Math.max(...candidates);
    const wrapped = signed ? maxLines * 12.0 + 2.0 : maxLines * 13.2 + 1.0;
    return compact ? wrapped : Math.max(baseExcelRowHeight(row), wrapped);
  }

  function ensureMergedGroupHeights(heights, startIdx, endIdx, text, widthPt, signed = false) {
    if (endIdx <= startIdx || !String(text ?? '').trim()) return;
    const fontRatio = signed ? 1.0 : 1.1;
    const lines = estimateTextLines(text, widthPt, fontRatio);
    const needed = signed ? lines * 12.0 + 2.0 : lines * 13.2 + 1.0;
    let current = 0;
    for (let i = startIdx; i <= endIdx; i++) current += heights[i];
    if (current >= needed) return;
    const extra = (needed - current) / (endIdx - startIdx + 1);
    for (let i = startIdx; i <= endIdx; i++) heights[i] += extra;
  }

  function needsCompactExcelRows(rows, titleHeight, sectionHeight = 0) {
    let height = printedRowHeight(titleHeight) + printedRowHeight(ROSTER_HEADER_HEIGHT) + sectionHeight;
    const onePage = PRINTABLE_HEIGHT * 100 / NORMAL_PRINT_SCALE;
    for (let i = 0; i < rows.length; i++) {
      height += printedRowHeight(estimateRosterRowHeight(rows[i], { compact: false }));
      if (height > onePage) return true;
    }
    return height > onePage;
  }

  function fillExcelPages(cuts, heights, insideMerge, available) {
    const last = cuts.length - 1;
    const furthest = new Array(cuts.length).fill(last);
    const remainingPages = new Array(cuts.length).fill(0);
    let end = last;
    for (let start = last - 1; start >= 0; start--) {
      while (end > start + 1 && heights[cuts[end]] - heights[cuts[start]] > available) {
        end--;
      }
      furthest[start] = end;
      remainingPages[start] = remainingPages[end] + 1;
    }
    const breaks = [];
    let start = 0;
    while (furthest[start] < last) {
      const limit = furthest[start];
      let cut = limit;
      for (let cand = limit; cand > start; cand--) {
        if (heights[cuts[limit]] - heights[cuts[cand]] > 42) break;
        if (remainingPages[cand] === remainingPages[limit] && !insideMerge.has(cuts[cand])) {
          cut = cand;
          break;
        }
      }
      breaks.push(cuts[cut]);
      start = cut;
    }
    return breaks;
  }

  function planExcelPrint(rowHeights, headerHeight, insideMerge = new Set(), { fixedScale = true, lastBreakRow = null } = {}) {
    if (!fixedScale || !Array.isArray(rowHeights) || rowHeights.length === 0) {
      return { scale: null, breaks: [] };
    }
    const n = rowHeights.length;
    const prefix = new Array(n + 1).fill(0);
    for (let i = 0; i < n; i++) {
      prefix[i + 1] = prefix[i] + printedRowHeight(rowHeights[i]);
    }
    const totalHeight = prefix[n];
    const capacity = (scale) => PRINTABLE_HEIGHT * 100 / scale - headerHeight;
    if (totalHeight <= capacity(SINGLE_PAGE_MIN_SCALE)) {
      return { scale: null, breaks: [] };
    }

    const maxBreak = lastBreakRow !== null ? Math.min(n - 1, lastBreakRow) : n - 1;
    const candidates = [];
    for (let r = 1; r <= maxBreak; r++) candidates.push(r);
    if (!candidates.length) return { scale: NORMAL_PRINT_SCALE, breaks: [] };

    let bestTwoPages = null;
    for (let scale = NORMAL_PRINT_SCALE; scale >= MINIMUM_PRINT_SCALE; scale--) {
      const available = capacity(scale);
      if (totalHeight > 2 * available) continue;
      let bestFill = null;
      let boundaryFill = null;
      let bestFirst = -1;
      let boundaryFirst = -1;
      for (const r of candidates) {
        const firstPage = prefix[r];
        const lastPage = totalHeight - firstPage;
        if (Math.max(firstPage, lastPage) > available) continue;
        if (firstPage > bestFirst) {
          bestFirst = firstPage;
          bestFill = r;
        }
        if (!insideMerge.has(r) && firstPage > boundaryFirst) {
          boundaryFirst = firstPage;
          boundaryFill = r;
        }
      }
      if (boundaryFill !== null && boundaryFirst >= available * 0.85) {
        return { scale, breaks: [boundaryFill] };
      }
      if (bestFill !== null && bestTwoPages === null) {
        bestTwoPages = { scale, breaks: [bestFill] };
      }
    }
    if (bestTwoPages !== null) return bestTwoPages;

    const cuts = [0, ...candidates, n];
    return {
      scale: NORMAL_PRINT_SCALE,
      breaks: fillExcelPages(cuts, prefix, insideMerge, capacity(NORMAL_PRINT_SCALE)),
    };
  }

  Object.assign(ROS, {
    ROSTER_METRICS: {
      PRINTABLE_HEIGHT,
      NORMAL_PRINT_SCALE,
      MINIMUM_PRINT_SCALE,
      SINGLE_PAGE_MIN_SCALE,
      ROSTER_HEADER_HEIGHT,
      COL_W_BIRLIGI_PT,
      COL_W_RUTBE_PT,
      COL_W_ADSOYAD_PT,
      COL_W_DIGER_PT,
    },
    printedRowHeight,
    estimateTitleRowHeight,
    estimateTextLines,
    estimateRosterRowHeight,
    ensureMergedGroupHeights,
    needsCompactExcelRows,
    planExcelPrint,
  });
})();
