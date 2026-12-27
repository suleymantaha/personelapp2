// Nizam Standalone v2 — 3-Step Activity Wizard (Flutter ActivityFormScreen + Preview 1:1)
window.NizamViewActivityForm = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const I18N = window.NizamI18n;

  let draft = null;

  function initDraft(params = {}) {
    const initDate = params.date || DOM.todayIso();
    const initTemplate = params.template || '';
    if (params._fresh) delete params._fresh;
    draft = {
      step: 1,
      initDate,
      initTemplate,
      date: initDate,
      title: initTemplate || 'Heybet',
      customTitle: '',
      commonDuty: guessDuty(initTemplate || 'Heybet'),
      selectedIds: new Set(),
      squadDuties: {}, // squadId -> duty
      overrides: {}, // pid -> { duty, note }
      search: '',
      filter: 'all', // all | selected | unselected | unassigned
      expandedSquads: new Set(),
      mergeIntoId: null,
    };
  }

  function guessDuty(tpl) {
    const n = DOM.normalizeTr(tpl);
    if (n.includes('heybet')) return 'HEYBET';
    if (n.includes('hazir')) return 'HAZIR KITA';
    if (n.includes('guluskur')) return 'GÜLÜŞKÜR';
    if (n.includes('nobet')) return 'NÖBETÇİ';
    if (n.includes('meti')) return 'METİ';
    return 'GÖREVLİ';
  }

  function effectiveDuty(p) {
    if (draft.overrides[p.id]?.duty) return draft.overrides[p.id].duty;
    const sqKey = p.timId == null ? 'none' : String(p.timId);
    if (draft.squadDuties[sqKey]) return draft.squadDuties[sqKey];
    return draft.commonDuty;
  }

  function computeStep1Groups(activeP, squads, sqMap) {
    const q = DOM.normalizeTr(draft.search);
    const filtered = activeP.filter((p) => {
      if (draft.filter === 'selected' && !draft.selectedIds.has(p.id)) return false;
      if (draft.filter === 'unselected' && draft.selectedIds.has(p.id)) return false;
      if (draft.filter === 'unassigned' && p.timId != null) return false;
      if (!q) return true;
      const sqName = sqMap.get(p.timId)?.timAdi || '';
      return DOM.normalizeTr(`${p.adSoyad} ${p.rutbe} ${sqName} ${p.birlik}`).includes(q);
    });

    const groups = [];
    squads.forEach((sq) => {
      const mems = filtered.filter((p) => p.timId === sq.id).sort(DOM.comparePersonnelWithinTeam);
      if (mems.length) groups.push({ key: String(sq.id), name: sq.timAdi, mems });
    });
    const noSq = filtered.filter((p) => p.timId == null).sort(DOM.comparePersonnelWithinTeam);
    if (noSq.length) groups.push({ key: 'none', name: 'Boşta / Tim Dışı', mems: noSq });
    return { q, groups };
  }

  function buildStep1GroupsHtml(groups, q) {
    return groups.map((g) => {
      const selCount = g.mems.filter((m) => draft.selectedIds.has(m.id)).length;
      const allSel = selCount === g.mems.length;
      const someSel = selCount > 0 && !allSel;
      const open = q.length > 0 || draft.expandedSquads.has(g.key);
      return `<div class="acc-card">
        <div class="acc-hdr" data-toggle-sq="${g.key}">
          <div class="row">
            <input type="checkbox" data-sq-chk="${g.key}" ${allSel ? 'checked' : ''} data-indet="${someSel ? '1' : '0'}" style="width:18px;height:18px;cursor:pointer" />
            <strong>${DOM.esc(g.name)}</strong>
            <span class="pill">${selCount}/${g.mems.length}</span>
          </div>
          <span class="muted">${open ? '▲' : '▼'}</span>
        </div>
        ${open ? `<div class="acc-body">
          ${g.mems.map((m) => `<label class="member-row" style="cursor:pointer">
            <input type="checkbox" data-p-chk="${m.id}" ${draft.selectedIds.has(m.id) ? 'checked' : ''} style="width:18px;height:18px" />
            <div class="member-info">
              <div class="member-name">${DOM.esc(m.adSoyad)}</div>
              <div class="member-sub">${DOM.esc(m.rutbe)}</div>
            </div>
          </label>`).join('')}
        </div>` : ''}
      </div>`;
    }).join('') || `<div class="empty-state">Personel bulunamadı. Önce Personel & Tim ekranından personel ekleyin veya .nizam yedeği yükleyin.</div>`;
  }

  function bindStep1GroupsEvents(root, app, activeP) {
    root.querySelectorAll('input[data-indet="1"]').forEach((el) => { el.indeterminate = true; });
    root.querySelectorAll('[data-toggle-sq]').forEach((el) => {
      el.onclick = (e) => {
        if (e.target.tagName === 'INPUT') return;
        const k = el.dataset.toggleSq;
        if (draft.expandedSquads.has(k)) draft.expandedSquads.delete(k); else draft.expandedSquads.add(k);
        render(root, app);
      };
    });
    root.querySelectorAll('[data-sq-chk]').forEach((el) => {
      el.onchange = () => {
        const k = el.dataset.sqChk;
        const mems = activeP.filter((p) => (k === 'none' ? p.timId == null : String(p.timId) === k));
        mems.forEach((m) => { if (el.checked) draft.selectedIds.add(m.id); else draft.selectedIds.delete(m.id); });
        render(root, app);
      };
    });
    root.querySelectorAll('[data-p-chk]').forEach((el) => {
      el.onchange = () => {
        const id = Number(el.dataset.pChk);
        if (el.checked) draft.selectedIds.add(id); else draft.selectedIds.delete(id);
        render(root, app);
      };
    });
  }

  function render(root, app, params = {}) {
    const hasIncomingChange = Boolean(
      params._fresh
      || (params.date && draft && params.date !== draft.initDate)
      || (params.template !== undefined && draft && (params.template || '') !== (draft.initTemplate || ''))
    );
    if (!draft || hasIncomingChange) initDraft(params);
    const st = ST.get();
    const activeP = ST.getActivePersonnel();
    const squads = DOM.orderDisplaySquads(st.tables.squads);
    const sqMap = ST.getSquadMap();

    const stepBadge = `<div class="chip-row">
      <span class="chip ${draft.step === 1 ? 'active' : ''}" style="cursor:default">1. Personel (${draft.selectedIds.size})</span>
      <span class="chip ${draft.step === 2 ? 'active' : ''}" style="cursor:default">2. Görev & Detay</span>
      <span class="chip ${draft.step === 3 ? 'active' : ''}" style="cursor:default">3. Çakışma & Kayıt</span>
    </div>`;

    let body = '';
    if (draft.step === 1) {
      const { q, groups } = computeStep1Groups(activeP, squads, sqMap);
      const groupsHtml = buildStep1GroupsHtml(groups, q);

      body = `
        <div class="card">
          <div class="row">
            <input class="input" id="af-search" placeholder="İsim, rütbe veya tim ara..." value="${DOM.esc(draft.search)}" style="flex:1;min-width:180px" />
            <button class="btn btn-soft btn-sm" id="af-bulk-btn">📋 Metinden Yapıştır</button>
          </div>
          <div class="chip-row mt-8">
            <span class="chip ${draft.filter === 'all' ? 'active' : ''}" data-flt="all">Tümü (${activeP.length})</span>
            <span class="chip ${draft.filter === 'selected' ? 'active' : ''}" data-flt="selected">Seçilenler (${draft.selectedIds.size})</span>
            <span class="chip ${draft.filter === 'unselected' ? 'active' : ''}" data-flt="unselected">Seçilmeyenler</span>
            <span class="chip ${draft.filter === 'unassigned' ? 'active' : ''}" data-flt="unassigned">Timsiz</span>
          </div>
        </div>
        <div class="mt-12" id="af-groups">${groupsHtml}</div>
        <div class="card mt-12 row-between" style="position:sticky;bottom:8px;z-index:20">
          <strong>${draft.selectedIds.size} kişi seçili</strong>
          <div class="row">
            ${draft.selectedIds.size ? '<button class="btn btn-sm" id="af-clear-sel">Temizle</button>' : ''}
            <button class="btn btn-primary" id="af-next-2" ${draft.selectedIds.size === 0 ? 'disabled' : ''}>Devam Et →</button>
          </div>
        </div>
      `;
    } else if (draft.step === 2) {
      const selPeople = activeP.filter((p) => draft.selectedIds.has(p.id)).sort(DOM.comparePersonnelWithinTeam);
      const bySquad = new Map();
      selPeople.forEach((p) => {
        const k = p.timId == null ? 'none' : String(p.timId);
        if (!bySquad.has(k)) bySquad.set(k, []);
        bySquad.get(k).push(p);
      });

      const squadCards = [...bySquad.entries()].map(([k, list]) => {
        const sqName = k === 'none' ? 'Tim Dışı' : (sqMap.get(Number(k))?.timAdi || 'Tim');
        const sqDuty = draft.squadDuties[k] || '';
        return `<div class="acc-card">
          <div class="acc-hdr" style="cursor:default">
            <strong>${DOM.esc(sqName)} (${list.length})</strong>
            <select class="select" data-sq-duty="${k}" style="width:auto;min-width:150px">
              <option value="">Ortak Görev (${DOM.esc(draft.commonDuty)})</option>
              ${I18N.DUTY_TYPES.map((d) => `<option value="${DOM.esc(d.key)}" ${sqDuty === d.key ? 'selected' : ''}>${DOM.esc(d.key)}</option>`).join('')}
            </select>
          </div>
          <div class="acc-body">
            ${list.map((p) => {
              const eff = effectiveDuty(p);
              const note = draft.overrides[p.id]?.note || '';
              return `<div class="member-row">
                <div class="member-info">
                  <div class="member-name">${DOM.esc(p.adSoyad)}</div>
                  <div class="member-sub">${DOM.esc(p.rutbe)}${note ? ' · ' + DOM.esc(note) : ''}</div>
                </div>
                <span class="pill">${DOM.esc(eff)}</span>
                <button class="btn btn-sm" data-ov-p="${p.id}">Düzenle</button>
              </div>`;
            }).join('')}
          </div>
        </div>`;
      }).join('');

      body = `
        <div class="card">
          <div class="grid-2">
            <div class="field">
              <label>Tarih</label>
              <input type="date" class="input" id="af-date" value="${draft.date}" />
            </div>
            <div class="field">
              <label>Ortak Görev Türü</label>
              <select class="select" id="af-common-duty">
                ${I18N.DUTY_TYPES.map((d) => `<option value="${DOM.esc(d.key)}" ${draft.commonDuty === d.key ? 'selected' : ''}>${DOM.esc(d.key)}</option>`).join('')}
              </select>
            </div>
          </div>
          <div class="field">
            <label>Faaliyet Kart Başlığı</label>
            <div class="chip-row">
              ${I18N.ACTIVITY_TEMPLATES.map((t) => `<span class="chip ${draft.title === t ? 'active' : ''}" data-tpl="${DOM.esc(t)}">${DOM.esc(t)}</span>`).join('')}
            </div>
            ${draft.title === 'Diğer' ? `<input class="input mt-8" id="af-custom-title" placeholder="Özel faaliyet adı yazın..." value="${DOM.esc(draft.customTitle)}" />` : ''}
          </div>
        </div>
        <div class="mt-12">${squadCards}</div>
        <div class="card mt-12 row-between">
          <button class="btn" id="af-back-1">← Personel Seçimi</button>
          <button class="btn btn-primary" id="af-next-3">Çakışma Önizle →</button>
        </div>
      `;
    } else {
      const finalTitle = draft.title === 'Diğer' ? (draft.customTitle.trim() || 'Görev') : draft.title;
      const selPeople = activeP.filter((p) => draft.selectedIds.has(p.id));
      const existingSame = st.tables.activities.find((a) => a.tarih === draft.date && DOM.normalizeTr(a.faaliyetAdi) === DOM.normalizeTr(finalTitle));
      const conflictMap = new Map();
      selPeople.forEach((p) => {
        const c = DOM.checkConflicts(st, draft.date, [p.id], effectiveDuty(p), draft.mergeIntoId);
        if (c.has(p.id)) conflictMap.set(p.id, c.get(p.id));
      });
      const okList = selPeople.filter((p) => !conflictMap.has(p.id));
      const badList = selPeople.filter((p) => conflictMap.has(p.id));

      body = `
        <div class="card">
          <div class="card-title">Özet — ${DOM.esc(finalTitle)} (${DOM.fmtDateTr(draft.date)})</div>
          <div class="row">
            <span class="badge badge-ok">Kaydedilecek: ${okList.length}</span>
            <span class="badge ${badList.length ? 'badge-danger' : 'badge-leave'}">Çakışma (Atlanacak): ${badList.length}</span>
          </div>
          ${existingSame ? `<div class="card mt-12" style="background:var(--warn-bg);border-color:var(--warn)">
            <strong>Aynı tarihte "${DOM.esc(existingSame.faaliyetAdi)}" kartı zaten mevcut.</strong>
            <div class="chip-row mt-8">
              <span class="chip ${draft.mergeIntoId === existingSame.id ? 'active' : ''}" id="af-merge-yes">Mevcut Karta Ekle</span>
              <span class="chip ${draft.mergeIntoId == null ? 'active' : ''}" id="af-merge-no">Yeni Kart Oluştur</span>
            </div>
          </div>` : ''}
        </div>
        ${badList.length ? `<div class="card mt-12">
          <div class="card-title" style="color:var(--danger)">Çakışan Personeller (Atlanacak)</div>
          ${badList.map((p) => `<div class="member-row">
            <div class="member-info">
              <div class="member-name">${DOM.esc(p.adSoyad)} (${DOM.esc(p.rutbe)})</div>
              <div class="member-sub" style="color:var(--danger)">${DOM.esc(conflictMap.get(p.id))}</div>
            </div>
          </div>`).join('')}
        </div>` : ''}
        <div class="card mt-12 row-between">
          <button class="btn" id="af-back-2">← Görev Detayları</button>
          <button class="btn btn-primary" id="af-save" ${okList.length === 0 ? 'disabled' : ''}>Kaydet (${okList.length} Kişi)</button>
        </div>
      `;
    }

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="af-back-home">←</button>
          <div>
            <h1 class="page-title">Faaliyet Çizelgesi</h1>
            <div class="page-sub">${DOM.fmtDateTr(draft.date)}</div>
          </div>
        </div>
        ${stepBadge}
      </div>
      ${body}
    `;

    root.querySelector('#af-back-home').onclick = () => app.back();

    if (draft.step === 1) {
      const sInput = root.querySelector('#af-search');
      sInput.oninput = (e) => {
        draft.search = e.target.value;
        const { q: nextQ, groups: nextGroups } = computeStep1Groups(activeP, squads, sqMap);
        const groupsEl = root.querySelector('#af-groups');
        if (groupsEl) {
          groupsEl.innerHTML = buildStep1GroupsHtml(nextGroups, nextQ);
          bindStep1GroupsEvents(root, app, activeP);
        }
      };
      root.querySelector('#af-bulk-btn').onclick = () => window.NizamModals.openBulkImport(app, draft.date);
      root.querySelectorAll('[data-flt]').forEach((el) => { el.onclick = () => { draft.filter = el.dataset.flt; render(root, app); }; });
      bindStep1GroupsEvents(root, app, activeP);
      root.querySelector('#af-clear-sel')?.addEventListener('click', () => { draft.selectedIds.clear(); render(root, app); });
      root.querySelector('#af-next-2').onclick = () => { draft.step = 2; render(root, app); };
    } else if (draft.step === 2) {
      root.querySelector('#af-date').onchange = (e) => {
        if (!/^\d{4}-\d{2}-\d{2}$/.test(e.target.value)) { e.target.value = draft.date; return; }
        draft.date = e.target.value;
      };
      root.querySelector('#af-common-duty').onchange = (e) => { draft.commonDuty = e.target.value; render(root, app); };
      root.querySelectorAll('[data-tpl]').forEach((el) => {
        el.onclick = () => {
          draft.title = el.dataset.tpl;
          if (draft.title !== 'Diğer') draft.commonDuty = guessDuty(draft.title);
          render(root, app);
        };
      });
      root.querySelector('#af-custom-title')?.addEventListener('input', (e) => { draft.customTitle = e.target.value; });
      root.querySelectorAll('[data-sq-duty]').forEach((el) => {
        el.onchange = () => {
          const k = el.dataset.sqDuty;
          if (el.value) draft.squadDuties[k] = el.value; else delete draft.squadDuties[k];
          render(root, app);
        };
      });
      root.querySelectorAll('[data-ov-p]').forEach((el) => {
        el.onclick = () => {
          const pid = Number(el.dataset.ovP);
          const p = ST.getPersonMap().get(pid);
          const cur = draft.overrides[pid] || { duty: effectiveDuty(p), note: '' };
          app.openModal(`Kişiye Özel Görev — ${p.adSoyad}`, `
            <div class="field"><label>Görev Türü</label>
              <select class="select" id="ov-duty">${I18N.DUTY_TYPES.map((d) => `<option value="${DOM.esc(d.key)}" ${cur.duty === d.key ? 'selected' : ''}>${DOM.esc(d.key)}</option>`).join('')}</select>
            </div>
            <div class="field"><label>Açıklama / Not</label><input class="input" id="ov-note" value="${DOM.esc(cur.note || '')}" /></div>
            <button class="btn btn-primary btn-block" id="ov-ok">Uygula</button>
          `, (box) => {
            box.querySelector('#ov-ok').onclick = () => {
              draft.overrides[pid] = { duty: box.querySelector('#ov-duty').value, note: box.querySelector('#ov-note').value.trim() };
              app.closeModal();
              render(root, app);
            };
          });
        };
      });
      root.querySelector('#af-back-1').onclick = () => { draft.step = 1; render(root, app); };
      root.querySelector('#af-next-3').onclick = () => { draft.step = 3; render(root, app); };
    } else {
      root.querySelector('#af-merge-yes')?.addEventListener('click', () => {
        const finalTitle = draft.title === 'Diğer' ? (draft.customTitle.trim() || 'Görev') : draft.title;
        const ex = ST.get().tables.activities.find((a) => a.tarih === draft.date && DOM.normalizeTr(a.faaliyetAdi) === DOM.normalizeTr(finalTitle));
        draft.mergeIntoId = ex ? ex.id : null;
        render(root, app);
      });
      root.querySelector('#af-merge-no')?.addEventListener('click', () => { draft.mergeIntoId = null; render(root, app); });
      root.querySelector('#af-back-2').onclick = () => { draft.step = 2; render(root, app); };
      root.querySelector('#af-save').onclick = () => {
        const finalTitle = draft.title === 'Diğer' ? (draft.customTitle.trim() || 'Görev') : draft.title;
        const selPeople = activeP.filter((p) => draft.selectedIds.has(p.id));
        const items = [];
        for (const p of selPeople) {
          const duty = effectiveDuty(p);
          const conf = DOM.checkConflicts(ST.get(), draft.date, [p.id], duty, draft.mergeIntoId);
          if (!conf.has(p.id)) {
            items.push({ personelId: p.id, gorevVeyaIzin: duty, aciklama: draft.overrides[p.id]?.note || null, durum: 'onaylandi' });
          }
        }
        const actId = ST.createActivityWithAssignments({ faaliyetAdi: finalTitle, tarih: draft.date, items, mergeIntoId: draft.mergeIntoId });
        draft = null;
        app.toast(`${finalTitle} kaydedildi (${items.length} kişi).`, 'ok');
        app.go('activity-detail', { activityId: actId });
      };
    }
  }

  return { render };
})();
