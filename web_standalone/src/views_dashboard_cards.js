// Nizam Standalone v2 — Dashboard Summary & Bento Card Builders
window.NizamDashboardCards = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;

  function getDaySummary(state, dateIso) {
    const activeP = ST.getActivePersonnel();
    const activeIds = new Set(activeP.map((p) => p.id));
    const acts = state.tables.activities.filter((a) => a.tarih === dateIso);
    const actIds = new Set(acts.map((a) => a.id));
    const asgs = state.tables.assignments.filter((a) => actIds.has(a.faaliyetId) && a.durum !== 'reddedildi' && activeIds.has(a.personelId));

    const assignedSet = new Set();
    const leaveSet = new Set();
    for (const a of asgs) {
      if (DOM.isOperationalDuty(a.gorevVeyaIzin)) assignedSet.add(a.personelId);
      else leaveSet.add(a.personelId);
    }
    const prevIso = DOM.addDays(dateIso, -1);
    const prevActIds = new Set(state.tables.activities.filter((a) => a.tarih === prevIso).map((a) => a.id));
    for (const a of state.tables.assignments) {
      if (prevActIds.has(a.faaliyetId) && a.durum !== 'reddedildi' && activeIds.has(a.personelId) && DOM.isTwoDayDuty(a.gorevVeyaIzin)) {
        assignedSet.add(a.personelId);
      }
    }
    for (const r of (state.tables.reports || [])) {
      if (activeIds.has(r.personelId) && DOM.isValidIsoDate(r.raporBaslangic) && DOM.isValidIsoDate(r.raporBitis) && dateIso >= r.raporBaslangic && dateIso <= r.raporBitis) {
        leaveSet.add(r.personelId);
      }
    }
    for (const id of assignedSet) leaveSet.delete(id);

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

  function buildSummarySection({ selectedDayTab, today, tomorrow, todaySum, cur, missingTomorrow, pendingCount, isDark }) {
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
    const rawSegs = cur.cards
      .filter((c) => c.count > 0)
      .map((c) => ({ pct: Math.max(2, (c.count / denom) * 100), bg: DOM.getDutyColor(c.activity.faaliyetAdi, isDark), title: `${c.activity.faaliyetAdi}: ${c.count}` }));
    if (cur.leave > 0) {
      rawSegs.push({ pct: Math.max(2, (cur.leave / denom) * 100), bg: 'var(--muted)', title: `İzin/Rapor: ${cur.leave}` });
    }
    const sumPct = rawSegs.reduce((s, x) => s + x.pct, 0);
    const scale = sumPct > 100 ? (100 / sumPct) : 1;
    const segs = rawSegs.map((s) => `<div class="prop-seg" style="width:${Math.max(0, Math.min(100, s.pct * scale)).toFixed(2)}%;background:${s.bg}" title="${DOM.esc(s.title)}"></div>`);
    const assignPct = cur.total ? Math.round((cur.assigned / cur.total) * 100) : 0;

    return `<section class="card">
      <div class="row-between">
        <div class="seg-bar">
          <button class="seg-btn ${selectedDayTab === 'today' ? 'active' : ''}" id="seg-today">
            Bugün · ${Number(today.slice(8, 10))} ${todaySum.cards.length ? '✓' : ''}
          </button>
          <button class="seg-btn ${selectedDayTab === 'tomorrow' ? 'active' : ''}" id="seg-tom">
            Yarın · ${Number(tomorrow.slice(8, 10))} ${missingTomorrow.length ? `<span class="badge badge-warn">${missingTomorrow.length} Eksik</span>` : '✓'}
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
    </section>`;
  }

  function buildBentoPrimary({ cur, importCount }) {
    const quickTemplates = ['Heybet', 'Nöbet', 'Hazır Kıta', 'METİ'];
    return `<section class="bento-primary">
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
            <div class="chip-row"><span class="tag-static">Otomatik Eşleştir</span><span class="tag-static">Çoklu Tim</span></div>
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
            <div class="chip-row"><span class="tag-static">Heybet</span><span class="tag-static">Nöbet · H.K</span></div>
            <span class="dock-cta">Üret →</span>
          </div>
        </div>
      </div>
    </section>`;
  }

  function buildBentoModules({ st, activeP, monthLabel, filledDays, totalDays, matrixFillPct, near20Count, hasAnalyticsData, ledger, avgX, busiestTeam, todaySum, temDocs, temDrafts, temFinal, totalActs, activeAsgs }) {
    return `<section class="bento-modules">
      <div class="mod-card" id="mod-matrix">
        <div class="row-between"><span class="mod-ico">🗓️</span><span class="pill">%${matrixFillPct} Dolu</span></div>
        <div><div class="mod-title">Aylık Matris</div><div class="mod-sub">${DOM.esc(monthLabel)} · ${filledDays}/${totalDays} gün işlendi</div></div>
        <div class="mod-meter">
          <div class="mod-meter-track"><div class="mod-meter-bar" style="width:${matrixFillPct ? Math.max(4, matrixFillPct) : 0}%"></div></div>
          <div class="mod-meter-note">${near20Count > 0 ? `⚠ ${near20Count} personel 20-X sınırında` : '20-X aylık görev kotası normal'}</div>
        </div>
        <div class="chip-row"><button type="button" class="chip active" data-go-mx="grid">Matris</button><button type="button" class="chip" data-go-mx="x">20-X Takip</button></div>
      </div>
      <div class="mod-card" id="mod-analytics">
        <div class="row-between"><span class="mod-ico">📊</span><span class="pill">${hasAnalyticsData ? `${ledger.balanceScore}/100` : 'Veri Yok'}</span></div>
        <div><div class="mod-title">Tim Görev Analizi</div><div class="mod-sub">${hasAnalyticsData ? `Denge: ${DOM.esc(ledger.balanceLabel)} · Ort. ${avgX} X/kişi` : 'Henüz görev kaydı yok · %0'}</div></div>
        <div class="mod-meter">
          <div class="mod-meter-track"><div class="mod-meter-bar" style="width:${hasAnalyticsData ? Math.max(6, ledger.balanceScore) : 0}%"></div></div>
          <div class="mod-meter-note">${!hasAnalyticsData ? (activeP.length === 0 ? 'Analiz için önce personel kadrosu ekleyin' : 'Görev girildiğinde tim yük dengesi hesaplanır') : (busiestTeam ? `En yoğun: ${DOM.esc(busiestTeam.squad?.timAdi || '')} (${busiestTeam.avgX.toFixed(1)} X)` : `${st.tables.squads.length} tim yük karşılaştırması`)}</div>
        </div>
        <div class="chip-row"><button type="button" class="chip" id="chip-watch-roster">Nöbet Çizelgesi →</button></div>
      </div>
      <div class="mod-card" id="mod-temgundrap">
        <div class="row-between"><span class="mod-ico">📑</span><span class="pill">${temDrafts ? `Taslak ${temDrafts}` : `${temDocs.length} Belge`}</span></div>
        <div><div class="mod-title">TEMGÜNDRAP</div><div class="mod-sub">Günlük EK-A operasyon çizelgesi aktarımı</div></div>
        <div class="mod-stats">
          <div class="mod-stat"><span class="mod-stat-val">${todaySum.cards.length}</span><span class="mod-stat-lbl">Bugün</span></div>
          <div class="mod-stat"><span class="mod-stat-val">${temDrafts}</span><span class="mod-stat-lbl">Taslak</span></div>
          <div class="mod-stat"><span class="mod-stat-val">${temFinal}</span><span class="mod-stat-lbl">Arşiv</span></div>
        </div>
        <div class="chip-row"><span class="dock-cta">EK-A Hazırla →</span></div>
      </div>
      <div class="mod-card" id="mod-archive">
        <div class="row-between"><span class="mod-ico">🗂️</span><span class="pill">${totalActs} Kayıt</span></div>
        <div><div class="mod-title">Faaliyet Arşivi</div><div class="mod-sub">${activeAsgs} aktif atama · tarih ve görev filtresi</div></div>
        ${buildRecentActsHtml(st)}
        <div class="chip-row"><span class="dock-cta">Arşivi İncele →</span></div>
      </div>
    </section>`;
  }

  function buildDockRow({ st, activeP, cur }) {
    return `<section class="dock-row">
      <div class="dock-card" id="dock-personnel">
        <div class="row" style="gap:10px;min-width:0">
          <div class="quick-ico">👥</div>
          <div style="min-width:0"><div style="font-weight:800">Personel & Tim</div><div class="muted small">${activeP.length} Aktif Personel · ${st.tables.squads.length} Tim</div></div>
        </div>
        <div class="dock-pills">${buildTopSquadsHtml(st, activeP)}</div>
        <span class="dock-cta">Yönet ›</span>
      </div>
      <div class="dock-card" id="dock-output">
        <div class="row" style="gap:10px;min-width:0">
          <div class="quick-ico">🖨️</div>
          <div style="min-width:0"><div style="font-weight:800">Çıktı Merkezi</div><div class="muted small">${cur.cards.length} Kart Hazır · ${DOM.esc(DOM.fmtDateTr(cur.dateIso))}</div></div>
        </div>
        <div class="dock-pills">
          <button type="button" class="chip" data-out-fmt="pdf">A4 PDF</button>
          <button type="button" class="chip" data-out-fmt="xls">XLS</button>
          <button type="button" class="chip" data-out-fmt="png">PNG</button>
          <button type="button" class="chip" data-out-20x="1">20-X</button>
        </div>
        <span class="dock-cta">Aç ›</span>
      </div>
    </section>`;
  }

  return { getDaySummary, buildSummarySection, buildBentoPrimary, buildBentoModules, buildDockRow };
})();
