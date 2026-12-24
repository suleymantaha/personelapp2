// Official Output Center (Çıktı Merkezi): 2-day card merge, 20-X filter, signers, 3 A4 print styles, Excel, PNG, WhatsApp text.
window.NizamViews = window.NizamViews || {};

window.NizamViews.output = (root, app) => {
  const st = window.NizamStore.getState();
  const date = app.ui.outputDate || window.NizamStore.todayIso();
  app.ui.outputDate = date;
  const prevDate = (() => { const d = new Date(`${date}T12:00:00`); d.setDate(d.getDate() - 1); return d.toISOString().slice(0, 10); })();

  if (!app.ui.outputSelected) app.ui.outputSelected = new Set();
  const sel = app.ui.outputSelected;
  const dayTab = app.ui.outputDayTab || 'today';
  const apply20X = app.ui.outputApply20X !== false;
  const rankOrdered = Boolean(app.ui.outputRankOrdered);
  const style = app.ui.outputStyle || 2;
  const timeRange = app.ui.outputTimeRange || '';

  const todayCards = st.tables.activities.filter((a) => a.tarih === date);
  const prevCards = st.tables.activities.filter((a) => a.tarih === prevDate);
  const visibleCards = dayTab === 'today' ? todayCards : prevCards;
  const asgCount = (actId) => st.tables.assignments.filter((a) => a.faaliyetId === actId).length;

  const { included, excluded } = window.NizamRoster.buildRosterRows(st, [...sel], date, { apply20X, rankOrdered });
  const signers = window.NizamStore.getSigners();

  root.innerHTML = `
    <div class="page-head">
      <div class="page-head-title">
        <button class="btn btn-sm" data-back>← Ana Sayfa</button>
        <h2>Çıktı Merkezi</h2>
      </div>
      <div class="page-actions">
        <div class="date-nav">
          <button class="btn btn-sm" id="out-prev-d">◀</button>
          <input class="input date-input" type="date" id="out-date" value="${app.esc(date)}" />
          <button class="btn btn-sm" id="out-next-d">▶</button>
        </div>
        <button class="btn btn-sm btn-full" id="btn-edit-signers">✍ İmzaları Düzenle</button>
      </div>
    </div>

    <div class="card mb-12">
      <div class="row-between">
        <div>
          <strong style="font-size:18px">${included.length} kişi çıktıda</strong>
          ${excluded.length ? `<span class="pill pill-warning" style="margin-left:8px">${excluded.length} kişi (21+ X hariç)</span>` : ''}
          <div class="muted">${sel.size} kart seçili · İki günün ortak kişileri otomatik tekilleştirilir</div>
        </div>
        <div class="row">
          <button class="btn btn-sm ${apply20X ? 'btn-primary' : ''}" id="btn-toggle-20x">21+ X Hariç: ${apply20X ? 'Açık' : 'Kapalı'}</button>
          <button class="btn btn-sm ${rankOrdered ? 'btn-primary' : ''}" id="btn-toggle-rank">${rankOrdered ? 'Rütbe Sırası' : 'Tim + Rütbe'}</button>
        </div>
      </div>
    </div>

    <div class="grid-2 mb-12">
      <div class="card">
        <div class="tabs mb-12" style="width:100%">
          <button class="tab-btn ${dayTab === 'today' ? 'active' : ''}" data-otab="today">Seçili Gün (${todayCards.length})</button>
          <button class="tab-btn ${dayTab === 'prev' ? 'active' : ''}" data-otab="prev">Önceki Gün (${prevCards.length})</button>
        </div>
        ${visibleCards.length === 0 ? '<div class="muted">Bu güne ait faaliyet kartı yok.</div>' : `
          <div class="stack" style="gap:8px">
            ${visibleCards.map((c) => `
              <label class="mcard row-between" style="cursor:pointer">
                <span class="row" style="gap:8px">
                  <input type="checkbox" data-card-chk="${c.id}" ${sel.has(c.id) ? 'checked' : ''} style="width:18px;height:18px" />
                  <strong>${app.esc(c.faaliyetAdi)}</strong>
                </span>
                <span class="pill pill-primary">${asgCount(c.id)} kişi</span>
              </label>
            `).join('')}
          </div>
        `}
      </div>

      <div class="card">
        <h3 style="margin-top:0">Çıktı Ayarları & İndir</h3>
        <div class="field">
          <label>Saat Aralığı (İsteğe Bağlı)</label>
          <input class="input" id="out-time" placeholder="Örn: 08:00-17:00" value="${app.esc(timeRange)}" />
        </div>
        <div class="field">
          <label>Resmi Belge Düzeni (A4 Stil)</label>
          <select class="input" id="out-style">
            <option value="1" ${style === 1 ? 'selected' : ''}>Stil 1: Dikey Blok Mimarisi (VIP)</option>
            <option value="2" ${style === 2 ? 'selected' : ''}>Stil 2: Akıllı Sayfa Kırılımı (5 Sütun)</option>
            <option value="3" ${style === 3 ? 'selected' : ''}>Stil 3: Askeri Şerit Başlık</option>
          </select>
        </div>
        <div class="action-grid">
          <button class="btn btn-primary" id="btn-out-print" ${included.length ? '' : 'disabled'}>🖨 A4 Yazdır / PDF</button>
          <button class="btn" id="btn-out-xls" ${included.length ? '' : 'disabled'}>📊 Resmi Excel (.xls)</button>
          <button class="btn" id="btn-out-png" ${included.length ? '' : 'disabled'}>🖼 Uzun Görsel (.png)</button>
          <button class="btn" id="btn-out-txt" ${included.length ? '' : 'disabled'}>📋 Metin Kopyala</button>
        </div>
      </div>
    </div>

    ${included.length > 0 ? `
      <div class="card">
        <div class="row-between mb-12">
          <strong>Resmi Evrak Önizlemesi</strong>
          <span class="muted">${app.esc(signers[0].name)} / ${app.esc(signers[1].name)}</span>
        </div>
        <div style="overflow-x:auto;background:#FFF;color:#111;padding:12px;border-radius:10px;border:1px solid var(--border)">
          ${window.NizamRoster.buildOfficialHtml(included, date, { timeRange, style, signers })}
        </div>
      </div>
    ` : ''}
  `;

  root.querySelector('[data-back]').addEventListener('click', () => app.navigate('dashboard'));
  const shift = (d) => { const x = new Date(`${date}T12:00:00`); x.setDate(x.getDate() + d); app.ui.outputDate = x.toISOString().slice(0, 10); app.render(); };
  root.querySelector('#out-prev-d').addEventListener('click', () => shift(-1));
  root.querySelector('#out-next-d').addEventListener('click', () => shift(1));
  root.querySelector('#out-date').addEventListener('change', (e) => { app.ui.outputDate = e.target.value; app.render(); });
  root.querySelectorAll('[data-otab]').forEach((b) => b.addEventListener('click', () => { app.ui.outputDayTab = b.getAttribute('data-otab'); app.render(); }));
  root.querySelectorAll('[data-card-chk]').forEach((chk) => chk.addEventListener('change', () => {
    const id = Number(chk.getAttribute('data-card-chk'));
    chk.checked ? sel.add(id) : sel.delete(id);
    app.render();
  }));
  root.querySelector('#btn-toggle-20x').addEventListener('click', () => { app.ui.outputApply20X = !apply20X; app.render(); });
  root.querySelector('#btn-toggle-rank').addEventListener('click', () => { app.ui.outputRankOrdered = !rankOrdered; app.render(); });
  root.querySelector('#out-time').addEventListener('input', (e) => { app.ui.outputTimeRange = e.target.value; });
  root.querySelector('#out-style').addEventListener('change', (e) => { app.ui.outputStyle = Number(e.target.value); app.render(); });

  root.querySelector('#btn-out-print').addEventListener('click', () => {
    const html = window.NizamRoster.buildOfficialHtml(included, date, { timeRange: app.ui.outputTimeRange || '', style, signers });
    window.NizamExporters.printHtml('', html);
  });
  root.querySelector('#btn-out-xls').addEventListener('click', () => {
    window.NizamRoster.exportOfficialExcel(included, date, { timeRange: app.ui.outputTimeRange || '', signers });
    app.toast(window.NizamI18n.msg.excelDownloaded, 'ok');
  });
  root.querySelector('#btn-out-png').addEventListener('click', () => {
    window.NizamRoster.exportLongPng(included, date, { timeRange: app.ui.outputTimeRange || '', signers });
    app.toast(window.NizamI18n.msg.pngDownloaded, 'ok');
  });
  root.querySelector('#btn-out-txt').addEventListener('click', async () => {
    const txt = window.NizamRoster.buildWhatsAppText(included, date, app.ui.outputTimeRange || '');
    try { await navigator.clipboard.writeText(txt); app.toast(window.NizamI18n.msg.copied, 'ok'); }
    catch (_) { app.openModal('Metin Listesi', `<textarea class="input" rows="12">${app.esc(txt)}</textarea>`); }
  });

  root.querySelector('#btn-edit-signers').addEventListener('click', () => {
    app.openModal('İmza Bloğu (Tanzim / Tasdik)', `
      <h4 style="margin:0 0 8px">TANZİM EDEN</h4>
      <div class="field"><label>Ad Soyad</label><input class="input" id="s0-name" value="${app.esc(signers[0].name)}" /></div>
      <div class="grid-2">
        <div class="field"><label>Rütbe</label><input class="input" id="s0-rank" value="${app.esc(signers[0].rank)}" /></div>
        <div class="field"><label>Görev</label><input class="input" id="s0-role" value="${app.esc(signers[0].role)}" /></div>
      </div>
      <h4 style="margin:12px 0 8px">TASDİK EDEN</h4>
      <div class="field"><label>Ad Soyad</label><input class="input" id="s1-name" value="${app.esc(signers[1].name)}" /></div>
      <div class="grid-2">
        <div class="field"><label>Rütbe</label><input class="input" id="s1-rank" value="${app.esc(signers[1].rank)}" /></div>
        <div class="field"><label>Görev</label><input class="input" id="s1-role" value="${app.esc(signers[1].role)}" /></div>
      </div>
      <div class="row" style="justify-content:flex-end;margin-top:12px">
        <button class="btn" data-close-modal>İptal</button>
        <button class="btn btn-primary" id="btn-save-sig">Kaydet</button>
      </div>
    `, (modal) => {
      modal.querySelector('#btn-save-sig').addEventListener('click', () => {
        window.NizamStore.setSigners([
          { name: modal.querySelector('#s0-name').value.trim(), rank: modal.querySelector('#s0-rank').value.trim(), role: modal.querySelector('#s0-role').value.trim() },
          { name: modal.querySelector('#s1-name').value.trim(), rank: modal.querySelector('#s1-rank').value.trim(), role: modal.querySelector('#s1-role').value.trim() },
        ]);
        app.closeModal();
        app.toast(window.NizamI18n.msg.saved, 'ok');
        app.render();
      });
    });
  });
};
