// Nizam Standalone v2 — TEMGUNDRAP Activity Conversion, DTG Formatter & Print/Excel/JSON Exporters
window.NizamTemgundrapExport = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const ROS = window.NizamRoster;
  const I18N = window.NizamI18n;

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

  function printTemgundrap(doc) {
    const title = `${doc.unitTitle} ${DOM.fmtDateTr(doc.date)} TARİHİNDE PLANLANAN OPERASYON TAKİP ÇİZELGESİ`;
    const rows = (doc.operations || []).map((op, i) => {
      const tot = totalStrength(op.strength);
      const veh = formatVehicles(op.vehicles);
      return `<tr>
        <td style="text-align:center">${i + 1}</td>
        <td>${DOM.esc(op.issuingUnit).replace(/\n/g, '<br/>')}</td>
        <td>${DOM.esc(op.operationArea)}</td>
        <td>(${tot}) PERSONEL${veh ? '<br/>' + DOM.esc(veh) : ''}</td>
        <td>${DOM.esc(op.commander?.rank || '')} ${DOM.esc(op.commander?.name || '')}${op.commander?.phone ? '<br/>' + DOM.esc(op.commander.phone) : ''}</td>
        <td>SB:${op.strength?.officer || 0} ASB:${op.strength?.nco || 0}<br/>U.J:${op.strength?.specialistGendarmerie || 0} U.Ç:${op.strength?.specialistSergeant || 0}${(op.strength?.enlisted || 0) > 0 ? ` ER:${op.strength.enlisted}` : ''}</td>
        <td style="text-align:center">${DOM.esc(fmtDtg(op.startAt))}</td>
        <td style="text-align:center">${DOM.esc(fmtDtg(op.endAt))}</td>
        <td>${DOM.esc(op.purpose)}</td>
        <td>${DOM.esc(op.description)}</td>
      </tr>`;
    }).join('');
    const html = `<div style="font-family:Roboto,Arial,sans-serif;color:#000;font-size:8.5pt">
      <div style="text-align:center;font-weight:700;font-size:11pt;margin-bottom:8px">${DOM.esc(title)}</div>
      <table style="width:100%;border-collapse:collapse">
        <thead><tr style="background:#D9D9D9;font-weight:700">
          <th>S.NU</th><th>ÇIKARAN BİRLİK</th><th>OPERASYON BÖLGESİ</th><th>KUVVETİ</th><th>KOMUTAN</th><th>MEVCUT</th><th>BAŞLAMA</th><th>BİTİŞ</th><th>MAKSAT</th><th>AÇIKLAMA</th>
        </tr></thead>
        <tbody>${rows}</tbody>
      </table>
      <style>#print-host th,#print-host td{border:1px solid #444;padding:4px;vertical-align:middle}</style>
      <div style="text-align:right;margin-top:20px;font-size:9.5pt">
        <div style="display:inline-block;text-align:center;min-width:200px">
          <div>(İMZALI)</div><div style="height:22px"></div>
          <strong>${DOM.esc(doc.approverName)}</strong><br/>${DOM.esc(doc.approverRank)}<br/>${DOM.esc(doc.approverDuty)}
        </div>
      </div>
    </div>`;
    ROS.printHtml(html, true);
  }

  function exportTemgundrapExcel(doc) {
    const hdr = ['S.NU', 'ÇIKARAN BİRLİK', 'OPERASYON BÖLGESİ', 'KUVVETİ', 'KOMUTAN', 'MEVCUT', 'BAŞLAMA', 'BİTİŞ', 'MAKSAT', 'AÇIKLAMA'];
    const title = `${doc.unitTitle || ''} ${DOM.fmtDateTr(doc.date)} TARİHİNDE PLANLANAN OPERASYON TAKİP ÇİZELGESİ`.trim();
    const sCell = (v) => ROS.xmlEsc(DOM.excelSafeCell(v));
    const rXml = (doc.operations || []).map((op, i) => {
      const tot = totalStrength(op.strength);
      const veh = formatVehicles(op.vehicles);
      const forceText = `(${tot}) PERSONEL${veh ? '\n' + veh : ''}`;
      const cmdText = `${op.commander?.rank || ''} ${op.commander?.name || ''}${op.commander?.phone ? '\n' + op.commander.phone : ''}`.trim();
      return `<Row>
      <Cell ss:StyleID="cellC"><Data ss:Type="Number">${i + 1}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${sCell(op.issuingUnit)}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${sCell(op.operationArea)}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${sCell(forceText)}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${sCell(cmdText)}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${sCell(formatStrengthLine(op.strength, ' '))}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${sCell(fmtDtg(op.startAt))}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${sCell(fmtDtg(op.endAt))}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${sCell(op.purpose)}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${sCell(op.description)}</Data></Cell>
    </Row>`;
    }).join('');
    const ops = doc.operations || [];
    const sigXml = `
      <Row ss:Height="12"/>
      <Row ss:Height="18"><Cell ss:Index="8" ss:MergeAcross="2" ss:StyleID="sig"><Data ss:Type="String">(İMZALI)</Data></Cell></Row>
      <Row ss:Height="18"><Cell ss:Index="8" ss:MergeAcross="2" ss:StyleID="sigB"><Data ss:Type="String">${sCell(doc.approverName || '')}</Data></Cell></Row>
      <Row ss:Height="16"><Cell ss:Index="8" ss:MergeAcross="2" ss:StyleID="sig"><Data ss:Type="String">${sCell(doc.approverRank || '')}</Data></Cell></Row>
      <Row ss:Height="16"><Cell ss:Index="8" ss:MergeAcross="2" ss:StyleID="sig"><Data ss:Type="String">${sCell(doc.approverDuty || '')}</Data></Cell></Row>`;
    const totalRows = 2 + ops.length + 5;
    const pb = ROS.buildLandscapePrintBlock('TEMGÜNDRAP', totalRows, hdr.length, 'R1:R2');
    const titleRow = `<Row ss:Height="28"><Cell ss:MergeAcross="9" ss:StyleID="title"><Data ss:Type="String">${sCell(title)}</Data></Cell></Row>`;
    const hdrRow = `<Row ss:Height="22">${hdr.map((h) => `<Cell ss:StyleID="hdr"><Data ss:Type="String">${sCell(h)}</Data></Cell>`).join('')}</Row>`;
    const colWidths = [34, 118, 125, 96, 128, 92, 82, 82, 92, 165].map((w) => `<Column ss:Width="${w}"/>`).join('');
    const ws = `<Worksheet ss:Name="TEMGÜNDRAP">${pb.names}<Table>${colWidths}${titleRow}${hdrRow}${rXml}${sigXml}</Table>${pb.options}</Worksheet>`;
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

  return { convertActivitiesToOps, totalStrength, formatStrengthLine, fmtDtg, formatVehicles, printTemgundrap, exportTemgundrapExcel, exportTemgundrapJson };
})();
