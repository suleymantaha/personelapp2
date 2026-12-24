window.NizamViews = window.NizamViews || {};

window.NizamViews.personnel = (root, app) => {
  const st = window.NizamStore.getState();
  const query = (app.ui.personnelSearch || '').trim().toLowerCase();
  const openTeams = app.ui.openTeams || new Set();
  app.ui.openTeams = openTeams;

  const all = window.NizamStore.sortPersonnel(st.tables.personnel.filter((p) => p.aktif !== false));
  const filtered = query
    ? all.filter((p) => `${p.rutbe} ${p.adSoyad} ${p.birlik || ''} ${p.telefon || ''}`.toLowerCase().includes(query))
    : all;

  const groups = st.tables.squads.map((sq) => ({
    id: sq.id,
    name: sq.timAdi,
    members: filtered.filter((p) => p.timId === sq.id),
  }));
  const unassigned = filtered.filter((p) => p.timId == null || !st.tables.squads.some((s) => s.id === p.timId));
  if (unassigned.length > 0) {
    groups.push({ id: -1, name: 'Bağımsız / Tim Dışı', members: unassigned });
  }

  root.innerHTML = `
    <div class="page-head">
      <div class="page-head-title">
        <button class="btn btn-sm" data-back>← Ana Sayfa</button>
        <h2>Personel ve Timler <span class="pill pill-primary">${all.length} Kişi</span></h2>
      </div>
      <div class="page-actions">
        <button class="btn btn-sm" id="btn-add-squad">+ Yeni Tim</button>
        <button class="btn btn-sm" id="btn-bulk-add">📋 Toplu Ekle</button>
        <button class="btn btn-primary btn-full" id="btn-add-person">+ Personel Ekle</button>
      </div>
    </div>

    <div class="card mb-12">
      <input class="input" id="inp-person-search" placeholder="Ad soyad, rütbe, birlik veya telefon ara..." value="${app.esc(app.ui.personnelSearch || '')}" />
    </div>

    <div class="stack">
      ${groups.map((g) => {
        const isOpen = openTeams.has(g.id) || (query.length > 0 && g.members.length > 0);
        return `
          <div class="accordion">
            <button class="accordion-head" data-toggle-team="${g.id}">
              <span>${app.esc(g.name)}</span>
              <span class="pill ${g.members.length ? 'pill-primary' : ''}">${g.members.length} personel ${isOpen ? '▲' : '▼'}</span>
            </button>
            ${isOpen ? `
              <div class="accordion-body">
                ${g.members.length === 0 ? '<div class="muted">Bu timde kayıtlı personel yok.</div>' : `
                  <div class="table-wrap desktop-table">
                    <table>
                      <thead><tr><th>#</th><th>Rütbe</th><th>Ad Soyad</th><th>Birlik</th><th>Telefon</th><th>İşlem</th></tr></thead>
                      <tbody>
                        ${g.members.map((p, idx) => `
                          <tr>
                            <td>${idx + 1}</td>
                            <td><strong>${app.esc(p.rutbe)}</strong></td>
                            <td>${app.esc(p.adSoyad)}</td>
                            <td>${app.esc(p.birlik || '-')}</td>
                            <td>${app.esc(p.telefon || '-')}</td>
                            <td>
                              <button class="btn btn-sm" data-edit-person="${p.id}">Düzenle</button>
                              <button class="btn btn-sm btn-danger" data-del-person="${p.id}">Sil</button>
                            </td>
                          </tr>
                        `).join('')}
                      </tbody>
                    </table>
                  </div>
                  <div class="mobile-cards">
                    ${g.members.map((p, idx) => `
                      <div class="mcard">
                        <div class="mcard-top">
                          <div>
                            <div class="mcard-name">${idx + 1}. ${app.esc(p.rutbe)} ${app.esc(p.adSoyad)}</div>
                            <div class="mcard-meta">${app.esc(p.birlik || 'Birlik belirtilmedi')}${p.telefon ? ` · ${app.esc(p.telefon)}` : ''}</div>
                          </div>
                        </div>
                        <div class="mcard-actions">
                          <button class="btn btn-sm" data-edit-person="${p.id}">Düzenle</button>
                          <button class="btn btn-sm btn-danger" data-del-person="${p.id}">Sil</button>
                        </div>
                      </div>
                    `).join('')}
                  </div>
                `}
              </div>
            ` : ''}
          </div>
        `;
      }).join('')}
    </div>
  `;

  root.querySelector('[data-back]').addEventListener('click', () => app.navigate('dashboard'));
  const searchEl = root.querySelector('#inp-person-search');
  searchEl.addEventListener('input', (e) => {
    app.ui.personnelSearch = e.target.value;
    app.render();
    const next = document.getElementById('inp-person-search');
    if (next) { next.focus(); next.setSelectionRange(next.value.length, next.value.length); }
  });

  root.querySelectorAll('[data-toggle-team]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const id = Number(btn.getAttribute('data-toggle-team'));
      if (openTeams.has(id)) openTeams.delete(id);
      else openTeams.add(id);
      app.render();
    });
  });

  root.querySelector('#btn-add-person').addEventListener('click', () => openPersonModal(app, null));
  root.querySelector('#btn-add-squad').addEventListener('click', () => openSquadModal(app));
  root.querySelector('#btn-bulk-add').addEventListener('click', () => openBulkAddModal(app));

  root.querySelectorAll('[data-edit-person]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const id = Number(btn.getAttribute('data-edit-person'));
      const p = st.tables.personnel.find((x) => x.id === id);
      if (p) openPersonModal(app, p);
    });
  });
  root.querySelectorAll('[data-del-person]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const id = Number(btn.getAttribute('data-del-person'));
      window.NizamStore.deletePersonnel(id);
      app.toast(window.NizamI18n.msg.deleted, 'ok');
      app.render();
    });
  });

  function openPersonModal(appRef, person) {
    const squads = window.NizamStore.getState().tables.squads;
    appRef.openModal(person ? 'Personel Düzenle' : 'Yeni Personel Ekle', `
      <div class="field"><label>Ad Soyad *</label><input class="input" id="f-ad" value="${appRef.esc(person?.adSoyad || '')}" /></div>
      <div class="grid-2">
        <div class="field">
          <label>Rütbe *</label>
          <select class="input" id="f-rutbe">
            <option value="">Rütbe Seçiniz</option>
            ${window.NizamI18n.ranks.map((r) => `<option value="${appRef.esc(r)}" ${person?.rutbe === r ? 'selected' : ''}>${appRef.esc(r)}</option>`).join('')}
          </select>
        </div>
        <div class="field">
          <label>Bağlı Olduğu Tim</label>
          <select class="input" id="f-tim">
            <option value="">Bağımsız / Tim Dışı</option>
            ${squads.map((s) => `<option value="${s.id}" ${person?.timId === s.id ? 'selected' : ''}>${appRef.esc(s.timAdi)}</option>`).join('')}
          </select>
        </div>
      </div>
      <div class="grid-2">
        <div class="field"><label>Birlik / Bölük</label><input class="input" id="f-birlik" value="${appRef.esc(person?.birlik || '')}" /></div>
        <div class="field"><label>Telefon</label><input class="input" id="f-tel" value="${appRef.esc(person?.telefon || '')}" /></div>
      </div>
      <div class="row" style="justify-content:flex-end;margin-top:14px">
        <button class="btn" data-close-modal>İptal</button>
        <button class="btn btn-primary" id="btn-save-person">Kaydet</button>
      </div>
    `, (modal) => {
      modal.querySelector('#btn-save-person').addEventListener('click', () => {
        const adSoyad = modal.querySelector('#f-ad').value.trim();
        const rutbe = modal.querySelector('#f-rutbe').value.trim();
        const timVal = modal.querySelector('#f-tim').value;
        const birlik = modal.querySelector('#f-birlik').value.trim();
        const telefon = modal.querySelector('#f-tel').value.trim();
        if (!adSoyad) return appRef.toast(window.NizamI18n.msg.nameRequired, 'warn');
        if (!rutbe) return appRef.toast(window.NizamI18n.msg.rankRequired, 'warn');
        const timId = timVal ? Number(timVal) : null;
        if (person) {
          window.NizamStore.updatePersonnel(person.id, { adSoyad, rutbe, timId, birlik, telefon: telefon || null });
        } else {
          window.NizamStore.addPersonnel({ adSoyad, rutbe, timId, birlik, telefon: telefon || null });
        }
        if (timId != null) openTeams.add(timId);
        appRef.closeModal();
        appRef.toast(window.NizamI18n.msg.saved, 'ok');
        appRef.render();
      });
    });
  }

  function openSquadModal(appRef) {
    appRef.openModal('Yeni Tim Oluştur', `
      <div class="field"><label>Tim Adı *</label><input class="input" id="f-sq-name" placeholder="Örn: 13-B Timi" /></div>
      <div class="row" style="justify-content:flex-end">
        <button class="btn" data-close-modal>İptal</button>
        <button class="btn btn-primary" id="btn-save-sq">Ekle</button>
      </div>
    `, (modal) => {
      modal.querySelector('#btn-save-sq').addEventListener('click', () => {
        const name = modal.querySelector('#f-sq-name').value.trim();
        if (!name) return appRef.toast('Tim adı boş olamaz.', 'warn');
        window.NizamStore.addSquad(name);
        appRef.closeModal();
        appRef.toast(window.NizamI18n.msg.saved, 'ok');
        appRef.render();
      });
    });
  }

  function openBulkAddModal(appRef) {
    const squads = window.NizamStore.getState().tables.squads;
    appRef.openModal('Metinden Toplu Personel Ekle', `
      <div class="field">
        <label>Hedef Tim</label>
        <select class="input" id="f-bulk-tim">
          <option value="">Bağımsız / Tim Dışı</option>
          ${squads.map((s) => `<option value="${s.id}">${appRef.esc(s.timAdi)}</option>`).join('')}
        </select>
      </div>
      <div class="field">
        <label>Her satıra bir personel (Rütbe Ad Soyad veya sadece Ad Soyad)</label>
        <textarea class="input" id="f-bulk-txt" rows="7" placeholder="J.Asb.Üçvş. Ahmet Yılmaz&#10;J.Uzm.Çvş. Mehmet Kaya"></textarea>
      </div>
      <div class="row" style="justify-content:flex-end">
        <button class="btn" data-close-modal>İptal</button>
        <button class="btn btn-primary" id="btn-run-bulk">Toplu Ekle</button>
      </div>
    `, (modal) => {
      modal.querySelector('#btn-run-bulk').addEventListener('click', () => {
        const timVal = modal.querySelector('#f-bulk-tim').value;
        const timId = timVal ? Number(timVal) : null;
        const lines = modal.querySelector('#f-bulk-txt').value.split(/\r?\n/).map((l) => l.trim()).filter(Boolean);
        let added = 0;
        for (const line of lines) {
          const matchedRank = window.NizamI18n.ranks.find((r) => line.startsWith(r + ' '));
          const rutbe = matchedRank || 'J.Uzm.Çvş.';
          const adSoyad = matchedRank ? line.slice(matchedRank.length).trim() : line;
          if (!adSoyad) continue;
          window.NizamStore.addPersonnel({ adSoyad, rutbe, timId, birlik: '' });
          added++;
        }
        if (timId != null && added > 0) openTeams.add(timId);
        appRef.closeModal();
        appRef.toast(`${added} personel eklendi.`, added ? 'ok' : 'warn');
        appRef.render();
      });
    });
  }
};
