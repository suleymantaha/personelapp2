window.NizamViews = window.NizamViews || {};

window.NizamViews.dashboard = (root, app) => {
  const st = window.NizamStore.getState();
  const today = window.NizamStore.todayIso(0);
  const tomorrow = window.NizamStore.todayIso(1);
  const activePersonnel = st.tables.personnel.filter((p) => p.aktif !== false);
  const todayActs = st.tables.activities.filter((a) => a.tarih === today);
  const tomorrowActs = st.tables.activities.filter((a) => a.tarih === tomorrow);
  const todayActIds = new Set(todayActs.map((a) => a.id));
  const assignedToday = new Set(st.tables.assignments.filter((a) => todayActIds.has(a.faaliyetId)).map((a) => a.personelId));

  const now = new Date();
  const y = now.getFullYear(), m = now.getMonth() + 1;
  const ymPrefix = `${y}-${String(m).padStart(2, '0')}-`;
  const monthActIds = new Set(st.tables.activities.filter((a) => (a.tarih || '').startsWith(ymPrefix)).map((a) => a.id));
  const xByPerson = new Map();
  for (const a of st.tables.assignments) {
    if (!monthActIds.has(a.faaliyetId)) continue;
    if (window.NizamStore.dutyInfo(a.gorevVeyaIzin).countsX) {
      xByPerson.set(a.personelId, (xByPerson.get(a.personelId) || 0) + 1);
    }
  }
  const near20X = [...xByPerson.values()].filter((v) => v >= 18).length;

  root.innerHTML = `
    <div class="card mb-12">
      <div class="row-between">
        <div class="row">
          <span class="pill pill-primary">Bugün · ${app.esc(window.NizamRoster.fmtTrDate(today))} (${todayActs.length} Kart)</span>
          <span class="pill">Yarın · ${app.esc(window.NizamRoster.fmtTrDate(tomorrow))} (${tomorrowActs.length} Kart)</span>
        </div>
        <div class="row">
          <span class="pill pill-success">${activePersonnel.length} Mevcut</span>
          <span class="pill">${assignedToday.size} Atanmış</span>
          ${near20X > 0 ? `<span class="pill pill-warning">${near20X} kişi 18+ X</span>` : ''}
        </div>
      </div>
      ${!window.NizamStore.isStorageOk() ? `<p class="muted mt-12" style="color:var(--warning)">⚠ ${app.esc(window.NizamI18n.msg.storageWarning)}</p>` : ''}
    </div>

    <div class="bento-grid-top">
      <button class="card bento-hero" data-nav="activities">
        <div class="row-between">
          <span class="pill" style="background:rgba(255,255,255,.2);color:#FFF">📋 Günlük Operasyon</span>
          <span class="pill" style="background:rgba(255,255,255,.2);color:#FFF">${todayActs.length} Kart</span>
        </div>
        <div>
          <div class="bento-title" style="font-size:20px">Faaliyet Çizelgesi</div>
          <div class="bento-sub">Tim/personel seç, 18 görev türünden ata, önizle ve kaydet</div>
        </div>
      </button>

      <div class="stack">
        <button class="card bento-card" style="min-height:76px" data-nav="bulkText">
          <div class="row-between">
            <div>
              <div class="bento-title" style="margin:0">Metinden Toplu Aktar</div>
              <div class="bento-sub">WhatsApp listesini yapıştırıp otomatik eşleştir</div>
            </div>
            <span class="pill pill-success">WhatsApp →</span>
          </div>
        </button>
        <button class="card bento-card" style="min-height:76px" data-nav="output">
          <div class="row-between">
            <div>
              <div class="bento-title" style="margin:0">Çıktı Merkezi</div>
              <div class="bento-sub">2 gün birleştir, 20-X kuralı, imzalı A4 PDF · XLS · PNG</div>
            </div>
            <span class="pill pill-primary">Çıktı Al →</span>
          </div>
        </button>
      </div>
    </div>

    <div class="bento-grid-main">
      <button class="card bento-card" data-nav="matrix">
        <div class="row-between"><span class="pill pill-primary">📅 Matris</span><span class="pill">${window.NizamI18n.monthsTr[m - 1]}</span></div>
        <div>
          <div class="bento-title">Aylık Matris & 20-X</div>
          <div class="bento-sub">1–31 gün hücre düzenleme, 20-X takibi ve Excel</div>
        </div>
      </button>

      <button class="card bento-card" data-nav="analytics">
        <div class="row-between"><span class="pill pill-success">📊 Analiz</span><span class="pill">${st.tables.squads.length} Tim</span></div>
        <div>
          <div class="bento-title">Tim Görev Analizi</div>
          <div class="bento-sub">Dönem bazlı tim yükü, X ortalaması ve sıradaki tim</div>
        </div>
      </button>

      <button class="card bento-card" data-nav="personnel">
        <div class="row-between"><span class="pill pill-warning">👥 Kadro</span><span class="pill">${activePersonnel.length} Kişi</span></div>
        <div>
          <div class="bento-title">Personel & Tim</div>
          <div class="bento-sub">${st.tables.squads.length} tim, kıdem sıralaması ve toplu ekleme</div>
        </div>
      </button>

      <button class="card bento-card" data-nav="backup">
        <div class="row-between"><span class="pill">💾 Senkron</span><span class="pill pill-success">.nizam</span></div>
        <div>
          <div class="bento-title">Tam Yedek Al / Yükle</div>
          <div class="bento-sub">Telefon ↔ Kurum PC SHA-256 kayıpsız aktarım</div>
        </div>
      </button>
    </div>
  `;

  root.querySelectorAll('[data-nav]').forEach((el) => {
    el.addEventListener('click', () => app.navigate(el.getAttribute('data-nav')));
  });
};
