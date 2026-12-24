// WhatsApp / Bulk Text Activity Importer with Turkish-aware name matching.
window.NizamViews = window.NizamViews || {};

window.NizamViews.bulkText = (root, app) => {
  const st = window.NizamStore.getState();
  const date = app.ui.bulkDate || window.NizamStore.todayIso();
  const raw = app.ui.bulkRaw || '';
  const actName = app.ui.bulkActName || 'Heybet';
  const duty = app.ui.bulkDuty || 'HEYBET';
  const matches = app.ui.bulkMatches || null;

  function normTr(s) {
    return String(s || '')
      .replace(/İ/g, 'i').replace(/I/g, 'i').replace(/ı/g, 'i')
      .replace(/Ğ/g, 'g').replace(/ğ/g, 'g').replace(/Ü/g, 'u').replace(/ü/g, 'u')
      .replace(/Ş/g, 's').replace(/ş/g, 's').replace(/Ö/g, 'o').replace(/ö/g, 'o')
      .replace(/Ç/g, 'c').replace(/ç/g, 'c')
      .toLowerCase().replace(/[^a-z0-9\s]/g, ' ').replace(/\s+/g, ' ').trim();
  }

  function parseMatches(text) {
    const people = st.tables.personnel.filter((p) => p.aktif !== false);
    const indexed = people.map((p) => ({ p, norm: normTr(p.adSoyad), parts: normTr(p.adSoyad).split(' ').filter((w) => w.length >= 2) }));
    const found = new Map();
    const unmatched = [];
    const lines = text.split(/\r?\n/).map((l) => l.trim()).filter((l) => l.length >= 3);
    for (const line of lines) {
      const nLine = normTr(line);
      let hit = indexed.find((x) => x.norm && nLine.includes(x.norm));
      if (!hit) {
        hit = indexed.find((x) => x.parts.length >= 2 && x.parts.every((w) => nLine.includes(w)));
      }
      if (hit) found.set(hit.p.id, hit.p);
      else unmatched.push(line);
    }
    return { matched: [...found.values()], unmatched };
  }

  root.innerHTML = `
    <div class="page-head">
      <div class="page-head-title">
        <button class="btn btn-sm" data-back>← Ana Sayfa</button>
        <h2>Metinden Toplu Aktar (WhatsApp)</h2>
      </div>
    </div>

    <div class="card mb-12">
      <div class="grid-2">
        <div class="field"><label>Tarih</label><input class="input" type="date" id="bt-date" value="${app.esc(date)}" /></div>
        <div class="field"><label>Faaliyet Adı</label><input class="input" id="bt-act" value="${app.esc(actName)}" /></div>
      </div>
      <div class="field">
        <label>Görev Türü</label>
        <select class="input" id="bt-duty">
          ${window.NizamI18n.dutyTypes.map((d) => `<option value="${app.esc(d.code)}" ${duty === d.code ? 'selected' : ''}>${app.esc(d.code)}</option>`).join('')}
        </select>
      </div>
      <div class="field">
        <label>WhatsApp / Liste Metnini Yapıştırın</label>
        <textarea class="input" id="bt-raw" rows="6" placeholder="1. J.Asb.Üçvş. Ahmet Yılmaz&#10;2. J.Uzm.Çvş. Mehmet Kaya">${app.esc(raw)}</textarea>
      </div>
      <button class="btn btn-primary backup-btn" id="btn-bt-parse">🔍 Eşleştir ve Önizle</button>
    </div>

    ${matches ? `
      <div class="card">
        <div class="row-between mb-12">
          <div class="row">
            <span class="pill pill-success">${matches.matched.length} Eşleşen</span>
            ${matches.unmatched.length ? `<span class="pill pill-warning">${matches.unmatched.length} Eşleşmeyen Satır</span>` : ''}
          </div>
          <button class="btn btn-primary" id="btn-bt-save" ${matches.matched.length ? '' : 'disabled'}>✓ Faaliyet Kartı Olarak Kaydet</button>
        </div>
        <div class="stack" style="gap:6px">
          ${matches.matched.map((p, i) => `<div class="mcard"><div class="mcard-name">${i + 1}. ${app.esc(p.rutbe)} ${app.esc(p.adSoyad)}</div></div>`).join('')}
        </div>
        ${matches.unmatched.length ? `<div class="muted mt-12">Eşleşmeyen satırlar: ${app.esc(matches.unmatched.slice(0, 6).join(' | '))}</div>` : ''}
      </div>
    ` : ''}
  `;

  root.querySelector('[data-back]').addEventListener('click', () => app.navigate('dashboard'));
  root.querySelector('#bt-date').addEventListener('change', (e) => { app.ui.bulkDate = e.target.value; });
  root.querySelector('#bt-act').addEventListener('input', (e) => { app.ui.bulkActName = e.target.value; });
  root.querySelector('#bt-duty').addEventListener('change', (e) => { app.ui.bulkDuty = e.target.value; });
  root.querySelector('#bt-raw').addEventListener('input', (e) => { app.ui.bulkRaw = e.target.value; });
  root.querySelector('#btn-bt-parse').addEventListener('click', () => {
    const text = root.querySelector('#bt-raw').value;
    app.ui.bulkRaw = text;
    app.ui.bulkMatches = parseMatches(text);
    app.render();
  });
  root.querySelector('#btn-bt-save')?.addEventListener('click', () => {
    const name = (app.ui.bulkActName || '').trim() || 'Faaliyet';
    const d = app.ui.bulkDate || window.NizamStore.todayIso();
    const g = app.ui.bulkDuty || 'HEYBET';
    window.NizamStore.saveActivity(
      { faaliyetAdi: name, tarih: d },
      matches.matched.map((p) => ({ personelId: p.id, gorevVeyaIzin: g, aciklama: '' })),
    );
    app.ui.bulkMatches = null; app.ui.bulkRaw = '';
    app.ui.activityDate = d; app.ui.actMode = 'archive';
    app.toast(`${matches.matched.length} personel ile faaliyet kaydedildi.`, 'ok');
    app.navigate('activities');
  });
};
