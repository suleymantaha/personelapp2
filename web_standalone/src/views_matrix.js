// Nizam Standalone v2 — Monthly Matrix (Desktop Fixed-Col + Mobile 7-Col Calendar + Day Sheet + X Tracking)
window.NizamViewMatrix = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const MX = window.NizamMatrix;
  const ROS = window.NizamRoster;
  const I18N = window.NizamI18n;

  let curYm = DOM.todayIso().slice(0, 7);
  let activeTab = 'grid'; // grid | x
  let search = '';
  let expandedTeams = new Set();
  let expandedMobilePeople = new Set();

  function shiftYm(ym, delta) {
    const [y, m] = ym.split('-').map(Number);
    const dt = new Date(y, m - 1 + delta, 1);
    return `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, '0')}`;
  }

  function cellColors(code) {
    if (code === 'X') return { bg: 'var(--ok-bg)', fg: 'var(--ok)' };
    if (code === 'İZ' || code === 'İST') return { bg: 'var(--leave-bg)', fg: 'var(--leave)' };
    if (code === 'RAP' || code === 'SVK') return { bg: 'var(--danger-bg)', fg: 'var(--danger)' };
    if (code === 'B') return { bg: 'var(--warn-bg)', fg: 'var(--warn)' };
    return { bg: 'transparent', fg: 'var(--muted)' };
  }

  function openDaySheet(app, person, day, ym, cell, onRefresh) {
    const dateIso = `${ym}-${String(day).padStart(2, '0')}`;
    const entries = cell ? cell.entries : [];
    const st = ST.get();
    const dayActs = st.tables.activities.filter((a) => a.tarih === dateIso);

    const listHtml = entries.map((e, i) => `<div class="card" style="padding:10px">
      <div class="row-between">
        <div>
          <strong>${DOM.esc(e.activityName)}</strong>
          <div class="muted small">${DOM.esc(e.duty)}${e.isContinuation ? ' (Devam günü)' : ''}${e.note ? ' · ' + DOM.esc(e.note) : ''}</div>
        </div>
        ${e.assignmentId ? `<div class="row">
          <button class="btn btn-sm" data-m-cp="${i}">Kopyala</button>
          <button class="btn btn-sm btn-danger" data-m-del="${e.assignmentId}">Sil</button>
        </div>` : '<span class="badge badge-danger">Rapor</span>'}
      </div>
    </div>`).join('') || '<div class="muted small">Bu günde kayıt yok.</div>';

    app.openModal(`${person.rutbe} ${person.adSoyad} — ${DOM.fmtDateTr(dateIso)}`, `
      ${listHtml}
      <div class="card mt-12">
        <div class="card-title">Bu Güne Kayıt Ekle</div>
        <div class="grid-2">
          <div class="field"><label>Faaliyet Kartı</label>
            <select class="select" id="md-act">
              <option value="new">+ Yeni Kart Oluştur</option>
              ${dayActs.map((a) => `<option value="${a.id}">${DOM.esc(a.faaliyetAdi)}</option>`).join('')}
            </select>
          </div>
          <div class="field"><label>Görev / Durum</label>
            <select class="select" id="md-duty">${I18N.DUTY_TYPES.map((d) => `<option value="${DOM.esc(d.key)}">${DOM.esc(d.key)}</option>`).join('')}</select>
          </div>
        </div>
        <div class="field" id="md-new-wrap"><label>Yeni Kart Adı</label><input class="input" id="md-new-name" value="Görev" /></div>
        <div class="field"><label>Not (Opsiyonel)</label><input class="input" id="md-note" /></div>
        <button class="btn btn-primary btn-block" id="md-add">Kaydet</button>
      </div>
    `, (box) => {
      const actSel = box.querySelector('#md-act');
      const newWrap = box.querySelector('#md-new-wrap');
      const syncWrap = () => { newWrap.style.display = actSel.value === 'new' ? 'flex' : 'none'; };
      actSel.onchange = syncWrap; syncWrap();

      box.querySelectorAll('[data-m-del]').forEach((btn) => {
        btn.onclick = () => { ST.deleteAssignment(Number(btn.dataset.mDel)); app.closeModal(); onRefresh(); };
      });
      box.querySelectorAll('[data-m-cp]').forEach((btn) => {
        btn.onclick = () => {
          const e = entries[Number(btn.dataset.mCp)];
          const targetDay = prompt(`Hangi güne kopyalansın? (1-${MX.daysInMonth(ym)})`, String(Math.min(day + 1, MX.daysInMonth(ym))));
          const dNum = Number(targetDay);
          if (!dNum || dNum < 1 || dNum > MX.daysInMonth(ym)) return;
          const tIso = `${ym}-${String(dNum).padStart(2, '0')}`;
          const ex = ST.get().tables.activities.find((a) => a.tarih === tIso && DOM.normalizeTr(a.faaliyetAdi) === DOM.normalizeTr(e.activityName));
          ST.createActivityWithAssignments({
            faaliyetAdi: e.activityName, tarih: tIso, mergeIntoId: ex?.id ?? null,
            items: [{ personelId: person.id, gorevVeyaIzin: e.duty, aciklama: e.note || null }],
          });
          app.closeModal(); app.toast(`${DOM.fmtDateTr(tIso)} tarihine kopyalandı.`, 'ok'); onRefresh();
        };
      });
      box.querySelector('#md-add').onclick = () => {
        const mergeId = actSel.value === 'new' ? null : Number(actSel.value);
        const title = mergeId ? '' : (box.querySelector('#md-new-name').value.trim() || 'Görev');
        ST.createActivityWithAssignments({
          faaliyetAdi: title, tarih: dateIso, mergeIntoId: mergeId,
          items: [{ personelId: person.id, gorevVeyaIzin: box.querySelector('#md-duty').value, aciklama: box.querySelector('#md-note').value.trim() || null }],
        });
        app.closeModal(); app.toast('Kayıt eklendi.', 'ok'); onRefresh();
      };
    });
  }

  function exportMatrixExcel(mx, people) {
    const hdrCells = ['S.No', 'Rütbesi', 'Adı Soyadı', ...Array.from({ length: mx.totalDays }, (_, i) => String(i + 1)), 'Toplam X']
      .map((h) => `<Cell ss:StyleID="mxHdr"><Data ss:Type="String">${ROS.xmlEsc(h)}</Data></Cell>`).join('');
    let rowsXml = `<Row ss:Height="22">${hdrCells}</Row>`;
    people.forEach((p, idx) => {
      const pMap = mx.cells.get(p.id) || new Map();
      const dayCells = Array.from({ length: mx.totalDays }, (_, i) => {
        const c = pMap.get(i + 1)?.displayCode || '-';
        const sid = c === 'X' ? 'mxX' : (c === 'İZ' || c === 'İST') ? 'mxL' : (c === 'RAP' || c === 'SVK') ? 'mxR' : c === 'B' ? 'mxB' : 'mxE';
        return `<Cell ss:StyleID="${sid}"><Data ss:Type="String">${c}</Data></Cell>`;
      }).join('');
      rowsXml += `<Row ss:Height="18">
        <Cell ss:StyleID="mxE"><Data ss:Type="Number">${idx + 1}</Data></Cell>
        <Cell ss:StyleID="mxTxt"><Data ss:Type="String">${ROS.xmlEsc(p.rutbe)}</Data></Cell>
        <Cell ss:StyleID="mxTxt"><Data ss:Type="String">${ROS.xmlEsc(p.adSoyad)}</Data></Cell>
        ${dayCells}
        <Cell ss:StyleID="mxX"><Data ss:Type="Number">${mx.xTotals.get(p.id) || 0}</Data></Cell>
      </Row>`;
    });

    const xml = `<?xml version="1.0" encoding="UTF-8"?><?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">
<Styles>
  <Style ss:ID="mxHdr"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1" ss:Color="#FFFFFF"/><Interior ss:Color="#4A5D36" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/></Style>
  <Style ss:ID="mxTxt"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="mxE"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="mxX"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Interior ss:Color="#C8E6C9" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="mxL"><Font ss:FontName="Calibri" ss:Size="10"/><Interior ss:Color="#E0E0E0" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="mxR"><Font ss:FontName="Calibri" ss:Size="10"/><Interior ss:Color="#FFCDD2" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="mxB"><Font ss:FontName="Calibri" ss:Size="10"/><Interior ss:Color="#FFF9C4" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
</Styles><Worksheet ss:Name="Aylık Faaliyet Matrisi"><Table>
  <Column ss:Width="34"/><Column ss:Width="88"/><Column ss:Width="150"/>
  ${Array.from({ length: mx.totalDays }, () => '<Column ss:Width="26"/>').join('')}<Column ss:Width="54"/>
  ${rowsXml}
</Table></Worksheet></Workbook>`;
    ROS.downloadBlob(xml, `Faaliyet_Matrisi_${mx.ym.replace('-', '_')}.xls`, 'application/vnd.ms-excel;charset=utf-8');
  }

  function render(root, app, params = {}) {
    if (params.tab) activeTab = params.tab;
    const st = ST.get();
    const mx = MX.buildMonthlyMatrix(st, curYm);
    const squads = DOM.orderDisplaySquads(st.tables.squads);
    const activeP = ST.getActivePersonnel();
    const q = DOM.normalizeTr(search);
    const filteredP = activeP.filter((p) => !q || DOM.normalizeTr(`${p.adSoyad} ${p.rutbe}`).includes(q));
    const isMobile = window.innerWidth <= 640;
    const today = DOM.todayIso();
    const isDark = ST.getTheme() === 'dark';

    const groups = [];
    squads.forEach((sq) => {
      const mems = filteredP.filter((p) => p.timId === sq.id).sort(DOM.comparePersonnelWithinTeam);
      if (mems.length) groups.push({ id: sq.id, name: sq.timAdi, mems });
    });
    const noSq = filteredP.filter((p) => p.timId == null).sort(DOM.comparePersonnelWithinTeam);
    if (noSq.length) groups.push({ id: 0, name: 'Tim Dışı', mems: noSq });

    let contentHtml = '';
    if (activeTab === 'x') {
      const sorted = [...filteredP].sort((a, b) => (mx.xTotals.get(b.id) || 0) - (mx.xTotals.get(a.id) || 0));
      const sqMap = ST.getSquadMap();
      contentHtml = `<div class="card">
        <div class="card-title">Çarpı (X) Takibi — ${curYm} (${sorted.length} Kişi)</div>
        ${sorted.map((p, i) => {
          const x = mx.xTotals.get(p.id) || 0;
          const badge = x > 20 ? 'badge-danger' : (x >= 18 ? 'badge-warn' : 'badge-ok');
          return `<div class="member-row">
            <div class="member-no">${i + 1}.</div>
            <div class="member-info">
              <div class="member-name">${DOM.esc(p.adSoyad)}</div>
              <div class="member-sub">${DOM.esc(p.rutbe)} · ${DOM.esc(sqMap.get(p.timId)?.timAdi || 'Tim Dışı')}</div>
            </div>
            <span class="badge ${badge}">${x} X ${x > 20 ? '(21+)' : x >= 18 ? '(Yakın)' : ''}</span>
          </div>`;
        }).join('') || '<div class="empty-state">Kayıt yok.</div>'}
      </div>`;
    } else {
      contentHtml = groups.map((g) => {
        const open = Boolean(q) || expandedTeams.has(g.id);
        let body = '';
        if (open) {
          if (!isMobile) {
            const daysArr = Array.from({ length: mx.totalDays }, (_, i) => i + 1);
            body = `<div class="matrix-wrap"><table class="mx">
              <thead><tr>
                <th class="mx-sticky">Personel / Toplam X</th>
                ${daysArr.map((d) => {
                  const isT = `${curYm}-${String(d).padStart(2, '0')}` === today;
                  return `<th class="mx-day ${isT ? 'mx-today' : ''}">${d}</th>`;
                }).join('')}
              </tr></thead>
              <tbody>
                ${g.mems.map((p, idx) => {
                  const pMap = mx.cells.get(p.id) || new Map();
                  const tot = mx.xTotals.get(p.id) || 0;
                  return `<tr>
                    <td class="mx-sticky">
                      <div class="row-between" style="flex-wrap:nowrap">
                        <div style="min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">
                          <strong>${idx + 1}. ${DOM.esc(p.adSoyad)}</strong>
                          <div class="muted" style="font-size:10.5px">${DOM.esc(p.rutbe)}</div>
                        </div>
                        <span class="badge ${tot >= 18 ? 'badge-danger' : 'badge-ok'}">${tot}</span>
                      </div>
                    </td>
                    ${daysArr.map((d) => {
                      const c = pMap.get(d);
                      const code = c?.displayCode || '-';
                      const col = cellColors(code);
                      return `<td class="mx-day" data-mx-cell="${p.id}:${d}" style="background:${col.bg};color:${col.fg}">
                        ${code}${c?.entries?.length > 1 ? '<span class="mx-dot"></span>' : ''}
                      </td>`;
                    }).join('')}
                  </tr>`;
                }).join('')}
              </tbody>
            </table></div>`;
          } else {
            // Mobile 7-col interactive calendar per person
            const firstDow = (new Date(`${curYm}-01T00:00:00`).getDay() + 6) % 7;
            body = g.mems.map((p) => {
              const pOpen = expandedMobilePeople.has(p.id);
              const tot = mx.xTotals.get(p.id) || 0;
              const pMap = mx.cells.get(p.id) || new Map();
              let cal = '';
              if (pOpen) {
                const blanks = Array.from({ length: firstDow }, () => '<div></div>').join('');
                const daysHtml = Array.from({ length: mx.totalDays }, (_, i) => {
                  const d = i + 1;
                  const c = pMap.get(d);
                  const code = c?.displayCode || '';
                  const lbl = code === 'X' ? DOM.getDutyShort(c.primaryDuty) : code;
                  const col = code === 'X' ? DOM.getDutyColor(c.primaryDuty, isDark) : null;
                  const stStyle = col ? `background:${col}28;border-color:${col};color:${col}` : (code ? `background:${cellColors(code).bg};color:${cellColors(code).fg}` : '');
                  return `<div class="cal-cell" data-mx-cell="${p.id}:${d}" style="${stStyle}">
                    <span class="cal-day-num">${d}</span>
                    <span class="cal-code">${DOM.esc(lbl || '-')}</span>
                    ${c?.entries?.length > 1 ? '<span class="mx-dot"></span>' : ''}
                  </div>`;
                }).join('');
                cal = `<div class="cal-grid">${I18N.DAYS_SHORT.map((dn) => `<div class="cal-hdr">${dn}</div>`).join('')}${blanks}${daysHtml}</div>`;
              }
              return `<div style="border-top:1px solid var(--border)">
                <div class="member-row" data-mob-p="${p.id}" style="cursor:pointer">
                  <div class="member-info"><div class="member-name">${DOM.esc(p.adSoyad)}</div><div class="member-sub">${DOM.esc(p.rutbe)}</div></div>
                  <span class="badge ${tot >= 18 ? 'badge-danger' : 'badge-ok'}">${tot} gün</span>
                  <span class="muted">${pOpen ? '▲' : '▼'}</span>
                </div>
                ${cal}
              </div>`;
            }).join('');
          }
        }
        return `<div class="acc-card">
          <div class="acc-hdr" data-mx-tm="${g.id}">
            <div class="row"><strong>${DOM.esc(g.name)}</strong><span class="pill">${g.mems.length}</span></div>
            <span class="muted">${open ? '▲' : '▼'}</span>
          </div>
          ${open ? `<div class="acc-body">${body}</div>` : ''}
        </div>`;
      }).join('') || '<div class="empty-state">Personel bulunamadı.</div>';
    }

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="mx-back">←</button>
          <div><h1 class="page-title">Aylık Matris</h1><div class="page-sub">${curYm} · ${filteredP.length}/${activeP.length} kişi</div></div>
        </div>
        <button class="btn btn-sm btn-ok" id="mx-xls">📊 Excel (.xls)</button>
      </div>

      <div class="card">
        <div class="row-between">
          <div class="chip-row">
            <span class="chip ${activeTab === 'grid' ? 'active' : ''}" id="mx-tab-grid">Matris</span>
            <span class="chip ${activeTab === 'x' ? 'active' : ''}" id="mx-tab-x">Çarpı (X) Takibi</span>
          </div>
          <div class="row">
            <button class="btn btn-sm btn-icon" id="mx-prev">‹</button>
            <input type="month" class="input" id="mx-ym" value="${curYm}" style="width:auto;min-height:32px;padding:4px 8px" />
            <button class="btn btn-sm btn-icon" id="mx-next">›</button>
          </div>
        </div>
        <input class="input mt-8" id="mx-search" placeholder="Personel veya rütbe ara..." value="${DOM.esc(search)}" />
      </div>

      <div class="mt-8">${contentHtml}</div>
    `;

    root.querySelector('#mx-back').onclick = () => app.back();
    root.querySelector('#mx-tab-grid').onclick = () => { activeTab = 'grid'; render(root, app); };
    root.querySelector('#mx-tab-x').onclick = () => { activeTab = 'x'; render(root, app); };
    root.querySelector('#mx-prev').onclick = () => { curYm = shiftYm(curYm, -1); render(root, app); };
    root.querySelector('#mx-next').onclick = () => { curYm = shiftYm(curYm, 1); render(root, app); };
    root.querySelector('#mx-ym').onchange = (e) => { curYm = e.target.value; render(root, app); };
    root.querySelector('#mx-search').oninput = (e) => { search = e.target.value; render(root, app); root.querySelector('#mx-search').focus(); };
    root.querySelector('#mx-xls').onclick = () => { exportMatrixExcel(mx, filteredP); app.toast('Matris Excel indirildi.', 'ok'); };

    root.querySelectorAll('[data-mx-tm]').forEach((el) => {
      el.onclick = () => {
        const id = Number(el.dataset.mxTm);
        if (expandedTeams.has(id)) expandedTeams.delete(id); else expandedTeams.add(id);
        render(root, app);
      };
    });
    root.querySelectorAll('[data-mob-p]').forEach((el) => {
      el.onclick = () => {
        const id = Number(el.dataset.mobP);
        if (expandedMobilePeople.has(id)) expandedMobilePeople.delete(id); else expandedMobilePeople.add(id);
        render(root, app);
      };
    });
    root.querySelectorAll('[data-mx-cell]').forEach((el) => {
      el.onclick = () => {
        const [pid, day] = el.dataset.mxCell.split(':').map(Number);
        const person = ST.getPersonMap().get(pid);
        const cell = mx.cells.get(pid)?.get(day) || null;
        openDaySheet(app, person, day, curYm, cell, () => render(root, app));
      };
    });
  }

  return { render };
})();
