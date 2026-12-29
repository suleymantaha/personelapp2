// Nizam Standalone v2 — Activity Archive (Summary Cards + Date Range & Turkish Search)
window.NizamViewArchive = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const I18N = window.NizamI18n;
  const ROS = window.NizamRoster;
  const openExportSheet = (...args) => window.NizamArchiveExport.openExportSheet(...args);

  let curDate = DOM.todayIso();
  let rangeMode = false;
  let rangeStart = DOM.todayIso();
  let rangeEnd = DOM.todayIso();
  let searchQuery = '';
  let selectMode = false;
  let selectedActIds = new Set();
  let reorderMode = false;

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
              ${rangeMode ? `<span class="pill">${DOM.esc(DOM.fmtDateTr(act.tarih))}</span>` : ''}
              <span class="pill">${timSet.size} Tim · ${valid.length} Personel</span>
              ${pend ? `<span class="badge badge-warn">${pend} Bekliyor</span>` : ''}
              ${rej ? `<span class="badge badge-danger">${rej} Red</span>` : ''}
            </div>
          </div>
        </div>
        ${reorderMode && !rangeMode && !searchQuery.trim() ? `<div class="row">
          <button class="btn btn-sm btn-icon" data-mv-up="${idx}" ${idx === 0 ? 'disabled' : ''}>↑</button>
          <button class="btn btn-sm btn-icon" data-mv-dn="${idx}" ${idx === acts.length - 1 ? 'disabled' : ''}>↓</button>
        </div>` : `<button class="btn btn-sm btn-icon" data-act-menu="${act.id}">⋮</button>`}
      </div>`;
    }).join('') || `<div class="empty-state">
      <div>${rangeMode ? 'Seçili tarih aralığında' : DOM.esc(DOM.fmtDateTr(curDate)) + ' tarihinde'} eşleşen faaliyet kartı yok.</div>
      <div class="row" style="justify-content:center;margin-top:10px">
        <button class="btn btn-primary" id="ar-new-empty">+ Faaliyet Oluştur</button>
        ${!isToday && !rangeMode ? '<button class="btn" id="ar-today-empty">Bugüne Dön</button>' : ''}
      </div>
    </div>`;
  }

  function openCardMenuModal(root, app, st, act) {
    const actId = act.id;
    const pend = st.tables.assignments.filter((a) => a.faaliyetId === actId && a.durum === 'beklemede').length;
    app.openModal(`Kart İşlemleri — ${act.faaliyetAdi}`, `
      <div class="field">
        ${pend ? `<button class="btn btn-ok btn-block" id="am-appr">✓ Tümünü Onayla (${pend})</button>` : ''}
        <button class="btn btn-block mt-8" id="am-ren">✏️ Yeniden Adlandır</button>
        <button class="btn btn-block mt-8" id="am-meta">🏷️ Bölge / Görev Şekli</button>
        <button class="btn btn-block mt-8" id="am-dt">📅 Tarihi Değiştir</button>
        <button class="btn btn-block mt-8" id="am-cp">📋 Başka Güne Kopyala</button>
        <button class="btn btn-danger btn-block mt-8" id="am-del">🗑️ Kartı Sil</button>
      </div>
    `, (box) => {
      box.querySelector('#am-appr')?.addEventListener('click', () => { ST.approveAllForActivity(actId); app.closeModal(); app.toast('Onaylandı.', 'ok'); renderArchive(root, app); });
      box.querySelector('#am-ren').onclick = () => {
        app.openModal('Kartı Yeniden Adlandır', `
          <div class="field"><label>Yeni Kart Adı *</label><input class="input" id="am-ren-inp" value="${DOM.esc(act.faaliyetAdi)}" /></div>
          <button class="btn btn-primary btn-block mt-8" id="am-ren-ok">Kaydet</button>
        `, (rbox) => {
          const inp = rbox.querySelector('#am-ren-inp');
          inp?.focus();
          rbox.querySelector('#am-ren-ok').onclick = () => {
            const n = (inp?.value || '').trim();
            if (!n) { app.toast('Lütfen geçerli bir kart adı girin.', 'warn'); return; }
            ST.updateActivity(actId, { faaliyetAdi: n });
            app.closeModal();
            renderArchive(root, app);
          };
        });
      };
      box.querySelector('#am-meta').onclick = () => {
        const AE = window.NizamArchiveExport;
        app.openModal(`Bölge / Görev Şekli — ${act.faaliyetAdi}`, `
          ${AE.titleMetaFieldsHtml('am', { bolge: act.bolge || '', gorevSekli: act.gorevSekli || '' })}
          <button class="btn btn-primary btn-block mt-12" id="am-meta-save">Kaydet</button>
        `, (mbox) => {
          const prevEl = mbox.querySelector('#am-title-prev');
          const updatePrev = () => {
            if (prevEl) prevEl.textContent = `Başlık: ${ROS.formatOfficialTitle(act.tarih, '', AE.readTitleMeta(mbox, 'am'))}`;
          };
          mbox.querySelector('#am-bolge')?.addEventListener('input', updatePrev);
          mbox.querySelector('#am-gorev')?.addEventListener('input', updatePrev);
          updatePrev();
          mbox.querySelector('#am-meta-save').onclick = () => {
            ST.setActivityTitleMeta([actId], AE.readTitleMeta(mbox, 'am'));
            app.toast('Bölge / görev şekli kaydedildi.', 'ok');
            app.closeModal();
            renderArchive(root, app);
          };
        });
      };
      box.querySelector('#am-dt').onclick = () => {
        app.openModal('Kart Tarihini Değiştir', `
          <div class="field"><label>Yeni Tarih</label><input type="date" class="input" id="am-dt-inp" value="${DOM.esc(act.tarih)}" /></div>
          <button class="btn btn-primary btn-block mt-8" id="am-dt-ok">Tarihi Güncelle</button>
        `, (dbox) => {
          dbox.querySelector('#am-dt-ok').onclick = () => {
            const d = (dbox.querySelector('#am-dt-inp')?.value || '').trim();
            if (!DOM.isValidIsoDate(d)) { app.toast('Geçersiz tarih formatı (YYYY-AA-GG).', 'warn'); return; }
            ST.updateActivity(actId, { tarih: d });
            app.closeModal();
            renderArchive(root, app);
          };
        });
      };
      box.querySelector('#am-cp').onclick = () => {
        app.openModal('Kartı Başka Güne Kopyala', `
          <div class="field"><label>Hedef Tarih</label><input type="date" class="input" id="am-cp-inp" value="${DOM.esc(DOM.addDays(act.tarih, 1))}" /></div>
          <button class="btn btn-primary btn-block mt-8" id="am-cp-ok">Kopyala</button>
        `, (cbox) => {
          cbox.querySelector('#am-cp-ok').onclick = () => {
            const d = (cbox.querySelector('#am-cp-inp')?.value || '').trim();
            if (!DOM.isValidIsoDate(d)) { app.toast('Geçersiz tarih formatı (YYYY-AA-GG).', 'warn'); return; }
            ST.copyActivityToDate(actId, d);
            app.closeModal();
            app.toast(`${DOM.fmtDateTr(d)} tarihine kopyalandı.`, 'ok');
          };
        });
      };
      box.querySelector('#am-del').onclick = () => {
        if (confirm(`"${act.faaliyetAdi}" kartı silinsin mi?`)) {
          ST.deleteActivity(actId); app.closeModal(); app.toast(I18N.msg.deleted, 'ok'); renderArchive(root, app);
        }
      };
    });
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
        const act = st.tables.activities.find((a) => a.id === Number(btn.dataset.actMenu));
        if (act) openCardMenuModal(root, app, st, act);
      };
    });
  }

  function renderArchive(root, app, params = {}) {
    if (params.date) {
      const safeD = DOM.safeIsoDate(params.date, curDate);
      if (safeD !== curDate) selectedActIds.clear();
      curDate = safeD; rangeStart = safeD; rangeEnd = safeD;
    }
    const st = ST.get();
    const validActIds = new Set(st.tables.activities.map((a) => a.id));
    for (const id of [...selectedActIds]) {
      if (!validActIds.has(id)) selectedActIds.delete(id);
    }
    const acts = getFilteredActivities(st);
    const isToday = curDate === DOM.todayIso();
    const [fromIso, toIso] = getRangeBounds();
    const subLabel = rangeMode
      ? `${DOM.esc(DOM.fmtDateTr(fromIso))} – ${DOM.esc(DOM.fmtDateTr(toIso))} · ${acts.length} Kart`
      : `${DOM.esc(DOM.fmtDateTr(curDate))} · ${acts.length} Kart`;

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
          <div class="field" style="margin-bottom:0"><label>Başlangıç Tarihi</label><input type="date" class="input" id="ar-sdate" value="${DOM.esc(rangeStart)}" required /></div>
          <div class="field" style="margin-bottom:0"><label>Bitiş Tarihi</label><input type="date" class="input" id="ar-edate" value="${DOM.esc(rangeEnd)}" required /></div>
        </div>` : `<div class="row-between">
          <button class="btn btn-icon" id="ar-prev">‹</button>
          <input type="date" class="input" id="ar-date" value="${DOM.esc(curDate)}" required style="width:auto;min-width:155px;text-align:center;font-weight:700" />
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
          <button class="btn btn-sm ${reorderMode ? 'btn-primary' : ''}" id="ar-reorder" ${rangeMode || searchQuery.trim() ? 'disabled' : ''}>⇅ ${reorderMode ? 'Sırayı Bitir' : 'Sırala'}</button>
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
      if (!DOM.isValidIsoDate(e.target.value)) { e.target.value = curDate; return; }
      curDate = e.target.value; selectedActIds.clear(); renderArchive(root, app);
    });
    root.querySelector('#ar-range-tgl').onclick = () => {
      rangeMode = !rangeMode;
      if (rangeMode) { rangeStart = curDate; rangeEnd = curDate; reorderMode = false; }
      selectedActIds.clear();
      renderArchive(root, app);
    };
    root.querySelector('#ar-sdate')?.addEventListener('change', (e) => {
      if (!DOM.isValidIsoDate(e.target.value)) { e.target.value = rangeStart; return; }
      rangeStart = e.target.value; selectedActIds.clear(); renderArchive(root, app);
    });
    root.querySelector('#ar-edate')?.addEventListener('change', (e) => {
      if (!DOM.isValidIsoDate(e.target.value)) { e.target.value = rangeEnd; return; }
      rangeEnd = e.target.value; selectedActIds.clear(); renderArchive(root, app);
    });
    root.querySelector('#ar-search').oninput = (e) => {
      searchQuery = e.target.value;
      if (searchQuery.trim() && reorderMode) reorderMode = false;
      const curActs = getFilteredActivities(st);
      const listEl = root.querySelector('#ar-list');
      const subEl = root.querySelector('#ar-sub');
      const reordBtn = root.querySelector('#ar-reorder');
      if (reordBtn) reordBtn.disabled = rangeMode || Boolean(searchQuery.trim());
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
    root.querySelector('#ar-reorder').onclick = () => { if (rangeMode || searchQuery.trim()) return; reorderMode = !reorderMode; selectMode = false; renderArchive(root, app); };
    root.querySelector('#ar-sel-all')?.addEventListener('click', () => { getFilteredActivities(ST.get()).forEach((a) => selectedActIds.add(a.id)); renderArchive(root, app); });
    root.querySelector('#ar-sel-clr')?.addEventListener('click', () => { selectedActIds.clear(); renderArchive(root, app); });
    root.querySelector('#ar-sel-export')?.addEventListener('click', () => openExportSheet(app, [...selectedActIds], rangeMode ? fromIso : curDate, 'Seçilen Kartlar'));

    bindListEvents(root, app, st, acts);
  }

  return { renderArchive, openExportSheet };
})();
