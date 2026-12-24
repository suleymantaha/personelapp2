window.NizamViews = window.NizamViews || {};

window.NizamViews.matrix = (root, app) => {
  const st = window.NizamStore.getState();
  const now = new Date();
  const year = app.ui.matrixYear || now.getFullYear();
  const month = app.ui.matrixMonth || (now.getMonth() + 1);
  const subTab = app.ui.matrixTab || 'matrix';
  app.ui.matrixYear = year;
  app.ui.matrixMonth = month;

  const days = new Date(year, month, 0).getDate();
  const ym = `${year}-${String(month).padStart(2, '0')}`;
  const personnel = window.NizamStore.sortPersonnel(st.tables.personnel.filter((p) => p.aktif !== false));
  const sMap = new Map(st.tables.squads.map((s) => [s.id, s.timAdi]));

  // Build personId -> Map(day -> dutyCode)
  const actDateMap = new Map();
  for (const a of st.tables.activities) {
    if ((a.tarih || '').startsWith(`${ym}-`)) {
      const day = Number(a.tarih.slice(8, 10));
      if (day >= 1 && day <= days) actDateMap.set(a.id, day);
    }
  }
  const matrixMap = new Map();
  for (const asg of st.tables.assignments) {
    const day = actDateMap.get(asg.faaliyetId);
    if (!day) continue;
    if (!matrixMap.has(asg.personelId)) matrixMap.set(asg.personelId, new Map());
    matrixMap.get(asg.personelId).set(day, asg.gorevVeyaIzin);
  }

  const dayHeaders = Array.from({ length: days }, (_, i) => `<th>${i + 1}</th>`).join('');
  const mLabel = `${window.NizamI18n.monthsTr[month - 1]} ${year}`;

  root.innerHTML = `
    <div class="page-head">
      <div class="page-head-title">
        <button class="btn btn-sm" data-back>← Ana Sayfa</button>
        <h2>Aylık Matris & 20-X</h2>
      </div>
      <div class="page-actions">
        <div class="date-nav">
          <button class="btn btn-sm" id="btn-prev-m">◀</button>
          <span class="pill pill-primary month-pill">${app.esc(mLabel)}</span>
          <button class="btn btn-sm" id="btn-next-m">▶</button>
        </div>
        <button class="btn btn-sm" id="btn-print-matrix">🖨 Yazdır</button>
        <button class="btn btn-primary btn-sm" id="btn-xls-matrix" ${personnel.length ? '' : 'disabled'}>📊 Excel (.xls)</button>
      </div>
    </div>

    <div class="row-between mb-12">
      <div class="tabs">
        <button class="tab-btn ${subTab === 'matrix' ? 'active' : ''}" data-mtab="matrix">Matris</button>
        <button class="tab-btn ${subTab === 'x20' ? 'active' : ''}" data-mtab="x20">Çarpı (20-X) Takibi</button>
      </div>
      <span class="muted">Hücreye tıklayarak hızlı görev/izin atayabilirsiniz.</span>
    </div>

    ${personnel.length === 0 ? `<div class="card">Gösterilecek kayıtlı personel bulunmuyor.</div>` : subTab === 'matrix' ? `
      <div class="table-wrap">
        <table class="matrix-table">
          <thead><tr><th class="sticky-name">Personel</th>${dayHeaders}<th>X</th></tr></thead>
          <tbody>
            ${personnel.map((p) => {
              const pDays = matrixMap.get(p.id) || new Map();
              let xCount = 0;
              const cells = Array.from({ length: days }, (_, idx) => {
                const d = idx + 1;
                const code = pDays.get(d);
                const info = code ? window.NizamStore.dutyInfo(code) : null;
                if (info && info.countsX) xCount++;
                return `<td><button class="mcell ${info ? info.cls : ''}" data-cell="${p.id}:${d}">${info ? info.short : '-'}</button></td>`;
              }).join('');
              const xCls = xCount >= 20 ? 'pill-danger' : xCount >= 18 ? 'pill-warning' : 'pill-primary';
              return `<tr>
                <td class="sticky-name"><strong>${app.esc(p.rutbe)}</strong> ${app.esc(p.adSoyad)}<div class="muted">${app.esc(p.timId != null ? (sMap.get(p.timId) || '') : 'Timsiz')}</div></td>
                ${cells}
                <td><span class="pill ${xCls}">${xCount}</span></td>
              </tr>`;
            }).join('')}
          </tbody>
        </table>
      </div>
    ` : render20XSummary(personnel, matrixMap, sMap, app)}
  `;

  root.querySelector('[data-back]').addEventListener('click', () => app.navigate('dashboard'));
  const shiftMonth = (delta) => {
    const d = new Date(year, month - 1 + delta, 1);
    app.ui.matrixYear = d.getFullYear();
    app.ui.matrixMonth = d.getMonth() + 1;
    app.render();
  };
  root.querySelector('#btn-prev-m').addEventListener('click', () => shiftMonth(-1));
  root.querySelector('#btn-next-m').addEventListener('click', () => shiftMonth(1));
  root.querySelectorAll('[data-mtab]').forEach((b) => b.addEventListener('click', () => {
    app.ui.matrixTab = b.getAttribute('data-mtab');
    app.render();
  }));
  root.querySelector('#btn-xls-matrix').addEventListener('click', () => {
    window.NizamExporters.exportMatrixExcel(year, month, personnel, matrixMap, st);
    app.toast(window.NizamI18n.msg.excelDownloaded, 'ok');
  });
  root.querySelector('#btn-print-matrix').addEventListener('click', () => {
    const tbl = root.querySelector('.table-wrap');
    if (tbl) window.NizamExporters.printHtml(`AYLIK FAALİYET MATRİSİ · ${app.esc(mLabel)}`, tbl.innerHTML);
  });

  root.querySelectorAll('[data-cell]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const [pid, day] = btn.getAttribute('data-cell').split(':').map(Number);
      const iso = `${ym}-${String(day).padStart(2, '0')}`;
      const p = personnel.find((x) => x.id === pid);
      const current = matrixMap.get(pid)?.get(day) || '';
      app.openModal(`${p ? `${p.rutbe} ${p.adSoyad}` : ''} · ${iso}`, `
        <div class="stack">
          ${window.NizamI18n.dutyTypes.map((d) => `
            <button class="btn ${current === d.code ? 'btn-primary' : ''}" data-pick-duty="${d.code}">${d.short} — ${d.code}</button>
          `).join('')}
          <button class="btn btn-danger" data-pick-duty="">Temizle (-)</button>
        </div>
      `, (modal) => {
        modal.querySelectorAll('[data-pick-duty]').forEach((b) => {
          b.addEventListener('click', () => {
            window.NizamStore.setMatrixCell(pid, iso, b.getAttribute('data-pick-duty'));
            app.closeModal();
            app.render();
          });
        });
      });
    });
  });

  function render20XSummary(list, mMap, squadMap, appRef) {
    const rows = list.map((p) => {
      const pDays = mMap.get(p.id) || new Map();
      let x = 0;
      pDays.forEach((code) => { if (window.NizamStore.dutyInfo(code).countsX) x++; });
      return { p, x, team: p.timId != null ? (squadMap.get(p.timId) || '') : 'Timsiz' };
    }).sort((a, b) => b.x - a.x);
    const badge = (x) => x >= 20 ? '<span class="pill pill-danger">20-X Sınırı</span>' : x >= 18 ? '<span class="pill pill-warning">Yakın</span>' : '<span class="pill pill-success">Uygun</span>';
    return `
      <div class="table-wrap desktop-table">
        <table>
          <thead><tr><th>Tim</th><th>Rütbe</th><th>Ad Soyad</th><th>Toplam X</th><th>Durum</th></tr></thead>
          <tbody>
            ${rows.map((r) => `
              <tr>
                <td>${appRef.esc(r.team)}</td>
                <td><strong>${appRef.esc(r.p.rutbe)}</strong></td>
                <td>${appRef.esc(r.p.adSoyad)}</td>
                <td><strong>${r.x}</strong></td>
                <td>${badge(r.x)}</td>
              </tr>
            `).join('')}
          </tbody>
        </table>
      </div>
      <div class="mobile-cards">
        ${rows.map((r) => `
          <div class="mcard">
            <div class="mcard-top">
              <div>
                <div class="mcard-name">${appRef.esc(r.p.rutbe)} ${appRef.esc(r.p.adSoyad)}</div>
                <div class="mcard-meta">${appRef.esc(r.team)} · <strong>${r.x} X</strong></div>
              </div>
              ${badge(r.x)}
            </div>
          </div>
        `).join('')}
      </div>
    `;
  }
};

