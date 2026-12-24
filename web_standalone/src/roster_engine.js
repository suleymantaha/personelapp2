// Official Nizam Roster Engine: 2-day merge, 20-X filter, rank summary, 3 A4 print styles, Excel, Canvas PNG & WhatsApp text.
window.NizamRoster = (() => {
  function fmtTrDate(iso) {
    const p = String(iso || '').split('T')[0].split('-');
    return p.length === 3 ? `${p[2]}.${p[1]}.${p[0]}` : iso;
  }

  function formatOfficialTitle(isoDate, timeRange) {
    const t = (timeRange || '').trim();
    const timePart = t ? ` (${t} SAATLERİ ARASI)` : '';
    return `${window.NizamI18n.unitName} ${fmtTrDate(isoDate)} TARİHİ${timePart} ${window.NizamI18n.defaultActivityTitle} PERSONEL İSİM LİSTESİ`;
  }

  function countMonthlyXUpTo(state, targetIso) {
    const ym = targetIso.slice(0, 7);
    const actIds = new Set(
      state.tables.activities
        .filter((a) => (a.tarih || '').startsWith(`${ym}-`) && a.tarih <= targetIso)
        .map((a) => a.id),
    );
    const map = new Map();
    for (const asg of state.tables.assignments) {
      if (!actIds.has(asg.faaliyetId)) continue;
      if (window.NizamStore.dutyInfo(asg.gorevVeyaIzin).countsX) {
        map.set(asg.personelId, (map.get(asg.personelId) || 0) + 1);
      }
    }
    return map;
  }

  function buildRosterRows(state, selectedActivityIds, targetIso, { apply20X = false, rankOrdered = false } = {}) {
    const idSet = new Set(selectedActivityIds);
    const pMap = new Map(state.tables.personnel.map((p) => [p.id, p]));
    const sMap = new Map(state.tables.squads.map((s) => [s.id, s.timAdi]));
    const xMap = countMonthlyXUpTo(state, targetIso);

    const byPerson = new Map();
    for (const asg of state.tables.assignments) {
      if (!idSet.has(asg.faaliyetId)) continue;
      const p = pMap.get(asg.personelId);
      if (!p || byPerson.has(p.id)) continue;
      const teamName = asg.gorevTimAdi || (p.timId != null ? sMap.get(p.timId) : '') || '';
      const xCount = xMap.get(p.id) || 0;
      byPerson.set(p.id, {
        person: p,
        teamName,
        unit: p.birlik || window.NizamI18n.defaultMemberUnit,
        duty: asg.gorevVeyaIzin || 'GÖREVLİ',
        note: asg.aciklama || '',
        xCount,
      });
    }

    const allRows = [...byPerson.values()];
    const excluded = apply20X ? allRows.filter((r) => r.xCount > 20) : [];
    const included = apply20X ? allRows.filter((r) => r.xCount <= 20) : allRows;

    included.sort((a, b) => {
      if (!rankOrdered) {
        const ta = a.teamName || 'ZZZ';
        const tb = b.teamName || 'ZZZ';
        if (ta !== tb) return ta.localeCompare(tb, 'tr');
      }
      const wa = window.NizamStore.rankWeight(a.person.rutbe);
      const wb = window.NizamStore.rankWeight(b.person.rutbe);
      if (wa !== wb) return wa - wb;
      return (a.person.adSoyad || '').localeCompare(b.person.adSoyad || '', 'tr');
    });

    return { included, excluded };
  }

  function rankGroup(rutbe) {
    const w = window.NizamStore.rankWeight(rutbe);
    if (w <= 70) return 'SB';
    if (w <= 130) return 'ASB';
    if ((rutbe || '').includes('Uzm.J')) return 'UZMJ';
    if ((rutbe || '').includes('Uzm')) return 'UZMERB';
    return 'ER';
  }

  function calcRankSummary(rows) {
    const buckets = {
      hazir: { SB: 0, ASB: 0, UZMJ: 0, UZMERB: 0, ER: 0, total: 0 },
      guluskur: { SB: 0, ASB: 0, UZMJ: 0, UZMERB: 0, ER: 0, total: 0 },
      other: { SB: 0, ASB: 0, UZMJ: 0, UZMERB: 0, ER: 0, total: 0 },
    };
    for (const r of rows) {
      const up = (r.duty || '').toUpperCase().replace(/İ/g, 'I').replace(/Ş/g, 'S');
      const b = up.includes('HAZIR KITA') ? buckets.hazir : up.includes('GULUSKUR') ? buckets.guluskur : buckets.other;
      b[rankGroup(r.person.rutbe)]++;
      b.total++;
    }
    const fmt = (b) => [
      b.SB ? `SB. ${b.SB}` : '',
      b.ASB ? `ASB. ${b.ASB}` : '',
      b.UZMJ ? `UZM.J. ${b.UZMJ}` : '',
      b.UZMERB ? `UZM.ERB. ${b.UZMERB}` : '',
      b.ER ? `ER ${b.ER}` : '',
    ].filter(Boolean).join(', ');
    return {
      hazirText: fmt(buckets.hazir), hazirTotal: buckets.hazir.total,
      guluskurText: fmt(buckets.guluskur), guluskurTotal: buckets.guluskur.total,
      otherText: fmt(buckets.other), otherTotal: buckets.other.total,
    };
  }

  function buildOfficialHtml(rows, isoDate, { timeRange = '', style = 2, signers = null } = {}) {
    const esc = window.NizamApp.esc;
    const sig = signers || window.NizamStore.getSigners();
    const title = formatOfficialTitle(isoDate, timeRange);
    const sum = calcRankSummary(rows);

    let lastTeam = null;
    const bodyRows = rows.map((r, i) => {
      let band = '';
      if (style === 3 && r.teamName && r.teamName !== lastTeam) {
        lastTeam = r.teamName;
        band = `<tr><td colspan="5" style="background:#E5E7EB !important;font-weight:700;text-align:left;padding:5px 8px">${esc(r.teamName)}</td></tr>`;
      }
      const otherCol = style === 1
        ? [r.duty, r.note].filter(Boolean).join(' · ')
        : (r.note || (r.duty !== 'GÖREVLİ' ? r.duty : ''));
      return `${band}<tr>
        <td style="text-align:center;width:44px">${i + 1}</td>
        <td><strong>${esc(r.unit)}</strong></td>
        <td style="text-align:center">${esc(r.person.rutbe)}</td>
        <td>${esc(r.person.adSoyad)}</td>
        <td>${esc(otherCol)}</td>
      </tr>`;
    }).join('');

    return `
      <div style="font-family:Calibri,Arial,sans-serif;color:#111">
        <div style="background:#E8EEF6;border:1px solid #8A99B0;padding:10px 12px;text-align:center;font-weight:700;font-size:13pt;margin-bottom:8px;color:#1E3A5F">${esc(title)}</div>
        <table style="width:100%;border-collapse:collapse;font-size:10pt">
          <thead>
            <tr>
              <th style="width:44px;text-align:center">S. NU</th>
              <th>BİRLİĞİ</th>
              <th style="text-align:center">RÜTBE</th>
              <th>ADI SOYADI</th>
              <th>DİĞER</th>
            </tr>
          </thead>
          <tbody>${bodyRows}</tbody>
        </table>
        <table style="width:100%;border:none;margin-top:24px;margin-bottom:18px">
          <tr>
            <td style="border:none !important;width:50%;text-align:center;vertical-align:top">
              <div style="font-weight:700;margin-bottom:28px">${esc(sig[0].title)}</div>
              <div style="font-weight:700">${esc(sig[0].name)}</div>
              <div>${esc(sig[0].rank)}</div>
              <div>${esc(sig[0].role)}</div>
            </td>
            <td style="border:none !important;width:50%;text-align:center;vertical-align:top">
              <div style="font-weight:700;margin-bottom:28px">${esc(sig[1].title)}</div>
              <div style="font-weight:700">${esc(sig[1].name)}</div>
              <div>${esc(sig[1].rank)}</div>
              <div>${esc(sig[1].role)}</div>
            </td>
          </tr>
        </table>
        <table style="width:100%;border-collapse:collapse;font-size:9.5pt">
          <thead>
            <tr><th>Hazır Kıta</th><th>Gülüşkür</th><th>Diğer Tüm Personel</th></tr>
          </thead>
          <tbody>
            <tr><td>${esc(sum.hazirText)}</td><td>${esc(sum.guluskurText)}</td><td>${esc(sum.otherText)}</td></tr>
            <tr><td><strong>Toplam ${sum.hazirTotal}</strong></td><td><strong>Toplam ${sum.guluskurTotal}</strong></td><td><strong>Toplam ${sum.otherTotal}</strong></td></tr>
          </tbody>
        </table>
      </div>
    `;
  }

  function exportOfficialExcel(rows, isoDate, { timeRange = '', signers = null } = {}) {
    const sig = signers || window.NizamStore.getSigners();
    const title = formatOfficialTitle(isoDate, timeRange);
    const sum = calcRankSummary(rows);
    const esc = (v) => String(v ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
    const c = (v, s = 'Cell', t = 'String') => `<Cell ss:StyleID="${s}"><Data ss:Type="${t}">${t === 'Number' ? (Number(v) || 0) : esc(v)}</Data></Cell>`;
    let xmlRows = `<Row ss:Height="28"><Cell ss:MergeAcross="4" ss:StyleID="Title"><Data ss:Type="String">${esc(title)}</Data></Cell></Row>`;
    xmlRows += `<Row ss:Height="22">${['S. NU', 'BİRLİĞİ', 'RÜTBE', 'ADI SOYADI', 'DİĞER'].map((h) => c(h, 'Header')).join('')}</Row>`;
    rows.forEach((r, i) => {
      const other = [r.duty !== 'GÖREVLİ' ? r.duty : '', r.note].filter(Boolean).join(' · ');
      xmlRows += `<Row ss:Height="20">${c(i + 1, 'Center', 'Number')}${c(r.unit)}${c(r.person.rutbe, 'Center')}${c(r.person.adSoyad)}${c(other)}</Row>`;
    });
    xmlRows += `<Row ss:Height="14"></Row>`;
    xmlRows += `<Row ss:Height="20">${c(sig[0].title, 'Center')}${c('')}${c('')}${c(sig[1].title, 'Center')}${c('')}</Row>`;
    xmlRows += `<Row ss:Height="20">${c(sig[0].name, 'Center')}${c('')}${c('')}${c(sig[1].name, 'Center')}${c('')}</Row>`;
    xmlRows += `<Row ss:Height="18">${c(sig[0].rank, 'Center')}${c('')}${c('')}${c(sig[1].rank, 'Center')}${c('')}</Row>`;
    xmlRows += `<Row ss:Height="18">${c(sig[0].role, 'Center')}${c('')}${c('')}${c(sig[1].role, 'Center')}${c('')}</Row>`;
    xmlRows += `<Row ss:Height="14"></Row>`;
    xmlRows += `<Row ss:Height="20">${c('Hazır Kıta', 'Header')}${c('Gülüşkür', 'Header')}<Cell ss:MergeAcross="2" ss:StyleID="Header"><Data ss:Type="String">Diğer Tüm Personel</Data></Cell></Row>`;
    xmlRows += `<Row ss:Height="20">${c(sum.hazirText)}${c(sum.guluskurText)}<Cell ss:MergeAcross="2" ss:StyleID="Cell"><Data ss:Type="String">${esc(sum.otherText)}</Data></Cell></Row>`;
    xmlRows += `<Row ss:Height="20">${c(`Toplam ${sum.hazirTotal}`)}${c(`Toplam ${sum.guluskurTotal}`)}<Cell ss:MergeAcross="2" ss:StyleID="Cell"><Data ss:Type="String">Toplam ${sum.otherTotal}</Data></Cell></Row>`;

    const workbook = `<?xml version="1.0" encoding="utf-8"?><?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">
 <Styles>
  <Style ss:ID="Title"><Font ss:FontName="Calibri" ss:Size="12" ss:Bold="1" ss:Color="#1E3A5F"/><Alignment ss:Horizontal="Center" ss:Vertical="Center" ss:WrapText="1"/><Interior ss:Color="#E8EEF6" ss:Pattern="Solid"/></Style>
  <Style ss:ID="Header"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Interior ss:Color="#DCE3F2" ss:Pattern="Solid"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="Cell"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="Center"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
 </Styles>
 <Worksheet ss:Name="Personel_Listesi"><Table><Column ss:Width="40"/><Column ss:Width="150"/><Column ss:Width="105"/><Column ss:Width="180"/><Column ss:Width="150"/>${xmlRows}</Table></Worksheet>
</Workbook>`;
    window.NizamExporters.downloadText(`Seçilen_Kartlar_${isoDate}.xls`, workbook, 'application/vnd.ms-excel;charset=utf-8');
  }

  function exportLongPng(rows, isoDate, { timeRange = '', signers = null } = {}) {
    const sig = signers || window.NizamStore.getSigners();
    const title = formatOfficialTitle(isoDate, timeRange);
    const sum = calcRankSummary(rows);
    const W = 1200, pad = 28, rowH = 34;
    const H = 120 + (rows.length + 1) * rowH + 170 + 115;
    const canvas = document.createElement('canvas');
    canvas.width = W; canvas.height = H;
    const ctx = canvas.getContext('2d');
    ctx.fillStyle = '#FFFFFF'; ctx.fillRect(0, 0, W, H);

    // Title banner
    ctx.fillStyle = '#E8EEF6'; ctx.fillRect(pad, pad, W - pad * 2, 68);
    ctx.fillStyle = '#1E3A5F'; ctx.font = 'bold 19px "Segoe UI", Arial, sans-serif'; ctx.textAlign = 'center';
    ctx.fillText(title.slice(0, 78), W / 2, pad + 30);
    if (title.length > 78) ctx.fillText(title.slice(78), W / 2, pad + 54);

    // Table
    const cols = [65, 250, 175, 360, W - pad * 2 - 850];
    const headers = ['S. NU', 'BİRLİĞİ', 'RÜTBE', 'ADI SOYADI', 'DİĞER'];
    let y = pad + 78;
    const drawRow = (vals, isHead = false) => {
      let x = pad;
      for (let i = 0; i < cols.length; i++) {
        ctx.fillStyle = isHead ? '#DCE3F2' : '#FFFFFF';
        ctx.fillRect(x, y, cols[i], rowH);
        ctx.strokeStyle = '#334155'; ctx.lineWidth = 1;
        ctx.strokeRect(x, y, cols[i], rowH);
        ctx.fillStyle = '#111827';
        ctx.font = (isHead || i === 1) ? 'bold 14px "Segoe UI", Arial, sans-serif' : '14px "Segoe UI", Arial, sans-serif';
        ctx.textAlign = (isHead || i === 0 || i === 2) ? 'center' : 'left';
        const tx = (isHead || i === 0 || i === 2) ? x + cols[i] / 2 : x + 10;
        ctx.fillText(String(vals[i] || '').slice(0, 34), tx, y + 22);
        x += cols[i];
      }
      y += rowH;
    };
    drawRow(headers, true);
    rows.forEach((r, i) => {
      const other = [r.duty !== 'GÖREVLİ' ? r.duty : '', r.note].filter(Boolean).join(' · ');
      drawRow([i + 1, r.unit, r.person.rutbe, r.person.adSoyad, other], false);
    });

    // Signatures
    y += 34;
    ctx.fillStyle = '#111827'; ctx.textAlign = 'center';
    [sig[0], sig[1]].forEach((s, idx) => {
      const cx = idx === 0 ? W * 0.25 : W * 0.75;
      ctx.font = 'bold 14px "Segoe UI", Arial, sans-serif'; ctx.fillText(s.title, cx, y);
      ctx.font = 'bold 14px "Segoe UI", Arial, sans-serif'; ctx.fillText(s.name, cx, y + 48);
      ctx.font = '14px "Segoe UI", Arial, sans-serif'; ctx.fillText(s.rank, cx, y + 70);
      ctx.fillText(s.role, cx, y + 92);
    });

    // Summary table
    y += 126;
    const sw = (W - pad * 2) / 3;
    const sHeaders = ['Hazır Kıta', 'Gülüşkür', 'Diğer Tüm Personel'];
    const sTexts = [sum.hazirText, sum.guluskurText, sum.otherText];
    const sTotals = [`Toplam ${sum.hazirTotal}`, `Toplam ${sum.guluskurTotal}`, `Toplam ${sum.otherTotal}`];
    [sHeaders, sTexts, sTotals].forEach((arr, rIdx) => {
      for (let i = 0; i < 3; i++) {
        const x = pad + i * sw;
        ctx.fillStyle = rIdx === 0 ? '#E2E8F0' : '#FFFFFF';
        ctx.fillRect(x, y, sw, 30);
        ctx.strokeStyle = '#334155'; ctx.strokeRect(x, y, sw, 30);
        ctx.fillStyle = '#111827';
        ctx.font = rIdx === 0 ? 'bold 14px "Segoe UI", Arial, sans-serif' : '14px "Segoe UI", Arial, sans-serif';
        ctx.textAlign = rIdx === 0 ? 'center' : 'left';
        ctx.fillText(arr[i] || '', rIdx === 0 ? x + sw / 2 : x + 10, y + 20);
      }
      y += 30;
    });

    const a = document.createElement('a');
    a.href = canvas.toDataURL('image/png');
    a.download = `Seçilen_Kartlar_${isoDate}.png`;
    document.body.appendChild(a); a.click(); a.remove();
  }

  function buildWhatsAppText(rows, isoDate, timeRange) {
    const lines = [formatOfficialTitle(isoDate, timeRange), ''];
    rows.forEach((r, i) => {
      const note = [r.duty !== 'GÖREVLİ' ? r.duty : '', r.note].filter(Boolean).join(' - ');
      lines.push(`${i + 1}. ${r.person.rutbe} ${r.person.adSoyad}${note ? ` (${note})` : ''}`);
    });
    lines.push('', `Toplam: ${rows.length} personel`);
    return lines.join('\n');
  }

  return {
    fmtTrDate, formatOfficialTitle, countMonthlyXUpTo, buildRosterRows,
    calcRankSummary, buildOfficialHtml, exportOfficialExcel, exportLongPng, buildWhatsAppText,
  };
})();
