// Nizam Standalone v2 — Interactive PersonnelXView (Team Accordions, Duty Ribbons, Personnel & Team Calendar Modals)
window.NizamViewMatrixX = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const MX = window.NizamMatrix;
  const I18N = window.NizamI18n;

  let expandedXTeams = new Set();

  function cellColors(code) {
    if (code === 'X') return { bg: 'var(--ok-bg)', fg: 'var(--ok)' };
    if (code === 'İZ' || code === 'İST') return { bg: 'var(--leave-bg)', fg: 'var(--leave)' };
    if (code === 'RAP' || code === 'SVK') return { bg: 'var(--danger-bg)', fg: 'var(--danger)' };
    if (code === 'B') return { bg: 'var(--warn-bg)', fg: 'var(--warn)' };
    return { bg: 'transparent', fg: 'var(--muted)' };
  }

  function openPersonnelCalendar(app, person, ym, onRefresh) {
    let curYm = DOM.safeYm(ym, DOM.todayIso().slice(0, 7));
    const drawModal = () => {
      const st = ST.get();
      const mx = MX.buildMonthlyMatrix(st, curYm);
      const ledger = MX.computePeriodDutyLedger(st, `${curYm}-01`, `${curYm}-${String(mx.totalDays).padStart(2, '0')}`);
      const stP = ledger.people.find((x) => x.person.id === person.id) || { xDays: 0, teamXDays: 0, indivXDays: 0, leaveDays: 0, maxConsec: 0, dutyCounts: new Map() };
      const isDark = ST.getTheme() === 'dark';
      const pMap = mx.cells.get(person.id) || new Map();
      const tot = mx.xTotals.get(person.id) || 0;
      const dutyEntries = [...stP.dutyCounts.entries()].sort((a, b) => b[1] - a[1]);
      const used = dutyEntries.reduce((s, [, v]) => s + v, 0) + stP.leaveDays;
      const empty = Math.max(0, Math.max(mx.totalDays, used, 1) - used);
      const ribbonSegs = dutyEntries.map(([dk, val]) => {
        const col = DOM.getDutyColor(dk, isDark);
        return `<div class="x-rib-seg" style="flex:${val};background:${col};color:${DOM.getContrastInk(col)}" title="${DOM.esc(dk)}: ${val}g">${DOM.esc(DOM.getDutyShort(dk))} ${val}</div>`;
      }).join('')
        + (stP.leaveDays > 0 ? `<div class="x-rib-seg" style="flex:${stP.leaveDays};background:var(--leave-bg);color:var(--leave)">İzn ${stP.leaveDays}</div>` : '')
        + (empty > 0 ? `<div style="flex:${empty}"></div>` : '');
      const firstDow = DOM.dowIndex(curYm, 1);
      const blanks = Array.from({ length: firstDow }, () => '<div></div>').join('');
      const daysHtml = Array.from({ length: mx.totalDays }, (_, i) => {
        const d = i + 1;
        const c = pMap.get(d);
        const code = c?.displayCode || '';
        const lbl = code === 'X' ? DOM.getDutyShort(c.primaryDuty) : code;
        const col = code === 'X' ? DOM.getDutyColor(c.primaryDuty, isDark) : null;
        const style = col ? `background:${col}28;border-color:${col};color:${col}` : (code ? `background:${cellColors(code).bg};color:${cellColors(code).fg}` : '');
        const tip = c ? c.entries.map((e) => `${e.activityName}: ${e.duty}`).join(' | ') : 'Kayıt eklemek için tıkla';
        return `<div class="cal-cell" data-pc-day="${d}" style="${style}" title="${DOM.esc(tip)}">
          <span class="cal-day-num">${d}</span>
          <span class="cal-code">${DOM.esc(lbl || '-')}</span>
          ${c?.entries?.length > 1 ? '<span class="mx-dot"></span>' : ''}
        </div>`;
      }).join('');

      app.openModal(`${person.rutbe} ${person.adSoyad} — ${curYm} (${tot} X)`, `
        <div class="row-between mb-8">
          <div class="row" style="gap:6px">
            <button type="button" class="btn btn-sm btn-icon" id="pcal-prev" title="Önceki Ay">‹</button>
            <strong style="min-width:74px;text-align:center">${DOM.esc(curYm)}</strong>
            <button type="button" class="btn btn-sm btn-icon" id="pcal-next" title="Sonraki Ay">›</button>
          </div>
          <span class="muted small">Tim ${stP.teamXDays} · Ferdi ${stP.indivXDays} · İzin/Rapor ${stP.leaveDays}g</span>
        </div>
        <div class="x-ribbon" style="margin:0 0 8px">${ribbonSegs}</div>
        <div class="muted small" style="margin-bottom:8px">Bir güne tıklayarak görev ekleyebilir, düzenleyebilir, kopyalayabilir veya silebilirsiniz.</div>
        <div class="cal-grid" style="padding:0">${I18N.DAYS_SHORT.map((dn) => `<div class="cal-hdr">${dn}</div>`).join('')}${blanks}${daysHtml}</div>
      `, (box) => {
        box.querySelector('#pcal-prev').onclick = () => { curYm = DOM.shiftYm(curYm, -1); drawModal(); };
        box.querySelector('#pcal-next').onclick = () => { curYm = DOM.shiftYm(curYm, 1); drawModal(); };
        box.querySelectorAll('[data-pc-day]').forEach((el) => {
          el.onclick = () => {
            const d = Number(el.dataset.pcDay);
            window.NizamViewMatrix.openDaySheet(app, person, d, curYm, pMap.get(d) || null, () => {
              onRefresh();
              drawModal();
            });
          };
        });
      }, true);
    };
    drawModal();
  }

  function openTeamCalendar(app, teamId, teamName, ym) {
    const validYm = DOM.safeYm(ym, DOM.todayIso().slice(0, 7));
    const st = ST.get();
    const mx = MX.buildMonthlyMatrix(st, validYm);
    const members = ST.getActivePersonnel().filter((p) => p.timId === teamId);
    const firstDow = DOM.dowIndex(validYm, 1);
    const blanks = Array.from({ length: firstDow }, () => '<div></div>').join('');

    const dayDetails = new Map();
    const daysHtml = Array.from({ length: mx.totalDays }, (_, i) => {
      const d = i + 1;
      const dutyCount = new Map();
      let onDuty = 0;
      for (const m of members) {
        const c = mx.cells.get(m.id)?.get(d);
        if (c && c.displayCode === 'X') {
          onDuty++;
          dutyCount.set(c.primaryDuty, (dutyCount.get(c.primaryDuty) || 0) + 1);
        }
      }
      dayDetails.set(d, { onDuty, dutyCount });
      const topDuty = [...dutyCount.entries()].sort((a, b) => b[1] - a[1])[0]?.[0] || '';
      const has = onDuty > 0;
      return `<div class="cal-cell" data-tc-day="${d}" style="${has ? 'background:var(--primary-soft);border-color:var(--primary)' : ''}">
        <span class="cal-day-num">${d}</span>
        <span class="cal-code" style="color:${has ? 'var(--primary)' : 'var(--muted)'}">${has ? onDuty + ' kişi' : '-'}</span>
        ${topDuty ? `<span style="font-size:9px;color:var(--muted)">${DOM.esc(DOM.getDutyShort(topDuty))}</span>` : ''}
      </div>`;
    }).join('');

    app.openModal(`${teamName} — Aylık Tim Takvimi (${validYm})`, `
      <div class="muted small" style="margin-bottom:8px">${members.length} personel · Gün detayını görmek için bir güne tıklayın.</div>
      <div class="cal-grid" style="padding:0">${I18N.DAYS_SHORT.map((dn) => `<div class="cal-hdr">${dn}</div>`).join('')}${blanks}${daysHtml}</div>
      <div id="tc-day-box" class="mt-12"></div>
    `, (box) => {
      box.querySelectorAll('[data-tc-day]').forEach((el) => {
        el.onclick = () => {
          const d = Number(el.dataset.tcDay);
          const info = dayDetails.get(d);
          const list = [...info.dutyCount.entries()].map(([k, v]) => `<span class="pill">${DOM.esc(k)}: ${v}</span>`).join(' ');
          box.querySelector('#tc-day-box').innerHTML = `<div class="card">
            <strong>${String(d).padStart(2, '0')}.${validYm.slice(5, 7)}.${validYm.slice(0, 4)} — ${info.onDuty}/${members.length} Görevli</strong>
            <div class="chip-row mt-8">${list || '<span class="muted small">Görev kaydı yok.</span>'}</div>
          </div>`;
        };
      });
    }, true);
  }

  function renderXTab({ curYm, filteredP, groups, q, kpiFilter }) {
    const st = ST.get();
    const days = MX.daysInMonth(curYm);
    const ledger = MX.computePeriodDutyLedger(st, `${curYm}-01`, `${curYm}-${String(days).padStart(2, '0')}`);
    const pStatMap = new Map(ledger.people.map((x) => [x.person.id, x]));
    const isDark = ST.getTheme() === 'dark';

    const maxScale = Math.max(days, ...ledger.people.map((p) => p.xDays + p.leaveDays));
    const legendDuties = ledger.dutyTotals.map((d) => d.duty);

    const legendHtml = legendDuties.length ? `<div class="card" style="padding:10px 12px;margin-bottom:10px">
      <div class="muted small" style="font-weight:700;margin-bottom:6px">🎨 Görev Renkleri (${legendDuties.length + 1})</div>
      <div class="chip-row">
        ${legendDuties.map((d) => {
          const col = DOM.getDutyColor(d, isDark);
          return `<span class="x-leg-pill" style="background:${col}22;border-color:${col}66;color:${col}">
            <span style="width:8px;height:8px;border-radius:50%;background:${col}"></span>${DOM.esc(d)}
          </span>`;
        }).join('')}
        <span class="x-leg-pill" style="background:var(--leave-bg);border-color:var(--border);color:var(--leave)">
          <span style="width:8px;height:8px;border-radius:50%;background:var(--muted)"></span>İzin / Rapor
        </span>
      </div>
    </div>` : '';

    const groupsHtml = groups.map((g) => {
      const open = Boolean(q) || kpiFilter !== 'all' || expandedXTeams.has(g.id);
      const cards = open ? g.mems.map((p, idx) => {
        const stP = pStatMap.get(p.id) || { xDays: 0, teamXDays: 0, indivXDays: 0, leaveDays: 0, maxConsec: 0, dutyCounts: new Map() };
        const near20 = stP.xDays >= DOM.RULES.NEAR_X_THRESHOLD;
        const dutyEntries = [...stP.dutyCounts.entries()].sort((a, b) => b[1] - a[1]);
        const used = dutyEntries.reduce((s, [, v]) => s + v, 0) + stP.leaveDays;
        const scale = Math.max(maxScale, used, 1);
        const empty = Math.max(0, scale - used);

        const metaParts = [p.rutbe];
        if (stP.xDays > 0) metaParts.push(`Tim ${stP.teamXDays} / Ferdi ${stP.indivXDays}`);
        if (stP.maxConsec >= 2) metaParts.push(`Ardışık ${stP.maxConsec}g`);
        if (stP.leaveDays > 0) metaParts.push(`İzin/Rapor ${stP.leaveDays}g`);

        const ribbonSegs = dutyEntries.map(([dk, val]) => {
          const col = DOM.getDutyColor(dk, isDark);
          return `<div class="x-rib-seg" style="flex:${val};background:${col};color:${DOM.getContrastInk(col)}" title="${DOM.esc(dk)}: ${val}g">${DOM.esc(DOM.getDutyShort(dk))} ${val}</div>`;
        }).join('')
          + (stP.leaveDays > 0 ? `<div class="x-rib-seg" style="flex:${stP.leaveDays};background:var(--leave-bg);color:var(--leave)" title="İzin/Rapor: ${stP.leaveDays}g">İzn ${stP.leaveDays}</div>` : '')
          + (empty > 0 ? `<div style="flex:${empty}"></div>` : '');

        const breakdown = dutyEntries.slice(0, 4).map(([dk, val]) => `${dk} ${val}g`).join(' · ');

        return `<div class="x-pcard ${near20 ? 'near20' : ''}" data-x-person="${p.id}">
          <div class="row-between" style="flex-wrap:nowrap">
            <div class="row" style="min-width:0;flex:1;flex-wrap:nowrap">
              <span class="pill" style="min-width:28px;justify-content:center">${idx + 1}</span>
              <div style="min-width:0;flex:1">
                <div style="font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${DOM.esc(p.adSoyad)}</div>
                <div class="muted small" style="white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${DOM.esc(metaParts.join(' · '))}</div>
              </div>
            </div>
            <div class="row" style="flex-shrink:0">
              <span class="badge ${stP.xDays >= DOM.RULES.MAX_X_LIMIT ? 'badge-danger' : near20 ? 'badge-warn' : 'badge-ok'}">${stP.xDays} X</span>
              <span class="muted small" title="Takvimi aç ve düzenle">📅</span>
            </div>
          </div>
          <div class="x-ribbon">${ribbonSegs}</div>
          ${breakdown ? `<div class="muted small mt-8" style="font-size:11px">${DOM.esc(breakdown)}</div>` : ''}
        </div>`;
      }).join('') : '';

      return `<div class="acc-card">
        <div class="acc-hdr" data-x-tm="${g.id}">
          <div class="row">
            <strong>${DOM.esc(g.name)}</strong>
            <span class="pill">${g.mems.length} kişi</span>
          </div>
          <div class="row">
            ${g.id !== 0 ? `<button class="btn btn-sm btn-soft" data-x-tcal="${g.id}" data-x-tname="${DOM.esc(g.name)}" title="Tim Aylık Görev Takvimi">📅 Takvim</button>` : ''}
            <span class="muted">${open ? '▲' : '▼'}</span>
          </div>
        </div>
        ${open ? `<div class="acc-body" style="padding:4px 0">${cards}</div>` : ''}
      </div>`;
    }).join('') || '<div class="empty-state">Filtreye uyan personel bulunamadı.</div>';

    const exportBar = `<div class="card" style="padding:10px 12px;margin-bottom:10px">
      <div class="row-between">
        <div>
          <strong>20-X Resmi Çarpı Çizelgesi (${DOM.esc(curYm)})</strong>
          <div class="muted small">${filteredP.length} personel · Tim / Ferdi X dağılımı ve aylık sınır takibi</div>
        </div>
        <div class="row">
          <button class="btn btn-sm btn-primary" id="x-print">🖨️ 20-X Yazdır / PDF</button>
          <button class="btn btn-sm btn-ok" id="x-xls">📊 20-X Excel (.xls)</button>
        </div>
      </div>
    </div>`;

    return `${exportBar}${legendHtml}${groupsHtml}`;
  }

  function bindXTab({ root, app, curYm, groups, onRefresh }) {
    root.querySelector('#x-xls')?.addEventListener('click', () => {
      window.NizamMatrixXExport.export20XExcel(curYm, groups);
      app.toast('20-X Excel indirildi.', 'ok');
    });
    root.querySelector('#x-print')?.addEventListener('click', () => window.NizamMatrixXExport.print20XSchedule(curYm, groups));
    root.querySelectorAll('[data-x-tm]').forEach((el) => {
      el.onclick = (e) => {
        if (e.target.closest('button')) return;
        const id = Number(el.dataset.xTm);
        if (expandedXTeams.has(id)) expandedXTeams.delete(id); else expandedXTeams.add(id);
        onRefresh();
      };
    });
    root.querySelectorAll('[data-x-tcal]').forEach((btn) => {
      btn.onclick = (e) => {
        e.stopPropagation();
        openTeamCalendar(app, Number(btn.dataset.xTcal), btn.dataset.xTname, curYm);
      };
    });
    root.querySelectorAll('[data-x-person]').forEach((card) => {
      card.onclick = () => {
        const p = ST.getPersonMap().get(Number(card.dataset.xPerson));
        if (p) openPersonnelCalendar(app, p, curYm, onRefresh);
      };
    });
  }

  function toggleAll(groups) {
    const allOpen = groups.length > 0 && groups.every((g) => expandedXTeams.has(g.id));
    if (allOpen) expandedXTeams.clear(); else groups.forEach((g) => expandedXTeams.add(g.id));
  }
  function isAllOpen(groups) {
    return groups.length > 0 && groups.every((g) => expandedXTeams.has(g.id));
  }

  return { renderXTab, bindXTab, toggleAll, isAllOpen, openPersonnelCalendar, cellColors };
})();
