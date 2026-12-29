// Nizam Standalone v2 — Activity Detail View (Squad Accordions, Add/Edit/Move Assignment)
(() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const I18N = window.NizamI18n;
  const VA = window.NizamViewArchive;

  let openDetailSquads = new Set();
  let lastDetailActId = null;

  function renderDetail(root, app, params = {}) {
    const st = ST.get();
    const act = st.tables.activities.find((a) => a.id === params.activityId);
    if (!act) { app.go('activity-archive'); return; }
    if (lastDetailActId !== act.id) {
      openDetailSquads.clear();
      lastDetailActId = act.id;
    }
    const sqMap = ST.getSquadMap();
    const pMap = ST.getPersonMap();
    const asgs = st.tables.assignments.filter((a) => a.faaliyetId === act.id);
    const activeAsgs = asgs.filter((a) => a.durum !== 'reddedildi');
    const rejectedCount = asgs.length - activeAsgs.length;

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
    const validGroupIds = new Set(orderedGroups.map((g) => g.tid));
    for (const tid of [...openDetailSquads]) {
      if (!validGroupIds.has(tid)) openDetailSquads.delete(tid);
    }

    const groupsHtml = orderedGroups.map((g) => {
      const open = openDetailSquads.size === 0 || openDetailSquads.has(g.tid);
      const validInGroup = g.rows.filter((r) => r.asg.durum !== 'reddedildi').length;
      const rejInGroup = g.rows.length - validInGroup;
      return `<div class="acc-card">
        <div class="acc-hdr" data-dt-sq="${g.tid}">
          <div class="row">
            <strong>${DOM.esc(g.tName)}</strong>
            <span class="pill">${validInGroup}</span>
            ${rejInGroup ? `<span class="badge badge-danger">${rejInGroup} Red</span>` : ''}
          </div>
          <span class="muted">${open ? '▲' : '▼'}</span>
        </div>
        ${open ? `<div class="acc-body">
          ${g.rows.map(({ asg, person }, i) => {
            const isRej = asg.durum === 'reddedildi';
            return `<div class="member-row" style="${isRej ? 'opacity:0.55' : ''}">
            <div class="member-no">${i + 1}.</div>
            <div class="member-info">
              <div class="member-name" style="${isRej ? 'text-decoration:line-through' : ''}">${DOM.esc(person.adSoyad)} ${isRej ? '<span class="badge badge-danger">Reddedildi</span>' : ''}</div>
              <div class="member-sub">${DOM.esc(person.rutbe)}${asg.aciklama ? ' · ' + DOM.esc(asg.aciklama) : ''}</div>
            </div>
            <span class="pill">${DOM.esc(asg.gorevVeyaIzin)}</span>
            <button class="btn btn-sm btn-icon" data-asg-edit="${asg.id}">⋮</button>
          </div>`;
          }).join('')}
        </div>` : ''}
      </div>`;
    }).join('') || `<div class="empty-state">Bu kartta personel yok.</div>`;

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="dt-back">←</button>
          <div>
            <h1 class="page-title">${DOM.esc(act.faaliyetAdi)}</h1>
            <div class="page-sub">${DOM.esc(DOM.fmtDateTr(act.tarih))} · ${activeAsgs.length} Personel${rejectedCount ? ` (${rejectedCount} Red)` : ''} · ${orderedGroups.length} Tim</div>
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
    root.querySelector('#dt-export').onclick = () => VA.openExportSheet(app, [act.id], act.tarih, act.faaliyetAdi);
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
      if (!avail.length) {
        app.toast('Tüm aktif personeller bu kartta zaten mevcut.', 'warn');
        return;
      }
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
          const duty = box.querySelector('#ap-duty').value;
          const conf = DOM.checkConflicts(ST.get(), act.tarih, [pid], duty, act.id);
          if (conf.has(pid)) {
            if (!confirm(`Çakışma uyarısı: ${conf.get(pid)}\nYine de bu karta eklemek istiyor musunuz?`)) return;
          }
          ST.createActivityWithAssignments({
            faaliyetAdi: act.faaliyetAdi, tarih: act.tarih, mergeIntoId: act.id,
            items: [{ personelId: pid, gorevVeyaIzin: duty, aciklama: box.querySelector('#ap-note').value.trim() || null }],
          });
          app.closeModal();
          renderDetail(root, app, params);
        };
      });
    };

    root.querySelectorAll('[data-asg-edit]').forEach((btn) => {
      btn.onclick = () => {
        const asg = st.tables.assignments.find((x) => x.id === Number(btn.dataset.asgEdit));
        if (!asg) return;
        const person = pMap.get(asg.personelId);
        if (!person) return;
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
            const nextDuty = box.querySelector('#ae-duty').value;
            if (nextDuty !== asg.gorevVeyaIzin || mv) {
              const conf = DOM.checkConflicts(ST.get(), act.tarih, [asg.personelId], nextDuty, act.id);
              if (conf.has(asg.personelId)) {
                if (!confirm(`Çakışma uyarısı: ${conf.get(asg.personelId)}\nYine de kaydetmek istiyor musunuz?`)) return;
              }
            }
            const ok = ST.updateAssignment(asg.id, {
              gorevVeyaIzin: nextDuty,
              aciklama: box.querySelector('#ae-note').value.trim() || null,
              faaliyetId: mv || asg.faaliyetId,
            });
            if (ok === false) {
              app.toast('Bu personel hedef kartta zaten kayıtlı.', 'warn');
              return;
            }
            app.closeModal();
            renderDetail(root, app, params);
          };
          box.querySelector('#ae-del').onclick = () => {
            ST.deleteAssignment(asg.id);
            app.closeModal();
            app.toast(I18N.msg.deleted, 'ok');
            renderDetail(root, app, params);
          };
        });
      };
    });
  }

  Object.assign(VA, { renderDetail });
})();