window.NizamViews.analytics = (root, app) => {
  const st = window.NizamStore.getState();
  const now = new Date();
  const year = app.ui.matrixYear || now.getFullYear();
  const month = app.ui.matrixMonth || (now.getMonth() + 1);
  const ym = `${year}-${String(month).padStart(2, '0')}`;
  const mActIds = new Set(st.tables.activities.filter((a) => (a.tarih || '').startsWith(`${ym}-`)).map((a) => a.id));

  const teamRows = st.tables.squads.map((sq) => {
    const members = st.tables.personnel.filter((p) => p.aktif !== false && p.timId === sq.id);
    const memberIds = new Set(members.map((m) => m.id));
    let totalX = 0;
    for (const a of st.tables.assignments) {
      if (!mActIds.has(a.faaliyetId) || !memberIds.has(a.personelId)) continue;
      if (window.NizamStore.dutyInfo(a.gorevVeyaIzin).countsX) totalX++;
    }
    const avg = members.length ? (totalX / members.length) : 0;
    return { sq, count: members.length, totalX, avg };
  });

  const activeTeams = teamRows.filter((t) => t.count > 0).sort((a, b) => a.avg - b.avg);
  const nextTeam = activeTeams[0];

  root.innerHTML = `
    <div class="page-head">
      <div class="page-head-title">
        <button class="btn btn-sm" data-back>← Ana Sayfa</button>
        <h2>Tim Görev Analizi · ${app.esc(window.NizamI18n.monthsTr[month - 1])} ${year}</h2>
      </div>
    </div>
    ${nextTeam ? `<div class="card mb-12"><span class="pill pill-success">Sıradaki Tim Önerisi</span> <strong style="margin-left:8px">${app.esc(nextTeam.sq.timAdi)}</strong> (${nextTeam.avg.toFixed(1)} ort. X)</div>` : ''}
    <div class="grid-2">
      ${teamRows.map((t) => `
        <div class="card">
          <div class="row-between">
            <strong>${app.esc(t.sq.timAdi)}</strong>
            <span class="pill pill-primary">${t.avg.toFixed(1)} X ort.</span>
          </div>
          <div class="muted mt-12">${t.count} aktif personel · Toplam ${t.totalX} X görev</div>
        </div>
      `).join('')}
    </div>
  `;
  root.querySelector('[data-back]').addEventListener('click', () => app.navigate('dashboard'));
};
