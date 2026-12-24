// Nizam Standalone v2 — Monthly Batch & Daily Range Batch Print/Excel Views (Zero Blank Pages, Managed Print_Area)
(() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const MX = window.NizamMatrix;
  const ROS = window.NizamRoster;
  const I18N = window.NizamI18n;

  function renderMonthlyBatch(root, app, params = {}) {
    let ym = params.ym || DOM.todayIso().slice(0, 7);
    let applyX = true;
    let includeSig = true;
    let timeRange = '';
    const prefs = ROS.getPrintPrefs();
    let style = prefs.style;
    let excludeSummary = !prefs.includeSummaryInPrint;
    let fitSingle = prefs.fitSinglePage;
    const deselectedDays = new Set();

    const draw = () => {
      const st = ST.get();
      const totalDays = MX.daysInMonth(ym);
      const signers = ST.getSigners();
      const plans = [];
      for (let d = 1; d <= totalDays; d++) {
        const dIso = `${ym}-${String(d).padStart(2, '0')}`;
        const prevIso = DOM.addDays(dIso, -1);
        const curActs = st.tables.activities.filter((a) => a.tarih === dIso);
        const prevActs = st.tables.activities.filter((a) => a.tarih === prevIso && !DOM.normKey(a.faaliyetAdi).includes('KULE') && (DOM.normKey(a.faaliyetAdi).includes('NOBET') || DOM.normKey(a.faaliyetAdi).includes('HAZIR') || DOM.normKey(a.faaliyetAdi).includes('GULUSKUR')));
        const ids = [...curActs.map((a) => a.id), ...prevActs.map((a) => a.id)];
        if (!ids.length) continue;
        let rows = ROS.buildRosterRows(st, ids, { combinedUnit: true, rankOrdered: true });
        let excl = 0;
        if (applyX) {
          const r = MX.applyRosterMatrixXRule(st, dIso, rows, true);
          rows = r.included; excl = r.excluded.length;
        }
        plans.push({ day: d, dIso, rows, excl, cards: ids.length });
      }
      const chosen = plans.filter((p) => !deselectedDays.has(p.day));

      root.innerHTML = `
        <div class="page-hdr">
          <div class="page-hdr-left">
            <button class="btn btn-icon" id="mb-back">←</button>
            <div><h1 class="page-title">Ay Sonu Toplu Çıktı</h1><div class="page-sub">${ym} · ${chosen.length}/${plans.length} gün seçili</div></div>
          </div>
          <div class="row">
            <button class="btn btn-sm" id="mb-all">Tümünü Seç</button>
            <button class="btn btn-sm" id="mb-none">Temizle</button>
          </div>
        </div>
        <div class="card">
          <div class="grid-3">
            <div class="field"><label>Ay</label><input type="month" class="input" id="mb-ym" value="${ym}" /></div>
            <div class="field"><label>A4 Yazdırma Stili</label>
              <select class="select" id="mb-style">
                <option value="verticalBlock" ${style === 'verticalBlock' ? 'selected' : ''}>Stil 1: Dikey Blok</option>
                <option value="smartPageChunk" ${style === 'smartPageChunk' ? 'selected' : ''}>Stil 2: Akıllı Sayfa Kırılımı</option>
                <option value="headerBand" ${style === 'headerBand' ? 'selected' : ''}>Stil 3: Askeri Şerit Başlık</option>
              </select>
            </div>
            <div class="field"><label>Saat Aralığı (Opsiyonel)</label><input class="input" id="mb-time" value="${DOM.esc(timeRange)}" placeholder="06.00-08.00" /></div>
          </div>
          <div class="row mt-8" style="gap:14px">
            <label class="row small" style="cursor:pointer"><input type="checkbox" id="mb-x" ${applyX ? 'checked' : ''} /> 20-X Sınırı</label>
            <label class="row small" style="cursor:pointer"><input type="checkbox" id="mb-sig" ${includeSig ? 'checked' : ''} /> İmza Bloğu</label>
            <label class="row small" style="cursor:pointer"><input type="checkbox" id="mb-nosum" ${excludeSummary ? 'checked' : ''} /> Bilgi/İcmal Yazdırma Dışı</label>
            <label class="row small" style="cursor:pointer"><input type="checkbox" id="mb-fit1" ${fitSingle ? 'checked' : ''} /> Tek Sayfaya Sığdır</label>
          </div>
          <div class="row mt-12">
            <button class="btn btn-ok" id="mb-xls" ${!chosen.length ? 'disabled' : ''}>📊 Çok-Sekmeli Excel (${chosen.length})</button>
            <button class="btn btn-primary" id="mb-print" ${!chosen.length ? 'disabled' : ''}>🖨️ Seçili Günleri Yazdır (${chosen.length})</button>
          </div>
        </div>
        <div class="card mt-8">
          ${plans.map((p) => {
            const on = !deselectedDays.has(p.day);
            return `<div class="member-row" data-mb-day="${p.day}" style="cursor:pointer">
              <input type="checkbox" ${on ? 'checked' : ''} style="width:17px;height:17px" />
              <div class="member-no">${String(p.day).padStart(2, '0')}</div>
              <div class="member-info"><strong>${DOM.fmtDateTr(p.dIso)}</strong> · ${p.cards} kart</div>
              <span class="badge badge-ok">${p.rows.length} kişi</span>
              ${p.excl ? `<span class="badge badge-danger">${p.excl} hariç</span>` : ''}
            </div>`;
          }).join('') || '<div class="empty-state">Bu ayda kayıtlı faaliyet yok.</div>'}
        </div>
      `;
      root.querySelector('#mb-back').onclick = () => app.back();
      root.querySelector('#mb-ym').onchange = (e) => {
        if (!/^\d{4}-\d{2}$/.test(e.target.value)) { e.target.value = ym; return; }
        ym = e.target.value; deselectedDays.clear(); draw();
      };
      root.querySelector('#mb-style').onchange = (e) => { style = e.target.value; ROS.savePrintPrefs({ style }); };
      root.querySelector('#mb-time').oninput = (e) => { timeRange = e.target.value; };
      root.querySelector('#mb-x').onchange = (e) => { applyX = e.target.checked; draw(); };
      root.querySelector('#mb-sig').onchange = (e) => { includeSig = e.target.checked; };
      root.querySelector('#mb-nosum').onchange = (e) => { excludeSummary = e.target.checked; ROS.savePrintPrefs({ includeSummaryInPrint: !excludeSummary }); };
      root.querySelector('#mb-fit1').onchange = (e) => { fitSingle = e.target.checked; ROS.savePrintPrefs({ fitSinglePage: fitSingle }); };
      root.querySelector('#mb-all').onclick = () => { deselectedDays.clear(); draw(); };
      root.querySelector('#mb-none').onclick = () => { plans.forEach((p) => deselectedDays.add(p.day)); draw(); };
      root.querySelectorAll('[data-mb-day]').forEach((el) => {
        el.onclick = () => {
          const d = Number(el.dataset.mbDay);
          if (deselectedDays.has(d)) deselectedDays.delete(d); else deselectedDays.add(d);
          draw();
        };
      });
      root.querySelector('#mb-xls').onclick = () => {
        ROS.exportMultiSheetRosterExcel(chosen.map((p) => ({
          name: String(p.day).padStart(2, '0'),
          title: ROS.formatOfficialTitle(p.dIso, timeRange),
          rows: p.rows, signers, includeSignatures: includeSig, fitSinglePage: fitSingle,
        })), `${ym}_Birlesik_Listeler.xls`);
        app.toast(`${chosen.length} sekmeli Excel indirildi (Print_Area ayarlı).`, 'ok');
      };
      root.querySelector('#mb-print').onclick = () => {
        ROS.printBatchRosters(chosen.map((p) => ({
          title: ROS.formatOfficialTitle(p.dIso, timeRange),
          rows: p.rows, signers, style, includeSignatures: includeSig,
          includeSummaryInPrint: !excludeSummary, fitSinglePage: fitSingle, dateIso: p.dIso,
        })));
      };
    };
    draw();
  }

  function renderDailyBatch(root, app, params = {}) {
    let startDate = params.date || DOM.todayIso();
    let endDate = startDate;
    let timeRange = '';
    let includeSig = false; // Flutter DailyBatchRosterService default: unsigned vertical block
    const prefs = ROS.getPrintPrefs();
    let style = prefs.style;
    let excludeSummary = !prefs.includeSummaryInPrint;
    let fitSingle = prefs.fitSinglePage;
    const rawGroups = ST.getJsonPref('daily_output_groups_v1', null);
    const validGroups = Array.isArray(rawGroups)
      ? rawGroups.filter((g) => g && typeof g === 'object' && !Array.isArray(g) && typeof g.name === 'string' && Array.isArray(g.include))
      : [];
    const groups = validGroups.length ? validGroups : I18N.OFFICIAL.defaultDailyGroups;
    const disabledGroups = new Set();

    const getDates = (s, e) => {
      const a = s <= e ? s : e, b = s <= e ? e : s;
      const out = [];
      for (let cur = a, guard = 0; cur <= b && guard < 31; cur = DOM.addDays(cur, 1), guard++) out.push(cur);
      return out;
    };

    const draw = () => {
      const st = ST.get();
      const signers = ST.getSigners();
      const dates = getDates(startDate, endDate);
      const isSingleDay = dates.length === 1;

      const items = [];
      const groupSummary = groups.map((g, gi) => {
        let totalPeople = 0, activeDays = 0;
        dates.forEach((dIso) => {
          const acts = st.tables.activities.filter((a) => a.tarih === dIso);
          const gActs = acts.filter((a) => {
            const u = DOM.upperTr(a.faaliyetAdi);
            return g.include.some((k) => u.includes(k)) && !(g.exclude || []).some((k) => u.includes(k));
          });
          const rows = ROS.buildRosterRows(st, gActs.map((a) => a.id), { combinedUnit: false });
          if (rows.length) {
            totalPeople += rows.length;
            activeDays++;
            if (!disabledGroups.has(gi)) {
              const sheetName = isSingleDay ? g.name : `${dIso.slice(8, 10)}.${dIso.slice(5, 7)}_${g.name}`;
              items.push({ sheetName, groupName: g.name, dateIso: dIso, rows });
            }
          }
        });
        return { gi, group: g, totalPeople, activeDays };
      });

      root.innerHTML = `
        <div class="page-hdr">
          <div class="page-hdr-left">
            <button class="btn btn-icon" id="db-back">←</button>
            <div><h1 class="page-title">Günlük Toplu Çıktı</h1><div class="page-sub">${isSingleDay ? DOM.fmtDateTr(dates[0]) : `${DOM.fmtDateTr(dates[0])} – ${DOM.fmtDateTr(dates[dates.length - 1])}`} · ${items.length} liste hazır</div></div>
          </div>
        </div>
        <div class="card">
          <div class="grid-3">
            <div class="field"><label>Başlangıç Tarihi</label><input type="date" class="input" id="db-sdate" value="${startDate}" /></div>
            <div class="field"><label>Bitiş Tarihi</label><input type="date" class="input" id="db-edate" value="${endDate}" /></div>
            <div class="field"><label>A4 Yazdırma Stili</label>
              <select class="select" id="db-style">
                <option value="verticalBlock" ${style === 'verticalBlock' ? 'selected' : ''}>Stil 1: Dikey Blok</option>
                <option value="smartPageChunk" ${style === 'smartPageChunk' ? 'selected' : ''}>Stil 2: Akıllı Sayfa Kırılımı</option>
                <option value="headerBand" ${style === 'headerBand' ? 'selected' : ''}>Stil 3: Askeri Şerit Başlık</option>
              </select>
            </div>
          </div>
          <div class="row mt-8" style="gap:14px">
            <input class="input" id="db-time" value="${DOM.esc(timeRange)}" placeholder="Saat aralığı (opsiyonel)" style="max-width:210px" />
            <label class="row small" style="cursor:pointer"><input type="checkbox" id="db-sig" ${includeSig ? 'checked' : ''} /> İmza Bloğu</label>
            <label class="row small" style="cursor:pointer"><input type="checkbox" id="db-nosum" ${excludeSummary ? 'checked' : ''} /> Bilgi/İcmal Yazdırma Dışı</label>
            <label class="row small" style="cursor:pointer"><input type="checkbox" id="db-fit1" ${fitSingle ? 'checked' : ''} /> Tek Sayfaya Sığdır</label>
          </div>
        </div>
        <div class="mt-8">
          ${groupSummary.map((m) => {
            const on = !disabledGroups.has(m.gi);
            return `<div class="card" data-db-grp="${m.gi}" style="cursor:pointer;opacity:${on ? 1 : .55}">
              <div class="row-between">
                <div class="row">
                  <input type="checkbox" ${on ? 'checked' : ''} style="width:18px;height:18px" />
                  <div><strong>${DOM.esc(m.group.name)}</strong><div class="muted small">${m.activeDays ? `${m.activeDays} gün eşleşti` : 'Eşleşen kart yok'}</div></div>
                </div>
                <span class="pill">${m.totalPeople} kişi</span>
              </div>
            </div>`;
          }).join('')}
        </div>
        <div class="card mt-8 row">
          <button class="btn btn-ok" id="db-xls" ${!items.length ? 'disabled' : ''}>📊 Gruplu Tek Excel (${items.length} sekme)</button>
          <button class="btn btn-primary" id="db-print" ${!items.length ? 'disabled' : ''}>🖨️ Tek Seferde Yazdır (${items.length} liste)</button>
        </div>
      `;
      root.querySelector('#db-back').onclick = () => app.back();
      root.querySelector('#db-sdate').onchange = (e) => {
        if (!/^\d{4}-\d{2}-\d{2}$/.test(e.target.value)) { e.target.value = startDate; return; }
        startDate = e.target.value; if (endDate < startDate) endDate = startDate; draw();
      };
      root.querySelector('#db-edate').onchange = (e) => {
        if (!/^\d{4}-\d{2}-\d{2}$/.test(e.target.value)) { e.target.value = endDate; return; }
        endDate = e.target.value; draw();
      };
      root.querySelector('#db-style').onchange = (e) => { style = e.target.value; ROS.savePrintPrefs({ style }); };
      root.querySelector('#db-time').oninput = (e) => { timeRange = e.target.value; };
      root.querySelector('#db-sig').onchange = (e) => { includeSig = e.target.checked; };
      root.querySelector('#db-nosum').onchange = (e) => { excludeSummary = e.target.checked; ROS.savePrintPrefs({ includeSummaryInPrint: !excludeSummary }); };
      root.querySelector('#db-fit1').onchange = (e) => { fitSingle = e.target.checked; ROS.savePrintPrefs({ fitSinglePage: fitSingle }); };
      root.querySelectorAll('[data-db-grp]').forEach((el) => {
        el.onclick = () => {
          const gi = Number(el.dataset.dbGrp);
          if (disabledGroups.has(gi)) disabledGroups.delete(gi); else disabledGroups.add(gi);
          draw();
        };
      });
      root.querySelector('#db-xls').onclick = () => {
        ROS.exportMultiSheetRosterExcel(items.map((it) => ({
          name: it.sheetName, title: ROS.formatOfficialTitle(it.dateIso, timeRange),
          rows: it.rows, signers, includeSignatures: includeSig, fitSinglePage: fitSingle,
        })), `Gunluk_Toplu_${startDate}${isSingleDay ? '' : '_' + endDate}.xls`);
        app.toast(`${items.length} sekmeli Excel indirildi (Print_Area ayarlı).`, 'ok');
      };
      root.querySelector('#db-print').onclick = () => {
        ROS.printBatchRosters(items.map((it) => ({
          title: ROS.formatOfficialTitle(it.dateIso, timeRange),
          rows: it.rows, signers, style, includeSignatures: includeSig,
          includeSummaryInPrint: !excludeSummary, fitSinglePage: fitSingle, dateIso: it.dateIso,
        })));
      };
    };
    draw();
  }

  Object.assign(window.NizamViewOutput, { renderMonthlyBatch, renderDailyBatch });
})();
