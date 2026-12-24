// Nizam Standalone v2 — Bulk WhatsApp Import Modal, Backup/Restore (.nizam v2), Settings, Pending Approvals
window.NizamModals = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const BP = window.NizamBulkParser;
  const ROS = window.NizamRoster;
  const CODEC = window.NizamBackupCodec;

  function openBulkImport(app, defaultDate) {
    let blocks = [];
    const renderStep1 = () => {
      app.openModal('Metinden / WhatsApp Toplu İçe Aktar', `
        <div class="field"><label>Varsayılan Tarih</label><input type="date" class="input" id="bi-date" value="${defaultDate || DOM.todayIso()}" /></div>
        <div class="field"><label>WhatsApp / Görev Listesi Metni</label>
          <textarea class="textarea" id="bi-raw" placeholder="24.12.2026 Heybet&#10;1. J.Ütğm. Ali Veli&#10;2. J.Uzm.Çvş. Mehmet Kaya"></textarea>
        </div>
        <button class="btn btn-primary btn-block" id="bi-parse">Ayrıştır ve Kartları Oluştur</button>
      `, (box) => {
        box.querySelector('#bi-parse').onclick = () => {
          const dt = box.querySelector('#bi-date').value || DOM.todayIso();
          blocks = BP.parseBulkActivityText(box.querySelector('#bi-raw').value, ST.get(), dt);
          if (!blocks.length) { app.toast('Ayrıştırılacak personel satırı bulunamadı.', 'warn'); return; }
          renderStep2();
        };
      }, true);
    };

    const renderStep2 = () => {
      const activeP = ST.getActivePersonnel().sort(DOM.comparePersonnelWithinTeam);
      const html = blocks.map((b, bi) => {
        const matchedCount = b.rows.filter((r) => r.personId != null).length;
        return `<div class="card">
          <div class="row-between">
            <strong>${DOM.esc(b.title)} · ${DOM.fmtDateTr(b.date)}</strong>
            <span class="badge ${matchedCount === b.rows.length ? 'badge-ok' : 'badge-warn'}">${matchedCount}/${b.rows.length} eşleşti</span>
          </div>
          <div class="mt-8">
            ${b.rows.map((r, ri) => `<div class="member-row" style="padding:6px 0">
              <div class="member-info">
                <div class="member-name">${DOM.esc(r.parsedName)} <span class="pill">${DOM.esc(r.duty)}</span></div>
                <div class="member-sub">${r.personId ? 'Eşleşti' : (r.ambiguous ? 'Belirsiz — seçiniz' : 'Eşleşmedi')}</div>
              </div>
              <select class="select" data-bi-sel="${bi}:${ri}" style="width:200px">
                <option value="">— Atla —</option>
                ${activeP.map((p) => `<option value="${p.id}" ${r.personId === p.id ? 'selected' : ''}>${DOM.esc(p.rutbe)} ${DOM.esc(p.adSoyad)}</option>`).join('')}
              </select>
            </div>`).join('')}
          </div>
        </div>`;
      }).join('');

      app.openModal('Eşleştirme Önizleme & Kayıt', `
        <div style="max-height:58vh;overflow-y:auto">${html}</div>
        <div class="row-between mt-12">
          <button class="btn" id="bi-back">← Geri</button>
          <button class="btn btn-primary" id="bi-commit">Kartları Kaydet (${blocks.length})</button>
        </div>
      `, (box) => {
        box.querySelectorAll('[data-bi-sel]').forEach((sel) => {
          sel.onchange = () => {
            const [bi, ri] = sel.dataset.biSel.split(':').map(Number);
            blocks[bi].rows[ri].personId = sel.value ? Number(sel.value) : null;
          };
        });
        box.querySelector('#bi-back').onclick = renderStep1;
        box.querySelector('#bi-commit').onclick = () => {
          let totalSaved = 0;
          for (const b of blocks) {
            const valid = b.rows.filter((r) => r.personId != null);
            if (!valid.length) continue;
            valid.forEach((r) => {
              const p = ST.getPersonMap().get(r.personId);
              if (p && DOM.normalizeTr(r.parsedName) !== DOM.normalizeTr(p.adSoyad)) ST.learnAlias(r.parsedName, p.id);
            });
            const ex = ST.get().tables.activities.find((a) => a.tarih === b.date && DOM.normalizeTr(a.faaliyetAdi) === DOM.normalizeTr(b.title));
            ST.createActivityWithAssignments({
              faaliyetAdi: b.title, tarih: b.date, mergeIntoId: ex?.id ?? null,
              items: valid.map((r) => ({ personelId: r.personId, gorevVeyaIzin: r.duty, durum: 'onaylandi' })),
            });
            totalSaved += valid.length;
          }
          app.closeModal();
          app.toast(`${totalSaved} görevlendirme kaydedildi.`, 'ok');
          app.refresh();
        };
      }, true);
    };
    renderStep1();
  }

  function openBackup(app) {
    const st = ST.get();
    const lastIso = ST.getPref('nizam_last_backup_iso', null);
    let parsedBackup = null;

    app.openModal('Tam Yedekleme & Geri Yükle (.nizam v2)', `
      <div class="card">
        <div class="card-title">Dışa Aktar (Mobil Uygulama ile %100 Uyumlu)</div>
        <div class="muted small mb-8">Personel: ${st.tables.personnel.length} · Tim: ${st.tables.squads.length} · Faaliyet: ${st.tables.activities.length} · Atama: ${st.tables.assignments.length}${lastIso ? ' · Son yedek: ' + DOM.fmtDateTr(lastIso.slice(0, 10)) : ''}</div>
        <div class="grid-2 mt-8">
          <button class="btn btn-primary" id="bk-dl">💾 .nizam Dosyası İndir</button>
          <button class="btn btn-soft" id="bk-copy">📋 Yedek Metnini Kopyala</button>
        </div>
      </div>

      <div class="card mt-8">
        <div class="card-title">Geri Yükle (.nizam veya JSON)</div>
        <input type="file" id="bk-file" accept=".nizam,.json,application/json,text/plain" class="input" />
        <div class="field mt-8"><label>Veya Panodan Yapıştır</label><textarea class="textarea" id="bk-paste" style="min-height:70px" placeholder="Yedek JSON içeriğini yapıştırın..."></textarea></div>
        <div id="bk-preview"></div>
        <div class="grid-2 mt-8">
          <button class="btn" id="bk-check">🔍 Doğrula & Önizle</button>
          <button class="btn btn-danger" id="bk-restore" disabled>♻️ Yedeği Geri Yükle</button>
        </div>
      </div>
    `, (box) => {
      const previewEl = box.querySelector('#bk-preview');
      const restoreBtn = box.querySelector('#bk-restore');
      const validateText = (txt) => {
        try {
          parsedBackup = CODEC.parseAndValidate(txt);
          const pr = parsedBackup.preview;
          previewEl.innerHTML = `<div class="card mt-8" style="background:var(--ok-bg);color:var(--ok)">
            <strong>✓ SHA-256 Doğrulandı</strong><br/>
            Personel: ${pr.personnelCount} · Tim: ${pr.squadCount} · Faaliyet: ${pr.activityCount} · Atama: ${pr.assignmentCount} · TEMGÜNDRAP: ${pr.temgundrapCount}
          </div>`;
          restoreBtn.disabled = false;
        } catch (err) {
          parsedBackup = null;
          restoreBtn.disabled = true;
          previewEl.innerHTML = `<div class="card mt-8" style="background:var(--danger-bg);color:var(--danger)">${DOM.esc(err.message)}</div>`;
        }
      };

      box.querySelector('#bk-dl').onclick = () => {
        ST.setPref('nizam_last_backup_iso', new Date().toISOString());
        const json = CODEC.exportJson(ST.get());
        ROS.downloadBlob(json, CODEC.makeBackupFilename(), 'application/json;charset=utf-8');
        app.toast('Yedek dosyası indirildi.', 'ok');
      };
      box.querySelector('#bk-copy').onclick = () => {
        const json = CODEC.exportJson(ST.get());
        if (!navigator.clipboard?.writeText) { app.toast('Pano erişimi desteklenmiyor.', 'warn'); return; }
        navigator.clipboard.writeText(json)
          .then(() => app.toast('Yedek panoya kopyalandı.', 'ok'))
          .catch(() => app.toast('Kopyalanamadı.', 'warn'));
      };
      box.querySelector('#bk-file').onchange = (e) => {
        const f = e.target.files?.[0];
        if (!f) return;
        const reader = new FileReader();
        reader.onload = () => { box.querySelector('#bk-paste').value = String(reader.result || ''); validateText(reader.result); };
        reader.readAsText(f, 'utf-8');
      };
      box.querySelector('#bk-check').onclick = () => validateText(box.querySelector('#bk-paste').value);
      restoreBtn.onclick = () => {
        if (!parsedBackup) return;
        if (!confirm('Mevcut tarayıcı verileri bu yedek ile değiştirilecek. Onaylıyor musunuz?')) return;
        ST.replaceAll(parsedBackup.state);
        ST.syncFromSuiteStorage();
        app.closeModal();
        app.toast('Yedek başarıyla geri yüklendi.', 'ok');
        app.go('dashboard');
      };
    });
  }

  function openSettings(app) {
    const suiteId = ST.getSuiteTheme();
    const themes = window.NizamI18n.SUITE.themes;
    app.openModal('Ayarlar', `
      <div class="card">
        <strong>Hesap: admin</strong>
        <div class="muted small">Rol: Birlik Yöneticisi (Admin) · Çevrimdışı Tek Dosya Kurum Sürümü</div>
      </div>
      <div class="card mt-8">
        <div class="card-title">${DOM.esc(window.NizamI18n.SUITE.suiteThemeTitle)}</div>
        <div class="suite-theme-grid">
          ${themes.map((t) => `
            <button type="button" class="suite-theme-opt ${suiteId === t.id ? 'is-active' : ''}" data-st-suite="${DOM.esc(t.id)}">
              <span class="suite-sw-dot" style="--sw:${DOM.esc(t.sw)}"></span>
              <span>${DOM.esc(t.label)}</span>
            </button>
          `).join('')}
        </div>
      </div>
      <button class="btn btn-primary btn-block mt-12" id="st-bak">Tam Yedekleme (.nizam v2)</button>
    `, (box) => {
      box.querySelectorAll('[data-st-suite]').forEach((btn) => {
        btn.onclick = () => {
          ST.setSuiteTheme(btn.getAttribute('data-st-suite'));
          app.closeModal();
          app.refresh();
        };
      });
      box.querySelector('#st-bak').onclick = () => { app.closeModal(); openBackup(app); };
    });
  }

  function renderPendingApprovals(root, app) {
    const st = ST.get();
    const actMap = new Map(st.tables.activities.map((a) => [a.id, a]));
    const pMap = ST.getPersonMap();
    const pending = st.tables.assignments.filter((a) => a.durum === 'beklemede');

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="pa-back">←</button>
          <div><h1 class="page-title">Bekleyen Onaylar</h1><div class="page-sub">${pending.length} kayıt</div></div>
        </div>
      </div>
      ${pending.map((a) => {
        const p = pMap.get(a.personelId);
        const act = actMap.get(a.faaliyetId);
        return `<div class="card row-between">
          <div>
            <strong>${DOM.esc(p?.rutbe || '')} ${DOM.esc(p?.adSoyad || '')}</strong>
            <div class="muted small">${DOM.esc(act?.faaliyetAdi || '')} · ${DOM.fmtDateTr(act?.tarih)} · ${DOM.esc(a.gorevVeyaIzin)}</div>
          </div>
          <div class="row">
            <button class="btn btn-sm btn-ok" data-ap-ok="${a.id}">Onayla</button>
            <button class="btn btn-sm btn-danger" data-ap-rej="${a.id}">Reddet</button>
          </div>
        </div>`;
      }).join('') || '<div class="empty-state">Onay bekleyen görevlendirme yok.</div>'}
    `;
    root.querySelector('#pa-back').onclick = () => app.back();
    root.querySelectorAll('[data-ap-ok]').forEach((b) => { b.onclick = () => { ST.updateAssignment(Number(b.dataset.apOk), { durum: 'onaylandi' }); renderPendingApprovals(root, app); }; });
    root.querySelectorAll('[data-ap-rej]').forEach((b) => { b.onclick = () => { ST.updateAssignment(Number(b.dataset.apRej), { durum: 'reddedildi' }); renderPendingApprovals(root, app); }; });
  }

  return { openBulkImport, openBackup, openSettings, renderPendingApprovals };
})();
