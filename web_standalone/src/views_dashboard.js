// Nizam Standalone v2 — Dashboard (Zengin Canlı Komuta Kokpiti)
window.NizamViewDashboard = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const MX = window.NizamMatrix;
  const I18N = window.NizamI18n;

  let selectedDayTab = null; // 'today' | 'tomorrow'

  function getDaySummary(state, dateIso) {
    const activeP = ST.getActivePersonnel();
    const acts = state.tables.activities.filter((a) => a.tarih === dateIso);
    const actIds = new Set(acts.map((a) => a.id));
    const asgs = state.tables.assignments.filter((a) => actIds.has(a.faaliyetId) && a.durum !== 'reddedildi');

    const assignedSet = new Set();
    const leaveSet = new Set();
    for (const a of asgs) {
      if (DOM.isOperationalDuty(a.gorevVeyaIzin)) assignedSet.add(a.personelId);
      else leaveSet.add(a.personelId);
    }
    const prevIso = DOM.addDays(dateIso, -1);
    const prevActIds = new Set(state.tables.activities.filter((a) => a.tarih === prevIso).map((a) => a.id));
    for (const a of state.tables.assignments) {
      if (prevActIds.has(a.faaliyetId) && a.durum !== 'reddedildi' && DOM.isTwoDayDuty(a.gorevVeyaIzin)) {
        assignedSet.add(a.personelId);
      }
    }
    for (const r of (state.tables.reports || [])) {
      if (dateIso >= r.raporBaslangic && dateIso <= r.raporBitis) leaveSet.add(r.personelId);
    }

    const unassigned = activeP.filter((p) => !assignedSet.has(p.id) && !leaveSet.has(p.id));
    const cards = acts.map((a) => ({
      activity: a,
      count: asgs.filter((x) => x.faaliyetId === a.id).length,
      pending: asgs.filter((x) => x.faaliyetId === a.id && x.durum === 'beklemede').length,
    }));

    return { dateIso, cards, total: activeP.length, assigned: assignedSet.size, leave: leaveSet.size, unassigned };
  }

  function buildRecentActsHtml(state) {
    const allActs = [...state.tables.activities]
      .sort((a, b) => (b.tarih || '').localeCompare(a.tarih || '') || (b.id - a.id))
      .slice(0, 2);
    if (!allActs.length) {
      return `<div class="mod-stats">
        <div class="mod-stat"><span class="mod-stat-val">0</span><span class="mod-stat-lbl">Toplam Kart</span></div>
        <div class="mod-stat"><span class="mod-stat-val">0</span><span class="mod-stat-lbl">Atama</span></div>
      </div>`;
    }
    const asgCounts = new Map();
    for (const a of state.tables.assignments) {
      if (a.durum !== 'reddedildi') asgCounts.set(a.faaliyetId, (asgCounts.get(a.faaliyetId) || 0) + 1);
    }
    return `<div class="mod-mini-list">${allActs.map((a) => `
      <div class="mod-mini-row" data-open-act="${a.id}" style="cursor:pointer" title="Kart detayını aç">
        <span class="mod-mini-name">${DOM.esc(a.faaliyetAdi)}</span>
        <span class="mod-mini-meta">${DOM.esc(DOM.fmtDateTr(a.tarih).slice(0, 5))} · ${asgCounts.get(a.id) || 0}K</span>
      </div>`).join('')}</div>`;
  }

  function buildTopSquadsHtml(state, activeP) {
    const counts = new Map();
    for (const p of activeP) {
      if (p.timId != null) counts.set(p.timId, (counts.get(p.timId) || 0) + 1);
    }
    const top = state.tables.squads
      .map((s) => ({ name: s.timAdi, count: counts.get(s.id) || 0 }))
      .filter((s) => s.count > 0)
      .sort((a, b) => b.count - a.count)
      .slice(0, 2);
    if (!top.length) {
      return `<button type="button" class="chip" data-dock-p="add">Kadro Ekle</button><button type="button" class="chip" data-dock-p="teams">Tim Yapısı</button>`;
    }
    return `${top.map((s) => `<button type="button" class="chip" data-dock-sq="${DOM.esc(s.name)}">${DOM.esc(s.name)}: ${s.count}</button>`).join('')}<button type="button" class="chip" data-dock-p="add">+ Kadro Ekle</button><button type="button" class="chip" data-dock-p="teams">Tim Yapısı</button>`;
  }

  function render(root, app) {
    const st = ST.get();
    const today = DOM.todayIso();
    const tomorrow = DOM.addDays(today, 1);
    const todaySum = getDaySummary(st, today);
    const tomSum = getDaySummary(st, tomorrow);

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

    const pendingCount = st.tables.assignments.filter((a) => a.durum === 'beklemede').length;
    const ym = today.slice(0, 7);
    const [yrNum, moNum] = ym.split('-').map(Number);
    const monthLabel = `${I18N.MONTHS_TR[(moNum || 1) - 1] || ''} ${yrNum || ''}`.trim();
    const totalDays = MX.daysInMonth(ym);
    const ledger = MX.computePeriodDutyLedger(st, `${ym}-01`, `${ym}-${String(totalDays).padStart(2, '0')}`);
    const activeP = ST.getActivePersonnel();
    const filledDays = ledger.dailyCounts.size;
    const matrixFillPct = Math.round((filledDays / Math.max(1, totalDays)) * 100);
    const near20Count = (ledger.people || []).filter((p) => p.xDays >= 18).length;
    const totalXInMonth = (ledger.people || []).reduce((s, p) => s + p.xDays, 0);
    const hasAnalyticsData = activeP.length > 0 && totalXInMonth > 0;
    const avgX = ledger.people?.length
      ? (totalXInMonth / ledger.people.length).toFixed(1)
      : '0.0';
    const busiestTeam = (ledger.teams || [])
      .filter((t) => t.totalX > 0)
      .sort((a, b) => b.avgX - a.avgX)[0] || null;
    const temDocs = ST.getTemgundrapDocs();
    const temDrafts = temDocs.filter((d) => d.isDraft !== false).length;
    const temFinal = temDocs.length - temDrafts;
    const importCount = (st.tables.bulkImportHistory || []).length;
    const totalActs = st.tables.activities.length;
    const activeAsgs = st.tables.assignments.filter((a) => a.durum !== 'reddedildi').length;

    const rightStatusPill = pendingCount > 0
      ? `<button class="btn btn-sm btn-danger" id="dash-pending">${pendingCount} Onay Bekliyor</button>`
      : `<button class="btn btn-sm btn-ok" id="dash-go-out">Çıktı Al →</button>`;

    let tilesHtml = cur.cards.map((c) => {
      const col = DOM.getDutyColor(c.activity.faaliyetAdi, isDark);
      return `<button class="duty-tile" data-open-act="${c.activity.id}" style="border-left:4px solid ${col}">
        <div class="duty-tile-count">${c.count}</div>
        <div class="duty-tile-name">${DOM.esc(c.activity.faaliyetAdi)}</div>
      </button>`;
    }).join('');

    if (selectedDayTab === 'tomorrow') {
      tilesHtml += missingTomorrow.map((name) => `<button class="duty-tile missing" data-missing-name="${DOM.esc(name)}">
        <div class="duty-tile-count" style="color:var(--primary)">+ Gir</div>
        <div class="duty-tile-name">${DOM.esc(name)}</div>
      </button>`).join('');
    }
    if (!tilesHtml) {
      tilesHtml = `<div class="muted small" style="padding:8px 2px">Bu tarih için henüz faaliyet kartı girilmedi.</div>`;
    }

    const denom = Math.max(1, cur.total);
    const segs = cur.cards.map((c) => {
      const pct = Math.max(2, Math.round((c.count / denom) * 100));
      return `<div class="prop-seg" style="width:${pct}%;background:${DOM.getDutyColor(c.activity.faaliyetAdi, isDark)}" title="${DOM.esc(c.activity.faaliyetAdi)}: ${c.count}"></div>`;
    });
    if (cur.leave > 0) segs.push(`<div class="prop-seg" style="width:${Math.round((cur.leave / denom) * 100)}%;background:var(--muted)" title="İzin/Rapor: ${cur.leave}"></div>`);

    const dToday = Number(today.slice(8, 10));
    const dTom = Number(tomorrow.slice(8, 10));
    const quickTemplates = ['Heybet', 'Nöbet', 'Hazır Kıta', 'METİ'];
    const assignPct = cur.total ? Math.round((cur.assigned / cur.total) * 100) : 0;

    root.innerHTML = `<div class="dash-shell">
      <section class="card">
        <div class="row-between">
          <div class="seg-bar">
            <button class="seg-btn ${selectedDayTab === 'today' ? 'active' : ''}" id="seg-today">
              Bugün · ${dToday} ${todaySum.cards.length ? '✓' : ''}
            </button>
            <button class="seg-btn ${selectedDayTab === 'tomorrow' ? 'active' : ''}" id="seg-tom">
              Yarın · ${dTom} ${missingTomorrow.length ? `<span class="badge badge-warn">${missingTomorrow.length} Eksik</span>` : '✓'}
            </button>
          </div>
          ${rightStatusPill}
        </div>

        <div class="duty-tiles">${tilesHtml}</div>

        <div class="prop-bar">${segs.join('')}</div>
        <div class="row-between small">
          <span class="muted">${cur.assigned} Görevde (%${assignPct}) · ${cur.leave} İzin/Rapor · ${cur.total} Mevcut</span>
          ${cur.total === 0
            ? `<button type="button" class="btn btn-sm btn-primary" id="dash-add-personnel">+ Personel Ekleyin →</button>`
            : cur.unassigned.length > 0
              ? `<button type="button" class="btn btn-sm btn-soft" id="dash-unassigned">${cur.unassigned.length} Atanmamış →</button>`
              : `<span class="badge badge-ok">Tümü Atandı ✓</span>`}
        </div>
      </section>

      <section class="bento-primary">
        <div class="hero-card" id="bento-activity-form">
          <div class="row-between">
            <div class="row" style="gap:10px">
              <span class="hero-ico">📅</span>
              <div>
                <div class="hero-title">Faaliyet Çizelgesi</div>
                <div class="hero-sub">Günlük görev gir · 3 adımlı sihirbaz · ${DOM.esc(DOM.fmtDateTr(cur.dateIso))}</div>
              </div>
            </div>
            <span class="pill">${cur.cards.length} Kart</span>
          </div>

          <div class="hero-kpis">
            <div class="hero-kpi"><span class="hero-kpi-val">${cur.assigned}</span><span class="hero-kpi-lbl">Görevli</span></div>
            <div class="hero-kpi"><span class="hero-kpi-val">${cur.leave}</span><span class="hero-kpi-lbl">İzin / Rapor</span></div>
            <div class="hero-kpi"><span class="hero-kpi-val">${cur.unassigned.length}</span><span class="hero-kpi-lbl">Atanmamış</span></div>
          </div>

          <div class="hero-chips">
            ${quickTemplates.map((tpl) => `<button type="button" class="hero-chip" data-quick-tpl="${DOM.esc(tpl)}">+ ${DOM.esc(tpl)}</button>`).join('')}
          </div>
        </div>

        <div class="quick-stack">
          <div class="quick-card" id="bento-bulk-text">
            <div class="row-between" style="width:100%">
              <div class="quick-ico">📋</div>
              <span class="pill">${importCount ? `${importCount} Aktarım` : 'Hızlı Giriş'}</span>
            </div>
            <div>
              <div class="mod-title">Metinden / WhatsApp</div>
              <div class="mod-sub">Listeyi yapıştır, rütbe & isim otomatik eşleşsin</div>
            </div>
            <div class="quick-foot">
              <div class="chip-row">
                <span class="tag-static">Otomatik Eşleştir</span>
                <span class="tag-static">Çoklu Tim</span>
              </div>
              <span class="dock-cta">Aç →</span>
            </div>
          </div>

          <div class="quick-card" id="bento-daily-batch">
            <div class="row-between" style="width:100%">
              <div class="quick-ico">📦</div>
              <span class="pill">${cur.cards.length} Kart Hazır</span>
            </div>
            <div>
              <div class="mod-title">Günlük Toplu Çıktı</div>
              <div class="mod-sub">Heybet & Nöbet gruplu tek tık Excel / A4 paket</div>
            </div>
            <div class="quick-foot">
              <div class="chip-row">
                <span class="tag-static">Heybet</span>
                <span class="tag-static">Nöbet · H.K</span>
              </div>
              <span class="dock-cta">Üret →</span>
            </div>
          </div>
        </div>
      </section>

      <section class="bento-modules">
        <div class="mod-card" id="mod-matrix">
          <div class="row-between">
            <span class="mod-ico">🗓️</span>
            <span class="pill">%${matrixFillPct} Dolu</span>
          </div>
          <div>
            <div class="mod-title">Aylık Matris</div>
            <div class="mod-sub">${DOM.esc(monthLabel)} · ${filledDays}/${totalDays} gün işlendi</div>
          </div>
          <div class="mod-meter">
            <div class="mod-meter-track"><div class="mod-meter-bar" style="width:${matrixFillPct ? Math.max(4, matrixFillPct) : 0}%"></div></div>
            <div class="mod-meter-note">${near20Count > 0 ? `⚠ ${near20Count} personel 20-X sınırında` : '20-X aylık görev kotası normal'}</div>
          </div>
          <div class="chip-row">
            <button type="button" class="chip active" data-go-mx="grid">Matris</button>
            <button type="button" class="chip" data-go-mx="x">20-X Takip</button>
          </div>
        </div>

        <div class="mod-card" id="mod-analytics">
          <div class="row-between">
            <span class="mod-ico">📊</span>
            <span class="pill">${hasAnalyticsData ? `${ledger.balanceScore}/100` : 'Veri Yok'}</span>
          </div>
          <div>
            <div class="mod-title">Tim Görev Analizi</div>
            <div class="mod-sub">${hasAnalyticsData ? `Denge: ${DOM.esc(ledger.balanceLabel)} · Ort. ${avgX} X/kişi` : 'Henüz görev kaydı yok · %0'}</div>
          </div>
          <div class="mod-meter">
            <div class="mod-meter-track"><div class="mod-meter-bar" style="width:${hasAnalyticsData ? Math.max(6, ledger.balanceScore) : 0}%"></div></div>
            <div class="mod-meter-note">${!hasAnalyticsData ? (activeP.length === 0 ? 'Analiz için önce personel kadrosu ekleyin' : 'Görev girildiğinde tim yük dengesi hesaplanır') : (busiestTeam ? `En yoğun: ${DOM.esc(busiestTeam.teamName)} (${busiestTeam.avgX.toFixed(1)} X)` : `${st.tables.squads.length} tim yük karşılaştırması`)}</div>
          </div>
          <div class="chip-row">
            <button type="button" class="chip" id="chip-watch-roster">Nöbet Çizelgesi →</button>
          </div>
        </div>

        <div class="mod-card" id="mod-temgundrap">
          <div class="row-between">
            <span class="mod-ico">📑</span>
            <span class="pill">${temDrafts ? `Taslak ${temDrafts}` : `${temDocs.length} Belge`}</span>
          </div>
          <div>
            <div class="mod-title">TEMGÜNDRAP</div>
            <div class="mod-sub">Günlük EK-A operasyon çizelgesi aktarımı</div>
          </div>
          <div class="mod-stats">
            <div class="mod-stat"><span class="mod-stat-val">${todaySum.cards.length}</span><span class="mod-stat-lbl">Bugün</span></div>
            <div class="mod-stat"><span class="mod-stat-val">${temDrafts}</span><span class="mod-stat-lbl">Taslak</span></div>
            <div class="mod-stat"><span class="mod-stat-val">${temFinal}</span><span class="mod-stat-lbl">Arşiv</span></div>
          </div>
          <div class="chip-row">
            <span class="dock-cta">EK-A Hazırla →</span>
          </div>
        </div>

        <div class="mod-card" id="mod-archive">
          <div class="row-between">
            <span class="mod-ico">🗂️</span>
            <span class="pill">${totalActs} Kayıt</span>
          </div>
          <div>
            <div class="mod-title">Faaliyet Arşivi</div>
            <div class="mod-sub">${activeAsgs} aktif atama · tarih ve görev filtresi</div>
          </div>
          ${buildRecentActsHtml(st)}
          <div class="chip-row">
            <span class="dock-cta">Arşivi İncele →</span>
          </div>
        </div>
      </section>

      <section class="dock-row">
        <div class="dock-card" id="dock-personnel">
          <div class="row" style="gap:10px;min-width:0">
            <div class="quick-ico">👥</div>
            <div style="min-width:0">
              <div style="font-weight:800">Personel & Tim</div>
              <div class="muted small">${activeP.length} Aktif Personel · ${st.tables.squads.length} Tim</div>
            </div>
          </div>
          <div class="dock-pills">${buildTopSquadsHtml(st, activeP)}</div>
          <span class="dock-cta">Yönet ›</span>
        </div>

        <div class="dock-card" id="dock-output">
          <div class="row" style="gap:10px;min-width:0">
            <div class="quick-ico">🖨️</div>
            <div style="min-width:0">
              <div style="font-weight:800">Çıktı Merkezi</div>
              <div class="muted small">${cur.cards.length} Kart Hazır · ${DOM.esc(DOM.fmtDateTr(cur.dateIso))}</div>
            </div>
          </div>
          <div class="dock-pills">
            <button type="button" class="chip" data-out-fmt="pdf">A4 PDF</button>
            <button type="button" class="chip" data-out-fmt="xls">XLS</button>
            <button type="button" class="chip" data-out-fmt="png">PNG</button>
            <button type="button" class="chip" data-out-20x="1">20-X</button>
          </div>
          <span class="dock-cta">Aç ›</span>
        </div>
      </section>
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
