// Nizam Standalone v2 — 3-Step Activity Wizard Controller
window.NizamViewActivityForm = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const I18N = window.NizamI18n;
  const STEPS = window.NizamActivitySteps;

  let draft = null;

  function guessDuty(tpl) {
    const n = DOM.normalizeTr(tpl);
    if (n.includes('heybet')) return 'HEYBET';
    if (n.includes('hazir')) return 'HAZIR KITA';
    if (n.includes('guluskur')) return 'GÜLÜŞKÜR';
    if (n.includes('nobet')) return 'NÖBETÇİ';
    if (n.includes('meti')) return 'METİ';
    return 'GÖREVLİ';
  }

  function initDraft(params = {}) {
    const initDate = DOM.safeIsoDate(params.date, DOM.todayIso());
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
      squadDuties: {},
      overrides: {},
      search: '',
      filter: 'all',
      expandedSquads: new Set(),
      mergeIntoId: null,
    };
  }

  function effectiveDuty(p) {
    if (draft.overrides[p.id]?.duty) return draft.overrides[p.id].duty;
    const sqKey = p.timId == null ? 'none' : String(p.timId);
    if (draft.squadDuties[sqKey]) return draft.squadDuties[sqKey];
    return draft.commonDuty;
  }

  function bindStep1GroupsEvents(root, app, groups) {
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
        const grp = groups.find((g) => g.key === k);
        const mems = grp ? grp.mems : [];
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

  function bindStep2Events(root, app) {
    root.querySelector('#af-date').onchange = (e) => {
      if (!DOM.isValidIsoDate(e.target.value)) { e.target.value = draft.date; return; }
      draft.date = e.target.value;
      draft.mergeIntoId = null;
      const subEl = root.querySelector('.page-sub');
      if (subEl) subEl.textContent = DOM.fmtDateTr(draft.date);
    };
    root.querySelector('#af-common-duty').onchange = (e) => { draft.commonDuty = e.target.value; render(root, app); };
    root.querySelectorAll('[data-tpl]').forEach((el) => {
      el.onclick = () => {
        draft.title = el.dataset.tpl;
        draft.mergeIntoId = null;
        if (draft.title !== 'Diğer') draft.commonDuty = guessDuty(draft.title);
        render(root, app);
      };
    });
    root.querySelector('#af-custom-title')?.addEventListener('input', (e) => {
      draft.customTitle = e.target.value;
      draft.mergeIntoId = null;
    });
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
        if (!p) return;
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
  }

  function bindStep3Events(root, app, activeP) {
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
      if (!items.length) {
        app.toast('Kaydedilecek çakışmasız personel bulunamadı.', 'warn');
        return;
      }
      const actId = ST.createActivityWithAssignments({ faaliyetAdi: finalTitle, tarih: draft.date, items, mergeIntoId: draft.mergeIntoId });
      draft = null;
      app.toast(`${finalTitle} kaydedildi (${items.length} kişi).`, 'ok');
      app.go('activity-detail', { activityId: actId });
    };
  }

  function render(root, app, params = {}) {
    const incomingDate = params.date ? DOM.safeIsoDate(params.date, DOM.todayIso()) : null;
    const hasIncomingChange = Boolean(
      params._fresh
      || (incomingDate && draft && incomingDate !== draft.initDate)
      || (params.template !== undefined && draft && (params.template || '') !== (draft.initTemplate || ''))
    );
    if (!draft || hasIncomingChange) initDraft(params);
    const st = ST.get();
    const activeP = ST.getActivePersonnel();
    const activeIdSet = new Set(activeP.map((p) => p.id));
    for (const id of [...draft.selectedIds]) {
      if (!activeIdSet.has(id)) draft.selectedIds.delete(id);
    }
    const squads = DOM.orderDisplaySquads(st.tables.squads);
    const sqMap = ST.getSquadMap();

    const stepBadge = `<div class="chip-row">
      <span class="chip ${draft.step === 1 ? 'active' : ''}" style="cursor:default">1. Personel (${draft.selectedIds.size})</span>
      <span class="chip ${draft.step === 2 ? 'active' : ''}" style="cursor:default">2. Görev & Detay</span>
      <span class="chip ${draft.step === 3 ? 'active' : ''}" style="cursor:default">3. Çakışma & Kayıt</span>
    </div>`;

    let body = '';
    let step1Groups = [];
    if (draft.step === 1) {
      const s1 = STEPS.buildStep1Html(draft, activeP, squads, sqMap);
      body = s1.html;
      step1Groups = s1.groups;
    } else if (draft.step === 2) {
      body = STEPS.buildStep2Html(draft, activeP, sqMap, effectiveDuty);
    } else {
      body = STEPS.buildStep3Html(draft, st, activeP, effectiveDuty);
    }

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="af-back-home">←</button>
          <div>
            <h1 class="page-title">Faaliyet Çizelgesi</h1>
            <div class="page-sub">${DOM.esc(DOM.fmtDateTr(draft.date))}</div>
          </div>
        </div>
        ${stepBadge}
      </div>
      ${body}
    `;

    root.querySelector('#af-back-home').onclick = () => app.back();
    if (draft.step === 1) {
      root.querySelector('#af-search').oninput = (e) => {
        draft.search = e.target.value;
        const { q: nextQ, groups: nextGroups } = STEPS.computeStep1Groups(draft, activeP, squads, sqMap);
        const groupsEl = root.querySelector('#af-groups');
        if (groupsEl) {
          groupsEl.innerHTML = STEPS.buildStep1GroupsHtml(draft, nextGroups, nextQ);
          bindStep1GroupsEvents(root, app, nextGroups);
        }
      };
      root.querySelector('#af-bulk-btn').onclick = () => window.NizamModals.openBulkImport(app, draft.date);
      root.querySelectorAll('[data-flt]').forEach((el) => { el.onclick = () => { draft.filter = el.dataset.flt; render(root, app); }; });
      bindStep1GroupsEvents(root, app, step1Groups);
      root.querySelector('#af-clear-sel')?.addEventListener('click', () => { draft.selectedIds.clear(); render(root, app); });
      root.querySelector('#af-next-2').onclick = () => { draft.step = 2; render(root, app); };
    } else if (draft.step === 2) {
      bindStep2Events(root, app);
    } else {
      bindStep3Events(root, app, activeP);
    }
  }

  return { render };
})();
