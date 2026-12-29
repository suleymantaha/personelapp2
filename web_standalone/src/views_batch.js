// Nizam Standalone v2 — Monthly Batch & Daily Range Batch Print/Excel Views (Zero Blank Pages, Managed Print_Area)
(() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const MX = window.NizamMatrix;
  const ROS = window.NizamRoster;
  const I18N = window.NizamI18n;

  function renderMonthlyBatch(root, app, params = {}) {
    let ym = DOM.safeYm(params.ym, DOM.todayIso().slice(0, 7));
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
      const precomputedMx = applyX ? MX.buildMonthlyMatrix(st, ym) : null;
      const plans = [];
      for (let d = 1; d <= totalDays; d++) {
        const dIso = `${ym}-${String(d).padStart(2, '0')}`;
        const prevIso = DOM.addDays(dIso, -1);
        const curActs = st.tables.activities.filter((a) => a.tarih === dIso);
        const prevActs = st.tables.activities.filter((a) => a.tarih === prevIso);
        const curActIds = new Set(curActs.map((a) => a.id));
        const allIds = [...curActIds, ...prevActs.map((a) => a.id)];
        if (!allIds.length) continue;
        const usedActIds = new Set();
        let rows = ROS.buildRosterRows(st, allIds, {
          combinedUnit: true,
          rankOrdered: true,
          assignmentFilter: (a) => {
            const ok = curActIds.has(a.faaliyetId) || DOM.isTwoDayDuty(a.gorevVeyaIzin);
            if (ok) usedActIds.add(a.faaliyetId);
            return ok;
          },
        });
        if (!rows.length) continue;
        let excl = 0;
        if (applyX) {
          const r = MX.applyRosterMatrixXRule(st, dIso, rows, true, precomputedMx);
          rows = r.included; excl = r.excluded.length;
        }
        if (!rows.length) continue;
        plans.push({ day: d, dIso, rows, excl, cards: usedActIds.size || curActIds.size, metaIds: curActIds.size ? [...curActIds] : [...usedActIds] });
      }
      const chosen = plans.filter((p) => !deselectedDays.has(p.day));

      root.innerHTML = `
        <div class="page-hdr">
          <div class="page-hdr-left">
            <button class="btn btn-icon" id="mb-back">←</button>
            <div><h1 class="page-title">Ay Sonu Toplu Çıktı</h1><div class="page-sub">${DOM.esc(ym)} · ${chosen.length}/${plans.length} gün seçili</div></div>
          </div>
          <div class="row">
            <button class="btn btn-sm" id="mb-all">Tümünü Seç</button>
            <button class="btn btn-sm" id="mb-none">Temizle</button>
          </div>
        </div>
        <div class="card">
          <div class="grid-3">
            <div class="field"><label>Ay</label><input type="month" class="input" id="mb-ym" value="${DOM.esc(ym)}" /></div>
            <div class="field"><label>A4 Yazdırma Stili</label>
              <select class="select" id="mb-style">${window.NizamArchiveExport.printStyleOptionsHtml(style)}</select>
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
              <div class="member-info"><strong>${DOM.esc(DOM.fmtDateTr(p.dIso))}</strong> · ${p.cards} kart</div>
              <span class="badge badge-ok">${p.rows.length} kişi</span>
              ${p.excl ? `<span class="badge badge-danger">${p.excl} hariç</span>` : ''}
            </div>`;
          }).join('') || '<div class="empty-state">Bu ayda kayıtlı faaliyet yok.</div>'}
        </div>
      `;
      root.querySelector('#mb-back').onclick = () => app.back();
      root.querySelector('#mb-ym').onchange = (e) => {
        if (!DOM.isValidYm(e.target.value)) { e.target.value = ym; return; }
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
          title: ROS.formatOfficialTitle(p.dIso, timeRange, ROS.resolveTitleMeta(ST.get(), p.metaIds, { dateIso: p.dIso })),
          rows: p.rows, signers, includeSignatures: includeSig, fitSinglePage: fitSingle,
        })), `${ym}_Birlesik_Listeler.xls`);
        app.toast(`${chosen.length} sekmeli Excel indirildi (Print_Area ayarlı).`, 'ok');
      };
      root.querySelector('#mb-print').onclick = () => {
        ROS.printBatchRosters(chosen.map((p) => ({
          title: ROS.formatOfficialTitle(p.dIso, timeRange, ROS.resolveTitleMeta(ST.get(), p.metaIds, { dateIso: p.dIso })),
          rows: p.rows, signers, style, includeSignatures: includeSig,
          includeSummaryInPrint: !excludeSummary, fitSinglePage: fitSingle, dateIso: p.dIso,
        })));
      };
    };
    draw();
  }

  function renderDailyBatch(root, app, params = {}) {
    let startDate = DOM.safeIsoDate(params.date, DOM.todayIso());
    let endDate = startDate;
    let timeRange = '';
    let includeSig = false; // Flutter DailyBatchRosterService default: unsigned vertical block
    let includeTwoDayCarry = true;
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
      let cur = a;
      for (let guard = 0; cur <= b && guard < DOM.RULES.MAX_BATCH_DAYS; cur = DOM.addDays(cur, 1), guard++) out.push(cur);
      return { dates: out, truncated: cur <= b, clampedEnd: out[out.length - 1] || a };
    };

    const draw = () => {
      const st = ST.get();
      const signers = ST.getSigners();
      const rangeInfo = getDates(startDate, endDate);
      const dates = rangeInfo.dates;
      const isSingleDay = dates.length === 1;

      const items = [];
      const groupSummary = groups.map((g, gi) => {
        const incKeys = (g.include || []).map((k) => DOM.upperTr(k)).filter(Boolean);
        const excKeys = (g.exclude || []).map((k) => DOM.upperTr(k)).filter(Boolean);
        const matchesGroup = (act) => {
          const u = DOM.upperTr(act.faaliyetAdi);
          return incKeys.some((k) => u.includes(k)) && !excKeys.some((k) => u.includes(k));
        };
        let totalPeople = 0, activeDays = 0;
        dates.forEach((dIso) => {
          const curActs = st.tables.activities.filter((a) => a.tarih === dIso && matchesGroup(a));
          const curIds = new Set(curActs.map((a) => a.id));
          let allIds = [...curIds];
          if (includeTwoDayCarry) {
            const prevIso = DOM.addDays(dIso, -1);
            const prevActs = st.tables.activities.filter((a) => a.tarih === prevIso && matchesGroup(a));
            allIds = [...curIds, ...prevActs.map((a) => a.id)];
          }
          if (!allIds.length) return;
          const rows = ROS.buildRosterRows(st, allIds, {
            combinedUnit: false,
            assignmentFilter: includeTwoDayCarry
              ? (a) => curIds.has(a.faaliyetId) || DOM.isTwoDayDuty(a.gorevVeyaIzin)
              : null,
          });
          if (rows.length) {
            totalPeople += rows.length;
            activeDays++;
            if (!disabledGroups.has(gi)) {
              const sheetName = isSingleDay ? g.name : `${dIso.slice(8, 10)}.${dIso.slice(5, 7)}_${g.name}`;
              items.push({ sheetName, groupName: g.name, dateIso: dIso, rows, metaIds: [...curIds] });
            }
          }
        });
        return { gi, group: g, totalPeople, activeDays };
      });

      root.innerHTML = `
        <div class="page-hdr">
          <div class="page-hdr-left">
            <button class="btn btn-icon" id="db-back">←</button>
            <div><h1 class="page-title">Günlük Toplu Çıktı</h1><div class="page-sub">${DOM.esc(isSingleDay ? DOM.fmtDateTr(dates[0]) : `${DOM.fmtDateTr(dates[0])} – ${DOM.fmtDateTr(dates[dates.length - 1])}`)} · ${items.length} liste hazır</div></div>
          </div>
        </div>
        <div class="card">
          <div class="grid-3">
            <div class="field"><label>Başlangıç Tarihi</label><input type="date" class="input" id="db-sdate" value="${DOM.esc(startDate)}" required /></div>
            <div class="field"><label>Bitiş Tarihi</label><input type="date" class="input" id="db-edate" value="${DOM.esc(endDate)}" required /></div>
            <div class="field"><label>A4 Yazdırma Stili</label>
              <select class="select" id="db-style">${window.NizamArchiveExport.printStyleOptionsHtml(style)}</select>
            </div>
          </div>
          <div class="row mt-8" style="gap:14px">
            <input class="input" id="db-time" value="${DOM.esc(timeRange)}" placeholder="Saat aralığı (opsiyonel)" style="max-width:210px" />
            <label class="row small" style="cursor:pointer"><input type="checkbox" id="db-carry" ${includeTwoDayCarry ? 'checked' : ''} /> 2 Günlük Görev Devamı</label>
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
      const applyClampedRange = (changed) => {
        if (endDate < startDate) {
          if (changed === 'end') [startDate, endDate] = [endDate, startDate];
          else endDate = startDate;
        }
        const info = getDates(startDate, endDate);
        if (info.truncated) {
          endDate = info.clampedEnd;
          app.toast(`Tarih aralığı en fazla ${DOM.RULES.MAX_BATCH_DAYS} gün olabilir; bitiş tarihi ${DOM.RULES.MAX_BATCH_DAYS}. güne sınırlandı.`, 'warn');
        }
      };
      root.querySelector('#db-sdate').onchange = (e) => {
        if (!DOM.isValidIsoDate(e.target.value)) { e.target.value = startDate; return; }
        startDate = e.target.value;
        applyClampedRange('start');
        draw();
      };
      root.querySelector('#db-edate').onchange = (e) => {
        if (!DOM.isValidIsoDate(e.target.value)) { e.target.value = endDate; return; }
        endDate = e.target.value;
        applyClampedRange('end');
        draw();
      };
      root.querySelector('#db-style').onchange = (e) => { style = e.target.value; ROS.savePrintPrefs({ style }); };
      root.querySelector('#db-time').oninput = (e) => { timeRange = e.target.value; };
      root.querySelector('#db-carry').onchange = (e) => { includeTwoDayCarry = e.target.checked; draw(); };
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
          name: it.sheetName, title: ROS.formatOfficialTitle(it.dateIso, timeRange, ROS.resolveTitleMeta(ST.get(), it.metaIds, { dateIso: it.dateIso })),
          rows: it.rows, signers, includeSignatures: includeSig, fitSinglePage: fitSingle,
        })), `Gunluk_Toplu_${startDate}${isSingleDay ? '' : '_' + endDate}.xls`);
        app.toast(`${items.length} sekmeli Excel indirildi (Print_Area ayarlı).`, 'ok');
      };
      root.querySelector('#db-print').onclick = () => {
        ROS.printBatchRosters(items.map((it) => ({
          title: ROS.formatOfficialTitle(it.dateIso, timeRange, ROS.resolveTitleMeta(ST.get(), it.metaIds, { dateIso: it.dateIso })),
          rows: it.rows, signers, style, includeSignatures: includeSig,
          includeSummaryInPrint: !excludeSummary, fitSinglePage: fitSingle, dateIso: it.dateIso,
        })));
      };
    };
    draw();
  }

  Object.assign(window.NizamViewOutput, { renderMonthlyBatch, renderDailyBatch });
})();
