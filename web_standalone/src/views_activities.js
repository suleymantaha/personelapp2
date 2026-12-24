window.NizamViews = window.NizamViews || {};

window.NizamViews.activities = (root, app) => {
  const st = window.NizamStore.getState();
  const mode = app.ui.actMode || 'wizard'; // 'wizard' | 'archive'
  const date = app.ui.activityDate || window.NizamStore.todayIso();
  app.ui.activityDate = date;

  if (!app.ui.wiz) {
    app.ui.wiz = { step: 1, filter: 'all', search: '', selected: new Set(), openTeams: new Set(), editId: null, name: '', commonDuty: 'GÖREVLİ', perPerson: {} };
  }
  const wiz = app.ui.wiz;
  const activePeople = window.NizamStore.sortPersonnel(st.tables.personnel.filter((p) => p.aktif !== false));
  const pMap = new Map(activePeople.map((p) => [p.id, p]));
  const sMap = new Map(st.tables.squads.map((s) => [s.id, s.timAdi]));
  const dayActs = st.tables.activities.filter((a) => a.tarih === date);
  const dayActIds = new Set(dayActs.map((a) => a.id));
  const assignedToday = new Set(st.tables.assignments.filter((a) => dayActIds.has(a.faaliyetId)).map((a) => a.personelId));

  root.innerHTML = `
    <div class="page-head">
      <div class="page-head-title">
        <button class="btn btn-sm" data-back>← Ana Sayfa</button>
        <h2>Faaliyet Çizelgesi</h2>
      </div>
      <div class="page-actions">
        <div class="tabs" style="grid-column:1/-1">
          <button class="tab-btn ${mode === 'wizard' ? 'active' : ''}" data-amode="wizard">➕ Yeni Kart (${wiz.step}/3)</button>
          <button class="tab-btn ${mode === 'archive' ? 'active' : ''}" data-amode="archive">🗂 Günlük Arşiv (${dayActs.length})</button>
        </div>
      </div>
    </div>
    <div id="act-body"></div>
  `;

  root.querySelector('[data-back]').addEventListener('click', () => app.navigate('dashboard'));
  root.querySelectorAll('[data-amode]').forEach((b) => b.addEventListener('click', () => {
    app.ui.actMode = b.getAttribute('data-amode');
    app.render();
  }));

  const body = root.querySelector('#act-body');
  if (mode === 'archive') return renderArchive(body);
  if (wiz.step === 1) return renderStep1(body);
  if (wiz.step === 2) return renderStep2(body);
  return renderStep3(body);

  function renderStep1(host) {
    const q = (wiz.search || '').trim().toLowerCase();
    const filtered = activePeople.filter((p) => {
      if (wiz.filter === 'selected' && !wiz.selected.has(p.id)) return false;
      if (wiz.filter === 'unassigned' && assignedToday.has(p.id)) return false;
      if (wiz.filter === 'noteam' && p.timId != null) return false;
      if (q && !`${p.rutbe} ${p.adSoyad} ${p.birlik || ''}`.toLowerCase().includes(q)) return false;
      return true;
    });

    const groups = st.tables.squads
      .map((sq) => ({ id: sq.id, name: sq.timAdi, members: filtered.filter((p) => p.timId === sq.id) }))
      .filter((g) => g.members.length > 0);
    const noteam = filtered.filter((p) => p.timId == null || !sMap.has(p.timId));
    if (noteam.length) groups.push({ id: -1, name: 'Bağımsız / Tim Dışı', members: noteam });

    host.innerHTML = `
      <div class="card mb-12">
        <input class="input mb-12" id="wiz-search" placeholder="Personel veya birlik ara..." value="${app.esc(wiz.search)}" />
        <div class="row">
          ${[
            ['all', 'Hepsi'], ['selected', `Seçilenler (${wiz.selected.size})`],
            ['unassigned', 'Atanmayanlar'], ['noteam', 'Timsiz'],
          ].map(([k, lbl]) => `<button class="btn btn-sm ${wiz.filter === k ? 'btn-primary' : ''}" data-wfilt="${k}">${lbl}</button>`).join('')}
        </div>
      </div>

      ${activePeople.length === 0 ? '<div class="card">Görevlendirilecek kayıtlı personel bulunamadı. Önce Personel & Tim ekranından personel ekleyin.</div>' : `
        <div class="stack mb-12">
          ${groups.map((g) => {
            const allSel = g.members.every((m) => wiz.selected.has(m.id));
            const open = wiz.openTeams.has(g.id) || q.length > 0;
            return `
              <div class="accordion">
                <div class="accordion-head" style="cursor:pointer" data-wopen="${g.id}">
                  <div class="row" style="gap:8px">
                    <input type="checkbox" data-team-chk="${g.id}" ${allSel ? 'checked' : ''} style="width:18px;height:18px" />
                    <span>${app.esc(g.name)}</span>
                  </div>
                  <span class="pill pill-primary">${g.members.filter((m) => wiz.selected.has(m.id)).length}/${g.members.length} ${open ? '▲' : '▼'}</span>
                </div>
                ${open ? `
                  <div class="accordion-body stack" style="gap:6px">
                    ${g.members.map((p) => `
                      <label class="row-between mcard" style="cursor:pointer">
                        <span class="row" style="gap:8px">
                          <input type="checkbox" data-p-chk="${p.id}" ${wiz.selected.has(p.id) ? 'checked' : ''} style="width:18px;height:18px" />
                          <span><strong>${app.esc(p.rutbe)}</strong> ${app.esc(p.adSoyad)}</span>
                        </span>
                        ${assignedToday.has(p.id) ? '<span class="pill pill-warning">Bugün görevli</span>' : ''}
                      </label>
                    `).join('')}
                  </div>
                ` : ''}
              </div>
            `;
          }).join('')}
        </div>
      `}

      <div class="card row-between">
        <div><strong>${wiz.selected.size} personel seçildi</strong><div class="muted">Tim onay kutusuyla tüm timi seçebilirsiniz.</div></div>
        <button class="btn btn-primary" id="btn-wiz-next" ${wiz.selected.size ? '' : 'disabled'}>Devam (${wiz.selected.size}) →</button>
      </div>
    `;

    const sEl = host.querySelector('#wiz-search');
    sEl.addEventListener('input', (e) => {
      wiz.search = e.target.value; app.render();
      const n = document.getElementById('wiz-search');
      if (n) { n.focus(); n.setSelectionRange(n.value.length, n.value.length); }
    });
    host.querySelectorAll('[data-wfilt]').forEach((b) => b.addEventListener('click', () => { wiz.filter = b.getAttribute('data-wfilt'); app.render(); }));
    host.querySelectorAll('[data-team-chk]').forEach((chk) => {
      chk.addEventListener('click', (e) => {
        e.stopPropagation();
        const gid = Number(chk.getAttribute('data-team-chk'));
        const g = groups.find((x) => x.id === gid);
        if (!g) return;
        g.members.forEach((m) => (chk.checked ? wiz.selected.add(m.id) : wiz.selected.delete(m.id)));
        app.render();
      });
    });
    host.querySelectorAll('[data-wopen]').forEach((hd) => hd.addEventListener('click', () => {
      const gid = Number(hd.getAttribute('data-wopen'));
      wiz.openTeams.has(gid) ? wiz.openTeams.delete(gid) : wiz.openTeams.add(gid);
      app.render();
    }));
    host.querySelectorAll('[data-p-chk]').forEach((chk) => chk.addEventListener('change', () => {
      const pid = Number(chk.getAttribute('data-p-chk'));
      chk.checked ? wiz.selected.add(pid) : wiz.selected.delete(pid);
      app.render();
    }));
    host.querySelector('#btn-wiz-next').addEventListener('click', () => { wiz.step = 2; app.render(); });
  }

  function renderStep2(host) {
    const chosen = [...wiz.selected].map((id) => pMap.get(id)).filter(Boolean);
    host.innerHTML = `
      <div class="card mb-12">
        <div class="grid-2">
          <div class="field"><label>Tarih</label><input class="input" type="date" id="w2-date" value="${app.esc(date)}" /></div>
          <div class="field"><label>Faaliyet Adı *</label><input class="input" id="w2-name" value="${app.esc(wiz.name)}" placeholder="Örn: Heybet" /></div>
        </div>
        <div class="row mb-12">
          ${window.NizamI18n.activityPresets.map((p) => `<button class="btn btn-sm ${wiz.name === p ? 'btn-primary' : ''}" data-preset="${app.esc(p)}">${app.esc(p)}</button>`).join('')}
        </div>
        <div class="field" style="margin:0">
          <label>Ortak Görev / İzin Türü (18 Resmi Tür)</label>
          <div class="row">
            <select class="input" id="w2-duty" style="flex:1">
              ${window.NizamI18n.dutyTypes.map((d) => `<option value="${app.esc(d.code)}" ${wiz.commonDuty === d.code ? 'selected' : ''}>${app.esc(d.code)}</option>`).join('')}
            </select>
            <button class="btn btn-sm" id="w2-apply-all">Tümüne Uygula</button>
          </div>
        </div>
      </div>

      <div class="card mb-12">
        <div class="row-between mb-12">
          <strong>Seçilen Personeller (${chosen.length})</strong>
          <span class="muted">Kişiye özel görev veya not değiştirebilirsiniz</span>
        </div>
        <div class="stack" style="gap:8px">
          ${chosen.map((p) => {
            const ov = wiz.perPerson[p.id] || { duty: wiz.commonDuty, note: '' };
            return `
              <div class="mcard">
                <div class="mcard-top">
                  <div class="mcard-name">${app.esc(p.rutbe)} ${app.esc(p.adSoyad)}</div>
                  <span class="pill">${app.esc(p.timId != null ? (sMap.get(p.timId) || '') : 'Timsiz')}</span>
                </div>
                <div class="grid-2 mt-12">
                  <select class="input" data-pduty="${p.id}">
                    ${window.NizamI18n.dutyTypes.map((d) => `<option value="${app.esc(d.code)}" ${ov.duty === d.code ? 'selected' : ''}>${app.esc(d.code)}</option>`).join('')}
                  </select>
                  <input class="input" data-pnote="${p.id}" placeholder="Açıklama (isteğe bağlı)" value="${app.esc(ov.note || '')}" />
                </div>
              </div>
            `;
          }).join('')}
        </div>
      </div>

      <div class="card row-between">
        <button class="btn" id="btn-w2-back">← Personel Seçimi</button>
        <button class="btn btn-primary" id="btn-w2-preview">Önizle ve Kaydet (${chosen.length}) →</button>
      </div>
    `;

    host.querySelector('#w2-date').addEventListener('change', (e) => { app.ui.activityDate = e.target.value; });
    host.querySelector('#w2-name').addEventListener('input', (e) => { wiz.name = e.target.value; });
    host.querySelectorAll('[data-preset]').forEach((b) => b.addEventListener('click', () => { wiz.name = b.getAttribute('data-preset'); app.render(); }));
    host.querySelector('#w2-duty').addEventListener('change', (e) => { wiz.commonDuty = e.target.value; });
    host.querySelector('#w2-apply-all').addEventListener('click', () => {
      chosen.forEach((p) => { wiz.perPerson[p.id] = { ...(wiz.perPerson[p.id] || {}), duty: wiz.commonDuty }; });
      app.toast('Ortak görev tüm seçilenlere uygulandı.', 'ok');
      app.render();
    });
    host.querySelectorAll('[data-pduty]').forEach((sel) => sel.addEventListener('change', () => {
      const id = Number(sel.getAttribute('data-pduty'));
      wiz.perPerson[id] = { ...(wiz.perPerson[id] || {}), duty: sel.value };
    }));
    host.querySelectorAll('[data-pnote]').forEach((inp) => inp.addEventListener('input', () => {
      const id = Number(inp.getAttribute('data-pnote'));
      wiz.perPerson[id] = { ...(wiz.perPerson[id] || { duty: wiz.commonDuty }), note: inp.value };
    }));
    host.querySelector('#btn-w2-back').addEventListener('click', () => { wiz.step = 1; app.render(); });
    host.querySelector('#btn-w2-preview').addEventListener('click', () => {
      if (!wiz.name.trim()) return app.toast(window.NizamI18n.msg.activityNameRequired, 'warn');
      wiz.step = 3; app.render();
    });
  }

  function renderStep3(host) {
    const chosen = [...wiz.selected].map((id) => pMap.get(id)).filter(Boolean);
    const byTeam = new Map();
    chosen.forEach((p) => {
      const t = p.timId != null ? (sMap.get(p.timId) || 'Timsiz') : 'Timsiz';
      if (!byTeam.has(t)) byTeam.set(t, []);
      byTeam.get(t).push(p);
    });
    host.innerHTML = `
      <div class="card mb-12">
        <h3 style="margin-top:0">Görevlendirme Önizlemesi</h3>
        <div class="row mb-12">
          <span class="pill pill-primary">${app.esc(wiz.name)}</span>
          <span class="pill">${app.esc(window.NizamRoster.fmtTrDate(date))}</span>
          <span class="pill pill-success">${chosen.length} Personel</span>
        </div>
        <div class="stack">
          ${[...byTeam.entries()].map(([team, members]) => `
            <div class="mcard">
              <div class="mcard-name">${app.esc(team)} · ${members.length} kişi</div>
              <div class="mcard-meta">${members.map((p) => `${app.esc(p.rutbe)} ${app.esc(p.adSoyad)} (${app.esc((wiz.perPerson[p.id]?.duty) || wiz.commonDuty)})`).join(' · ')}</div>
            </div>
          `).join('')}
        </div>
      </div>
      <div class="card row-between">
        <button class="btn" id="btn-w3-back">← Geri Dön ve Düzelt</button>
        <button class="btn btn-primary" id="btn-w3-save">✓ Onayla ve Kaydet</button>
      </div>
    `;
    host.querySelector('#btn-w3-back').addEventListener('click', () => { wiz.step = 2; app.render(); });
    host.querySelector('#btn-w3-save').addEventListener('click', () => {
      const rows = chosen.map((p) => ({
        personelId: p.id,
        gorevVeyaIzin: (wiz.perPerson[p.id]?.duty) || wiz.commonDuty,
        aciklama: wiz.perPerson[p.id]?.note || '',
      }));
      window.NizamStore.saveActivity({ id: wiz.editId, faaliyetAdi: wiz.name.trim(), tarih: date }, rows);
      app.ui.wiz = null;
      app.ui.actMode = 'archive';
      app.toast(window.NizamI18n.msg.saved, 'ok');
      app.render();
    });
  }

  function renderArchive(host) {
    host.innerHTML = `
      <div class="card mb-12 row-between">
        <div class="date-nav">
          <button class="btn btn-sm" id="arch-prev">◀</button>
          <input class="input date-input" type="date" id="arch-date" value="${app.esc(date)}" />
          <button class="btn btn-sm" id="arch-next">▶</button>
        </div>
        <button class="btn btn-primary btn-sm" id="arch-to-output">🖨 Çıktı Merkezi →</button>
      </div>
      ${dayActs.length === 0 ? `<div class="card">${app.esc(window.NizamRoster.fmtTrDate(date))} tarihinde kayıtlı faaliyet kartı yok.</div>` : `
        <div class="stack">
          ${dayActs.map((act) => {
            const asgs = st.tables.assignments.filter((a) => a.faaliyetId === act.id);
            return `
              <div class="card">
                <div class="row-between mb-12">
                  <div class="row"><strong style="font-size:15.5px">${app.esc(act.faaliyetAdi)}</strong><span class="pill pill-primary">${asgs.length} Kişi</span></div>
                  <div class="action-grid">
                    <button class="btn btn-sm" data-out-act="${act.id}">🖨 Çıktı Al</button>
                    <button class="btn btn-sm" data-edit-act="${act.id}">Düzenle</button>
                    <button class="btn btn-sm btn-danger" data-del-act="${act.id}">Sil</button>
                  </div>
                </div>
                <div class="mobile-cards" style="display:flex">
                  ${asgs.map((a, idx) => {
                    const p = pMap.get(a.personelId);
                    const info = window.NizamStore.dutyInfo(a.gorevVeyaIzin);
                    return `<div class="mcard"><div class="mcard-top"><div class="mcard-name">${idx + 1}. ${app.esc(p ? `${p.rutbe} ${p.adSoyad}` : `#${a.personelId}`)}</div><span class="pill ${info.cls}">${app.esc(a.gorevVeyaIzin)}</span></div>${a.aciklama ? `<div class="mcard-meta">${app.esc(a.aciklama)}</div>` : ''}</div>`;
                  }).join('')}
                </div>
              </div>
            `;
          }).join('')}
        </div>
      `}
    `;
    const shift = (d) => { const x = new Date(`${date}T12:00:00`); x.setDate(x.getDate() + d); app.ui.activityDate = x.toISOString().slice(0, 10); app.render(); };
    host.querySelector('#arch-prev').addEventListener('click', () => shift(-1));
    host.querySelector('#arch-next').addEventListener('click', () => shift(1));
    host.querySelector('#arch-date').addEventListener('change', (e) => { app.ui.activityDate = e.target.value; app.render(); });
    host.querySelector('#arch-to-output').addEventListener('click', () => { app.ui.outputDate = date; app.navigate('output'); });
    host.querySelectorAll('[data-out-act]').forEach((b) => b.addEventListener('click', () => {
      app.ui.outputDate = date;
      app.ui.outputSelected = new Set([Number(b.getAttribute('data-out-act'))]);
      app.navigate('output');
    }));
    host.querySelectorAll('[data-del-act]').forEach((b) => b.addEventListener('click', () => {
      window.NizamStore.deleteActivity(Number(b.getAttribute('data-del-act')));
      app.toast(window.NizamI18n.msg.deleted, 'ok');
      app.render();
    }));
    host.querySelectorAll('[data-edit-act]').forEach((b) => b.addEventListener('click', () => {
      const id = Number(b.getAttribute('data-edit-act'));
      const act = st.tables.activities.find((a) => a.id === id);
      const asgs = st.tables.assignments.filter((a) => a.faaliyetId === id);
      if (!act) return;
      const perPerson = {};
      asgs.forEach((a) => { perPerson[a.personelId] = { duty: a.gorevVeyaIzin, note: a.aciklama || '' }; });
      app.ui.wiz = { step: 2, filter: 'all', search: '', selected: new Set(asgs.map((a) => a.personelId)), openTeams: new Set(), editId: act.id, name: act.faaliyetAdi, commonDuty: asgs[0]?.gorevVeyaIzin || 'GÖREVLİ', perPerson };
      app.ui.actMode = 'wizard';
      app.render();
    }));
  }
};
