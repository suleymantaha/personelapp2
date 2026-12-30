// Nizam Standalone v2 — Dynamic Canvas PNG Roster Exporter (Zero Truncation, Mobile 760px×1.5 Ratio)
// Ported from spreadsheet_image_layout.dart
(() => {
  const ROS = window.NizamRoster;

  // Mobile 760px column widths scaled ×1.5 -> 1140px table + 24px side padding = 1188px
  const COLS = [112, 239, 197, 322, 270];
  const PAD = 24;
  const W = PAD * 2 + COLS.reduce((a, b) => a + b, 0); // 1188
  const COL_X = COLS.reduce((acc, w, i) => { acc.push(i === 0 ? PAD : acc[i - 1] + COLS[i - 1]); return acc; }, []);
  const FONT = 'Roboto, Arial, sans-serif';
  const MAX_CANVAS_H = 16000;
  const HDR_H = 38;
  const LINE_H = 18;
  const CELL_PAD_X = 8;
  const MIN_ROW_H = 30;

  function breakLongWord(ctx, word, maxWidth) {
    const parts = [];
    let chunk = '';
    for (const ch of word) {
      const test = chunk + ch;
      if (chunk && ctx.measureText(test).width > maxWidth) {
        parts.push(chunk);
        chunk = ch;
      } else {
        chunk = test;
      }
    }
    if (chunk) parts.push(chunk);
    return parts;
  }

  function wrapCanvasLines(ctx, text, maxWidth) {
    const raw = String(text ?? '').replace(/\r\n?/g, '\n');
    const safeMax = Math.max(20, maxWidth);
    const out = [];
    for (const para of raw.split('\n')) {
      const words = para.trim().split(/\s+/).filter(Boolean);
      if (!words.length) {
        out.push('');
        continue;
      }
      let cur = '';
      for (const word of words) {
        const test = cur ? `${cur} ${word}` : word;
        if (ctx.measureText(test).width <= safeMax) {
          cur = test;
          continue;
        }
        if (cur) { out.push(cur); cur = ''; }
        if (ctx.measureText(word).width <= safeMax) {
          cur = word;
        } else {
          const chunks = breakLongWord(ctx, word, safeMax);
          for (let i = 0; i < chunks.length - 1; i++) out.push(chunks[i]);
          cur = chunks[chunks.length - 1] || '';
        }
      }
      if (cur) out.push(cur);
    }
    return out.length ? out : [''];
  }

  function drawLines(ctx, lines, x, y, w, h, { align = 'center', font = `13.5px ${FONT}`, color = '#000', lineH = LINE_H } = {}) {
    ctx.fillStyle = color;
    ctx.font = font;
    ctx.textAlign = align;
    ctx.textBaseline = 'middle';
    const tx = align === 'left' ? x + CELL_PAD_X : x + w / 2;
    const totalH = lines.length * lineH;
    const startY = y + (h - totalH) / 2 + lineH / 2;
    for (let i = 0; i < lines.length; i++) {
      ctx.fillText(lines[i], tx, startY + i * lineH);
    }
  }

  function exportOfficialPng(opts, filename) {
    const prefs = ROS.getPrintPrefs();
    const { title, rows, signers, includeSignatures = true, includeSummaryInPrint = prefs.includeSummaryInPrint } = opts;
    if (!Array.isArray(rows) || !rows.length) return { truncated: false, empty: true };
    const mergeCells = !includeSignatures;
    const unitBlocks = ROS.computeBlocks(rows, ROS.sameUnit);
    const dutyBlocks = ROS.computeBlocks(rows, ROS.sameDuty);

    const probe = document.createElement('canvas').getContext('2d');
    const titleFont = `bold 18px ${FONT}`;
    const hdrFont = `bold 13.5px ${FONT}`;
    const bodyFont = `13.5px ${FONT}`;
    const bodyBoldFont = `bold 13.5px ${FONT}`;

    probe.font = titleFont;
    const titleLines = wrapCanvasLines(probe, title, W - PAD * 2 - 24);
    const titleH = Math.max(54, titleLines.length * 24 + 22);

    // Measure every cell with real glyph widths — zero truncation
    const rowLines = rows.map((r, idx) => {
      const mUnit = mergeCells && unitBlocks[idx].last > unitBlocks[idx].first;
      const mDuty = mergeCells && ROS.isSpecialDuty(r) && dutyBlocks[idx].last > dutyBlocks[idx].first;
      probe.font = bodyFont;
      const lNum = [String(r.sNu)];
      const lRank = wrapCanvasLines(probe, r.rutbe, COLS[2] - CELL_PAD_X * 2);
      probe.font = bodyBoldFont;
      const lName = wrapCanvasLines(probe, r.adSoyad, COLS[3] - CELL_PAD_X * 2);
      const lUnit = mUnit ? [''] : wrapCanvasLines(probe, r.birligi, COLS[1] - CELL_PAD_X * 2);
      probe.font = ROS.isSpecialDuty(r) ? bodyBoldFont : bodyFont;
      const lDuty = mDuty ? [''] : wrapCanvasLines(probe, r.diger || '', COLS[4] - CELL_PAD_X * 2);
      return { lNum, lUnit, lRank, lName, lDuty };
    });

    const rowHeights = rowLines.map((rl) => {
      const maxL = Math.max(rl.lNum.length, rl.lUnit.length, rl.lRank.length, rl.lName.length, rl.lDuty.length);
      return Math.max(MIN_ROW_H, maxL * LINE_H + 12);
    });

    // Distribute merged block text heights across spanned rows
    const mergedUnitLines = new Map();
    const mergedDutyLines = new Map();
    if (mergeCells) {
      for (let i = 0; i < rows.length;) {
        const ub = unitBlocks[i];
        if (ub.last > ub.first) {
          probe.font = bodyBoldFont;
          const lines = wrapCanvasLines(probe, rows[i].birligi, COLS[1] - CELL_PAD_X * 2);
          mergedUnitLines.set(i, lines);
          const needed = lines.length * LINE_H + 12;
          const cur = rowHeights.slice(ub.first, ub.last + 1).reduce((a, b) => a + b, 0);
          if (needed > cur) {
            const extra = (needed - cur) / (ub.last - ub.first + 1);
            for (let k = ub.first; k <= ub.last; k++) rowHeights[k] += extra;
          }
        }
        i = ub.last + 1;
      }
      for (let i = 0; i < rows.length;) {
        const db = dutyBlocks[i];
        if (ROS.isSpecialDuty(rows[i]) && db.last > db.first) {
          probe.font = bodyBoldFont;
          const lines = wrapCanvasLines(probe, rows[i].diger || '', COLS[4] - CELL_PAD_X * 2);
          mergedDutyLines.set(i, lines);
          const needed = lines.length * LINE_H + 12;
          const cur = rowHeights.slice(db.first, db.last + 1).reduce((a, b) => a + b, 0);
          if (needed > cur) {
            const extra = (needed - cur) / (db.last - db.first + 1);
            for (let k = db.first; k <= db.last; k++) rowHeights[k] += extra;
          }
        }
        i = db.last + 1;
      }
    }

    const tableH = rowHeights.reduce((a, b) => a + b, 0);
    const sum = ROS.computeRankSummary(rows);
    const showSum = !includeSignatures && includeSummaryInPrint;
    const sumBoxes = showSum ? [
      { label: 'HAZIR KITA', lines: ROS.formatBucketLines(sum.hazirKita) },
      { label: 'GÜLÜŞKÜR', lines: ROS.formatBucketLines(sum.guluskur) },
      { label: 'Diğer Tüm Personel', lines: ROS.formatBucketLines(sum.diger) },
    ] : [];
    const maxSumLines = sumBoxes.length ? Math.max(1, ...sumBoxes.map((b) => b.lines.length)) : 0;
    const sumBoxH = showSum ? (30 + 12 + maxSumLines * 19 + 10) : 0;
    const sigH = includeSignatures ? 132 : 0;

    const rawH = PAD * 2 + titleH + HDR_H + tableH + sigH + (showSum ? sumBoxH + 18 : 12);
    const truncated = rawH > MAX_CANVAS_H;
    const H = Math.min(Math.ceil(rawH), MAX_CANVAS_H);

    const c = document.createElement('canvas');
    c.width = W; c.height = H;
    const ctx = c.getContext('2d');
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, W, H);

    let y = PAD;
    ctx.fillStyle = '#E8EEF5';
    ctx.fillRect(PAD, y, W - PAD * 2, titleH);
    ctx.strokeStyle = '#000';
    ctx.lineWidth = 1.2;
    ctx.strokeRect(PAD, y, W - PAD * 2, titleH);
    drawLines(ctx, titleLines, PAD, y, W - PAD * 2, titleH, { align: 'center', font: titleFont, color: '#1B365D', lineH: 24 });
    y += titleH;

    ['S. NU', 'BİRLİĞİ', 'RÜTBE', 'ADI SOYADI', 'DİĞER'].forEach((h, i) => {
      ctx.fillStyle = '#D9D9D9';
      ctx.fillRect(COL_X[i], y, COLS[i], HDR_H);
      ctx.strokeRect(COL_X[i], y, COLS[i], HDR_H);
      drawLines(ctx, [h], COL_X[i], y, COLS[i], HDR_H, { align: 'center', font: hdrFont, color: '#000' });
    });
    y += HDR_H;

    const rowY = [y];
    for (let i = 0; i < rows.length; i++) rowY.push(rowY[i] + rowHeights[i]);

    ctx.strokeStyle = '#000';
    ctx.lineWidth = 0.9;
    for (let i = 0; i < rows.length; i++) {
      const r = rows[i];
      const ry = rowY[i];
      const rh = rowHeights[i];
      if (ry + rh > H - 16) break;
      const rl = rowLines[i];

      ctx.strokeRect(COL_X[0], ry, COLS[0], rh);
      drawLines(ctx, rl.lNum, COL_X[0], ry, COLS[0], rh, { align: 'center', font: bodyFont });

      ctx.strokeRect(COL_X[2], ry, COLS[2], rh);
      drawLines(ctx, rl.lRank, COL_X[2], ry, COLS[2], rh, { align: 'center', font: bodyFont });

      ctx.strokeRect(COL_X[3], ry, COLS[3], rh);
      drawLines(ctx, rl.lName, COL_X[3], ry, COLS[3], rh, { align: 'left', font: bodyFont });

      const ub = unitBlocks[i];
      if (!mergeCells || i === ub.first) {
        const bh = mergeCells ? (rowY[ub.last + 1] - ry) : rh;
        const lines = (mergeCells && mergedUnitLines.get(i)) || wrapCanvasLines(ctx, r.birligi, COLS[1] - CELL_PAD_X * 2);
        ctx.strokeRect(COL_X[1], ry, COLS[1], bh);
        drawLines(ctx, lines, COL_X[1], ry, COLS[1], bh, { align: 'center', font: bodyBoldFont });
      }

      const db = dutyBlocks[i];
      const sp = ROS.isSpecialDuty(r);
      if (!mergeCells || !sp || i === db.first) {
        const bh = (mergeCells && sp) ? (rowY[db.last + 1] - ry) : rh;
        const lines = (mergeCells && sp && mergedDutyLines.get(i)) || wrapCanvasLines(ctx, r.diger || '', COLS[4] - CELL_PAD_X * 2);
        ctx.strokeRect(COL_X[4], ry, COLS[4], bh);
        drawLines(ctx, lines, COL_X[4], ry, COLS[4], bh, { align: sp ? 'center' : 'left', font: sp ? bodyBoldFont : bodyFont });
      }
    }
    y = rowY[rows.length];

    if (includeSignatures && signers && signers.length >= 2 && y + 100 <= H) {
      y += 22;
      [0, 1].forEach((idx) => {
        const s = signers[idx];
        const cx = idx === 0 ? PAD + 220 : W - PAD - 220;
        ctx.fillStyle = '#000'; ctx.textAlign = 'center';
        ctx.font = `bold 13.5px ${FONT}`; ctx.fillText(s.title, cx, y);
        ctx.fillText(s.name, cx, y + 50);
        ctx.font = `13px ${FONT}`;
        ctx.fillText(s.rank, cx, y + 69);
        ctx.fillText(s.role, cx, y + 88);
      });
    } else if (showSum && y + sumBoxH <= H) {
      y += 14;
      const boxW = (W - PAD * 2) / 3;
      sumBoxes.forEach((b, i) => {
        const bx = PAD + i * boxW;
        ctx.strokeStyle = '#000'; ctx.lineWidth = 1;
        ctx.strokeRect(bx, y, boxW, sumBoxH);
        ctx.fillStyle = '#D9D9D9';
        ctx.fillRect(bx, y, boxW, 30);
        ctx.strokeRect(bx, y, boxW, 30);
        drawLines(ctx, [b.label], bx, y, boxW, 30, { align: 'center', font: `bold 13px ${FONT}` });
        ctx.textAlign = 'left'; ctx.fillStyle = '#000';
        b.lines.forEach((ln, li) => {
          ctx.font = li === b.lines.length - 1 ? `bold 12.5px ${FONT}` : `12.5px ${FONT}`;
          ctx.fillText(ln, bx + 12, y + 44 + li * 19);
        });
      });
    }

    if (truncated) {
      const warnMsg = `Liste çok uzun (${rows.length} satır); PNG görsel yüksekliği ${MAX_CANVAS_H}px sınırında kesildi. Tam çıktı için PDF veya Excel kullanın.`;
      if (typeof opts.onWarn === 'function') opts.onWarn(warnMsg);
      else window.NizamApp?.toast?.(warnMsg, 'warn');
    }

    c.toBlob((blob) => { if (blob) ROS.downloadBlob(blob, filename || 'Nizam_Liste.png', 'image/png'); }, 'image/png');
    return { truncated };
  }

  Object.assign(ROS, { exportOfficialPng });
})();
