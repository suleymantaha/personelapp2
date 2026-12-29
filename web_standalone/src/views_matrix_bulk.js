// Nizam Standalone v2 — Monthly Matrix Bulk Cell Modal & Matrix Excel Exporter
window.NizamMatrixBulk = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const MX = window.NizamMatrix;
  const ROS = window.NizamRoster;
  const I18N = window.NizamI18n;

  const cellEsc = (v) => (typeof ROS.cellEsc === 'function' ? ROS.cellEsc(v) : ROS.xmlEsc(typeof DOM.excelSafeCell === 'function' ? DOM.excelSafeCell(v) : v));
  const runBatch = (fn) => (typeof ST.withBatch === 'function' ? ST.withBatch(fn) : (fn(), ST.save()));

  function exportMatrixExcel(mx, people) {
    const hdrCells = ['S.No', 'Rütbesi', 'Adı Soyadı', ...Array.from({ length: mx.totalDays }, (_, i) => String(i + 1)), 'Toplam X']
      .map((h) => `<Cell ss:StyleID="mxHdr"><Data ss:Type="String">${cellEsc(h)}</Data></Cell>`).join('');
    let rowsXml = `<Row ss:Height="22">${hdrCells}</Row>`;
    people.forEach((p, idx) => {
      const pMap = mx.cells.get(p.id) || new Map();
      const dayCells = Array.from({ length: mx.totalDays }, (_, i) => {
        const c = pMap.get(i + 1)?.displayCode || '-';
        const sid = c === 'X' ? 'mxX' : (c === 'İZ' || c === 'İST') ? 'mxL' : (c === 'RAP' || c === 'SVK') ? 'mxR' : c === 'B' ? 'mxB' : 'mxE';
        return `<Cell ss:StyleID="${sid}"><Data ss:Type="String">${cellEsc(c)}</Data></Cell>`;
      }).join('');
      rowsXml += `<Row ss:Height="18"><Cell ss:StyleID="mxE"><Data ss:Type="Number">${idx + 1}</Data></Cell><Cell ss:StyleID="mxTxt"><Data ss:Type="String">${cellEsc(p.rutbe)}</Data></Cell><Cell ss:StyleID="mxTxt"><Data ss:Type="String">${cellEsc(p.adSoyad)}</Data></Cell>${dayCells}<Cell ss:StyleID="mxX"><Data ss:Type="Number">${mx.xTotals.get(p.id) || 0}</Data></Cell></Row>`;
    });
    const pb = ROS.buildLandscapePrintBlock('Aylık Faaliyet Matrisi', people.length + 1, mx.totalDays + 4, 'R1:R1');
    const xml = `<?xml version="1.0" encoding="UTF-8"?><?mso-application progid="Excel.Sheet"?>
<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet" xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet" xmlns:x="urn:schemas-microsoft-com:office:excel"><Styles>
  <Style ss:ID="mxHdr"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1" ss:Color="#FFFFFF"/><Interior ss:Color="#4A5D36" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/></Style>
  <Style ss:ID="mxTxt"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="mxE"><Font ss:FontName="Calibri" ss:Size="10"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="mxX"><Font ss:FontName="Calibri" ss:Size="10" ss:Bold="1"/><Interior ss:Color="#C8E6C9" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="mxL"><Font ss:FontName="Calibri" ss:Size="10"/><Interior ss:Color="#E0E0E0" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="mxR"><Font ss:FontName="Calibri" ss:Size="10"/><Interior ss:Color="#FFCDD2" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
  <Style ss:ID="mxB"><Font ss:FontName="Calibri" ss:Size="10"/><Interior ss:Color="#FFF9C4" ss:Pattern="Solid"/><Alignment ss:Horizontal="Center" ss:Vertical="Center"/><Borders><Border ss:Position="Bottom" ss:LineStyle="Continuous" ss:Weight="1"/><Border ss:Position="Right" ss:LineStyle="Continuous" ss:Weight="1"/></Borders></Style>
</Styles><Worksheet ss:Name="Aylık Faaliyet Matrisi">${pb.names}<Table><Column ss:Width="34"/><Column ss:Width="88"/><Column ss:Width="150"/>${Array.from({ length: mx.totalDays }, () => '<Column ss:Width="26"/>').join('')}<Column ss:Width="54"/>${rowsXml}</Table>${pb.options}</Worksheet></Workbook>`;
    ROS.downloadBlob(xml, `Faaliyet_Matrisi_${mx.ym.replace('-', '_')}.xls`, 'application/vnd.ms-excel;charset=utf-8');
  }

  function openBulkModal(app, ym, groups, onRefresh) {
    const maxDay = MX.daysInMonth(ym);
    const sqChips = groups.map((g) => `<button type="button" class="chip" data-mbx-sq="${g.id}">${DOM.esc(g.name)} (${g.mems.length})</button>`).join('');
    const listHtml = groups.map((g) => `
      <div style="padding:6px 0;border-bottom:1px solid var(--border)">
        <div class="small" style="font-weight:800;color:var(--primary);margin-bottom:4px">${DOM.esc(g.name)}</div>
        <div class="grid-2" style="gap:4px">
          ${g.mems.map((p) => `<label class="row small" style="gap:6px;cursor:pointer;padding:2px 4px">
            <input type="checkbox" data-mbx-p="${p.id}" data-mbx-g="${g.id}" value="${p.id}" />
            <span>${DOM.esc(p.rutbe)} ${DOM.esc(p.adSoyad)}</span>
          </label>`).join('')}
        </div>
      </div>
    `).join('');

    app.openModal(`Toplu Matris İşlemi (${ym})`, `
      <div class="grid-2">
        <div class="field"><label>Başlangıç Günü (1-${maxDay})</label><input type="number" class="input" id="mbx-sday" min="1" max="${maxDay}" value="1" /></div>
        <div class="field"><label>Bitiş Günü (1-${maxDay})</label><input type="number" class="input" id="mbx-eday" min="1" max="${maxDay}" value="1" /></div>
      </div>
      <div class="grid-2">
        <div class="field"><label>Görev / İzin Kodu</label>
          <select class="select" id="mbx-duty">${I18N.DUTY_TYPES.map((d) => `<option value="${DOM.esc(d.key)}">${DOM.esc(d.key)}</option>`).join('')}</select>
        </div>
        <div class="field"><label>Açıklama (Opsiyonel)</label><input class="input" id="mbx-note" placeholder="Not..." /></div>
      </div>
      <div class="field">
        <div class="row-between mb-8">
          <label style="margin:0">Personel / Tim Seçimi</label>
          <div class="row">
            <button type="button" class="btn btn-sm" id="mbx-all">Tümünü Seç</button>
            <button type="button" class="btn btn-sm" id="mbx-none">Temizle</button>
          </div>
        </div>
        <div class="chip-row mb-8" style="max-height:74px;overflow-y:auto">${sqChips}</div>
        <div id="mbx-list" style="max-height:34vh;overflow-y:auto;border:1px solid var(--border);border-radius:var(--r-md);padding:6px 10px">${listHtml}</div>
      </div>
      <div id="mbx-warn" class="card mt-8" style="display:none;padding:10px;border-color:var(--warn)"></div>
      <div class="grid-2 mt-8">
        <button class="btn btn-primary" id="mbx-apply">Seçili Günlere Uygula</button>
        <button class="btn btn-danger" id="mbx-clear">Seçili Günleri Temizle</button>
      </div>
    `, (box) => {
      const warnBox = box.querySelector('#mbx-warn');
      const applyBtn = box.querySelector('#mbx-apply');
      let pendingApplyKey = null;
      const resetApplyWarn = () => {
        pendingApplyKey = null;
        if (warnBox) { warnBox.style.display = 'none'; warnBox.innerHTML = ''; }
        if (applyBtn) applyBtn.textContent = 'Seçili Günlere Uygula';
      };

      const getSelectedPids = () => [...box.querySelectorAll('[data-mbx-p]:checked')].map((el) => Number(el.value));
      const parseDayRange = () => {
        const rawS = Number(String(box.querySelector('#mbx-sday').value || '').trim());
        const rawE = Number(String(box.querySelector('#mbx-eday').value || '').trim());
        if (!Number.isInteger(rawS) || !Number.isInteger(rawE) || rawS < 1 || rawE < 1 || rawS > maxDay || rawE > maxDay) {
          app.toast(`Geçersiz gün aralığı: ${ym} ayı 1-${maxDay} gün arasıdır.`, 'warn');
          return null;
        }
        return rawS <= rawE ? [rawS, rawE] : [rawE, rawS];
      };

      ['#mbx-sday', '#mbx-eday', '#mbx-duty', '#mbx-note'].forEach((sel) => {
        box.querySelector(sel)?.addEventListener('input', resetApplyWarn);
        box.querySelector(sel)?.addEventListener('change', resetApplyWarn);
      });
      box.querySelectorAll('[data-mbx-p]').forEach((c) => c.addEventListener('change', resetApplyWarn));

      box.querySelector('#mbx-all').onclick = () => { box.querySelectorAll('[data-mbx-p]').forEach((c) => { c.checked = true; }); resetApplyWarn(); };
      box.querySelector('#mbx-none').onclick = () => { box.querySelectorAll('[data-mbx-p]').forEach((c) => { c.checked = false; }); resetApplyWarn(); };
      box.querySelectorAll('[data-mbx-sq]').forEach((btn) => {
        btn.onclick = () => {
          const gid = btn.dataset.mbxSq;
          const checks = [...box.querySelectorAll(`[data-mbx-p][data-mbx-g="${gid}"]`)];
          const allChecked = checks.length > 0 && checks.every((c) => c.checked);
          checks.forEach((c) => { c.checked = !allChecked; });
          resetApplyWarn();
        };
      });

      box.querySelector('#mbx-apply').onclick = () => {
        const pids = getSelectedPids();
        if (!pids.length) { app.toast('En az bir personel seçiniz.', 'warn'); return; }
        const range = parseDayRange();
        if (!range) return;
        const [from, to] = range;
        const duty = box.querySelector('#mbx-duty').value;
        const note = box.querySelector('#mbx-note').value.trim() || null;
        const isTwoDay = DOM.isTwoDayDuty(duty);
        const applyKey = `${from}-${to}|${duty}|${pids.join(',')}`;

        const stCur = ST.get();
        const pMap = ST.getPersonMap();
        const conflictNotes = [];
        for (let d = from; d <= to; d++) {
          const dateIso = `${ym}-${String(d).padStart(2, '0')}`;
          const ex = stCur.tables.activities.find((a) => a.tarih === dateIso && DOM.normalizeTr(a.faaliyetAdi) === DOM.normalizeTr(duty));
          const cMap = DOM.checkConflicts(stCur, dateIso, pids, duty, ex?.id ?? null);
          for (const [pid, reason] of cMap.entries()) {
            const pName = pMap.get(pid)?.adSoyad || `#${pid}`;
            conflictNotes.push(`${DOM.fmtDateTr(dateIso)} · ${pName}: ${reason}`);
          }
        }
        const consecutiveTwoDay = isTwoDay && to > from;

        if ((conflictNotes.length > 0 || consecutiveTwoDay) && pendingApplyKey !== applyKey) {
          pendingApplyKey = applyKey;
          const warnParts = [];
          if (consecutiveTwoDay) {
            warnParts.push(`<div><strong>2 Günlük Görev Uyarısı:</strong> "${DOM.esc(duty)}" otomatik olarak ertesi günü (d+1) de kapsar. Ardışık günlere (${from}–${to}) toplu uygulamak çakışan/mükerrer devam günleri üretir.</div>`);
          }
          if (conflictNotes.length > 0) {
            const sample = conflictNotes.slice(0, 5).map((s) => `<li>${DOM.esc(s)}</li>`).join('');
            const more = conflictNotes.length > 5 ? `<div class="muted small">... ve ${conflictNotes.length - 5} çakışma daha</div>` : '';
            warnParts.push(`<div class="${consecutiveTwoDay ? 'mt-8' : ''}"><strong>${conflictNotes.length} Çakışma Tespit Edildi:</strong><ul class="small" style="margin:4px 0 0 16px">${sample}</ul>${more}</div>`);
          }
          warnBox.innerHTML = `${warnParts.join('')}<div class="muted small mt-8">Devam etmek için aşağıdaki butona tekrar tıklayın.</div>`;
          warnBox.style.display = 'block';
          applyBtn.textContent = 'Uyarıya Rağmen Uygula';
          return;
        }

        runBatch(() => {
          for (let d = from; d <= to; d++) {
            const dateIso = `${ym}-${String(d).padStart(2, '0')}`;
            const ex = ST.get().tables.activities.find((a) => a.tarih === dateIso && DOM.normalizeTr(a.faaliyetAdi) === DOM.normalizeTr(duty));
            ST.createActivityWithAssignments({
              faaliyetAdi: duty,
              tarih: dateIso,
              mergeIntoId: ex?.id ?? null,
              items: pids.map((pid) => ({ personelId: pid, gorevVeyaIzin: duty, aciklama: note })),
            });
          }
        });
        app.closeModal();
        app.toast(`${pids.length} personel için ${to - from + 1} gün işlendi.`, 'ok');
        onRefresh();
      };

      box.querySelector('#mbx-clear').onclick = () => {
        const pids = getSelectedPids();
        if (!pids.length) { app.toast('En az bir personel seçiniz.', 'warn'); return; }
        const range = parseDayRange();
        if (!range) return;
        const pidSet = new Set(pids);
        const [from, to] = range;
        const startIso = `${ym}-${String(from).padStart(2, '0')}`;
        const endIso = `${ym}-${String(to).padStart(2, '0')}`;
        const targetDates = new Set();
        for (let d = from; d <= to; d++) targetDates.add(`${ym}-${String(d).padStart(2, '0')}`);

        runBatch(() => {
          const st = ST.get();
          const actMap = new Map(st.tables.activities.map((a) => [a.id, a]));
          const touchedActIds = new Set();
          st.tables.assignments = st.tables.assignments.filter((a) => {
            if (!pidSet.has(a.personelId)) return true;
            const act = actMap.get(a.faaliyetId);
            if (!act || !act.tarih) return true;
            const cov = DOM.coveredDates(act.tarih, a.gorevVeyaIzin);
            const hit = cov.some((d) => targetDates.has(d));
            if (hit) touchedActIds.add(a.faaliyetId);
            return !hit;
          });
          const remainingActIds = new Set(st.tables.assignments.map((a) => a.faaliyetId));
          st.tables.activities = st.tables.activities.filter((act) => !(touchedActIds.has(act.id) && !remainingActIds.has(act.id)));
          ST.trimOrSplitReports(pids, startIso, endIso);
        });
        app.closeModal();
        app.toast('Seçili günler temizlendi.', 'ok');
        onRefresh();
      };
    }, true);
  }

  return { exportMatrixExcel, openBulkModal };
})();
