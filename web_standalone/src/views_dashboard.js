// Nizam Standalone v2 — Dashboard (Flutter Sekmesiz Bento Komuta Kokpiti 1:1)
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
    // Also count 2-day carryovers from previous day & reports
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

  function render(root, app) {
    const st = ST.get();
    const today = DOM.todayIso();
    const tomorrow = DOM.addDays(today, 1);
    const todaySum = getDaySummary(st, today);
    const tomSum = getDaySummary(st, tomorrow);

    // Expected cards for tomorrow: today's card names or defaults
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
    const totalDays = MX.daysInMonth(ym);
    const ledger = MX.computePeriodDutyLedger(st, `${ym}-01`, `${ym}-${String(totalDays).padStart(2, '0')}`);
    const activeP = ST.getActivePersonnel();
    const filledDays = ledger.dailyCounts.size;
    const matrixFillPct = Math.round((filledDays / Math.max(1, totalDays)) * 100);
    const temDocs = ST.getTemgundrapDocs();
    const temDrafts = temDocs.filter((d) => d.isDraft !== false).length;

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

    // Proportional bar
    const denom = Math.max(1, cur.total);
    const segs = cur.cards.map((c) => {
      const pct = Math.max(2, Math.round((c.count / denom) * 100));
      return `<div class="prop-seg" style="width:${pct}%;background:${DOM.getDutyColor(c.activity.faaliyetAdi, isDark)}" title="${DOM.esc(c.activity.faaliyetAdi)}: ${c.count}"></div>`;
    });
    if (cur.leave > 0) segs.push(`<div class="prop-seg" style="width:${Math.round((cur.leave / denom) * 100)}%;background:var(--muted)" title="İzin/Rapor: ${cur.leave}"></div>`);

    const dToday = Number(today.slice(8, 10));
    const dTom = Number(tomorrow.slice(8, 10));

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
          <span class="muted">${cur.leave} İzin/Rapor · ${cur.total} Mevcut</span>
          ${cur.unassigned.length > 0
            ? `<button class="btn btn-sm btn-soft" id="dash-unassigned">${cur.unassigned.length} Atanmamış →</button>`
            : `<span class="badge badge-ok">Tümü Atandı ✓</span>`}
        </div>
      </section>

      <section class="bento-primary">
        <div class="hero-card" id="bento-activity-form">
          <div class="row-between">
            <span style="font-size:22px">📅</span>
            <span class="pill">${todaySum.cards.length} Kart</span>
          </div>
          <div>
            <div class="hero-title">Faaliyet Çizelgesi</div>
            <div class="hero-sub">Günlük görev gir · 3 adımlı sihirbaz</div>
          </div>
        </div>
        <div class="quick-stack">
          <div class="quick-card" id="bento-bulk-text">
            <div class="quick-ico">📋</div>
            <div>
              <div style="font-weight:800">Metinden / WhatsApp</div>
              <div class="muted small">Listeyi yapıştır, otomatik eşleştir</div>
            </div>
          </div>
          <div class="quick-card" id="bento-daily-batch">
            <div class="quick-ico">📦</div>
            <div>
              <div style="font-weight:800">Günlük Toplu Çıktı</div>
              <div class="muted small">Heybet & Nöbet gruplu Excel / A4</div>
            </div>
          </div>
        </div>
      </section>

      <section class="bento-modules">
        <div class="mod-card" id="mod-matrix">
          <div class="row-between">
            <span style="font-size:20px">🗓️</span>
            <span class="pill">%${matrixFillPct}</span>
          </div>
          <div>
            <div class="mod-title">Aylık Matris</div>
            <div class="mod-sub">Excel / Dağıtım</div>
          </div>
          <div class="chip-row">
            <span class="chip active" data-go-mx="grid">Matris</span>
            <span class="chip" data-go-mx="x">20-X</span>
          </div>
        </div>

        <div class="mod-card" id="mod-analytics">
          <div class="row-between">
            <span style="font-size:20px">📊</span>
            <span class="pill">${ledger.balanceScore}/100</span>
          </div>
          <div>
            <div class="mod-title">Tim Görev Analizi</div>
            <div class="mod-sub">Denge: ${ledger.balanceLabel}</div>
          </div>
          <div class="chip-row">
            <span class="chip" id="chip-watch-roster">Nöbet Çizelgesi →</span>
          </div>
        </div>

        <div class="mod-card" id="mod-temgundrap">
          <div class="row-between">
            <span style="font-size:20px">📑</span>
            <span class="pill">${temDrafts ? 'Taslak ' + temDrafts : 'Arşiv ' + temDocs.length}</span>
          </div>
          <div>
            <div class="mod-title">TEMGÜNDRAP</div>
            <div class="mod-sub">Bugün ${todaySum.cards.length} faaliyet</div>
          </div>
        </div>

        <div class="mod-card" id="mod-archive">
          <div class="row-between">
            <span style="font-size:20px">🗂️</span>
            <span class="pill">${todaySum.cards.length} Kart</span>
          </div>
          <div>
            <div class="mod-title">Faaliyet Arşivi</div>
            <div class="mod-sub">Arama ve İnceleme</div>
          </div>
        </div>
      </section>

      <section class="dock-row">
        <div class="dock-card" id="dock-personnel">
          <div class="row">
            <div class="quick-ico">👥</div>
            <div>
              <div style="font-weight:800">Personel & Tim</div>
              <div class="muted small">${activeP.length} Kişi · ${st.tables.squads.length} Tim</div>
            </div>
          </div>
          <span class="muted">›</span>
        </div>
        <div class="dock-card" id="dock-output">
          <div class="row">
            <div class="quick-ico">🖨️</div>
            <div>
              <div style="font-weight:800">Çıktı Merkezi</div>
              <div class="muted small">A4 PDF · XLS · PNG · 20-X</div>
            </div>
          </div>
          <span class="muted">›</span>
        </div>
      </section>
    </div>`;

    root.querySelector('#seg-today').onclick = () => { selectedDayTab = 'today'; render(root, app); };
    root.querySelector('#seg-tom').onclick = () => { selectedDayTab = 'tomorrow'; render(root, app); };
    root.querySelector('#dash-pending')?.addEventListener('click', () => app.go('pending-approvals'));
    root.querySelector('#dash-go-out')?.addEventListener('click', () => app.go('roster-output', { date: cur.dateIso }));
    root.querySelector('#bento-activity-form').onclick = () => app.go('activity-form', { date: cur.dateIso });
    root.querySelector('#bento-bulk-text').onclick = () => window.NizamModals.openBulkImport(app, cur.dateIso);
    root.querySelector('#bento-daily-batch').onclick = () => app.go('daily-batch', { date: cur.dateIso });
    root.querySelector('#mod-matrix').onclick = (e) => {
      const ch = e.target.closest('[data-go-mx]');
      app.go('monthly-matrix', { tab: ch?.dataset.goMx === 'x' ? 'x' : 'grid' });
    };
    root.querySelector('#mod-analytics').onclick = (e) => {
      if (e.target.closest('#chip-watch-roster')) { app.go('watch-roster'); return; }
      app.go('team-analytics');
    };
    root.querySelector('#mod-temgundrap').onclick = () => app.go('temgundrap');
    root.querySelector('#mod-archive').onclick = () => app.go('activity-archive', { date: cur.cards.length ? cur.dateIso : today });
    root.querySelector('#dock-personnel').onclick = () => app.go('personnel');
    root.querySelector('#dock-output').onclick = () => app.go('roster-output', { date: cur.dateIso });

    root.querySelectorAll('[data-open-act]').forEach((el) => {
      el.onclick = () => app.go('activity-detail', { activityId: Number(el.dataset.openAct) });
    });

    root.querySelectorAll('[data-missing-name]').forEach((el) => {
      el.onclick = () => {
        const name = el.dataset.missingName;
        const todayMatch = todaySum.cards.find((c) => DOM.normalizeTr(c.activity.faaliyetAdi) === DOM.normalizeTr(name));
        app.openModal(`${name} — Yarın (${DOM.fmtDateTr(tomorrow)})`, `
          <div class="field">
            ${todayMatch ? `<button class="btn btn-primary btn-block" id="m-copy-tom">Bugünkü Karttan Yarına Kopyala (${todayMatch.count} kişi)</button>` : ''}
            <button class="btn btn-soft btn-block mt-8" id="m-new-tom">Yarın İçin Sıfırdan Oluştur</button>
          </div>
        `, (box) => {
          box.querySelector('#m-copy-tom')?.addEventListener('click', () => {
            const newId = ST.copyActivityToDate(todayMatch.activity.id, tomorrow);
            app.closeModal();
            app.toast(`${name} yarına kopyalandı.`, 'ok');
            app.go('activity-detail', { activityId: newId });
          });
          box.querySelector('#m-new-tom').onclick = () => {
            app.closeModal();
            app.go('activity-form', { date: tomorrow, template: name });
          };
        });
      };
    });

    root.querySelector('#dash-unassigned')?.addEventListener('click', () => {
      const sqMap = ST.getSquadMap();
      const rows = cur.unassigned.map((p, i) => `
        <div class="member-row">
          <div class="member-no">${i + 1}.</div>
          <div class="member-info">
            <div class="member-name">${DOM.esc(p.adSoyad)}</div>
            <div class="member-sub">${DOM.esc(p.rutbe)}</div>
          </div>
          <span class="pill">${DOM.esc(sqMap.get(p.timId)?.timAdi || 'Tim Dışı')}</span>
        </div>`).join('');
      app.openModal(`Atanmamış Personel (${cur.unassigned.length}) — ${DOM.fmtDateTr(cur.dateIso)}`, `
        <div style="max-height:55vh;overflow-y:auto;border:1px solid var(--border);border-radius:12px;">${rows}</div>
        <div class="mt-12">
          <button class="btn btn-primary btn-block" id="un-go-form">Bu Tarihe Görev Gir</button>
        </div>
      `, (box) => {
        box.querySelector('#un-go-form').onclick = () => {
          app.closeModal();
          app.go('activity-form', { date: cur.dateIso });
        };
      });
    });
  }

  return { render };
})();
