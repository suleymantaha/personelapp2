// Nizam Standalone v2 — Command Monthly Matrix (Full-Month Compact, Duty Codes, KPI Filters, Sticky Header, Mobile Calendar)
window.NizamViewMatrix = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const MX = window.NizamMatrix;
  const I18N = window.NizamI18n;
  const exportMatrixExcel = (...args) => window.NizamMatrixBulk.exportMatrixExcel(...args);
  const openBulkModal = (...args) => window.NizamMatrixBulk.openBulkModal(...args);
  const openDaySheet = (...args) => window.NizamMatrixDay.openDaySheet(...args);
  const cellColors = (...args) => window.NizamViewMatrixX.cellColors(...args);

  let curYm = DOM.todayIso().slice(0, 7);
  let activeTab = 'grid'; // grid | x
  let search = '';
  let searchTimer = null;
  let kpiFilter = 'all'; // all | over20 | near18 | today
  let cellMode = 'x'; // x | duty
  let compactMode = true;
  let expandedTeams = new Set();
  let expandedMobilePeople = new Set();
  let latestMx = null;
  let latestFilteredP = [];
  let latestGroups = [];

  function computeMatrixViewData(mx, squads, activeP, todayDay) {
    const q = DOM.normalizeTr(search);
    const filteredP = activeP.filter((p) => {
      const x = mx.xTotals.get(p.id) || 0;
      if (kpiFilter === 'over20' && x < DOM.RULES.MAX_X_LIMIT) return false;
      if (kpiFilter === 'near18' && (x < DOM.RULES.NEAR_X_THRESHOLD || x >= DOM.RULES.MAX_X_LIMIT)) return false;
      if (kpiFilter === 'today' && !(todayDay > 0 && mx.cells.get(p.id)?.get(todayDay)?.displayCode === 'X')) return false;
      return !q || DOM.normalizeTr(`${p.adSoyad} ${p.rutbe}`).includes(q);
    });
    const groups = [];
    squads.forEach((sq) => {
      const mems = filteredP.filter((p) => p.timId === sq.id).sort(DOM.comparePersonnelWithinTeam);
      if (mems.length) groups.push({ id: sq.id, name: sq.timAdi, mems });
    });
    const noSq = filteredP.filter((p) => p.timId == null).sort(DOM.comparePersonnelWithinTeam);
    if (noSq.length) groups.push({ id: 0, name: 'Tim Dışı', mems: noSq });
    const avgX = activeP.length ? (activeP.reduce((s, p) => s + (mx.xTotals.get(p.id) || 0), 0) / activeP.length) : 0;
    const allOpen = activeTab === 'x'
      ? window.NizamViewMatrixX.isAllOpen(groups)
      : (groups.length > 0 && groups.every((g) => expandedTeams.has(g.id)));
    return { q, filteredP, groups, avgX, allOpen };
  }

  function buildGridGroupBody(g, mx, daysArr, dayMeta, isDark, isMobile) {
    if (!isMobile) {
      return `<div class="matrix-wrap"><table class="mx ${compactMode ? 'mx-compact' : ''}">
        <thead><tr>
          <th class="mx-sticky">Personel · 20-X İlerleme</th>
          ${dayMeta.map((m) => `<th class="mx-day ${m.wknd ? 'mx-wknd' : ''} ${m.isToday ? 'mx-today-hdr' : ''}">${m.d}<span class="mx-dow">${m.dow}</span></th>`).join('')}
        </tr></thead>
        <tbody>
          ${g.mems.map((p, idx) => {
            const pMap = mx.cells.get(p.id) || new Map();
            const tot = mx.xTotals.get(p.id) || 0;
            const pct = Math.min(100, Math.round((tot / DOM.RULES.MAX_X_LIMIT) * 100));
            const pCol = tot >= DOM.RULES.MAX_X_LIMIT ? 'var(--danger)' : (tot >= DOM.RULES.NEAR_X_THRESHOLD ? 'var(--warn)' : 'var(--ok)');
            return `<tr>
              <td class="mx-sticky">
                <div class="row-between" style="flex-wrap:nowrap;gap:6px">
                  <div style="min-width:0;flex:1">
                    <div style="font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${idx + 1}. ${DOM.esc(p.adSoyad)}</div>
                    <div class="muted" style="font-size:10.5px">${DOM.esc(p.rutbe)}</div>
                    <div class="mx-prog"><div style="width:${pct}%;background:${pCol}"></div></div>
                  </div>
                  <span class="badge ${tot >= DOM.RULES.MAX_X_LIMIT ? 'badge-danger' : tot >= DOM.RULES.NEAR_X_THRESHOLD ? 'badge-warn' : 'badge-ok'}">${tot}</span>
                </div>
              </td>
              ${dayMeta.map((m) => {
                const c = pMap.get(m.d);
                const code = c?.displayCode || '';
                let pill = '<span class="muted" style="opacity:.35">·</span>';
                let tip = `${String(m.d).padStart(2, '0')}.${curYm.slice(5, 7)} — Kayıt yok`;
                if (c) {
                  tip = c.entries.map((e) => `${e.activityName}: ${e.duty}${e.isContinuation ? ' (Devam)' : ''}`).join(' | ');
                  if (code === 'X' && cellMode === 'duty') {
                    const dc = DOM.getDutyColor(c.primaryDuty, isDark);
                    pill = `<span class="mx-pill" style="background:${dc}2e;color:${dc};border:1px solid ${dc}66">${DOM.esc(DOM.getDutyShort(c.primaryDuty))}</span>`;
                  } else {
                    const col = cellColors(code);
                    pill = `<span class="mx-pill" style="background:${col.bg};color:${col.fg}">${code}</span>`;
                  }
                }
                return `<td class="mx-day ${m.wknd ? 'mx-wknd' : ''} ${m.isToday ? 'mx-today-col' : ''}" data-mx-cell="${p.id}:${m.d}" title="${DOM.esc(tip)}">${pill}${c?.entries?.length > 1 ? '<span class="mx-dot"></span>' : ''}</td>`;
              }).join('')}
            </tr>`;
          }).join('')}
        </tbody>
      </table></div>`;
    }
    const firstDow = DOM.dowIndex(curYm, 1);
    return g.mems.map((p) => {
      const pOpen = expandedMobilePeople.has(p.id);
      const tot = mx.xTotals.get(p.id) || 0;
      const pMap = mx.cells.get(p.id) || new Map();
      let cal = '';
      if (pOpen) {
        const blanks = Array.from({ length: firstDow }, () => '<div></div>').join('');
        const daysHtml = daysArr.map((d) => {
          const c = pMap.get(d);
          const code = c?.displayCode || '';
          const lbl = code === 'X' ? DOM.getDutyShort(c.primaryDuty) : code;
          const col = code === 'X' ? DOM.getDutyColor(c.primaryDuty, isDark) : null;
          const stStyle = col ? `background:${col}28;border-color:${col};color:${col}` : (code ? `background:${cellColors(code).bg};color:${cellColors(code).fg}` : '');
          return `<div class="cal-cell" data-mx-cell="${p.id}:${d}" style="${stStyle}"><span class="cal-day-num">${d}</span><span class="cal-code">${DOM.esc(lbl || '-')}</span>${c?.entries?.length > 1 ? '<span class="mx-dot"></span>' : ''}</div>`;
        }).join('');
        cal = `<div class="cal-grid">${I18N.DAYS_SHORT.map((dn) => `<div class="cal-hdr">${dn}</div>`).join('')}${blanks}${daysHtml}</div>`;
      }
      return `<div style="border-top:1px solid var(--border)">
        <div class="member-row" data-mob-p="${p.id}" style="cursor:pointer">
          <div class="member-info"><div class="member-name">${DOM.esc(p.adSoyad)}</div><div class="member-sub">${DOM.esc(p.rutbe)}</div></div>
          <span class="badge ${tot >= DOM.RULES.MAX_X_LIMIT ? 'badge-danger' : tot >= DOM.RULES.NEAR_X_THRESHOLD ? 'badge-warn' : 'badge-ok'}">${tot} gün</span>
          <span class="muted">${pOpen ? '▲' : '▼'}</span>
        </div>${cal}
      </div>`;
    }).join('');
  }

  function buildMatrixContentHtml({ root, app, mx, filteredP, groups, q, todayDay, isDark, isMobile }) {
    if (activeTab === 'x') {
      return window.NizamViewMatrixX.renderXTab({
        root, app, curYm, filteredP, groups, q, kpiFilter, onRefresh: () => render(root, app),
      });
    }
    const daysArr = Array.from({ length: mx.totalDays }, (_, i) => i + 1);
    const dayMeta = daysArr.map((d) => {
      const dw = DOM.dowIndex(curYm, d);
      return { d, dow: I18N.DAYS_SHORT[dw].slice(0, 2), wknd: dw >= 5, isToday: d === todayDay };
    });
    return groups.map((g) => {
      const open = Boolean(q) || kpiFilter !== 'all' || expandedTeams.has(g.id);
      const gAvg = g.mems.length ? (g.mems.reduce((s, p) => s + (mx.xTotals.get(p.id) || 0), 0) / g.mems.length).toFixed(1) : '0.0';
      const gOver = g.mems.filter((p) => (mx.xTotals.get(p.id) || 0) >= DOM.RULES.MAX_X_LIMIT).length;
      const body = open ? buildGridGroupBody(g, mx, daysArr, dayMeta, isDark, isMobile) : '';
      return `<div class="acc-card">
        <div class="acc-hdr" data-mx-tm="${g.id}">
          <div class="row">
            <strong>${DOM.esc(g.name)}</strong>
            <span class="pill">${g.mems.length} kişi</span>
            <span class="muted small">Ort. ${gAvg} X</span>
            ${gOver ? `<span class="badge badge-danger">${gOver} kişi 20+</span>` : ''}
          </div>
          <span class="muted">${open ? '▲' : '▼'}</span>
        </div>
        ${open ? `<div class="acc-body">${body}</div>` : ''}
      </div>`;
    }).join('') || '<div class="empty-state">Filtreye uyan personel bulunamadı.</div>';
  }

  function bindMatrixContentEvents({ root, app, mx, groups }) {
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
    if (activeTab === 'x') {
      window.NizamViewMatrixX.bindXTab({ root, app, curYm, groups, onRefresh: () => render(root, app) });
    }
    root.querySelectorAll('[data-mx-cell]').forEach((el) => {
      el.onclick = () => {
        const [pid, day] = el.dataset.mxCell.split(':').map(Number);
        const person = ST.getPersonMap().get(pid);
        if (!person) return;
        const cell = mx.cells.get(pid)?.get(day) || null;
        openDaySheet(app, person, day, curYm, cell, () => render(root, app));
      };
    });
  }

  function render(root, app, params = {}) {
    if (searchTimer) { clearTimeout(searchTimer); searchTimer = null; }
    if (params.tab) activeTab = params.tab;
    if (params.ym) curYm = DOM.safeYm(params.ym, curYm);
    curYm = DOM.safeYm(curYm, DOM.todayIso().slice(0, 7));
    const st = ST.get();
    const mx = MX.buildMonthlyMatrix(st, curYm);
    const squads = DOM.orderDisplaySquads(st.tables.squads);
    const activeP = ST.getActivePersonnel();
    const today = DOM.todayIso();
    const todayDay = today.startsWith(curYm) ? Number(today.slice(8, 10)) : -1;
    const isDark = ST.getTheme() === 'dark';
    const isMobile = window.innerWidth <= 640;

    const over20Cnt = activeP.filter((p) => (mx.xTotals.get(p.id) || 0) >= DOM.RULES.MAX_X_LIMIT).length;
    const near18Cnt = activeP.filter((p) => { const x = mx.xTotals.get(p.id) || 0; return x >= DOM.RULES.NEAR_X_THRESHOLD && x < DOM.RULES.MAX_X_LIMIT; }).length;
    const todayDutyCnt = todayDay > 0 ? activeP.filter((p) => mx.cells.get(p.id)?.get(todayDay)?.displayCode === 'X').length : 0;

    const { q, filteredP, groups, avgX, allOpen } = computeMatrixViewData(mx, squads, activeP, todayDay);
    latestMx = mx;
    latestFilteredP = filteredP;
    latestGroups = groups;

    const contentHtml = buildMatrixContentHtml({ root, app, mx, filteredP, groups, q, todayDay, isDark, isMobile });

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="mx-back">←</button>
          <div><h1 class="page-title">Aylık Matris</h1><div class="page-sub" id="mx-sub">${DOM.esc(curYm)} · ${filteredP.length}/${activeP.length} kişi · Ort. ${avgX.toFixed(1)} X</div></div>
        </div>
        <div class="page-actions">
          <button class="btn btn-sm btn-soft" id="mx-bulk">⚡ Toplu İşlem</button>
          <button class="btn btn-sm" id="mx-toggle-all">${allOpen ? 'Tümünü Kapat' : 'Tümünü Aç'}</button>
          <button class="btn btn-sm btn-ok" id="mx-xls">📊 Excel (.xls)</button>
        </div>
      </div>

      <div class="mx-kpi-strip">
        <div class="mx-kpi ${kpiFilter === 'all' ? 'active' : ''}" data-kf="all"><span class="muted small">Toplam Kadro</span><strong>${activeP.length}</strong></div>
        <div class="mx-kpi ${kpiFilter === 'over20' ? 'active' : ''}" data-kf="over20"><span class="muted small">20+ X Sınırında</span><strong style="color:var(--danger)">${over20Cnt}</strong></div>
        <div class="mx-kpi ${kpiFilter === 'near18' ? 'active' : ''}" data-kf="near18"><span class="muted small">18–19 X Yakın</span><strong style="color:var(--warn)">${near18Cnt}</strong></div>
        <div class="mx-kpi ${kpiFilter === 'today' ? 'active' : ''}" data-kf="today"><span class="muted small">Bugün Görevli</span><strong style="color:var(--ok)">${todayDutyCnt}</strong></div>
      </div>

      <div class="card">
        <div class="row-between">
          <div class="chip-row">
            <span class="chip ${activeTab === 'grid' ? 'active' : ''}" id="mx-tab-grid">Matris</span>
            <span class="chip ${activeTab === 'x' ? 'active' : ''}" id="mx-tab-x">Çarpı (X) Takibi</span>
            ${!isMobile && activeTab === 'grid' ? `
              <span class="chip ${cellMode === 'x' ? 'active' : ''}" id="mx-mode-x">Klasik (X)</span>
              <span class="chip ${cellMode === 'duty' ? 'active' : ''}" id="mx-mode-duty">Görev Kodu</span>
              <span class="chip ${compactMode ? 'active' : ''}" id="mx-compact">Tam Ay Sığdır</span>
            ` : ''}
          </div>
          <div class="row">
            <button class="btn btn-sm btn-icon" id="mx-prev">‹</button>
            <input type="month" class="input" id="mx-ym" value="${DOM.esc(curYm)}" style="width:auto;min-height:32px;padding:4px 8px" />
            <button class="btn btn-sm btn-icon" id="mx-next">›</button>
          </div>
        </div>
        <div class="row-between mt-8">
          <input class="input" id="mx-search" placeholder="Personel veya rütbe ara..." value="${DOM.esc(search)}" style="flex:1;min-width:200px" />
          <div class="mx-legend">
            <span><i class="mx-leg-dot" style="background:var(--ok)"></i>X Görev</span>
            <span><i class="mx-leg-dot" style="background:var(--leave)"></i>İZ/İST</span>
            <span><i class="mx-leg-dot" style="background:var(--danger)"></i>RAP/SVK</span>
            <span><i class="mx-leg-dot" style="background:var(--warn)"></i>B Bekleyen</span>
          </div>
        </div>
      </div>

      <div class="mt-8" id="mx-content">${contentHtml}</div>
    `;

    root.querySelector('#mx-back').onclick = () => app.back();
    root.querySelector('#mx-tab-grid').onclick = () => { activeTab = 'grid'; render(root, app); };
    root.querySelector('#mx-tab-x').onclick = () => { activeTab = 'x'; render(root, app); };
    root.querySelector('#mx-mode-x')?.addEventListener('click', () => { cellMode = 'x'; render(root, app); });
    root.querySelector('#mx-mode-duty')?.addEventListener('click', () => { cellMode = 'duty'; render(root, app); });
    root.querySelector('#mx-compact')?.addEventListener('click', () => { compactMode = !compactMode; render(root, app); });
    root.querySelector('#mx-toggle-all')?.addEventListener('click', () => {
      if (activeTab === 'x') window.NizamViewMatrixX.toggleAll(latestGroups);
      else if (latestGroups.length > 0 && latestGroups.every((g) => expandedTeams.has(g.id))) expandedTeams.clear();
      else latestGroups.forEach((g) => expandedTeams.add(g.id));
      render(root, app);
    });
    root.querySelectorAll('[data-kf]').forEach((el) => { el.onclick = () => { kpiFilter = el.dataset.kf; render(root, app); }; });
    root.querySelector('#mx-prev').onclick = () => { curYm = DOM.shiftYm(curYm, -1); render(root, app); };
    root.querySelector('#mx-next').onclick = () => { curYm = DOM.shiftYm(curYm, 1); render(root, app); };
    root.querySelector('#mx-ym').onchange = (e) => {
      if (!DOM.isValidYm(e.target.value)) { e.target.value = curYm; return; }
      curYm = e.target.value;
      render(root, app);
    };
    root.querySelector('#mx-search').oninput = (e) => {
      search = e.target.value;
      if (searchTimer) clearTimeout(searchTimer);
      searchTimer = setTimeout(() => {
        searchTimer = null;
        const contentEl = root.querySelector('#mx-content');
        if (!contentEl) return;
        const curSt = ST.get();
        const curMx = (latestMx && latestMx.ym === curYm) ? latestMx : MX.buildMonthlyMatrix(curSt, curYm);
        const curSquads = DOM.orderDisplaySquads(curSt.tables.squads);
        const curActiveP = ST.getActivePersonnel();
        const curToday = DOM.todayIso();
        const curTodayDay = curToday.startsWith(curYm) ? Number(curToday.slice(8, 10)) : -1;
        const next = computeMatrixViewData(curMx, curSquads, curActiveP, curTodayDay);
        latestMx = curMx;
        latestFilteredP = next.filteredP;
        latestGroups = next.groups;
        contentEl.innerHTML = buildMatrixContentHtml({
          root, app, mx: curMx, filteredP: next.filteredP, groups: next.groups,
          q: next.q, todayDay: curTodayDay, isDark: ST.getTheme() === 'dark', isMobile: window.innerWidth <= 640,
        });
        bindMatrixContentEvents({ root, app, mx: curMx, groups: next.groups });
        const subEl = root.querySelector('#mx-sub');
        if (subEl) subEl.textContent = `${curYm} · ${next.filteredP.length}/${curActiveP.length} kişi · Ort. ${next.avgX.toFixed(1)} X`;
        const tglBtn = root.querySelector('#mx-toggle-all');
        if (tglBtn) tglBtn.textContent = next.allOpen ? 'Tümünü Kapat' : 'Tümünü Aç';
      }, 120);
    };
    root.querySelector('#mx-bulk').onclick = () => openBulkModal(app, curYm, latestGroups, () => render(root, app));
    root.querySelector('#mx-xls').onclick = () => {
      const orderedPeople = latestGroups.flatMap((g) => g.mems);
      exportMatrixExcel(latestMx, orderedPeople);
      app.toast('Matris Excel indirildi.', 'ok');
    };

    bindMatrixContentEvents({ root, app, mx, groups });
  }

  return { render, openDaySheet };
})();
