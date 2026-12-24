// Offline client-side exporters: Excel SpreadsheetML (.xls), .nizam download, and A4 Print.
window.NizamExporters = (() => {
  function escXml(v) {
    return String(v ?? '')
      .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;').replace(/'/g, '&apos;');
  }

  function downloadText(filename, content, mime) {
    const blob = new Blob([content], { type: mime });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = filename;
    document.body.appendChild(a);
    a.click();
    a.remove();
    setTimeout(() => URL.revokeObjectURL(url), 4000);
  }

  function cell(val, style = 'Cell', type = 'String') {
    const safe = type === 'Number' ? String(Number(val) || 0) : escXml(val);
    return `<Cell ss:StyleID="${style}"><Data ss:Type="${type}">${safe}</Data></Cell>`;
  }

  function wrapWorkbook(sheetName, colWidths, rowsXml) {
    const cols = colWidths.map((w) => `<Column ss:Width="${w}"/>`).join('');
    return `<?xml version="1.0" encoding="utf-8"?>
<?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">
 <Styles>
  <Style ss:ID="Title"><Font ss:FontName="Calibri" ss:Size="13" ss:Bold="1" ss:Color="#1F2937"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Interior ss:Color="#E5EAF6" ss:Pattern="Solid"/></Style>
  <Style ss:ID="Header"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Interior ss:Color="#DCE3F2" ss:Pattern="Solid"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="Cell"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="Center"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Top" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Left" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
 </Styles>
 <Worksheet ss:Name="${escXml(sheetName.slice(0, 31))}">
  <Table>${cols}${rowsXml}</Table>
 </Worksheet>
</Workbook>`;
  }

  function exportActivityExcel(activity, assignments, state) {
    const pMap = new Map(state.tables.personnel.map((p) => [p.id, p]));
    const sMap = new Map(state.tables.squads.map((s) => [s.id, s.timAdi]));
    const enriched = assignments
      .map((a) => ({ a, p: pMap.get(a.personelId) }))
      .filter((x) => x.p)
      .sort((x, y) => window.NizamStore.rankWeight(x.p.rutbe) - window.NizamStore.rankWeight(y.p.rutbe));

    const title = `${activity.tarih} - ${activity.faaliyetAdi} PERSONEL LİSTESİ`;
    let rows = `<Row ss:Height="26"><Cell ss:MergeAcross="5" ss:StyleID="Title"><Data ss:Type="String">${escXml(title)}</Data></Cell></Row>`;
    rows += `<Row ss:Height="22">${['S.NU', 'TİM / BİRLİK', 'RÜTBE', 'ADI SOYADI', 'GÖREV / DURUM', 'AÇIKLAMA'].map((h) => cell(h, 'Header')).join('')}</Row>`;
    enriched.forEach(({ a, p }, i) => {
      const unit = a.gorevTimAdi || (p.timId != null ? sMap.get(p.timId) : '') || p.birlik || '';
      rows += `<Row ss:Height="20">${cell(i + 1, 'Center', 'Number')}${cell(unit)}${cell(p.rutbe)}${cell(p.adSoyad)}${cell(a.gorevVeyaIzin, 'Center')}${cell(a.aciklama || '')}</Row>`;
    });
    const xml = wrapWorkbook('Faaliyet', [38, 120, 95, 165, 95, 160], rows);
    const safeName = activity.faaliyetAdi.replace(/[^a-zA-Z0-9ğüşöçıİĞÜŞÖÇ_-]+/g, '_');
    downloadText(`Faaliyet_${activity.tarih}_${safeName}.xls`, xml, 'application/vnd.ms-excel;charset=utf-8');
  }

  function exportMatrixExcel(year, month, personnel, matrixMap, state) {
    const days = new Date(year, month, 0).getDate();
    const sMap = new Map(state.tables.squads.map((s) => [s.id, s.timAdi]));
    const mName = window.NizamI18n.monthsTr[month - 1];
    let rows = `<Row ss:Height="26"><Cell ss:MergeAcross="${days + 3}" ss:StyleID="Title"><Data ss:Type="String">${escXml(`AYLIK FAALİYET MATRİSİ - ${mName.toUpperCase()} ${year}`)}</Data></Cell></Row>`;
    let header = cell('S.NU', 'Header') + cell('TİM', 'Header') + cell('RÜTBE / AD SOYAD', 'Header');
    for (let d = 1; d <= days; d++) header += cell(d, 'Header', 'Number');
    header += cell('TOP. X', 'Header');
    rows += `<Row ss:Height="22">${header}</Row>`;

    personnel.forEach((p, i) => {
      const pDays = matrixMap.get(p.id) || new Map();
      let xCount = 0;
      let r = cell(i + 1, 'Center', 'Number')
        + cell(p.timId != null ? (sMap.get(p.timId) || '') : 'Timsiz')
        + cell(`${p.rutbe} ${p.adSoyad}`);
      for (let d = 1; d <= days; d++) {
        const code = pDays.get(d);
        if (code) {
          const info = window.NizamStore.dutyInfo(code);
          if (info.countsX) xCount++;
          r += cell(info.short, 'Center');
        } else {
          r += cell('-', 'Center');
        }
      }
      r += cell(xCount, 'Center', 'Number');
      rows += `<Row ss:Height="19">${r}</Row>`;
    });

    const widths = [34, 90, 175, ...Array(days).fill(24), 48];
    const xml = wrapWorkbook(`Matris_${year}_${String(month).padStart(2, '0')}`, widths, rows);
    downloadText(`Faaliyet_Matrisi_${year}_${String(month).padStart(2, '0')}.xls`, xml, 'application/vnd.ms-excel;charset=utf-8');
  }

  function printHtml(title, bodyHtml) {
    let host = document.getElementById('print-host');
    if (!host) {
      host = document.createElement('div');
      host.id = 'print-host';
      host.className = 'print-only';
      document.body.appendChild(host);
    }
    host.innerHTML = `${title ? `<h2 style="text-align:center;margin:0 0 12px">${title}</h2>` : ''}${bodyHtml}`;
    window.print();
  }

  return { downloadText, exportActivityExcel, exportMatrixExcel, printHtml };
})();
