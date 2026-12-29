// Nizam Standalone v2 — Canvas PNG Roster Exporter
(() => {
  const ROS = window.NizamRoster;

  function wrapCanvasText(ctx, text, maxWidth, maxLines = 2) {
    const words = String(text || '').trim().split(/\s+/).filter(Boolean);
    if (!words.length) return [''];
    const lines = [];
    let cur = '';
    for (const w of words) {
      const test = cur ? `${cur} ${w}` : w;
      if (ctx.measureText(test).width <= maxWidth || !cur) {
        cur = test;
      } else {
        lines.push(cur);
        cur = w;
        if (lines.length === maxLines - 1) break;
      }
    }
    const usedWords = lines.join(' ').split(/\s+/).filter(Boolean).length;
    if (lines.length < maxLines) {
      const rest = words.slice(usedWords).join(' ');
      if (rest) lines.push(rest);
    }
    if (lines.length === maxLines) {
      let last = lines[maxLines - 1];
      while (last.length > 3 && ctx.measureText(last).width > maxWidth) {
        last = last.slice(0, -1);
      }
      if (last !== lines[maxLines - 1]) lines[maxLines - 1] = `${last.trimEnd()}…`;
    }
    return lines;
  }

  function exportOfficialPng(opts, filename) {
    const prefs = ROS.getPrintPrefs();
    const { title, rows, signers, includeSignatures = true, includeSummaryInPrint = prefs.includeSummaryInPrint } = opts;
    if (!Array.isArray(rows) || !rows.length) return { truncated: false, empty: true };
    const mergeCells = !includeSignatures;
    const unitBlocks = ROS.computeBlocks(rows, ROS.sameUnit);
    const dutyBlocks = ROS.computeBlocks(rows, ROS.sameDuty);
    const W = 1120, pad = 32, rowH = 30, hdrH = 34;
    const MAX_CANVAS_H = 16000;
    const sum = ROS.computeRankSummary(rows);
    const showSum = !includeSignatures && includeSummaryInPrint;
    const sumBoxes = showSum ? [
      { label: 'HAZIR KITA', lines: ROS.formatBucketLines(sum.hazirKita) },
      { label: 'GÜLÜŞKÜR', lines: ROS.formatBucketLines(sum.guluskur) },
      { label: 'Diğer Tüm Personel', lines: ROS.formatBucketLines(sum.diger) },
    ] : [];
    const maxSumLines = sumBoxes.length ? Math.max(1, ...sumBoxes.map((b) => b.lines.length)) : 0;
    const sumBoxH = showSum ? (24 + 12 + maxSumLines * 16 + 8) : 0;

    const c = document.createElement('canvas');
    const measureCtx = c.getContext('2d');
    measureCtx.font = 'bold 16.5px Roboto, Arial, sans-serif';
    const titleLines = wrapCanvasText(measureCtx, title, W - pad * 2 - 24, 2);
    const titleH = titleLines.length > 1 ? 66 : 54;

    const rawH = pad * 2 + titleH + hdrH + rows.length * rowH + (includeSignatures ? 130 : 0) + (showSum ? sumBoxH + 20 : 12);
    const truncated = rawH > MAX_CANVAS_H;
    const H = Math.min(rawH, MAX_CANVAS_H);
    c.width = W; c.height = H;
    const ctx = c.getContext('2d');
    ctx.fillStyle = '#FFFFFF'; ctx.fillRect(0, 0, W, H);

    const cols = [64, 210, 165, 395, W - pad * 2 - 64 - 210 - 165 - 395];
    const colX = [pad, pad + 64, pad + 274, pad + 439, pad + 834];
    let y = pad;

    ctx.fillStyle = '#E8EEF5'; ctx.fillRect(pad, y, W - pad * 2, titleH);
    ctx.strokeStyle = '#333'; ctx.lineWidth = 1.2; ctx.strokeRect(pad, y, W - pad * 2, titleH);
    ctx.fillStyle = '#1B365D'; ctx.font = 'bold 16.5px Roboto, Arial, sans-serif';
    ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
    if (titleLines.length === 1) {
      ctx.fillText(titleLines[0], W / 2, y + titleH / 2);
    } else {
      const lineGap = 22;
      const startY = y + titleH / 2 - ((titleLines.length - 1) * lineGap) / 2;
      titleLines.forEach((ln, li) => ctx.fillText(ln, W / 2, startY + li * lineGap));
    }
    y += titleH;

    ['S. NU', 'BİRLİĞİ', 'RÜTBE', 'ADI SOYADI', 'DİĞER'].forEach((h, i) => {
      ctx.fillStyle = '#D9D9D9'; ctx.fillRect(colX[i], y, cols[i], hdrH);
      ctx.strokeRect(colX[i], y, cols[i], hdrH);
      ctx.fillStyle = '#000'; ctx.font = 'bold 13px Roboto, Arial, sans-serif';
      ctx.textAlign = 'center'; ctx.fillText(h, colX[i] + cols[i] / 2, y + hdrH / 2);
    });
    y += hdrH;
    const dataTop = y;

    rows.forEach((r, idx) => {
      const ry = dataTop + idx * rowH;
      if (ry + rowH > H - 20) return;
      ctx.strokeStyle = '#555'; ctx.lineWidth = 0.8;
      [0, 2, 3].forEach((ci) => {
        ctx.strokeRect(colX[ci], ry, cols[ci], rowH);
        ctx.fillStyle = '#000';
        ctx.font = ci === 3 ? 'bold 12.5px Roboto, Arial, sans-serif' : '12.5px Roboto, Arial, sans-serif';
        ctx.textAlign = ci === 3 ? 'left' : 'center';
        const txt = ci === 0 ? String(r.sNu) : ci === 2 ? r.rutbe : r.adSoyad;
        ctx.fillText(txt.slice(0, 40), ci === 3 ? colX[ci] + 8 : colX[ci] + cols[ci] / 2, ry + rowH / 2);
      });
      const ub = unitBlocks[idx];
      if (!mergeCells || idx === ub.first) {
        const bh = mergeCells ? (ub.last - ub.first + 1) * rowH : rowH;
        ctx.strokeRect(colX[1], ry, cols[1], bh);
        ctx.fillStyle = '#000'; ctx.font = 'bold 12.5px Roboto, Arial, sans-serif'; ctx.textAlign = 'center';
        ctx.fillText(r.birligi.slice(0, 24), colX[1] + cols[1] / 2, ry + bh / 2);
      }
      const db = dutyBlocks[idx];
      const sp = ROS.isSpecialDuty(r);
      if (!mergeCells || !sp || idx === db.first) {
        const bh = (mergeCells && sp) ? (db.last - db.first + 1) * rowH : rowH;
        ctx.strokeRect(colX[4], ry, cols[4], bh);
        ctx.fillStyle = '#000';
        ctx.font = sp ? 'bold 12.5px Roboto, Arial, sans-serif' : '12.5px Roboto, Arial, sans-serif';
        ctx.textAlign = sp ? 'center' : 'left';
        ctx.fillText((r.diger || '').slice(0, 24), sp ? colX[4] + cols[4] / 2 : colX[4] + 8, ry + bh / 2);
      }
    });
    y = dataTop + rows.length * rowH;

    if (includeSignatures && signers && signers.length >= 2 && y + 100 <= H) {
      y += 22;
      [0, 1].forEach((idx) => {
        const s = signers[idx]; const cx = idx === 0 ? pad + 210 : W - pad - 210;
        ctx.fillStyle = '#000'; ctx.textAlign = 'center';
        ctx.font = 'bold 13px Roboto, Arial, sans-serif'; ctx.fillText(s.title, cx, y);
        ctx.fillText(s.name, cx, y + 48);
        ctx.font = '12.5px Roboto, Arial, sans-serif';
        ctx.fillText(s.rank, cx, y + 66); ctx.fillText(s.role, cx, y + 84);
      });
    } else if (showSum && y + sumBoxH <= H) {
      y += 12;
      const boxW = (W - pad * 2 - 20) / 3;
      sumBoxes.forEach((b, i) => {
        const bx = pad + i * (boxW + 10);
        ctx.strokeStyle = '#555'; ctx.strokeRect(bx, y, boxW, sumBoxH);
        ctx.fillStyle = '#EFEFEF'; ctx.fillRect(bx, y, boxW, 24); ctx.strokeRect(bx, y, boxW, 24);
        ctx.fillStyle = '#000'; ctx.font = 'bold 12px Roboto, Arial, sans-serif'; ctx.textAlign = 'center';
        ctx.fillText(b.label, bx + boxW / 2, y + 12);
        ctx.textAlign = 'left';
        b.lines.forEach((l, li) => {
          ctx.font = li === b.lines.length - 1 ? 'bold 11.5px Roboto, Arial, sans-serif' : '11.5px Roboto, Arial, sans-serif';
          ctx.fillText(l, bx + 10, y + 36 + li * 16);
        });
      });
    }

    if (truncated) {
      const warnMsg = `Liste çok uzun (${rows.length} satır); PNG görsel yüksekliği 16000px sınırında kesildi. Tam çıktı için PDF veya Excel kullanın.`;
      if (typeof opts.onWarn === 'function') opts.onWarn(warnMsg);
      else window.NizamApp?.toast?.(warnMsg, 'warn');
    }

    c.toBlob((blob) => { if (blob) ROS.downloadBlob(blob, filename || 'Nizam_Liste.png', 'image/png'); }, 'image/png');
    return { truncated };
  }

  Object.assign(ROS, { exportOfficialPng });
})();
