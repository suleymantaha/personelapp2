// Nizam Standalone v2 — Personnel & Squads (Flutter PersonnelManagementScreen 1:1)
window.NizamViewPersonnel = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const I18N = window.NizamI18n;
  const BP = window.NizamBulkParser;

  let searchOpen = false;
  let searchQuery = '';
  let expandedSquads = new Set();
  let orderingMode = false;

  const LEAVE_TYPES = ['İZİNLİ', 'İSTİRAHATLİ', 'RAPORLU', 'SEVK'];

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
      if (rep.raporBaslangic <= today && rep.raporBitis >= today) {
        map.set(rep.personelId, {
          type: rep.raporTuru || 'RAPORLU',
          note: rep.aciklama || '',
          report: rep,
        });
      }
    }
    return map;
  }

  function render(root, app) {
    const st = ST.get();
    const today = DOM.todayIso();
    const leaveMap = getTodayLeaveMap(st, today);
    const activeP = ST.getActivePersonnel();
    const squads = DOM.orderDisplaySquads(st.tables.squads);
    const isDark = ST.getTheme() === 'dark';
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

    const listHtml = groups.map((g) => {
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

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="pm-back">←</button>
          <div>
            <h1 class="page-title">Personel ve Timler</h1>
            <div class="page-sub">Personel Listesi (${visibleTotal} Kişi)</div>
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

      <div class="mt-8">${listHtml}</div>
    `;

    root.querySelector('#pm-back').onclick = () => app.back();
    root.querySelector('#pm-search-tgl').onclick = () => {
      searchOpen = !searchOpen;
      if (searchOpen) orderingMode = false;
      else searchQuery = '';
      render(root, app);
    };
    if (searchOpen) {
      const inp = root.querySelector('#pm-search');
      inp.focus();
      inp.oninput = (e) => { searchQuery = e.target.value; render(root, app); };
    }
    root.querySelector('#pm-order-done')?.addEventListener('click', () => { orderingMode = false; render(root, app); });

    root.querySelector('#pm-add').onclick = () => {
      app.openModal('Personel Ekle', `
        <button class="btn btn-primary btn-block" id="pa-single">👤 Tek Personel Ekle</button>
        <button class="btn btn-soft btn-block mt-8" id="pa-bulk">📋 Metinden Toplu Ekle</button>
      `, (box) => {
        box.querySelector('#pa-single').onclick = () => { app.closeModal(); openPersonForm(app, null, () => render(root, app)); };
        box.querySelector('#pa-bulk').onclick = () => { app.closeModal(); openBulkPersonnelModal(app, () => render(root, app)); };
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
          const name = prompt('Yeni tim adı:');
          if (name && name.trim()) { ST.addSquad(name.trim()); app.closeModal(); app.toast('Tim eklendi.', 'ok'); render(root, app); }
        };
        box.querySelector('#pa-phone').onclick = () => { app.closeModal(); openBulkPhoneModal(app, () => render(root, app)); };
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
          box.querySelector('#pm-ed').onclick = () => { app.closeModal(); openPersonForm(app, p, () => render(root, app)); };
          box.querySelector('#pm-leave').onclick = () => { app.closeModal(); openLeaveModal(app, p, () => render(root, app)); };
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

  function openLeaveModal(app, person, onDone) {
    const st = ST.get();
    const today = DOM.todayIso();
    const existing = (st.tables.reports || []).find((r) => r.personelId === person.id && r.raporBaslangic <= today && r.raporBitis >= today);
    const curType = existing?.raporTuru || 'İZİNLİ';
    app.openModal(`İzin / Rapor Durumu — ${person.rutbe} ${person.adSoyad}`, `
      <div class="field"><label>Durum Türü</label>
        <select class="select" id="pl-type">
          ${LEAVE_TYPES.map((t) => `<option value="${t}" ${curType === t ? 'selected' : ''}>${t}</option>`).join('')}
        </select>
      </div>
      <div class="grid-2">
        <div class="field"><label>Başlangıç Tarihi</label><input type="date" class="input" id="pl-start" value="${existing?.raporBaslangic || today}" /></div>
        <div class="field"><label>Bitiş Tarihi</label><input type="date" class="input" id="pl-end" value="${existing?.raporBitis || today}" /></div>
      </div>
      <div class="field"><label>Açıklama / Not</label><input class="input" id="pl-note" value="${DOM.esc(existing?.aciklama || '')}" placeholder="İsteğe bağlı açıklama..." /></div>
      <div class="grid-2 mt-8">
        <button class="btn btn-primary" id="pl-save">Kaydet</button>
        <button class="btn btn-danger" id="pl-clear">İzni / Raporu Temizle</button>
      </div>
    `, (box) => {
      box.querySelector('#pl-save').onclick = () => {
        const sVal = box.querySelector('#pl-start').value || today;
        const eVal = box.querySelector('#pl-end').value || sVal;
        const [from, to] = sVal <= eVal ? [sVal, eVal] : [eVal, sVal];
        const type = box.querySelector('#pl-type').value || 'İZİNLİ';
        const note = box.querySelector('#pl-note').value.trim() || null;
        const curSt = ST.get();
        curSt.tables.reports = (curSt.tables.reports || []).filter((r) => !(r.personelId === person.id && r.raporBaslangic <= to && r.raporBitis >= from));
        curSt.tables.reports.push({
          id: ST.nextId('reports'),
          personelId: person.id,
          raporTuru: type,
          raporBaslangic: from,
          raporBitis: to,
          aciklama: note,
        });
        ST.save();
        app.closeModal();
        app.toast(`${person.adSoyad} için ${type} kaydedildi.`, 'ok');
        onDone();
      };
      box.querySelector('#pl-clear').onclick = () => {
        const sVal = box.querySelector('#pl-start').value || today;
        const eVal = box.querySelector('#pl-end').value || sVal;
        const [from, to] = sVal <= eVal ? [sVal, eVal] : [eVal, sVal];
        const curSt = ST.get();
        curSt.tables.reports = (curSt.tables.reports || []).filter((r) => !(r.personelId === person.id && r.raporBaslangic <= to && r.raporBitis >= from));
        const actDates = new Map(curSt.tables.activities.map((a) => [a.id, a.tarih]));
        curSt.tables.assignments = curSt.tables.assignments.filter((a) => {
          if (a.personelId !== person.id || DOM.isOperationalDuty(a.gorevVeyaIzin)) return true;
          const dt = actDates.get(a.faaliyetId);
          return !(dt && dt >= from && dt <= to);
        });
        ST.save();
        app.closeModal();
        app.toast('İzin / rapor durumu temizlendi.', 'ok');
        onDone();
      };
    });
  }

  function openPersonForm(app, existing, onDone) {
    const squads = DOM.orderDisplaySquads(ST.get().tables.squads);
    const stdRank = existing ? (I18N.RANKS.includes(DOM.normalizeRank(existing.rutbe)) ? DOM.normalizeRank(existing.rutbe) : 'DİĞER / ÖZEL RÜTBE') : 'J.Uzm.Çvş.';
    app.openModal(existing ? 'Personel Düzenle' : 'Yeni Personel', `
      <div class="field"><label>Ad Soyad *</label><input class="input" id="pf-name" value="${DOM.esc(existing?.adSoyad || '')}" /></div>
      <div class="grid-2">
        <div class="field"><label>Rütbe *</label>
          <select class="select" id="pf-rank">${I18N.RANKS.map((r) => `<option value="${DOM.esc(r)}" ${stdRank === r ? 'selected' : ''}>${DOM.esc(r)}</option>`).join('')}</select>
        </div>
        <div class="field"><label>Telefon</label><input class="input" id="pf-phone" value="${DOM.esc(existing?.telefon || '')}" placeholder="5XX XXX XX XX" /></div>
      </div>
      <div class="field" id="pf-custom-wrap" style="display:${stdRank === 'DİĞER / ÖZEL RÜTBE' ? 'flex' : 'none'}">
        <label>Özel Rütbe</label><input class="input" id="pf-custom" value="${DOM.esc(existing?.rutbe || '')}" />
      </div>
      <div class="grid-2">
        <div class="field"><label>Bağlı Olduğu Tim</label>
          <select class="select" id="pf-sq">
            <option value="">Bağımsız / Tim Dışı</option>
            ${squads.map((s) => `<option value="${s.id}" ${existing?.timId === s.id ? 'selected' : ''}>${DOM.esc(s.timAdi)} (${DOM.esc(DOM.getBolukName(s.timAdi))})</option>`).join('')}
          </select>
        </div>
        <div class="field"><label>Birlik / Bölük</label><input class="input" id="pf-unit" value="${DOM.esc(existing?.birlik || '')}" placeholder="Otomatik bölük" /></div>
      </div>
      <button class="btn btn-primary btn-block mt-8" id="pf-save">Kaydet</button>
    `, (box) => {
      box.querySelector('#pf-rank').onchange = (e) => {
        box.querySelector('#pf-custom-wrap').style.display = e.target.value === 'DİĞER / ÖZEL RÜTBE' ? 'flex' : 'none';
      };
      box.querySelector('#pf-save').onclick = () => {
        const name = box.querySelector('#pf-name').value.trim();
        if (!name) { app.toast('Lütfen ad soyad giriniz.', 'warn'); return; }
        let rank = box.querySelector('#pf-rank').value;
        if (rank === 'DİĞER / ÖZEL RÜTBE') rank = box.querySelector('#pf-custom').value.trim() || 'J.Er';
        const sqVal = box.querySelector('#pf-sq').value;
        const payload = {
          adSoyad: name, rutbe: rank,
          telefon: box.querySelector('#pf-phone').value.trim() || null,
          timId: sqVal ? Number(sqVal) : null,
          birlik: box.querySelector('#pf-unit').value.trim(),
        };
        if (existing) ST.updatePersonnel(existing.id, payload);
        else ST.addPersonnel(payload);
        app.closeModal();
        app.toast(I18N.msg.saved, 'ok');
        onDone();
      };
    });
  }

  function openBulkPersonnelModal(app, onDone) {
    const squads = DOM.orderDisplaySquads(ST.get().tables.squads);
    app.openModal('Metinden Toplu Personel Ekle', `
      <div class="field"><label>Hedef Tim</label>
        <select class="select" id="bp-sq"><option value="">Tim Dışı</option>${squads.map((s) => `<option value="${s.id}">${DOM.esc(s.timAdi)}</option>`).join('')}</select>
      </div>
      <div class="field"><label>Personel Listesi (Her satıra 1 kişi)</label>
        <textarea class="textarea" id="bp-txt" placeholder="1. J.Ütğm. Ali Veli&#10;2. J.Uzm.Çvş. Mehmet Kaya"></textarea>
      </div>
      <button class="btn btn-primary btn-block" id="bp-go">Ayrıştır ve Ekle</button>
    `, (box) => {
      box.querySelector('#bp-go').onclick = () => {
        const sqVal = box.querySelector('#bp-sq').value;
        const items = BP.parseBulkPersonnelText(box.querySelector('#bp-txt').value, sqVal ? Number(sqVal) : null);
        if (!items.length) { app.toast('Geçerli personel satırı bulunamadı.', 'warn'); return; }
        const existingNames = new Set(ST.getActivePersonnel().map((p) => DOM.normalizeTr(p.adSoyad)));
        let added = 0;
        for (const it of items) {
          if (existingNames.has(DOM.normalizeTr(it.adSoyad))) continue;
          ST.addPersonnel(it); added++;
        }
        app.closeModal();
        app.toast(`${added} yeni personel eklendi.`, 'ok');
        onDone();
      };
    });
  }

  function openBulkPhoneModal(app, onDone) {
    app.openModal('Toplu Telefon Numarası Ata', `
      <div class="field"><label>Ad Soyad & Telefon Satırları</label>
        <textarea class="textarea" id="bph-txt" placeholder="Ali Veli 0532 111 22 33&#10;Mehmet Kaya ; 5554443322"></textarea>
      </div>
      <button class="btn btn-primary btn-block" id="bph-go">Eşleştir ve Kaydet</button>
    `, (box) => {
      box.querySelector('#bph-go').onclick = () => {
        const rows = BP.parseBulkPhoneText(box.querySelector('#bph-txt').value, ST.get());
        let updated = 0;
        for (const r of rows) {
          if (r.personId && r.phone && (r.status === 'matched' || r.status === 'conflict')) {
            ST.updatePersonnel(r.personId, { telefon: r.phone }); updated++;
          }
        }
        app.closeModal();
        app.toast(`${updated} personelin telefonu güncellendi.`, 'ok');
        onDone();
      };
    });
  }

  return { render };
})();
