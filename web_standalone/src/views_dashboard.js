// Nizam Standalone v2 — Dashboard (Zengin Canlı Komuta Kokpiti)
window.NizamViewDashboard = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const MX = window.NizamMatrix;
  const I18N = window.NizamI18n;
  const DC = window.NizamDashboardCards;

  let selectedDayTab = null; // 'today' | 'tomorrow'

  function render(root, app) {
    const st = ST.get();
    const today = DOM.todayIso();
    const tomorrow = DOM.addDays(today, 1);
    const todaySum = DC.getDaySummary(st, today);
    const tomSum = DC.getDaySummary(st, tomorrow);

    const expectedNames = todaySum.cards.length
      ? [...new Set(todaySum.cards.map((c) => c.activity.faaliyetAdi))]
      : ['Nöbet', 'Heybet', 'Hazır Kıta', 'METİ'];
    const tomNormSet = new Set(tomSum.cards.map((c) => DOM.normalizeTr(c.activity.faaliyetAdi)));
    const missingTomorrow = expectedNames.filter((n) => !tomNormSet.has(DOM.normalizeTr(n)));

    if (!selectedDayTab) {
      selectedDayTab = (todaySum.cards.length > 0 && missingTomorrow.length > 0) ? 'tomorrow' : 'today';
    }
    const cur = selectedDayTab === 'tomorrow' ? tomSum : todaySum;
    const isDark = ST.getTheme() === 'dark';

    const activeP = ST.getActivePersonnel();
    const activeIdSet = new Set(activeP.map((p) => p.id));
    const actIdSet = new Set(st.tables.activities.map((a) => a.id));
    const pendingCount = st.tables.assignments.filter((a) => a.durum === 'beklemede' && activeIdSet.has(a.personelId) && actIdSet.has(a.faaliyetId)).length;
    const ym = today.slice(0, 7);
    const [yrNum, moNum] = ym.split('-').map(Number);
    const monthLabel = `${I18N.MONTHS_TR[(moNum || 1) - 1] || ''} ${yrNum || ''}`.trim();
    const totalDays = MX.daysInMonth(ym);
    const ledger = MX.computePeriodDutyLedger(st, `${ym}-01`, `${ym}-${String(totalDays).padStart(2, '0')}`);
    const filledDays = ledger.dailyCounts.size;
    const matrixFillPct = Math.round((filledDays / Math.max(1, totalDays)) * 100);
    const near20Count = (ledger.people || []).filter((p) => p.xDays >= DOM.RULES.NEAR_X_THRESHOLD).length;
    const totalXInMonth = (ledger.people || []).reduce((s, p) => s + p.xDays, 0);
    const hasAnalyticsData = activeP.length > 0 && totalXInMonth > 0;
    const avgX = ledger.people?.length ? (totalXInMonth / ledger.people.length).toFixed(1) : '0.0';
    const busiestTeam = (ledger.teams || []).filter((t) => t.totalX > 0).sort((a, b) => b.avgX - a.avgX)[0] || null;
    const temDocs = ST.getTemgundrapDocs();
    const temDrafts = temDocs.filter((d) => d.isDraft !== false).length;
    const temFinal = temDocs.length - temDrafts;
    const importCount = (st.tables.bulkImportHistory || []).length;
    const totalActs = st.tables.activities.length;
    const activeAsgs = st.tables.assignments.filter((a) => a.durum !== 'reddedildi').length;

    root.innerHTML = `<div class="dash-shell">
      ${DC.buildSummarySection({ selectedDayTab, today, tomorrow, todaySum, cur, missingTomorrow, pendingCount, isDark })}
      ${DC.buildBentoPrimary({ cur, importCount })}
      ${DC.buildBentoModules({ st, activeP, monthLabel, filledDays, totalDays, matrixFillPct, near20Count, hasAnalyticsData, ledger, avgX, busiestTeam, todaySum, temDocs, temDrafts, temFinal, totalActs, activeAsgs })}
      ${DC.buildDockRow({ st, activeP, cur })}
    </div>`;

    bindDashboardEvents({ root, app, cur, today, tomorrow, todaySum });
  }

  function bindDashboardEvents({ root, app, cur, today, tomorrow, todaySum }) {
    const openNewPerson = () => window.NizamViewPersonnelModals.openPersonForm(app, null, () => render(root, app));
    root.querySelector('#seg-today').onclick = () => { selectedDayTab = 'today'; render(root, app); };
    root.querySelector('#seg-tom').onclick = () => { selectedDayTab = 'tomorrow'; render(root, app); };
    root.querySelector('#dash-pending')?.addEventListener('click', () => app.go('pending-approvals'));
    root.querySelector('#dash-go-out')?.addEventListener('click', () => app.go('roster-output', { date: cur.dateIso }));
    root.querySelector('#dash-add-personnel')?.addEventListener('click', openNewPerson);
    root.querySelector('#bento-activity-form').onclick = (e) => {
      const tpl = e.target.closest('[data-quick-tpl]')?.dataset.quickTpl;
      app.go('activity-form', tpl ? { date: cur.dateIso, template: tpl, _fresh: true } : { date: cur.dateIso, _fresh: true });
    };
    root.querySelector('#bento-bulk-text').onclick = () => window.NizamModals.openBulkImport(app, cur.dateIso);
    root.querySelector('#bento-daily-batch').onclick = () => app.go('daily-batch', { date: cur.dateIso });
    root.querySelector('#mod-matrix').onclick = (e) => {
      app.go('monthly-matrix', { tab: e.target.closest('[data-go-mx]')?.dataset.goMx === 'x' ? 'x' : 'grid' });
    };
    root.querySelector('#mod-analytics').onclick = (e) => {
      app.go(e.target.closest('#chip-watch-roster') ? 'watch-roster' : 'team-analytics');
    };
    root.querySelector('#mod-temgundrap').onclick = () => app.go('temgundrap');
    root.querySelector('#mod-archive').onclick = () => app.go('activity-archive', { date: cur.cards.length ? cur.dateIso : today });
    root.querySelector('#dock-personnel').onclick = () => app.go('personnel', { squadName: '' });
    root.querySelectorAll('[data-dock-p]').forEach((btn) => {
      btn.onclick = (e) => { e.stopPropagation(); if (btn.dataset.dockP === 'add') openNewPerson(); else app.go('personnel', { expandAll: true }); };
    });
    root.querySelectorAll('[data-dock-sq]').forEach((btn) => {
      btn.onclick = (e) => { e.stopPropagation(); app.go('personnel', { squadName: btn.dataset.dockSq }); };
    });
    root.querySelector('#dock-output').onclick = () => app.go('roster-output', { date: cur.dateIso });
    root.querySelectorAll('[data-out-20x]').forEach((btn) => {
      btn.onclick = (e) => { e.stopPropagation(); app.go('monthly-matrix', { tab: 'x' }); };
    });
    root.querySelectorAll('[data-out-fmt]').forEach((btn) => {
      btn.onclick = (e) => { e.stopPropagation(); app.go('roster-output', { date: cur.dateIso, format: btn.dataset.outFmt }); };
    });
    root.querySelectorAll('[data-open-act]').forEach((el) => {
      el.onclick = (e) => { e.stopPropagation(); app.go('activity-detail', { activityId: Number(el.dataset.openAct) }); };
    });
    root.querySelectorAll('[data-missing-name]').forEach((el) => {
      el.onclick = () => {
        const name = el.dataset.missingName;
        const todayMatch = todaySum.cards.find((c) => DOM.normalizeTr(c.activity.faaliyetAdi) === DOM.normalizeTr(name));
        app.openModal(`${name} — Yarın (${DOM.fmtDateTr(tomorrow)})`, `<div class="field">
          ${todayMatch ? `<button class="btn btn-primary btn-block" id="m-copy-tom">Bugünkü Karttan Yarına Kopyala (${todayMatch.count} kişi)</button>` : ''}
          <button class="btn btn-soft btn-block mt-8" id="m-new-tom">Yarın İçin Sıfırdan Oluştur</button>
        </div>`, (box) => {
          box.querySelector('#m-copy-tom')?.addEventListener('click', () => {
            const newId = ST.copyActivityToDate(todayMatch.activity.id, tomorrow);
            app.closeModal(); app.toast(`${name} yarına kopyalandı.`, 'ok'); app.go('activity-detail', { activityId: newId });
          });
          box.querySelector('#m-new-tom').onclick = () => { app.closeModal(); app.go('activity-form', { date: tomorrow, template: name, _fresh: true }); };
        });
      };
    });
    root.querySelector('#dash-unassigned')?.addEventListener('click', () => {
      const sqMap = ST.getSquadMap();
      const rows = cur.unassigned.map((p, i) => `<div class="member-row"><div class="member-no">${i + 1}.</div>
        <div class="member-info"><div class="member-name">${DOM.esc(p.adSoyad)}</div><div class="member-sub">${DOM.esc(p.rutbe)}</div></div>
        <span class="pill">${DOM.esc(sqMap.get(p.timId)?.timAdi || 'Tim Dışı')}</span></div>`).join('');
      app.openModal(`Atanmamış Personel (${cur.unassigned.length}) — ${DOM.fmtDateTr(cur.dateIso)}`,
        `<div style="max-height:55vh;overflow-y:auto;border:1px solid var(--border);border-radius:12px;">${rows}</div>
        <div class="mt-12"><button class="btn btn-primary btn-block" id="un-go-form">Bu Tarihe Görev Gir</button></div>`,
        (box) => { box.querySelector('#un-go-form').onclick = () => { app.closeModal(); app.go('activity-form', { date: cur.dateIso, _fresh: true }); }; });
    });
  }

  return { render };
})();
