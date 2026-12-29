// Nizam Standalone v2 — 20-X Schedule Excel & Landscape Print Exporters
window.NizamMatrixXExport = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const MX = window.NizamMatrix;
  const ROS = window.NizamRoster;
  const I18N = window.NizamI18n;

  const cellEsc = (v) => (typeof ROS.cellEsc === 'function' ? ROS.cellEsc(v) : ROS.xmlEsc(typeof DOM.excelSafeCell === 'function' ? DOM.excelSafeCell(v) : v));

  function export20XExcel(curYm, groups) {
    const st = ST.get();
    const mx = MX.buildMonthlyMatrix(st, curYm);
    const ledger = MX.computePeriodDutyLedger(st, `${curYm}-01`, `${curYm}-${String(mx.totalDays).padStart(2, '0')}`);
    const pStatMap = new Map(ledger.people.map((x) => [x.person.id, x]));
    const [yr, mo] = curYm.split('-').map(Number);
    const mName = I18N.MONTHS_TR[(mo - 1) % 12] || curYm;
    const title = `${(window.NizamStore?.getUnitName?.() || I18N.OFFICIAL.unitName)} — ${mName} ${yr} 20-X RESMİ GÖREV ÇİZELGESİ`;
    const totalCols = 4 + mx.totalDays + 4;
    const hdrs = ['S.No', 'Birliği / Tim', 'Rütbesi', 'Adı Soyadı', ...Array.from({ length: mx.totalDays }, (_, i) => String(i + 1)), 'Tim X', 'Ferdi X', 'Toplam X', 'İzin'];
    let rowsXml = `<Row ss:Height="26"><Cell ss:MergeAcross="${totalCols - 1}" ss:StyleID="xTitle"><Data ss:Type="String">${cellEsc(title)}</Data></Cell></Row>`;
    rowsXml += `<Row ss:Height="20">${hdrs.map((h) => `<Cell ss:StyleID="xHdr"><Data ss:Type="String">${cellEsc(h)}</Data></Cell>`).join('')}</Row>`;
    let seq = 0;
    groups.forEach((g) => {
      g.mems.forEach((p) => {
        seq++;
        const pMap = mx.cells.get(p.id) || new Map();
        const stP = pStatMap.get(p.id) || { xDays: 0, teamXDays: 0, indivXDays: 0, leaveDays: 0 };
        const dayCells = Array.from({ length: mx.totalDays }, (_, i) => {
          const c = pMap.get(i + 1)?.displayCode || '-';
          const sid = c === 'X' ? 'xOn' : (c === 'İZ' || c === 'İST') ? 'xLv' : (c === 'RAP' || c === 'SVK') ? 'xRp' : 'xCell';
          return `<Cell ss:StyleID="${sid}"><Data ss:Type="String">${cellEsc(c)}</Data></Cell>`;
        }).join('');
        rowsXml += `<Row ss:Height="17">
          <Cell ss:StyleID="xCell"><Data ss:Type="Number">${seq}</Data></Cell>
          <Cell ss:StyleID="xTxt"><Data ss:Type="String">${cellEsc(g.name)}</Data></Cell>
          <Cell ss:StyleID="xTxt"><Data ss:Type="String">${cellEsc(p.rutbe)}</Data></Cell>
          <Cell ss:StyleID="xTxt"><Data ss:Type="String">${cellEsc(p.adSoyad)}</Data></Cell>
          ${dayCells}
          <Cell ss:StyleID="xCell"><Data ss:Type="Number">${stP.teamXDays}</Data></Cell>
          <Cell ss:StyleID="xCell"><Data ss:Type="Number">${stP.indivXDays}</Data></Cell>
          <Cell ss:StyleID="${stP.xDays >= DOM.RULES.MAX_X_LIMIT ? 'xWarn' : 'xOn'}"><Data ss:Type="Number">${stP.xDays}</Data></Cell>
          <Cell ss:StyleID="xCell"><Data ss:Type="Number">${stP.leaveDays}</Data></Cell>
        </Row>`;
      });
    });
    const pb = ROS.buildLandscapePrintBlock('20-X Resmi Çizelge', seq + 2, totalCols, 'R1:R2');
    const xml = `<?xml version="1.0" encoding="UTF-8"?><?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet" xmlns:x="urn:schemas-microsoft-com:office:excel"><Styles>
  <Style ss:ID="xTitle"><Font ss:FontName="Calibri" ss:Size="12" ss:Bold="1" ss:Color="#1B365D"/><Interior ss:Color="#E8EEF5" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/></Style>
  <Style ss:ID="xHdr"><Font ss:FontName="Calibri" ss:Size="9" ss:Bold="1" ss:Color="#FFFFFF"/><Interior ss:Color="#334155" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/></Style>
  <Style ss:ID="xTxt"><Font ss:FontName="Calibri" ss:Size="9"/><Alignment ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="xCell"><Font ss:FontName="Calibri" ss:Size="9"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="xOn"><Font ss:FontName="Calibri" ss:Size="9" ss:Bold="1"/><Interior ss:Color="#DCFCE7" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="xWarn"><Font ss:FontName="Calibri" ss:Size="9" ss:Bold="1"/><Interior ss:Color="#FEE2E2" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="xLv"><Font ss:FontName="Calibri" ss:Size="9"/><Interior ss:Color="#E2E8F0" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="xRp"><Font ss:FontName="Calibri" ss:Size="9"/><Interior ss:Color="#FFE4E6" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
</Styles><Worksheet ss:Name="20-X Resmi Çizelge">${pb.names}<Table><Column ss:Width="28"/><Column ss:Width="76"/><Column ss:Width="74"/><Column ss:Width="136"/>${Array.from({ length: mx.totalDays }, () => '<Column ss:Width="20"/>').join('')}<Column ss:Width="36"/><Column ss:Width="38"/><Column ss:Width="44"/><Column ss:Width="34"/>${rowsXml}</Table>${pb.options}</Worksheet></Workbook>`;
    ROS.downloadBlob(xml, `20X_Cizelge_${curYm.replace('-', '_')}.xls`, 'application/vnd.ms-excel;charset=utf-8');
  }

  function print20XSchedule(curYm, groups) {
    const st = ST.get();
    const mx = MX.buildMonthlyMatrix(st, curYm);
    const ledger = MX.computePeriodDutyLedger(st, `${curYm}-01`, `${curYm}-${String(mx.totalDays).padStart(2, '0')}`);
    const pStatMap = new Map(ledger.people.map((x) => [x.person.id, x]));
    const totalCols = 4 + mx.totalDays + 3;
    let seq = 0;
    const bodyRows = [];
    groups.forEach((g) => {
      g.mems.forEach((p) => {
        seq++;
        const pMap = mx.cells.get(p.id) || new Map();
        const stP = pStatMap.get(p.id) || { xDays: 0, teamXDays: 0, indivXDays: 0, leaveDays: 0 };
        const dayTds = Array.from({ length: mx.totalDays }, (_, i) => `<td style="text-align:center">${DOM.esc(pMap.get(i + 1)?.displayCode || '-')}</td>`).join('');
        bodyRows.push(`<tr><td style="text-align:center">${seq}</td><td>${DOM.esc(g.name)}</td><td>${DOM.esc(p.rutbe)}</td><td><b>${DOM.esc(p.adSoyad)}</b></td>${dayTds}<td style="text-align:center">${stP.teamXDays}/${stP.indivXDays}</td><td style="text-align:center;font-weight:700">${stP.xDays}</td><td style="text-align:center">${stP.leaveDays}</td></tr>`);
      });
    });
    const dayThs = Array.from({ length: mx.totalDays }, (_, i) => `<th>${i + 1}</th>`).join('');
    const html = `<style>
      #print-host .rp-tbl{width:100%;border-collapse:collapse;font-size:7.2pt;border:0.6px solid #333}
      #print-host .rp-tbl thead{display:table-header-group}
      #print-host .rp-tbl tbody tr{break-inside:avoid;page-break-inside:avoid}
      #print-host .rp-tbl th,#print-host .rp-tbl td{border:0.5px solid #444;padding:1.5px 2px}
      #print-host .rp-tbl th{background:#D9D9D9;font-weight:700;text-align:center}
    </style>
    <table class="rp-tbl">
      <thead>
        <tr><th colspan="${totalCols}" style="background:#E8EEF5;font-size:9pt;padding:4px">${DOM.esc(window.NizamStore?.getUnitName?.() || I18N.OFFICIAL.unitName)} — ${DOM.esc(curYm)} 20-X RESMİ ÇİZELGESİ</th></tr>
        <tr><th>S.N</th><th>Birliği</th><th>Rütbe</th><th>Adı Soyadı</th>${dayThs}<th>T/F</th><th>X</th><th>İzn</th></tr>
      </thead>
      <tbody>${bodyRows.join('')}</tbody>
    </table>`;
    ROS.printHtml(html, true);
  }

  return { export20XExcel, print20XSchedule };
})();
