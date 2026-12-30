// Nizam Standalone v2 — TEMGUNDRAP Activity Conversion, DTG Formatter & Mobile-Parity 11-Col Exporters
window.NizamTemgundrapExport = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const ROS = window.NizamRoster;
  const I18N = window.NizamI18n;

  const EXCEL_COL_WIDTHS = [36, 123, 146, 95, 168, 78, 26, 123, 123, 157, 134];

  function convertActivitiesToOps(state, dateIso) {
    const acts = state.tables.activities.filter((a) => a.tarih === dateIso);
    const pMap = ST.getPersonMap();
    const ops = [];
    for (const act of acts) {
      const asgs = state.tables.assignments.filter((a) => a.faaliyetId === act.id && a.durum === 'onaylandi' && DOM.isOperationalDuty(a.gorevVeyaIzin));
      if (!asgs.length) continue;
      const people = asgs.map((a) => pMap.get(a.personelId)).filter((p) => p && p.aktif !== false && !p.isDemo).sort((a, b) => DOM.getRankWeight(a.rutbe) - DOM.getRankWeight(b.rutbe));
      if (!people.length) continue;
      const str = { officer: 0, nco: 0, specialistGendarmerie: 0, specialistSergeant: 0, enlisted: 0 };
      people.forEach((p) => { str[DOM.getRankBucket(p.rutbe)]++; });
      const cmd = people[0];
      const u = DOM.upperTr(act.faaliyetAdi);
      const area = act.bolge ? DOM.upperTr(act.bolge) : (I18N.TEMGUNDRAP_AREAS.find((ar) => u.includes(ar.split(' ')[0])) || 'HEYBET TEPE BÖLGESİ');
      const purpose = act.gorevSekli ? DOM.upperTr(act.gorevSekli) : (u.includes('HEYBET') ? 'PUSU / KEŞİF' : u.includes('HAZIR') ? 'HAZIR KITA' : u.includes('DEVRİYE') ? 'DEVRİYE' : 'GÖREVLENDİRME');
      ops.push({
        id: 'op_' + Date.now() + '_' + act.id,
        sourceActivityId: act.id,
        issuingUnit: I18N.OFFICIAL.temgundrapIssuingUnit,
        operationArea: area,
        commander: { personnelId: cmd?.id ?? null, name: cmd?.adSoyad || '', rank: cmd?.rutbe || '', phone: cmd?.telefon || '' },
        strength: str,
        vehicles: [],
        startAt: `${dateIso}T08:00`,
        endAt: `${dateIso}T17:00`,
        purpose,
        description: act.faaliyetAdi,
      });
    }
    return ops;
  }

  function totalStrength(s) {
    return (s?.officer || 0) + (s?.nco || 0) + (s?.specialistGendarmerie || 0) + (s?.specialistSergeant || 0) + (s?.enlisted || 0);
  }

  function formatStrengthLine(s, sep = ' ') {
    const base = `SB:${s?.officer || 0} ASB:${s?.nco || 0}${sep}U.J:${s?.specialistGendarmerie || 0} U.Ç:${s?.specialistSergeant || 0}`;
    return (s?.enlisted || 0) > 0 ? `${base} ER:${s.enlisted}` : base;
  }

  function buildStrengthColumns(s) {
    const entries = [
      ['SUBAY', s?.officer || 0],
      ['ASTSUBAY', s?.nco || 0],
      ['UZMAN J.', s?.specialistGendarmerie || 0],
      ['J.UZM.ÇVŞ.', s?.specialistSergeant || 0],
    ];
    if ((s?.enlisted || 0) > 0) entries.push(['ER', s.enlisted]);
    entries.push(['TOPLAM', totalStrength(s)]);
    return {
      labels: entries.map((e) => e[0]),
      counts: entries.map((e) => String(e[1])),
    };
  }

  function fmtDtg(isoDt) {
    if (!isoDt || !/^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}/.test(String(isoDt))) return isoDt || '';
    const d = isoDt.slice(8, 10), m = Number(isoDt.slice(5, 7)), y = isoDt.slice(2, 4);
    if (m < 1 || m > 12) return isoDt;
    const hh = isoDt.slice(11, 13), mm = isoDt.slice(14, 16);
    const mon = DOM.upperTr((I18N.MONTHS_TR[m - 1] || '').slice(0, 3));
    return `${d} ${hh}${mm} ${mon} ${y}`;
  }

  function formatVehicles(vehicles) {
    return (vehicles || [])
      .map((v) => (typeof v === 'string' ? v.trim() : `${v?.model || ''} ${v?.plate || ''}`.trim()))
      .filter(Boolean)
      .join(', ');
  }

  function buildForceAndCommander(op) {
    const tot = totalStrength(op.strength);
    const veh = formatVehicles(op.vehicles);
    const forceText = `(${tot}) PERSONEL${veh ? '\n' + veh : ''}`;
    const cmdText = `${op.commander?.rank || ''} ${op.commander?.name || ''}${op.commander?.phone ? '\n' + op.commander.phone : ''}`.trim();
    return { forceText, cmdText };
  }

  function printTemgundrap(doc) {
    const title = `${doc.unitTitle} ${DOM.fmtDateTr(doc.date)} TARİHİNDE PLANLANAN OPERASYON TAKİP ÇİZELGESİ`;
    const rows = (doc.operations || []).map((op, i) => {
      const { forceText, cmdText } = buildForceAndCommander(op);
      const st = buildStrengthColumns(op.strength);
      return `<tr>
        <td style="text-align:center">${i + 1}</td>
        <td>${DOM.esc(op.issuingUnit).replace(/\n/g, '<br/>')}</td>
        <td>${DOM.esc(op.operationArea)}</td>
        <td>${DOM.esc(forceText).replace(/\n/g, '<br/>')}</td>
        <td>${DOM.esc(cmdText).replace(/\n/g, '<br/>')}</td>
        <td class="tg-lbl">${st.labels.map((l) => DOM.esc(l)).join('<br/>')}</td>
        <td class="tg-cnt">${st.counts.map((c) => DOM.esc(c)).join('<br/>')}</td>
        <td style="text-align:center">${DOM.esc(fmtDtg(op.startAt))}</td>
        <td style="text-align:center">${DOM.esc(fmtDtg(op.endAt))}</td>
        <td>${DOM.esc(op.purpose)}</td>
        <td>${DOM.esc(op.description)}</td>
      </tr>`;
    }).join('');
    const hasApprover = doc.approverName || doc.approverRank || doc.approverDuty;
    const approverHtml = hasApprover ? `<div style="text-align:right;margin-top:16pt;font-size:8.5pt;break-inside:avoid;">
      <div style="display:inline-block;text-align:center;min-width:180pt;">
        <div style="font-weight:700;">(İMZALI)</div>
        <div style="height:22pt;"></div>
        ${doc.approverName ? `<strong>${DOM.esc(doc.approverName)}</strong><br/>` : ''}
        ${doc.approverRank ? `${DOM.esc(doc.approverRank)}<br/>` : ''}
        ${doc.approverDuty ? `${DOM.esc(doc.approverDuty)}` : ''}
      </div>
    </div>` : '';
    const html = `<style>
      #print-host .tg-wrap{font-family:Roboto,Arial,sans-serif;color:#000;font-size:6.8pt;}
      #print-host .tg-title{text-align:center;font-weight:700;font-size:11.5pt;margin-bottom:6pt;}
      #print-host .tg-tbl{width:100%;border-collapse:collapse;table-layout:fixed;}
      #print-host .tg-tbl thead{display:table-header-group;}
      #print-host .tg-tbl tr{break-inside:avoid;page-break-inside:avoid;}
      #print-host .tg-tbl th,#print-host .tg-tbl td{border:0.6pt solid #000;padding:3pt;vertical-align:middle;text-align:center;word-wrap:break-word;overflow-wrap:break-word;}
      #print-host .tg-tbl th{background:#EEEEEE;font-weight:700;font-size:6.8pt;}
      #print-host .tg-tbl td.tg-lbl{text-align:left;line-height:1.28;font-size:6.3pt;}
      #print-host .tg-tbl td.tg-cnt{text-align:center;line-height:1.28;font-weight:700;font-size:6.3pt;}
    </style>
    <div class="tg-wrap">
      <div class="tg-title">${DOM.esc(title)}</div>
      <table class="tg-tbl">
        <colgroup>
          <col style="width:3.4%"/><col style="width:10.7%"/><col style="width:12.6%"/>
          <col style="width:7.8%"/><col style="width:13.2%"/><col style="width:7.2%"/><col style="width:2.5%"/>
          <col style="width:10.4%"/><col style="width:10.4%"/><col style="width:13.5%"/><col style="width:10.3%"/>
        </colgroup>
        <thead>
          <tr>
            <th rowspan="2">S.NU</th>
            <th rowspan="2">ÇIKARAN BİRLİK</th>
            <th rowspan="2">OPERASYON BÖLGESİ</th>
            <th colspan="4">KUVVETİ</th>
            <th rowspan="2">BAŞLAMA TARİH VE SAATİ</th>
            <th rowspan="2">BİTİŞ TARİH VE SAATİ</th>
            <th rowspan="2">MAKSAT</th>
            <th rowspan="2">AÇIKLAMA</th>
          </tr>
          <tr>
            <th>KUVVETİ</th>
            <th>KOMUTANI</th>
            <th colspan="2">MEVCUDU</th>
          </tr>
        </thead>
        <tbody>${rows}</tbody>
      </table>
      ${approverHtml}
    </div>`;
    ROS.printHtml(html, true);
  }

  function exportTemgundrapExcel(doc) {
    const title = `${doc.unitTitle || ''} ${DOM.fmtDateTr(doc.date)} TARİHİNDE PLANLANAN OPERASYON TAKİP ÇİZELGESİ`.trim();
    const sCell = (v) => ROS.xmlEsc(DOM.excelSafeCell(v));
    const ops = doc.operations || [];

    const titleRow = `<Row ss:Height="30"><Cell ss:MergeAcross="10" ss:StyleID="title"><Data ss:Type="String">${sCell(title)}</Data></Cell></Row>`;
    const hdrRow1 = `<Row ss:Height="22">` +
      `<Cell ss:Index="1" ss:MergeDown="1" ss:StyleID="hdr"><Data ss:Type="String">S.NU</Data></Cell>` +
      `<Cell ss:Index="2" ss:MergeDown="1" ss:StyleID="hdr"><Data ss:Type="String">ÇIKARAN BİRLİK</Data></Cell>` +
      `<Cell ss:Index="3" ss:MergeDown="1" ss:StyleID="hdr"><Data ss:Type="String">OPERASYON BÖLGESİ</Data></Cell>` +
      `<Cell ss:Index="4" ss:MergeAcross="3" ss:StyleID="hdr"><Data ss:Type="String">KUVVETİ</Data></Cell>` +
      `<Cell ss:Index="8" ss:MergeDown="1" ss:StyleID="hdr"><Data ss:Type="String">BAŞLAMA TARİH VE SAATİ</Data></Cell>` +
      `<Cell ss:Index="9" ss:MergeDown="1" ss:StyleID="hdr"><Data ss:Type="String">BİTİŞ TARİH VE SAATİ</Data></Cell>` +
      `<Cell ss:Index="10" ss:MergeDown="1" ss:StyleID="hdr"><Data ss:Type="String">MAKSAT</Data></Cell>` +
      `<Cell ss:Index="11" ss:MergeDown="1" ss:StyleID="hdr"><Data ss:Type="String">AÇIKLAMA</Data></Cell>` +
      `</Row>`;
    const hdrRow2 = `<Row ss:Height="20">` +
      `<Cell ss:Index="4" ss:StyleID="hdr"><Data ss:Type="String">KUVVETİ</Data></Cell>` +
      `<Cell ss:Index="5" ss:StyleID="hdr"><Data ss:Type="String">KOMUTANI</Data></Cell>` +
      `<Cell ss:Index="6" ss:MergeAcross="1" ss:StyleID="hdr"><Data ss:Type="String">MEVCUDU</Data></Cell>` +
      `</Row>`;

    const rXml = ops.map((op, i) => {
      const { forceText, cmdText } = buildForceAndCommander(op);
      const st = buildStrengthColumns(op.strength);
      const lblText = st.labels.join('\n');
      const cntText = st.counts.join('\n');
      const lineEst = Math.max(st.labels.length, String(op.description || '').split('\n').length, 5);
      const rowH = Math.max(88, lineEst * 15 + 14);
      return `<Row ss:Height="${rowH}">` +
        `<Cell ss:StyleID="cellC"><Data ss:Type="Number">${i + 1}</Data></Cell>` +
        `<Cell ss:StyleID="cellC"><Data ss:Type="String">${sCell(op.issuingUnit)}</Data></Cell>` +
        `<Cell ss:StyleID="cellC"><Data ss:Type="String">${sCell(op.operationArea)}</Data></Cell>` +
        `<Cell ss:StyleID="cellC"><Data ss:Type="String">${sCell(forceText)}</Data></Cell>` +
        `<Cell ss:StyleID="cellC"><Data ss:Type="String">${sCell(cmdText)}</Data></Cell>` +
        `<Cell ss:StyleID="cell"><Data ss:Type="String">${sCell(lblText)}</Data></Cell>` +
        `<Cell ss:StyleID="cellCB"><Data ss:Type="String">${sCell(cntText)}</Data></Cell>` +
        `<Cell ss:StyleID="cellC"><Data ss:Type="String">${sCell(fmtDtg(op.startAt))}</Data></Cell>` +
        `<Cell ss:StyleID="cellC"><Data ss:Type="String">${sCell(fmtDtg(op.endAt))}</Data></Cell>` +
        `<Cell ss:StyleID="cellC"><Data ss:Type="String">${sCell(op.purpose)}</Data></Cell>` +
        `<Cell ss:StyleID="cellC"><Data ss:Type="String">${sCell(op.description)}</Data></Cell>` +
        `</Row>`;
    }).join('');

    const hasApprover = doc.approverName || doc.approverRank || doc.approverDuty;
    const sigLines = hasApprover ? [
      `<Row ss:Height="14"/>`,
      `<Row ss:Height="20"><Cell ss:Index="9" ss:MergeAcross="2" ss:StyleID="sigB"><Data ss:Type="String">(İMZALI)</Data></Cell></Row>`,
      ...(doc.approverName ? [`<Row ss:Height="20"><Cell ss:Index="9" ss:MergeAcross="2" ss:StyleID="sig"><Data ss:Type="String">${sCell(doc.approverName)}</Data></Cell></Row>`] : []),
      ...(doc.approverRank ? [`<Row ss:Height="18"><Cell ss:Index="9" ss:MergeAcross="2" ss:StyleID="sig"><Data ss:Type="String">${sCell(doc.approverRank)}</Data></Cell></Row>`] : []),
      ...(doc.approverDuty ? [`<Row ss:Height="18"><Cell ss:Index="9" ss:MergeAcross="2" ss:StyleID="sig"><Data ss:Type="String">${sCell(doc.approverDuty)}</Data></Cell></Row>`] : []),
    ] : [];

    const totalRows = 3 + ops.length + sigLines.length;
    const pb = ROS.buildLandscapePrintBlock('TEMGÜNDRAP', totalRows, 11, 'R1:R3');
    const colWidths = EXCEL_COL_WIDTHS.map((w) => `<Column ss:Width="${w}"/>`).join('');
    const ws = `<Worksheet ss:Name="TEMGÜNDRAP">${pb.names}<Table>${colWidths}${titleRow}${hdrRow1}${hdrRow2}${rXml}${sigLines.join('')}</Table>${pb.options}</Worksheet>`;
    const fname = `${DOM.sanitizeFilename(`TEMGUNDRAP_${doc.date}`, 'TEMGUNDRAP')}.xls`;
    ROS.downloadBlob(ROS.wrapSpreadsheetXml(ws), fname, 'application/vnd.ms-excel;charset=utf-8');
  }

  function exportTemgundrapJson(doc) {
    const docDate = DOM.safeIsoDate(doc.date, DOM.todayIso());
    const flatOps = (doc.operations || []).map((op, i) => ({
      id: op.id || `op_${Date.now()}_${i}`,
      issuingUnit: op.issuingUnit || I18N.OFFICIAL.temgundrapIssuingUnit,
      area: op.operationArea || '',
      commanderName: op.commander?.name || '',
      commanderRank: op.commander?.rank || '',
      commanderPhone: op.commander?.phone || '',
      sb: Math.max(0, Math.floor(Number(op.strength?.officer) || 0)),
      asb: Math.max(0, Math.floor(Number(op.strength?.nco) || 0)),
      uzmJ: Math.max(0, Math.floor(Number(op.strength?.specialistGendarmerie) || 0)),
      jUzmCvs: Math.max(0, Math.floor(Number(op.strength?.specialistSergeant) || 0)),
      enlisted: Math.max(0, Math.floor(Number(op.strength?.enlisted) || 0)),
      vehicles: formatVehicles(op.vehicles),
      startAt: op.startAt || `${docDate}T08:00`,
      endAt: op.endAt || `${docDate}T17:00`,
      purpose: op.purpose || '',
      description: op.description || '',
    }));
    const payload = {
      version: 2,
      exportedFrom: 'Nizam',
      header: {
        docDate,
        unitTitle: doc.unitTitle || '',
        defaultIssuingUnit: I18N.OFFICIAL.temgundrapIssuingUnit,
        approverName: doc.approverName || '',
        approverRank: doc.approverRank || '',
        approverDuty: doc.approverDuty || '',
      },
      operationsByDate: { [docDate]: flatOps },
      operations: flatOps,
    };
    const fname = `${DOM.sanitizeFilename(`TEMGUNDRAP_${docDate}`, 'TEMGUNDRAP')}.json`;
    ROS.downloadBlob(JSON.stringify(payload, null, 2), fname, 'application/json;charset=utf-8');
  }

  return {
    convertActivitiesToOps, totalStrength, formatStrengthLine, buildStrengthColumns,
    fmtDtg, formatVehicles, printTemgundrap, exportTemgundrapExcel, exportTemgundrapJson,
  };
})();
