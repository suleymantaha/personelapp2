// Nizam Standalone v2 — Activity Archive (Summary Cards + Date Range & Turkish Search) + Activity Detail 1:1
window.NizamViewArchive = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const I18N = window.NizamI18n;
  const openExportSheet = (...args) => window.NizamArchiveExport.openExportSheet(...args);

  let curDate = DOM.todayIso();
  let rangeMode = false;
  let rangeStart = DOM.todayIso();
  let rangeEnd = DOM.todayIso();
  let searchQuery = '';
  let selectMode = false;
  let selectedActIds = new Set();
  let reorderMode = false;
  let openDetailSquads = new Set();

  function getOrderedDayActivities(state, dateIso) {
    const acts = state.tables.activities.filter((a) => a.tarih === dateIso).sort((a, b) => b.id - a.id);
    const saved = ST.getCardOrder(dateIso);
    if (!saved.length) return acts;
    const pos = new Map(saved.map((id, i) => [id, i]));
    return acts.sort((a, b) => (pos.get(a.id) ?? 9999) - (pos.get(b.id) ?? 9999));
  }

  function getRangeBounds() {
    return rangeStart <= rangeEnd ? [rangeStart, rangeEnd] : [rangeEnd, rangeStart];
  }

  function getFilteredActivities(st) {
    let acts;
    if (rangeMode) {
      const [from, to] = getRangeBounds();
      acts = st.tables.activities
        .filter((a) => a.tarih >= from && a.tarih <= to)
        .sort((a, b) => (a.tarih === b.tarih ? b.id - a.id : b.tarih.localeCompare(a.tarih)));
    } else {
      acts = getOrderedDayActivities(st, curDate);
    }
    const q = DOM.normalizeTr(searchQuery);
    if (!q) return acts;
    const pMap = ST.getPersonMap();
    const asgByAct = new Map();
    for (const a of st.tables.assignments) {
      if (a.durum === 'reddedildi') continue;
      if (!asgByAct.has(a.faaliyetId)) asgByAct.set(a.faaliyetId, []);
      asgByAct.get(a.faaliyetId).push(a);
    }
    return acts.filter((act) => {
      if (DOM.normalizeTr(`${act.faaliyetAdi} ${act.tarih} ${DOM.fmtDateTr(act.tarih)}`).includes(q)) return true;
      const list = asgByAct.get(act.id) || [];
      return list.some((asg) => {
        const p = pMap.get(asg.personelId);
        return DOM.normalizeTr(`${p?.adSoyad || ''} ${p?.rutbe || ''} ${asg.gorevVeyaIzin || ''} ${asg.aciklama || ''}`).includes(q);
      });
    });
  }

  function buildCardsHtml(st, acts) {
    const isDark = ST.getTheme() === 'dark';
    const isToday = curDate === DOM.todayIso();
    const pMap = ST.getPersonMap();

    return acts.map((act, idx) => {
      const asgs = st.tables.assignments.filter((a) => a.faaliyetId === act.id);
      const valid = asgs.filter((a) => a.durum !== 'reddedildi');
      const pend = asgs.filter((a) => a.durum === 'beklemede').length;
      const rej = asgs.filter((a) => a.durum === 'reddedildi').length;
      const timSet = new Set(valid.map((a) => a.gorevTimId ?? pMap.get(a.personelId)?.timId).filter((x) => x != null));
      const col = pend > 0 ? 'var(--warn)' : DOM.getDutyColor(act.faaliyetAdi, isDark);
      const isSel = selectedActIds.has(act.id);

      return `<div class="act-card ${isSel ? 'selected' : ''}" data-act-id="${act.id}" style="border-left-color:${col}">
        <div class="row" style="min-width:0;flex:1">
          ${selectMode ? `<input type="checkbox" ${isSel ? 'checked' : ''} style="width:18px;height:18px" />` : ''}
          <div style="min-width:0">
            <div style="font-weight:800;font-size:15px">${DOM.esc(act.faaliyetAdi)}</div>
            <div class="row mt-8" style="gap:6px">
              ${rangeMode ? `<span class="pill">${DOM.fmtDateTr(act.tarih)}</span>` : ''}
              <span class="pill">${timSet.size} Tim · ${valid.length} Personel</span>
              ${pend ? `<span class="badge badge-warn">${pend} Bekliyor</span>` : ''}
              ${rej ? `<span class="badge badge-danger">${rej} Red</span>` : ''}
            </div>
          </div>
        </div>
        ${reorderMode && !rangeMode ? `<div class="row">
          <button class="btn btn-sm btn-icon" data-mv-up="${idx}" ${idx === 0 ? 'disabled' : ''}>↑</button>
          <button class="btn btn-sm btn-icon" data-mv-dn="${idx}" ${idx === acts.length - 1 ? 'disabled' : ''}>↓</button>
        </div>` : `<button class="btn btn-sm btn-icon" data-act-menu="${act.id}">⋮</button>`}
      </div>`;
    }).join('') || `<div class="empty-state">
      <div>${rangeMode ? 'Seçili tarih aralığında' : DOM.fmtDateTr(curDate) + ' tarihinde'} eşleşen faaliyet kartı yok.</div>
      <div class="row" style="justify-content:center;margin-top:10px">
        <button class="btn btn-primary" id="ar-new-empty">+ Faaliyet Oluştur</button>
        ${!isToday && !rangeMode ? '<button class="btn" id="ar-today-empty">Bugüne Dön</button>' : ''}
      </div>
    </div>`;
  }

  function bindListEvents(root, app, st, acts) {
    root.querySelector('#ar-new-empty')?.addEventListener('click', () => app.go('activity-form', { date: curDate, _fresh: true }));
    root.querySelector('#ar-today-empty')?.addEventListener('click', () => { curDate = DOM.todayIso(); renderArchive(root, app); });

    root.querySelectorAll('[data-mv-up],[data-mv-dn]').forEach((btn) => {
      btn.onclick = (e) => {
        e.stopPropagation();
        const i = Number(btn.dataset.mvUp ?? btn.dataset.mvDn);
        const j = btn.dataset.mvUp !== undefined ? i - 1 : i + 1;
        const ids = acts.map((a) => a.id);
        [ids[i], ids[j]] = [ids[j], ids[i]];
        ST.setCardOrder(curDate, ids);
        renderArchive(root, app);
      };
    });

    root.querySelectorAll('.act-card').forEach((card) => {
      card.onclick = (e) => {
        if (e.target.closest('[data-act-menu]') || (reorderMode && !rangeMode)) return;
        const id = Number(card.dataset.actId);
        if (selectMode) {
          if (selectedActIds.has(id)) selectedActIds.delete(id); else selectedActIds.add(id);
          renderArchive(root, app);
        } else {
          app.go('activity-detail', { activityId: id });
        }
      };
    });

    root.querySelectorAll('[data-act-menu]').forEach((btn) => {
      btn.onclick = (e) => {
        e.stopPropagation();
        const actId = Number(btn.dataset.actMenu);
        const act = st.tables.activities.find((a) => a.id === actId);
        if (!act) return;
        const pend = st.tables.assignments.filter((a) => a.faaliyetId === actId && a.durum === 'beklemede').length;
        app.openModal(`Kart İşlemleri — ${act.faaliyetAdi}`, `
          <div class="field">
            ${pend ? `<button class="btn btn-ok btn-block" id="am-appr">✓ Tümünü Onayla (${pend})</button>` : ''}
            <button class="btn btn-block mt-8" id="am-ren">✏️ Yeniden Adlandır</button>
            <button class="btn btn-block mt-8" id="am-dt">📅 Tarihi Değiştir</button>
            <button class="btn btn-block mt-8" id="am-cp">📋 Başka Güne Kopyala</button>
            <button class="btn btn-danger btn-block mt-8" id="am-del">🗑️ Kartı Sil</button>
          </div>
        `, (box) => {
          box.querySelector('#am-appr')?.addEventListener('click', () => { ST.approveAllForActivity(actId); app.closeModal(); app.toast('Onaylandı.', 'ok'); renderArchive(root, app); });
          box.querySelector('#am-ren').onclick = () => {
            const n = prompt('Yeni kart adı:', act.faaliyetAdi);
            if (n && n.trim()) { ST.updateActivity(actId, { faaliyetAdi: n.trim() }); app.closeModal(); renderArchive(root, app); }
          };
          box.querySelector('#am-dt').onclick = () => {
            const d = prompt('Yeni tarih (YYYY-AA-GG):', act.tarih);
            if (d && /^\d{4}-\d{2}-\d{2}$/.test(d)) { ST.updateActivity(actId, { tarih: d }); app.closeModal(); renderArchive(root, app); }
          };
          box.querySelector('#am-cp').onclick = () => {
            const d = prompt('Kopyalanacak tarih (YYYY-AA-GG):', DOM.addDays(act.tarih, 1));
            if (d && /^\d{4}-\d{2}-\d{2}$/.test(d)) { ST.copyActivityToDate(actId, d); app.closeModal(); app.toast(`${DOM.fmtDateTr(d)} tarihine kopyalandı.`, 'ok'); }
          };
          box.querySelector('#am-del').onclick = () => {
            if (confirm(`"${act.faaliyetAdi}" kartı silinsin mi?`)) { ST.deleteActivity(actId); app.closeModal(); renderArchive(root, app); }
          };
        });
      };
    });
  }

  function renderArchive(root, app, params = {}) {
    if (params.date) { curDate = params.date; rangeStart = params.date; rangeEnd = params.date; }
    const st = ST.get();
    const acts = getFilteredActivities(st);
    const isToday = curDate === DOM.todayIso();
    const [fromIso, toIso] = getRangeBounds();
    const subLabel = rangeMode
      ? `${DOM.fmtDateTr(fromIso)} – ${DOM.fmtDateTr(toIso)} · ${acts.length} Kart`
      : `${DOM.fmtDateTr(curDate)} · ${acts.length} Kart`;

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="ar-back">←</button>
          <div>
            <h1 class="page-title">Faaliyet Arşivi</h1>
            <div class="page-sub" id="ar-sub">${subLabel}</div>
          </div>
        </div>
        <div class="page-actions">
          ${!isToday && !rangeMode ? '<button class="btn btn-sm btn-soft" id="ar-today">Bugün</button>' : ''}
          <button class="btn btn-sm btn-primary" id="ar-add">+ Yeni</button>
        </div>
      </div>

      <div class="card">
        ${rangeMode ? `<div class="grid-2">
          <div class="field" style="margin-bottom:0"><label>Başlangıç Tarihi</label><input type="date" class="input" id="ar-sdate" value="${rangeStart}" /></div>
          <div class="field" style="margin-bottom:0"><label>Bitiş Tarihi</label><input type="date" class="input" id="ar-edate" value="${rangeEnd}" /></div>
        </div>` : `<div class="row-between">
          <button class="btn btn-icon" id="ar-prev">‹</button>
          <input type="date" class="input" id="ar-date" value="${curDate}" style="width:auto;min-width:155px;text-align:center;font-weight:700" />
          <button class="btn btn-icon" id="ar-next">›</button>
        </div>`}
        <div class="row mt-8" style="gap:8px;flex-wrap:wrap">
          <input class="input" id="ar-search" placeholder="Faaliyet, tarih veya personel ara..." value="${DOM.esc(searchQuery)}" style="flex:1;min-width:190px" />
          <button class="btn btn-sm ${rangeMode ? 'btn-primary' : ''}" id="ar-range-tgl">📅 ${rangeMode ? 'Tek Gün' : 'Tarih Aralığı'}</button>
        </div>
        <button class="btn btn-soft btn-block mt-8" id="ar-daily-batch">📦 Günlük Toplu Çıktı (Heybet / Nöbet Gruplu)</button>
        <div class="grid-3 mt-8">
          <button class="btn btn-sm ${selectMode ? 'btn-primary' : ''}" id="ar-sel-mode">☑ ${selectMode ? 'Seçimi Bitir' : 'Seç'}</button>
          <button class="btn btn-sm" id="ar-merge">🔗 Birleştir</button>
          <button class="btn btn-sm ${reorderMode ? 'btn-primary' : ''}" id="ar-reorder" ${rangeMode ? 'disabled' : ''}>⇅ ${reorderMode ? 'Sırayı Bitir' : 'Sırala'}</button>
        </div>
      </div>

      ${selectMode ? `<div class="card mt-8 row-between">
        <div class="row">
          <button class="btn btn-sm" id="ar-sel-all">Tümünü Seç</button>
          <button class="btn btn-sm" id="ar-sel-clr">Temizle</button>
        </div>
        <button class="btn btn-sm btn-primary" id="ar-sel-export" ${selectedActIds.size === 0 ? 'disabled' : ''}>Çıktı Al (${selectedActIds.size})</button>
      </div>` : ''}

      <div class="mt-12" id="ar-list">${buildCardsHtml(st, acts)}</div>
    `;

    root.querySelector('#ar-back').onclick = () => app.back();
    root.querySelector('#ar-add').onclick = () => app.go('activity-form', { date: curDate, _fresh: true });
    root.querySelector('#ar-today')?.addEventListener('click', () => { curDate = DOM.todayIso(); renderArchive(root, app); });
    root.querySelector('#ar-prev')?.addEventListener('click', () => { curDate = DOM.addDays(curDate, -1); selectedActIds.clear(); renderArchive(root, app); });
    root.querySelector('#ar-next')?.addEventListener('click', () => { curDate = DOM.addDays(curDate, 1); selectedActIds.clear(); renderArchive(root, app); });
    root.querySelector('#ar-date')?.addEventListener('change', (e) => {
      if (!/^\d{4}-\d{2}-\d{2}$/.test(e.target.value)) { e.target.value = curDate; return; }
      curDate = e.target.value; selectedActIds.clear(); renderArchive(root, app);
    });
    root.querySelector('#ar-range-tgl').onclick = () => {
      rangeMode = !rangeMode;
      if (rangeMode) { rangeStart = curDate; rangeEnd = curDate; reorderMode = false; }
      selectedActIds.clear();
      renderArchive(root, app);
    };
    root.querySelector('#ar-sdate')?.addEventListener('change', (e) => {
      if (!/^\d{4}-\d{2}-\d{2}$/.test(e.target.value)) { e.target.value = rangeStart; return; }
      rangeStart = e.target.value; selectedActIds.clear(); renderArchive(root, app);
    });
    root.querySelector('#ar-edate')?.addEventListener('change', (e) => {
      if (!/^\d{4}-\d{2}-\d{2}$/.test(e.target.value)) { e.target.value = rangeEnd; return; }
      rangeEnd = e.target.value; selectedActIds.clear(); renderArchive(root, app);
    });
    root.querySelector('#ar-search').oninput = (e) => {
      searchQuery = e.target.value;
      const curActs = getFilteredActivities(st);
      const listEl = root.querySelector('#ar-list');
      const subEl = root.querySelector('#ar-sub');
      if (listEl) {
        listEl.innerHTML = buildCardsHtml(st, curActs);
        bindListEvents(root, app, st, curActs);
      }
      if (subEl) {
        const [f, t] = getRangeBounds();
        subEl.textContent = rangeMode
          ? `${DOM.fmtDateTr(f)} – ${DOM.fmtDateTr(t)} · ${curActs.length} Kart`
          : `${DOM.fmtDateTr(curDate)} · ${curActs.length} Kart`;
      }
    };
    root.querySelector('#ar-daily-batch').onclick = () => app.go('daily-batch', { date: curDate });
    root.querySelector('#ar-merge').onclick = () => app.go('roster-output', { date: curDate });
    root.querySelector('#ar-sel-mode').onclick = () => { selectMode = !selectMode; reorderMode = false; selectedActIds.clear(); renderArchive(root, app); };
    root.querySelector('#ar-reorder').onclick = () => { if (rangeMode) return; reorderMode = !reorderMode; selectMode = false; renderArchive(root, app); };
    root.querySelector('#ar-sel-all')?.addEventListener('click', () => { acts.forEach((a) => selectedActIds.add(a.id)); renderArchive(root, app); });
    root.querySelector('#ar-sel-clr')?.addEventListener('click', () => { selectedActIds.clear(); renderArchive(root, app); });
    root.querySelector('#ar-sel-export')?.addEventListener('click', () => openExportSheet(app, [...selectedActIds], rangeMode ? fromIso : curDate, 'Seçilen Kartlar'));

    bindListEvents(root, app, st, acts);
  }

  function renderDetail(root, app, params = {}) {
    const st = ST.get();
    const act = st.tables.activities.find((a) => a.id === params.activityId);
    if (!act) { app.go('activity-archive'); return; }
    const sqMap = ST.getSquadMap();
    const pMap = ST.getPersonMap();
    const asgs = st.tables.assignments.filter((a) => a.faaliyetId === act.id);

    // Group by squad (official squad weight order, inside by rank -> sortOrder -> name)
    const groups = new Map();
    for (const a of asgs) {
      const p = pMap.get(a.personelId);
      if (!p) continue;
      const tid = a.gorevTimId ?? p.timId ?? 0;
      const tName = a.gorevTimAdi || sqMap.get(tid)?.timAdi || 'Tim Dışı';
      if (!groups.has(tid)) groups.set(tid, { tid, tName, rows: [] });
      groups.get(tid).rows.push({ asg: a, person: p });
    }
    const orderedGroups = [...groups.values()].sort((a, b) => DOM.getSquadOrderWeight(a.tName) - DOM.getSquadOrderWeight(b.tName));
    orderedGroups.forEach((g) => g.rows.sort((a, b) => DOM.comparePersonnelWithinTeam(a.person, b.person)));

    const groupsHtml = orderedGroups.map((g) => {
      const open = openDetailSquads.size === 0 || openDetailSquads.has(g.tid);
      return `<div class="acc-card">
        <div class="acc-hdr" data-dt-sq="${g.tid}">
          <div class="row"><strong>${DOM.esc(g.tName)}</strong><span class="pill">${g.rows.length}</span></div>
          <span class="muted">${open ? '▲' : '▼'}</span>
        </div>
        ${open ? `<div class="acc-body">
          ${g.rows.map(({ asg, person }, i) => `<div class="member-row">
            <div class="member-no">${i + 1}.</div>
            <div class="member-info">
              <div class="member-name">${DOM.esc(person.adSoyad)}</div>
              <div class="member-sub">${DOM.esc(person.rutbe)}${asg.aciklama ? ' · ' + DOM.esc(asg.aciklama) : ''}</div>
            </div>
            <span class="pill">${DOM.esc(asg.gorevVeyaIzin)}</span>
            <button class="btn btn-sm btn-icon" data-asg-edit="${asg.id}">⋮</button>
          </div>`).join('')}
        </div>` : ''}
      </div>`;
    }).join('') || `<div class="empty-state">Bu kartta personel yok.</div>`;

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="dt-back">←</button>
          <div>
            <h1 class="page-title">${DOM.esc(act.faaliyetAdi)}</h1>
            <div class="page-sub">${DOM.fmtDateTr(act.tarih)} · ${asgs.length} Personel · ${orderedGroups.length} Tim</div>
          </div>
        </div>
        <div class="page-actions">
          <button class="btn btn-sm btn-primary" id="dt-export">🖨️ Çıktı Al</button>
          <button class="btn btn-sm btn-soft" id="dt-tem">📑 TEMGÜNDRAP</button>
          <button class="btn btn-sm" id="dt-add-p">+ Kişi Ekle</button>
        </div>
      </div>
      ${groupsHtml}
    `;

    root.querySelector('#dt-back').onclick = () => app.back();
    root.querySelector('#dt-export').onclick = () => openExportSheet(app, [act.id], act.tarih, act.faaliyetAdi);
    root.querySelector('#dt-tem').onclick = () => app.go('temgundrap', { importDate: act.tarih });

    root.querySelectorAll('[data-dt-sq]').forEach((el) => {
      el.onclick = () => {
        const id = Number(el.dataset.dtSq);
        if (openDetailSquads.size === 0) orderedGroups.forEach((g) => openDetailSquads.add(g.tid));
        if (openDetailSquads.has(id)) openDetailSquads.delete(id); else openDetailSquads.add(id);
        renderDetail(root, app, params);
      };
    });

    root.querySelector('#dt-add-p').onclick = () => {
      const inCard = new Set(asgs.map((a) => a.personelId));
      const avail = ST.getActivePersonnel().filter((p) => !inCard.has(p.id)).sort(DOM.comparePersonnelWithinTeam);
      app.openModal('Karta Personel Ekle', `
        <div class="field"><label>Personel</label>
          <select class="select" id="ap-pid">${avail.map((p) => `<option value="${p.id}">${DOM.esc(p.rutbe)} ${DOM.esc(p.adSoyad)}</option>`).join('')}</select>
        </div>
        <div class="field"><label>Görev</label>
          <select class="select" id="ap-duty">${I18N.DUTY_TYPES.map((d) => `<option value="${DOM.esc(d.key)}">${DOM.esc(d.key)}</option>`).join('')}</select>
        </div>
        <div class="field"><label>Açıklama</label><input class="input" id="ap-note" /></div>
        <button class="btn btn-primary btn-block" id="ap-save">Ekle</button>
      `, (box) => {
        box.querySelector('#ap-save').onclick = () => {
          const pid = Number(box.querySelector('#ap-pid').value);
          if (!pid) return;
          ST.createActivityWithAssignments({
            faaliyetAdi: act.faaliyetAdi, tarih: act.tarih, mergeIntoId: act.id,
            items: [{ personelId: pid, gorevVeyaIzin: box.querySelector('#ap-duty').value, aciklama: box.querySelector('#ap-note').value.trim() || null }],
          });
          app.closeModal();
          renderDetail(root, app, params);
        };
      });
    };

    root.querySelectorAll('[data-asg-edit]').forEach((btn) => {
      btn.onclick = () => {
        const asg = st.tables.assignments.find((x) => x.id === Number(btn.dataset.asgEdit));
        const person = pMap.get(asg.personelId);
        const sameDayOthers = st.tables.activities.filter((a) => a.tarih === act.tarih && a.id !== act.id);
        app.openModal(`${person.rutbe} ${person.adSoyad}`, `
          <div class="field"><label>Görev / Durum</label>
            <select class="select" id="ae-duty">${I18N.DUTY_TYPES.map((d) => `<option value="${DOM.esc(d.key)}" ${asg.gorevVeyaIzin === d.key ? 'selected' : ''}>${DOM.esc(d.key)}</option>`).join('')}</select>
          </div>
          <div class="field"><label>Açıklama</label><input class="input" id="ae-note" value="${DOM.esc(asg.aciklama || '')}" /></div>
          ${sameDayOthers.length ? `<div class="field"><label>Başka Karta Taşı</label>
            <select class="select" id="ae-move"><option value="">Bu kartta kalsın</option>${sameDayOthers.map((o) => `<option value="${o.id}">${DOM.esc(o.faaliyetAdi)}</option>`).join('')}</select>
          </div>` : ''}
          <div class="grid-2 mt-8">
            <button class="btn btn-primary" id="ae-save">Kaydet</button>
            <button class="btn btn-danger" id="ae-del">Karttan Çıkar</button>
          </div>
        `, (box) => {
          box.querySelector('#ae-save').onclick = () => {
            const mv = Number(box.querySelector('#ae-move')?.value || 0);
            ST.updateAssignment(asg.id, {
              gorevVeyaIzin: box.querySelector('#ae-duty').value,
              aciklama: box.querySelector('#ae-note').value.trim() || null,
              faaliyetId: mv || asg.faaliyetId,
            });
            app.closeModal();
            renderDetail(root, app, params);
          };
          box.querySelector('#ae-del').onclick = () => {
            ST.deleteAssignment(asg.id);
            app.closeModal();
            renderDetail(root, app, params);
          };
        });
      };
    });
  }

  return { renderArchive, renderDetail, openExportSheet };
})();
