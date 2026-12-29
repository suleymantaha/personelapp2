// Nizam Standalone v2 — Personnel & Squads (Flutter PersonnelManagementScreen 1:1)
window.NizamViewPersonnel = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const I18N = window.NizamI18n;
  const PM = window.NizamViewPersonnelModals;

  let searchOpen = false;
  let searchQuery = '';
  let expandedSquads = new Set();
  let orderingMode = false;

  function getTodayLeaveMap(st, today) {
    const map = new Map();
    const actMap = new Map(st.tables.activities.map((a) => [a.id, a]));
    for (const asg of st.tables.assignments) {
      if (asg.durum === 'reddedildi' || DOM.isOperationalDuty(asg.gorevVeyaIzin)) continue;
      const act = actMap.get(asg.faaliyetId);
      if (!act) continue;
      if (DOM.coveredDates(act.tarih, asg.gorevVeyaIzin).includes(today)) {
        map.set(asg.personelId, { type: asg.gorevVeyaIzin, note: asg.aciklama || '' });
      }
    }
    for (const rep of (st.tables.reports || [])) {
      if (DOM.isValidIsoDate(rep.raporBaslangic) && DOM.isValidIsoDate(rep.raporBitis) && rep.raporBaslangic <= today && rep.raporBitis >= today) {
        map.set(rep.personelId, {
          type: rep.raporTuru || 'RAPORLU',
          note: rep.aciklama || '',
          report: rep,
        });
      }
    }
    return map;
  }

  function computeGroups(activeP, squads, isDark) {
    const pal = isDark ? I18N.TEAM_COLORS_DARK : I18N.TEAM_COLORS_LIGHT;
    const q = DOM.normalizeTr(searchQuery);
    const groups = [];
    squads.forEach((sq, idx) => {
      const sqMatch = q && DOM.normalizeTr(sq.timAdi).includes(q);
      const mems = activeP.filter((p) => p.timId === sq.id && (!q || sqMatch || DOM.normalizeTr(`${p.adSoyad} ${p.rutbe} ${p.birlik}`).includes(q)))
        .sort(DOM.comparePersonnelWithinTeam);
      if (!q || sqMatch || mems.length) {
        groups.push({ id: sq.id, name: sq.timAdi, color: pal[Math.abs(sq.id) % pal.length], mems, sqIndex: idx });
      }
    });
    const unassigned = activeP.filter((p) => p.timId == null && (!q || DOM.normalizeTr(`${p.adSoyad} ${p.rutbe} ${p.birlik}`).includes(q)))
      .sort(DOM.comparePersonnelWithinTeam);
    if (unassigned.length) groups.push({ id: 0, name: 'Boşta / Kadro Dışı Personeller', color: pal[0], mems: unassigned, sqIndex: -1 });
    const visibleTotal = groups.reduce((s, g) => s + g.mems.length, 0);
    return { q, groups, visibleTotal };
  }

  function buildListHtml(groups, squads, leaveMap, q) {
    return groups.map((g) => {
      const open = Boolean(q) || expandedSquads.has(g.id);
      return `<div class="acc-card" style="border-color:${g.color}88">
        <div class="acc-hdr" data-sq-hdr="${g.id}" style="background:${g.color}16">
          <div class="row">
            <span style="color:${g.color};font-size:18px">🛡️</span>
            <div>
              <strong>${DOM.esc(g.name)}</strong>
              <div class="muted small">${g.mems.length} personel</div>
            </div>
          </div>
          <div class="row">
            ${orderingMode && g.id !== 0 ? `
              <button class="btn btn-sm btn-icon" data-sq-up="${g.sqIndex}" ${g.sqIndex === 0 ? 'disabled' : ''}>↑</button>
              <button class="btn btn-sm btn-icon" data-sq-dn="${g.sqIndex}" ${g.sqIndex === squads.length - 1 ? 'disabled' : ''}>↓</button>
            ` : `<span class="muted">${open ? '▲' : '▼'}</span>`}
          </div>
        </div>
        ${open ? `<div class="acc-body">
          ${g.mems.map((p, i) => {
            const lv = leaveMap.get(p.id);
            const lvBadge = lv
              ? `<span class="badge ${lv.type === 'RAPORLU' || lv.type === 'SEVK' ? 'badge-danger' : 'badge-leave'}" title="${DOM.esc(lv.note || lv.type)}">${DOM.esc(lv.type)}</span>`
              : '';
            return `<div class="member-row">
            <div class="member-no">${i + 1}.</div>
            <div class="member-info">
              <div class="member-name">${DOM.esc(p.adSoyad)}</div>
              <div class="member-sub">${DOM.esc(p.rutbe)}</div>
            </div>
            ${lvBadge}
            ${orderingMode && g.id !== 0 ? `
              <button class="btn btn-sm btn-icon" data-p-up="${g.id}:${i}" ${i === 0 ? 'disabled' : ''}>↑</button>
              <button class="btn btn-sm btn-icon" data-p-dn="${g.id}:${i}" ${i === g.mems.length - 1 ? 'disabled' : ''}>↓</button>
            ` : `<button class="btn btn-sm btn-icon" data-p-menu="${p.id}">⋮</button>`}
          </div>`;
          }).join('') || '<div class="muted small" style="padding:12px">Bu timde personel yok.</div>'}
        </div>` : ''}
      </div>`;
    }).join('') || `<div class="empty-state">Kriterlere uygun personel bulunamadı.</div>`;
  }

  function bindListEvents(root, app, groups, squads) {
    root.querySelectorAll('[data-sq-hdr]').forEach((el) => {
      el.onclick = (e) => {
        if (e.target.closest('button')) return;
        const id = Number(el.dataset.sqHdr);
        if (expandedSquads.has(id)) expandedSquads.delete(id); else expandedSquads.add(id);
        render(root, app);
      };
    });

    root.querySelectorAll('[data-sq-up],[data-sq-dn]').forEach((btn) => {
      btn.onclick = () => {
        const i = Number(btn.dataset.sqUp ?? btn.dataset.sqDn);
        const j = btn.dataset.sqUp !== undefined ? i - 1 : i + 1;
        const ids = squads.map((s) => s.id);
        [ids[i], ids[j]] = [ids[j], ids[i]];
        ST.saveDisplayOrder(ids, {});
        render(root, app);
      };
    });

    root.querySelectorAll('[data-p-up],[data-p-dn]').forEach((btn) => {
      btn.onclick = () => {
        const [gid, idxStr] = (btn.dataset.pUp ?? btn.dataset.pDn).split(':');
        const g = groups.find((x) => String(x.id) === gid);
        if (!g) return;
        const i = Number(idxStr);
        const j = btn.dataset.pUp !== undefined ? i - 1 : i + 1;
        const pids = g.mems.map((p) => p.id);
        [pids[i], pids[j]] = [pids[j], pids[i]];
        ST.saveDisplayOrder(squads.map((s) => s.id), { [gid]: pids });
        render(root, app);
      };
    });

    root.querySelectorAll('[data-p-menu]').forEach((btn) => {
      btn.onclick = () => {
        const p = ST.getPersonMap().get(Number(btn.dataset.pMenu));
        if (!p) return;
        app.openModal(`${p.rutbe} ${p.adSoyad}`, `
          <button class="btn btn-primary btn-block" id="pm-ed">✏️ Düzenle / Tim Değiştir</button>
          <button class="btn btn-soft btn-block mt-8" id="pm-leave">🏖️ İzin / Rapor Durumu</button>
          <button class="btn btn-soft btn-block mt-8" id="pm-cal">📅 Görev Şeridi & Takvim</button>
          <button class="btn btn-danger btn-block mt-8" id="pm-deact">🚫 Personeli Pasifleştir</button>
        `, (box) => {
          box.querySelector('#pm-ed').onclick = () => { app.closeModal(); PM.openPersonForm(app, p, () => render(root, app)); };
          box.querySelector('#pm-leave').onclick = () => { app.closeModal(); PM.openLeaveModal(app, p, () => render(root, app)); };
          box.querySelector('#pm-cal').onclick = () => {
            app.closeModal();
            window.NizamViewMatrixX?.openPersonnelCalendar?.(app, p, DOM.todayIso().slice(0, 7), () => render(root, app));
          };
          box.querySelector('#pm-deact').onclick = () => {
            if (confirm(`${p.adSoyad} pasifleştirilecektir. Geçmiş görev ve raporları korunur. Devam?`)) {
              ST.deactivatePersonnel(p.id); app.closeModal(); app.toast('Personel pasifleştirildi.', 'ok'); render(root, app);
            }
          };
        });
      };
    });
  }

  function render(root, app, params = {}) {
    const st = ST.get();
    if (params.squadName !== undefined) {
      const targetName = String(params.squadName || '').trim();
      delete params.squadName;
      orderingMode = false;
      if (targetName) {
        searchOpen = true;
        searchQuery = targetName;
        const matched = st.tables.squads.find((s) => DOM.normalizeTr(s.timAdi) === DOM.normalizeTr(targetName))
          || st.tables.squads.find((s) => DOM.normalizeTr(s.timAdi).includes(DOM.normalizeTr(targetName)));
        if (matched) expandedSquads = new Set([matched.id]);
      } else {
        searchOpen = false;
        searchQuery = '';
      }
    }
    if (params.expandAll) {
      delete params.expandAll;
      orderingMode = false;
      searchOpen = false;
      searchQuery = '';
      expandedSquads = new Set(st.tables.squads.map((s) => s.id));
    }
    const openNewModal = params.action === 'new';
    if (openNewModal) delete params.action;
    const today = DOM.todayIso();
    const leaveMap = getTodayLeaveMap(st, today);
    const activeP = ST.getActivePersonnel();
    const squads = DOM.orderDisplaySquads(st.tables.squads);
    const isDark = ST.getTheme() === 'dark';
    const { q, groups, visibleTotal } = computeGroups(activeP, squads, isDark);

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="pm-back">←</button>
          <div>
            <h1 class="page-title">Personel ve Timler</h1>
            <div class="page-sub" id="pm-sub">Personel Listesi (${visibleTotal} Kişi)</div>
          </div>
        </div>
        <div class="page-actions">
          <button class="btn btn-sm btn-icon" id="pm-search-tgl">${searchOpen ? '✕' : '🔍'}</button>
          <button class="btn btn-sm btn-primary" id="pm-add">+ Personel</button>
          <button class="btn btn-sm" id="pm-actions">⋮ İşlemler</button>
        </div>
      </div>

      ${searchOpen ? `<div class="card mb-8"><input class="input" id="pm-search" placeholder="Personel, rütbe veya tim ara..." value="${DOM.esc(searchQuery)}" /></div>` : ''}
      ${orderingMode ? `<div class="card row-between" style="background:var(--primary-soft)">
        <strong>Sıralama Düzenleme Modu</strong>
        <button class="btn btn-sm btn-primary" id="pm-order-done">Sıralamayı Bitir</button>
      </div>` : ''}

      <div class="mt-8" id="pm-list">${buildListHtml(groups, squads, leaveMap, q)}</div>
    `;

    root.querySelector('#pm-back').onclick = () => app.back();
    root.querySelector('#pm-search-tgl').onclick = () => {
      searchOpen = !searchOpen;
      if (searchOpen) orderingMode = false;
      else searchQuery = '';
      render(root, app);
      if (searchOpen) root.querySelector('#pm-search')?.focus();
    };
    if (searchOpen) {
      const inp = root.querySelector('#pm-search');
      if (inp) {
        inp.oninput = (e) => {
          searchQuery = e.target.value;
          const curSt = ST.get();
          const curActiveP = ST.getActivePersonnel();
          const curSquads = DOM.orderDisplaySquads(curSt.tables.squads);
          const curLeaveMap = getTodayLeaveMap(curSt, DOM.todayIso());
          const next = computeGroups(curActiveP, curSquads, ST.getTheme() === 'dark');
          const listEl = root.querySelector('#pm-list');
          const subEl = root.querySelector('#pm-sub');
          if (listEl) {
            listEl.innerHTML = buildListHtml(next.groups, curSquads, curLeaveMap, next.q);
            bindListEvents(root, app, next.groups, curSquads);
          }
          if (subEl) subEl.textContent = `Personel Listesi (${next.visibleTotal} Kişi)`;
        };
      }
    }
    root.querySelector('#pm-order-done')?.addEventListener('click', () => { orderingMode = false; render(root, app); });

    root.querySelector('#pm-add').onclick = () => {
      app.openModal('Personel Ekle', `
        <button class="btn btn-primary btn-block" id="pa-single">👤 Tek Personel Ekle</button>
        <button class="btn btn-soft btn-block mt-8" id="pa-bulk">📋 Metinden Toplu Ekle</button>
      `, (box) => {
        box.querySelector('#pa-single').onclick = () => { app.closeModal(); PM.openPersonForm(app, null, () => render(root, app)); };
        box.querySelector('#pa-bulk').onclick = () => { app.closeModal(); PM.openBulkPersonnelModal(app, () => render(root, app)); };
      });
    };

    root.querySelector('#pm-actions').onclick = () => {
      app.openModal('Yönetim İşlemleri', `
        <button class="btn btn-block" id="pa-squad">🛡️ Yeni Tim Oluştur</button>
        <button class="btn btn-block mt-8" id="pa-phone">📞 Toplu Telefon Ata</button>
        <button class="btn btn-block mt-8" id="pa-order">⇅ Sıralamayı Düzenle</button>
        <button class="btn btn-block mt-8" id="pa-bak">💾 Yedekle ve Geri Yükle</button>
      `, (box) => {
        box.querySelector('#pa-squad').onclick = () => {
          app.closeModal();
          app.openModal('Yeni Tim Oluştur', `
            <div class="field"><label>Tim Adı *</label><input class="input" id="ns-name" placeholder="Örn: 13-B Timi" /></div>
            <button class="btn btn-primary btn-block mt-8" id="ns-save">Oluştur</button>
          `, (sbox) => {
            const inp = sbox.querySelector('#ns-name');
            inp?.focus();
            sbox.querySelector('#ns-save').onclick = () => {
              const name = (inp?.value || '').trim();
              if (!name) { app.toast('Lütfen geçerli bir tim adı giriniz.', 'warn'); return; }
              const added = ST.addSquad(name);
              if (added === null || added === false) { app.toast('Bu tim adı zaten mevcut veya geçersiz.', 'warn'); return; }
              app.closeModal();
              app.toast('Tim eklendi.', 'ok');
              render(root, app);
            };
          });
        };
        box.querySelector('#pa-phone').onclick = () => { app.closeModal(); PM.openBulkPhoneModal(app, () => render(root, app)); };
        box.querySelector('#pa-order').onclick = () => {
          orderingMode = true;
          searchOpen = false;
          searchQuery = '';
          app.closeModal();
          render(root, app);
        };
        box.querySelector('#pa-bak').onclick = () => { app.closeModal(); window.NizamModals.openBackup(app); };
      });
    };

    bindListEvents(root, app, groups, squads);
    if (openNewModal) {
      PM.openPersonForm(app, null, () => render(root, app));
    }
  }

  return { render };
})();
