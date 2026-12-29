// Nizam Standalone v2 — Activity Wizard Step 1/2/3 HTML Builders
window.NizamActivitySteps = (() => {
  const DOM = window.NizamDomain;
  const I18N = window.NizamI18n;

  function computeStep1Groups(draft, activeP, squads, sqMap) {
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

  function buildStep1GroupsHtml(draft, groups, q) {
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

  function buildStep1Html(draft, activeP, squads, sqMap) {
    const { q, groups } = computeStep1Groups(draft, activeP, squads, sqMap);
    const groupsHtml = buildStep1GroupsHtml(draft, groups, q);
    return {
      groups,
      html: `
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
      `,
    };
  }

  function buildStep2Html(draft, activeP, sqMap, effectiveDuty) {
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

    return `
      <div class="card">
        <div class="grid-2">
          <div class="field">
            <label>Tarih</label>
            <input type="date" class="input" id="af-date" value="${DOM.esc(draft.date)}" required />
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
  }

  function buildStep3Html(draft, st, activeP, effectiveDuty) {
    const finalTitle = draft.title === 'Diğer' ? (draft.customTitle.trim() || 'Görev') : draft.title;
    const selPeople = activeP.filter((p) => draft.selectedIds.has(p.id));
    const existingSame = st.tables.activities.find((a) => a.tarih === draft.date && DOM.normalizeTr(a.faaliyetAdi) === DOM.normalizeTr(finalTitle));
    if (draft.mergeIntoId != null && existingSame?.id !== draft.mergeIntoId) {
      draft.mergeIntoId = null;
    }
    const conflictMap = new Map();
    selPeople.forEach((p) => {
      const c = DOM.checkConflicts(st, draft.date, [p.id], effectiveDuty(p), draft.mergeIntoId);
      if (c.has(p.id)) conflictMap.set(p.id, c.get(p.id));
    });
    const okList = selPeople.filter((p) => !conflictMap.has(p.id));
    const badList = selPeople.filter((p) => conflictMap.has(p.id));

    return `
      <div class="card">
        <div class="card-title">Özet — ${DOM.esc(finalTitle)} (${DOM.esc(DOM.fmtDateTr(draft.date))})</div>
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

  return { computeStep1Groups, buildStep1GroupsHtml, buildStep1Html, buildStep2Html, buildStep3Html };
})();
