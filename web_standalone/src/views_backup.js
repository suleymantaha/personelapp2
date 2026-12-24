window.NizamViews = window.NizamViews || {};

window.NizamViews.backup = (root, app) => {
  const st = window.NizamStore.getState();
  const pending = app.ui.pendingBackup || null;

  root.innerHTML = `
    <div class="page-head">
      <div class="page-head-title">
        <button class="btn btn-sm" data-back>← Ana Sayfa</button>
        <h2>.nizam Tam Yedekleme ve Geri Yükleme</h2>
      </div>
    </div>

    <div class="grid-2">
      <div class="card">
        <h3 style="margin-top:0">1. Yedek Al (.nizam İndir)</h3>
        <p class="muted">Telefonunuzdaki Nizam uygulamasıyla %100 uyumlu, SHA-256 doğrulamalı tam yedek dosyası üretir.</p>
        <div class="row mb-12">
          <span class="pill pill-primary">${st.tables.personnel.length} Personel</span>
          <span class="pill">${st.tables.squads.length} Tim</span>
          <span class="pill">${st.tables.activities.length} Faaliyet</span>
          <span class="pill">${st.tables.assignments.length} Atama</span>
        </div>
        <button class="btn btn-primary backup-btn" id="btn-export-nizam">⬇ Tam Yedeği İndir (.nizam)</button>
      </div>

      <div class="card">
        <h3 style="margin-top:0">2. Yedekten Geri Yükle (.nizam Seç)</h3>
        <p class="muted">Telefondan veya başka bilgisayardan aldığınız .nizam / .json dosyasını seçin; SHA-256 doğrulandıktan sonra onayınızla yüklenir.</p>
        <input type="file" id="inp-nizam-file" accept=".nizam,.json,application/json" style="display:none" />
        <button class="btn backup-btn" id="btn-pick-nizam">📂 Yedek Dosyası Seç</button>

        ${pending ? `
          <div class="card mt-12" style="background:var(--success-soft);border-color:var(--success)">
            <div style="font-weight:700;color:var(--success)">✓ ${app.esc(window.NizamI18n.msg.backupValidated)}</div>
            <div class="muted mt-12">
              Tarih: ${app.esc(pending.preview.exportedAt || '-')}<br/>
              Personel: <strong>${pending.preview.personnelCount}</strong> · Tim: <strong>${pending.preview.squadCount}</strong> · Faaliyet: <strong>${pending.preview.activityCount}</strong> · Atama: <strong>${pending.preview.assignmentCount}</strong>
              ${pending.preview.temgundrapCount ? ` · TEMGÜNDRAP: <strong>${pending.preview.temgundrapCount}</strong>` : ''}
            </div>
            <div class="row mt-12">
              <button class="btn btn-primary" id="btn-confirm-restore">Onayla ve Geri Yükle</button>
              <button class="btn" id="btn-cancel-restore">Vazgeç</button>
            </div>
          </div>
        ` : ''}
      </div>
    </div>
  `;

  root.querySelector('[data-back]').addEventListener('click', () => app.navigate('dashboard'));

  root.querySelector('#btn-export-nizam').addEventListener('click', () => {
    const json = window.NizamBackupCodec.exportJson(window.NizamStore.getState());
    const name = window.NizamBackupCodec.makeBackupFilename();
    window.NizamExporters.downloadText(name, json, 'application/json;charset=utf-8');
    app.toast(window.NizamI18n.msg.backupExported, 'ok');
  });

  const fileInput = root.querySelector('#inp-nizam-file');
  root.querySelector('#btn-pick-nizam').addEventListener('click', () => fileInput.click());
  fileInput.addEventListener('change', () => {
    const file = fileInput.files && fileInput.files[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      try {
        const parsed = window.NizamBackupCodec.parseAndValidate(String(reader.result || ''));
        app.ui.pendingBackup = parsed;
        app.toast(window.NizamI18n.msg.backupValidated, 'ok');
        app.render();
      } catch (err) {
        app.ui.pendingBackup = null;
        app.toast(err.message || window.NizamI18n.msg.backupInvalidJson, 'err');
        app.render();
      }
    };
    reader.readAsText(file, 'utf-8');
  });

  if (pending) {
    root.querySelector('#btn-confirm-restore').addEventListener('click', () => {
      window.NizamStore.replaceState(pending.state);
      app.ui.pendingBackup = null;
      app.toast(window.NizamI18n.msg.backupRestored, 'ok');
      app.navigate('dashboard');
    });
    root.querySelector('#btn-cancel-restore').addEventListener('click', () => {
      app.ui.pendingBackup = null;
      app.render();
    });
  }
};
