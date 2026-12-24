window.NizamViews = window.NizamViews || {};

window.NizamViews.activities = (root, app) => {
  const st = window.NizamStore.getState();
  const date = app.ui.activityDate || window.NizamStore.todayIso();
  app.ui.activityDate = date;

  const dayActs = st.tables.activities.filter((a) => a.tarih === date);
  const pMap = new Map(st.tables.personnel.map((p) => [p.id, p]));
  const sMap = new Map(st.tables.squads.map((s) => [s.id, s.timAdi]));

  root.innerHTML = `
    <div class="page-head">
      <div class="page-head-title">
        <button class="btn btn-sm" data-back>← Ana Sayfa</button>
        <h2>Faaliyet Çizelgesi</h2>
      </div>
      <div class="page-actions">
        <div class="date-nav">
          <button class="btn btn-sm" id="btn-prev-day">◀</button>
          <input class="input date-input" type="date" id="inp-act-date" value="${app.esc(date)}" />
          <button class="btn btn-sm" id="btn-next-day">▶</button>
        </div>
        <button class="btn btn-primary btn-full" id="btn-new-act">+ Yeni Faaliyet</button>
      </div>
    </div>

    ${dayActs.length === 0 ? `
      <div class="card" style="text-align:center;padding:32px">
        <div style="font-size:16px;font-weight:700">${app.esc(date)} tarihine ait faaliyet kartı yok.</div>
        <div class="muted mt-12">Yeni faaliyet ekleyip personel görevlendirmesi yapabilirsiniz.</div>
      </div>
    ` : `
      <div class="stack">
        ${dayActs.map((act) => {
          const asgs = st.tables.assignments.filter((a) => a.faaliyetId === act.id);
          return `
            <div class="card">
              <div class="row-between mb-12">
                <div class="row" style="gap:8px">
                  <strong style="font-size:15.5px">${app.esc(act.faaliyetAdi)}</strong>
                  <span class="pill pill-primary">${asgs.length} Personel</span>
                </div>
                <div class="action-grid">
                  <button class="btn btn-sm" data-print-act="${act.id}">🖨 A4 Yazdır</button>
                  <button class="btn btn-sm" data-xls-act="${act.id}">📊 Excel (.xls)</button>
                  <button class="btn btn-sm" data-edit-act="${act.id}">Düzenle</button>
                  <button class="btn btn-sm btn-danger" data-del-act="${act.id}">Sil</button>
                </div>
              </div>
              <div class="table-wrap desktop-table">
                <table>
                  <thead><tr><th>#</th><th>Tim</th><th>Rütbe</th><th>Ad Soyad</th><th>Durum</th><th>Açıklama</th></tr></thead>
                  <tbody>
                    ${asgs.map((a, idx) => {
                      const p = pMap.get(a.personelId);
                      const info = window.NizamStore.dutyInfo(a.gorevVeyaIzin);
                      const unit = a.gorevTimAdi || (p && p.timId != null ? sMap.get(p.timId) : '') || '-';
                      return `<tr>
                        <td>${idx + 1}</td>
                        <td>${app.esc(unit)}</td>
                        <td><strong>${app.esc(p ? p.rutbe : '-')}</strong></td>
                        <td>${app.esc(p ? p.adSoyad : `#${a.personelId}`)}</td>
                        <td><span class="pill ${info.cls}">${app.esc(a.gorevVeyaIzin)}</span></td>
                        <td>${app.esc(a.aciklama || '-')}</td>
                      </tr>`;
                    }).join('')}
                  </tbody>
                </table>
              </div>
              <div class="mobile-cards">
                ${asgs.map((a, idx) => {
                  const p = pMap.get(a.personelId);
                  const info = window.NizamStore.dutyInfo(a.gorevVeyaIzin);
                  const unit = a.gorevTimAdi || (p && p.timId != null ? sMap.get(p.timId) : '') || '-';
                  return `<div class="mcard">
                    <div class="mcard-top">
                      <div class="mcard-name">${idx + 1}. ${app.esc(p ? `${p.rutbe} ${p.adSoyad}` : `#${a.personelId}`)}</div>
                      <span class="pill ${info.cls}">${app.esc(a.gorevVeyaIzin)}</span>
                    </div>
                    <div class="mcard-meta">${app.esc(unit)}${a.aciklama ? ` · ${app.esc(a.aciklama)}` : ''}</div>
                  </div>`;
                }).join('')}
              </div>
            </div>
          `;
        }).join('')}
      </div>
    `}
  `;

  root.querySelector('[data-back]').addEventListener('click', () => app.navigate('dashboard'));
  root.querySelector('#inp-act-date').addEventListener('change', (e) => {
    app.ui.activityDate = e.target.value;
    app.render();
  });
  const shiftDay = (delta) => {
    const d = new Date(`${date}T12:00:00`);
    d.setDate(d.getDate() + delta);
    app.ui.activityDate = d.toISOString().slice(0, 10);
    app.render();
  };
  root.querySelector('#btn-prev-day').addEventListener('click', () => shiftDay(-1));
  root.querySelector('#btn-next-day').addEventListener('click', () => shiftDay(1));
  root.querySelector('#btn-new-act').addEventListener('click', () => openActivityModal(app, null, date));

  root.querySelectorAll('[data-edit-act]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const id = Number(btn.getAttribute('data-edit-act'));
      const act = st.tables.activities.find((a) => a.id === id);
      if (act) openActivityModal(app, act, act.tarih);
    });
  });
  root.querySelectorAll('[data-del-act]').forEach((btn) => {
    btn.addEventListener('click', () => {
      window.NizamStore.deleteActivity(Number(btn.getAttribute('data-del-act')));
      app.toast(window.NizamI18n.msg.deleted, 'ok');
      app.render();
    });
  });
  root.querySelectorAll('[data-xls-act]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const id = Number(btn.getAttribute('data-xls-act'));
      const act = st.tables.activities.find((a) => a.id === id);
      const asgs = st.tables.assignments.filter((a) => a.faaliyetId === id);
      if (act) {
        window.NizamExporters.exportActivityExcel(act, asgs, st);
        app.toast(window.NizamI18n.msg.excelDownloaded, 'ok');
      }
    });
  });
  root.querySelectorAll('[data-print-act]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const id = Number(btn.getAttribute('data-print-act'));
      const act = st.tables.activities.find((a) => a.id === id);
      const asgs = st.tables.assignments.filter((a) => a.faaliyetId === id);
      if (!act) return;
      const rows = asgs.map((a, idx) => {
        const p = pMap.get(a.personelId);
        const unit = a.gorevTimAdi || (p && p.timId != null ? sMap.get(p.timId) : '') || '';
        return `<tr><td>${idx + 1}</td><td>${app.esc(unit)}</td><td>${app.esc(p?.rutbe || '')}</td><td>${app.esc(p?.adSoyad || '')}</td><td>${app.esc(a.gorevVeyaIzin)}</td><td>${app.esc(a.aciklama || '')}</td></tr>`;
      }).join('');
      window.NizamExporters.printHtml(
        `${app.esc(act.tarih)} · ${app.esc(act.faaliyetAdi)} PERSONEL LİSTESİ`,
        `<table><thead><tr><th>S.NU</th><th>TİM</th><th>RÜTBE</th><th>ADI SOYADI</th><th>GÖREV</th><th>AÇIKLAMA</th></tr></thead><tbody>${rows}</tbody></table>`,
      );
    });
  });

  function openActivityModal(appRef, existing, targetDate) {
    const cur = window.NizamStore.getState();
    const people = window.NizamStore.sortPersonnel(cur.tables.personnel.filter((p) => p.aktif !== false));
    const existingAsgs = existing ? cur.tables.assignments.filter((a) => a.faaliyetId === existing.id) : [];
    const selectedSet = new Set(existingAsgs.map((a) => a.personelId));
    const defaultDuty = existingAsgs[0]?.gorevVeyaIzin || 'GÖREVLİ';
    const defaultNote = existingAsgs[0]?.aciklama || '';

    appRef.openModal(existing ? 'Faaliyet Düzenle' : 'Yeni Faaliyet Kartı', `
      <div class="grid-2">
        <div class="field"><label>Faaliyet Adı *</label><input class="input" id="fa-ad" value="${appRef.esc(existing?.faaliyetAdi || '')}" placeholder="Örn: Heybet / Devriye" /></div>
        <div class="field"><label>Tarih</label><input class="input" type="date" id="fa-tarih" value="${appRef.esc(targetDate)}" /></div>
      </div>
      <div class="grid-2">
        <div class="field">
          <label>Ortak Görev / İzin Türü</label>
          <select class="input" id="fa-gorev">
            ${window.NizamI18n.dutyTypes.map((d) => `<option value="${d.code}" ${defaultDuty === d.code ? 'selected' : ''}>${d.code}</option>`).join('')}
          </select>
        </div>
        <div class="field"><label>Açıklama (İsteğe bağlı)</label><input class="input" id="fa-not" value="${appRef.esc(defaultNote)}" /></div>
      </div>
      <div class="field">
        <div class="row-between mb-12">
          <label style="margin:0">Personel Seçimi (${people.length} kişi)</label>
          <button class="btn btn-sm" type="button" id="fa-sel-all">Tümünü Seç / Bırak</button>
        </div>
        <div style="max-height:220px;overflow-y:auto;border:1px solid var(--border);border-radius:10px;padding:8px">
          ${people.length === 0 ? '<div class="muted">Önce Personel & Tim ekranından personel ekleyin.</div>' : people.map((p) => `
            <label style="display:flex;align-items:center;gap:8px;padding:4px 2px;cursor:pointer">
              <input type="checkbox" class="fa-chk" value="${p.id}" ${selectedSet.has(p.id) ? 'checked' : ''} />
              <span><strong>${appRef.esc(p.rutbe)}</strong> ${appRef.esc(p.adSoyad)}</span>
            </label>
          `).join('')}
        </div>
      </div>
      <div class="row" style="justify-content:flex-end">
        <button class="btn" data-close-modal>İptal</button>
        <button class="btn btn-primary" id="btn-save-act">Kaydet</button>
      </div>
    `, (modal) => {
      modal.querySelector('#fa-sel-all').addEventListener('click', () => {
        const boxes = [...modal.querySelectorAll('.fa-chk')];
        const allChecked = boxes.length > 0 && boxes.every((b) => b.checked);
        boxes.forEach((b) => { b.checked = !allChecked; });
      });
      modal.querySelector('#btn-save-act').addEventListener('click', () => {
        const faaliyetAdi = modal.querySelector('#fa-ad').value.trim();
        const tarih = modal.querySelector('#fa-tarih').value;
        const gorevVeyaIzin = modal.querySelector('#fa-gorev').value;
        const aciklama = modal.querySelector('#fa-not').value.trim();
        const chosen = [...modal.querySelectorAll('.fa-chk:checked')].map((b) => Number(b.value));
        if (!faaliyetAdi) return appRef.toast(window.NizamI18n.msg.activityNameRequired, 'warn');
        if (!chosen.length) return appRef.toast(window.NizamI18n.msg.selectAtLeastOne, 'warn');
        window.NizamStore.saveActivity(
          { id: existing?.id, faaliyetAdi, tarih },
          chosen.map((personelId) => ({ personelId, gorevVeyaIzin, aciklama })),
        );
        appRef.ui.activityDate = tarih;
        appRef.closeModal();
        appRef.toast(window.NizamI18n.msg.saved, 'ok');
        appRef.render();
      });
    });
  }
};
