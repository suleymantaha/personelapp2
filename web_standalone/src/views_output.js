// Nizam Standalone v2 — Output Center (2-Day Merge, 20-X Rule, Signers, Print Preferences)
window.NizamViewOutput = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const MX = window.NizamMatrix;
  const ROS = window.NizamRoster;
  const I18N = window.NizamI18n;

  let curDate = DOM.todayIso();
  let dayTab = 'today'; // today | prev
  let selCurrent = [];
  let selPrev = [];
  let previewMode = false;
  let ruleApplied = false;
  let timeRange = '';
  let titleMeta = null;
  let includeSig = true;
  let preferredFormat = null; // 'pdf' | 'xls' | 'png' | null
  const FORMAT_LABELS = { pdf: 'A4 PDF / Yazdır', xls: 'Excel (.xls)', png: 'Tek PNG Görsel' };

  function renderOutput(root, app, params = {}) {
    const isInternal = Boolean(params && params._internal);
    const incomingDate = params && params.date ? DOM.safeIsoDate(params.date, curDate) : null;
    if (incomingDate && incomingDate !== curDate) {
      curDate = incomingDate;
      selCurrent = []; selPrev = []; previewMode = false; ruleApplied = false; titleMeta = null;
    } else if (!isInternal) {
      previewMode = false;
      ruleApplied = false;
      titleMeta = null;
    }
    curDate = DOM.safeIsoDate(curDate, DOM.todayIso());
    const incomingFmt = (params && typeof params.format === 'string' && FORMAT_LABELS[params.format]) ? params.format : null;
    if (!isInternal) {
      preferredFormat = incomingFmt;
    }
    const st = ST.get();
    const prevDate = DOM.addDays(curDate, -1);
    const curActs = st.tables.activities.filter((a) => a.tarih === curDate);
    const prevActs = st.tables.activities.filter((a) => a.tarih === prevDate);

    selCurrent = selCurrent.filter((id) => curActs.some((a) => a.id === id));
    selPrev = selPrev.filter((id) => prevActs.some((a) => a.id === id));
    if (!isInternal && incomingFmt && curActs.length > 0) {
      selCurrent = curActs.map((a) => a.id);
      selPrev = [];
      previewMode = true;
    }
    const allSelectedIds = [...selCurrent, ...selPrev];

    if (previewMode && allSelectedIds.length > 0) {
      renderPreview(root, app, allSelectedIds);
      return;
    }

    const activePIds = new Set(st.tables.personnel.filter((p) => p && p.aktif !== false && !p.isDemo).map((p) => p.id));
    const selCurSet = new Set(selCurrent);
    const selPrevSet = new Set(selPrev);
    const actCounts = new Map();
    const pSetCur = new Set();
    const pSetPrev = new Set();
    for (const a of st.tables.assignments) {
      if (a.durum !== 'onaylandi') continue;
      if (!activePIds.has(a.personelId)) continue;
      if (!DOM.isOperationalDuty(a.gorevVeyaIzin)) continue;
      actCounts.set(a.faaliyetId, (actCounts.get(a.faaliyetId) || 0) + 1);
      if (selCurSet.has(a.faaliyetId)) pSetCur.add(a.personelId);
      if (selPrevSet.has(a.faaliyetId)) pSetPrev.add(a.personelId);
    }
    const unionCount = new Set([...pSetCur, ...pSetPrev]).size;
    const commonCount = [...pSetCur].filter((id) => pSetPrev.has(id)).length;

    const listActs = dayTab === 'today' ? curActs : prevActs;
    const selList = dayTab === 'today' ? selCurrent : selPrev;

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="ro-back">←</button>
          <div>
            <h1 class="page-title">Çıktı Hazırla</h1>
            <div class="page-sub">Bugün ve önceki gün kartlarını birleştir${preferredFormat && FORMAT_LABELS[preferredFormat] ? ` · Hedef: ${DOM.esc(FORMAT_LABELS[preferredFormat])}` : ''}</div>
          </div>
        </div>
        <button class="btn btn-sm btn-soft" id="ro-monthly-batch">📅 Ay Sonu Toplu</button>
      </div>

      <div class="card">
        <div class="row-between">
          <div class="row">
            <label style="font-weight:700">Çıktı Tarihi:</label>
            <input type="date" class="input" id="ro-date" value="${DOM.esc(curDate)}" required style="width:auto" />
          </div>
          <div class="seg-bar">
            <button class="seg-btn ${dayTab === 'today' ? 'active' : ''}" id="ro-tab-cur">Bugün (${curActs.length})</button>
            <button class="seg-btn ${dayTab === 'prev' ? 'active' : ''}" id="ro-tab-prev">Önceki Gün (${prevActs.length})</button>
          </div>
        </div>
      </div>

      <div class="card mt-8">
        <div class="row-between">
          <strong>${DOM.esc(dayTab === 'today' ? DOM.fmtDateTr(curDate) : DOM.fmtDateTr(prevDate))} Kartları</strong>
          <button class="btn btn-sm" id="ro-sel-all-tab">Bu Günün Tümünü Seç</button>
        </div>
        <div class="mt-8">
          ${listActs.map((a) => {
            const cnt = actCounts.get(a.id) || 0;
            const checked = selList.includes(a.id);
            return `<div class="act-card ${checked ? 'selected' : ''}" data-pick-act="${a.id}">
              <div class="row">
                <input type="checkbox" ${checked ? 'checked' : ''} style="width:18px;height:18px" />
                <strong>${DOM.esc(a.faaliyetAdi)}</strong>
              </div>
              <span class="pill">${cnt} kişi</span>
            </div>`;
          }).join('') || '<div class="empty-state">Bu tarihte kart bulunmuyor.</div>'}
        </div>
      </div>

      <div class="card mt-8 row-between">
        <div>
          <strong>${unionCount} benzersiz kişi</strong> · ${allSelectedIds.length} kart seçili
          <div class="muted small">Bugün: ${pSetCur.size} · Önceki gün: ${pSetPrev.size}${commonCount ? ` · Ortak: ${commonCount}` : ''}</div>
        </div>
        <button class="btn btn-primary" id="ro-go-preview" ${allSelectedIds.length === 0 ? 'disabled' : ''}>Önizlemeye Geç →</button>
      </div>
    `;

    root.querySelector('#ro-back').onclick = () => app.back();
    root.querySelector('#ro-monthly-batch').onclick = () => app.go('monthly-batch', { ym: curDate.slice(0, 7) });
    root.querySelector('#ro-date').onchange = (e) => {
      if (!DOM.isValidIsoDate(e.target.value)) { e.target.value = curDate; return; }
      curDate = e.target.value; selCurrent = []; selPrev = []; titleMeta = null; renderOutput(root, app, { _internal: true });
    };
    root.querySelector('#ro-tab-cur').onclick = () => { dayTab = 'today'; renderOutput(root, app, { _internal: true }); };
    root.querySelector('#ro-tab-prev').onclick = () => { dayTab = 'prev'; renderOutput(root, app, { _internal: true }); };
    root.querySelector('#ro-sel-all-tab').onclick = () => {
      if (dayTab === 'today') selCurrent = curActs.map((a) => a.id);
      else selPrev = prevActs.map((a) => a.id);
      renderOutput(root, app, { _internal: true });
    };
    root.querySelectorAll('[data-pick-act]').forEach((el) => {
      el.onclick = () => {
        const id = Number(el.dataset.pickAct);
        const arr = dayTab === 'today' ? selCurrent : selPrev;
        const idx = arr.indexOf(id);
        if (idx >= 0) arr.splice(idx, 1); else arr.push(id);
        renderOutput(root, app, { _internal: true });
      };
    });
    root.querySelector('#ro-go-preview').onclick = () => { previewMode = true; ruleApplied = false; titleMeta = null; renderOutput(root, app, { _internal: true }); };
  }

  function renderPreview(root, app, actIds) {
    const st = ST.get();
    const prefs = ROS.getPrintPrefs();
    const baseRows = ROS.buildRosterRows(st, actIds, { combinedUnit: true, rankOrdered: true });
    const ruleRes = MX.applyRosterMatrixXRule(st, curDate, baseRows, true);
    const xDaysMap = new Map();
    ruleRes.included.forEach((r) => xDaysMap.set(r.personelId, r.xDays));
    ruleRes.excluded.forEach((r) => xDaysMap.set(r.personelId, r.xDays));
    const baseWithX = baseRows.map((r) => ({ ...r, xDays: xDaysMap.get(r.personelId) ?? 0 }));
    const activeRows = ruleApplied ? ruleRes.included : baseWithX;
    const signers = ST.getSigners();
    if (!titleMeta) titleMeta = ROS.resolveTitleMeta(st, actIds, { dateIso: curDate });

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="rp-back">←</button>
          <div>
            <h1 class="page-title">Çıktı Önizleme</h1>
            <div class="page-sub">${DOM.esc(DOM.fmtDateTr(curDate))} · ${activeRows.length} Personel · ${actIds.length} Kart</div>
          </div>
        </div>
      </div>

      <div class="card">
        <div class="row-between">
          <div>
            <span class="badge badge-danger">21+ X</span>
            <strong style="margin-left:6px">20-X Sınır Kuralı (1–${DOM.esc(DOM.fmtDateTr(curDate))})</strong>
            <div class="muted small">Seçilen güne kadar 20 X'i aşan personeller otomatik hariç tutulur.</div>
          </div>
          <button class="btn btn-sm ${ruleApplied ? 'btn-ok' : 'btn-primary'}" id="rp-toggle-rule">
            ${ruleApplied ? 'Normal Listeye Dön' : 'Kurallı Çıktıyı Önizle'}
          </button>
        </div>
        ${ruleApplied ? `<div class="row mt-8">
          <span class="badge badge-ok">${ruleRes.included.length} kişi çıktıda</span>
          <button class="btn btn-sm btn-danger" id="rp-show-excl">${ruleRes.excluded.length} kişi hariç (Detay)</button>
        </div>` : ''}
      </div>

      <div class="card mt-8">
        <div class="row-between">
          <strong>İmzalar (TANZİM EDEN / TASDİK EDEN)</strong>
          <button class="btn btn-sm" id="rp-edit-sig">Düzenle</button>
        </div>
        <div class="grid-2 mt-8 small">
          ${signers.map((s) => `<div style="padding:8px;border:1px solid var(--border);border-radius:10px">
            <div class="muted">${DOM.esc(s.title)}</div>
            <strong>${DOM.esc(s.name)}</strong> · ${DOM.esc(s.rank)}<br/>${DOM.esc(s.role)}
          </div>`).join('')}
        </div>
      </div>

      <div class="card mt-8">
        <div class="grid-2">
          <div class="field"><label>Saat Aralığı (Opsiyonel)</label>
            <input class="input" id="rp-time" value="${DOM.esc(timeRange)}" placeholder="06.00-08.00" />
            <div class="chip-row mt-8">${I18N.TIME_PRESETS.map((t) => `<span class="chip" data-rtp="${t}">${t}</span>`).join('')}</div>
          </div>
          <div class="field"><label>A4 Yazdırma Stili</label>
            <select class="select" id="rp-style">${window.NizamArchiveExport.printStyleOptionsHtml(prefs.style)}</select>
          </div>
        </div>
        ${window.NizamArchiveExport.titleMetaFieldsHtml('rp', titleMeta)}
        <div class="row mt-8" style="gap:14px">
          <label class="row small" style="cursor:pointer"><input type="checkbox" id="rp-sig" ${includeSig ? 'checked' : ''} /> İmza Bloğu</label>
          <label class="row small" style="cursor:pointer"><input type="checkbox" id="rp-nosum" ${!prefs.includeSummaryInPrint ? 'checked' : ''} /> Bilgi/İcmal Yazdırma Dışı (Print_Area)</label>
          <label class="row small" style="cursor:pointer"><input type="checkbox" id="rp-fit1" ${prefs.fitSinglePage ? 'checked' : ''} /> Tek Sayfaya Sığdır</label>
        </div>
        <div class="grid-4 mt-12">
          <button class="btn btn-primary" id="rp-print" ${preferredFormat === 'pdf' ? 'style="box-shadow:0 0 0 3px var(--primary-soft),0 0 0 2px var(--primary)"' : ''}>🖨️ Yazdır / PDF</button>
          <button class="btn btn-ok" id="rp-xls" ${preferredFormat === 'xls' ? 'style="box-shadow:0 0 0 3px var(--ok-bg),0 0 0 2px var(--ok)"' : ''}>📊 Excel (.xls)</button>
          <button class="btn btn-soft" id="rp-png" ${preferredFormat === 'png' ? 'style="box-shadow:0 0 0 3px var(--primary-soft),0 0 0 2px var(--primary)"' : ''}>🖼️ Tek PNG</button>
          <button class="btn" id="rp-wa">💬 WhatsApp</button>
        </div>
      </div>

      <div class="card mt-8">
        <div class="card-title">Personel Listesi (${activeRows.length})</div>
        <div class="table-wrap">
          <table class="tbl">
            <thead><tr><th>S.Nu</th><th>Birliği</th><th>Rütbe</th><th>Adı Soyadı</th><th>X</th></tr></thead>
            <tbody>${activeRows.map((r) => `<tr><td>${r.sNu}</td><td>${DOM.esc(r.birligi)}</td><td>${DOM.esc(r.rutbe)}</td><td><strong>${DOM.esc(r.adSoyad)}</strong></td><td>${r.xDays ?? '-'}</td></tr>`).join('')}</tbody>
          </table>
        </div>
      </div>
    `;

    root.querySelector('#rp-back').onclick = () => { previewMode = false; renderOutput(root, app, { _internal: true }); };
    root.querySelector('#rp-toggle-rule').onclick = () => { ruleApplied = !ruleApplied; renderPreview(root, app, actIds); };
    const prevEl = root.querySelector('#rp-title-prev');
    const updatePrev = () => {
      if (prevEl) prevEl.textContent = `Başlık: ${ROS.formatOfficialTitle(curDate, timeRange, titleMeta)}`;
    };
    const saveMeta = () => {
      const stNow = ST.get();
      const sameDayIds = actIds.filter((id) => stNow.tables.activities.some((a) => a.id === id && a.tarih === curDate));
      ST.setActivityTitleMeta(sameDayIds.length ? sameDayIds : actIds, titleMeta);
    };
    const syncMetaInputs = () => {
      titleMeta = window.NizamArchiveExport.readTitleMeta(root, 'rp');
      updatePrev();
    };
    root.querySelector('#rp-time').oninput = (e) => { timeRange = e.target.value; updatePrev(); };
    root.querySelector('#rp-bolge')?.addEventListener('input', syncMetaInputs);
    root.querySelector('#rp-gorev')?.addEventListener('input', syncMetaInputs);
    root.querySelector('#rp-bolge')?.addEventListener('change', () => { syncMetaInputs(); saveMeta(); });
    root.querySelector('#rp-gorev')?.addEventListener('change', () => { syncMetaInputs(); saveMeta(); });
    updatePrev();
    root.querySelectorAll('[data-rtp]').forEach((el) => { el.onclick = () => { timeRange = el.dataset.rtp; renderPreview(root, app, actIds); }; });
    root.querySelector('#rp-style').onchange = (e) => { ROS.savePrintPrefs({ style: e.target.value }); };
    root.querySelector('#rp-sig').onchange = (e) => { includeSig = e.target.checked; };
    root.querySelector('#rp-nosum').onchange = (e) => { ROS.savePrintPrefs({ includeSummaryInPrint: !e.target.checked }); };
    root.querySelector('#rp-fit1').onchange = (e) => { ROS.savePrintPrefs({ fitSinglePage: e.target.checked }); };

    root.querySelector('#rp-show-excl')?.addEventListener('click', () => {
      app.openModal(`Hariç Tutulan Personeller (${ruleRes.excluded.length})`, ruleRes.excluded.length
        ? ruleRes.excluded.map((p, i) => `<div class="member-row"><div class="member-no">${i + 1}.</div><div class="member-info"><div class="member-name">${DOM.esc(p.adSoyad)}</div><div class="member-sub">${DOM.esc(p.rutbe)}</div></div><span class="badge badge-danger">${p.xDays} gün X</span></div>`).join('')
        : '<div class="empty-state">20-X sınırını aşan personel yok.</div>');
    });

    root.querySelector('#rp-edit-sig').onclick = () => {
      app.openModal('İmzacıları Düzenle', `
        ${signers.map((s, i) => `<div class="card">
          <strong>${DOM.esc(s.title)}</strong>
          <div class="field mt-8"><label>Ad Soyad</label><input class="input" id="sg-n-${i}" value="${DOM.esc(s.name)}" /></div>
          <div class="grid-2">
            <div class="field"><label>Rütbe</label><input class="input" id="sg-r-${i}" value="${DOM.esc(s.rank)}" /></div>
            <div class="field"><label>Görevi</label><input class="input" id="sg-d-${i}" value="${DOM.esc(s.role)}" /></div>
          </div>
        </div>`).join('')}
        <button class="btn btn-primary btn-block mt-12" id="sg-save">Kaydet</button>
      `, (box) => {
        box.querySelector('#sg-save').onclick = () => {
          const updated = signers.map((s, i) => ({
            title: s.title,
            name: box.querySelector(`#sg-n-${i}`).value.trim() || s.name,
            rank: box.querySelector(`#sg-r-${i}`).value.trim() || s.rank,
            role: box.querySelector(`#sg-d-${i}`).value.trim() || s.role,
          }));
          ST.saveSigners(updated);
          app.closeModal();
          app.toast('İmzacılar kaydedildi.', 'ok');
          renderPreview(root, app, actIds);
        };
      });
    };

    const getOpts = () => {
      syncMetaInputs();
      saveMeta();
      const p = ROS.getPrintPrefs();
      return {
        title: ROS.formatOfficialTitle(curDate, timeRange, titleMeta), rows: activeRows, signers,
        style: p.style, includeSignatures: includeSig,
        includeSummaryInPrint: p.includeSummaryInPrint, fitSinglePage: p.fitSinglePage, dateIso: curDate,
      };
    };
    root.querySelector('#rp-print').onclick = () => ROS.printOfficialRoster(getOpts());
    root.querySelector('#rp-xls').onclick = () => { ROS.exportOfficialExcel(getOpts(), `Secilen_Kartlar_${curDate}.xls`); app.toast('Excel indirildi (Print_Area ayarlı).', 'ok'); };
    root.querySelector('#rp-png').onclick = () => {
      const res = ROS.exportOfficialPng(getOpts(), `Secilen_Kartlar_${curDate}.png`);
      if (res?.empty) { app.toast('Aktarılacak personel bulunamadı.', 'warn'); return; }
      if (!res?.truncated) app.toast('PNG indirildi.', 'ok');
    };
    if (preferredFormat) {
      const focusId = preferredFormat === 'pdf' ? '#rp-print' : preferredFormat === 'xls' ? '#rp-xls' : preferredFormat === 'png' ? '#rp-png' : null;
      if (focusId) root.querySelector(focusId)?.focus();
    }
    root.querySelector('#rp-wa').onclick = () => {
      if (!navigator.clipboard?.writeText) { app.toast('Pano erişimi desteklenmiyor.', 'warn'); return; }
      navigator.clipboard.writeText(ROS.generateWhatsAppText(getOpts()))
        .then(() => app.toast(I18N.msg.copied, 'ok'))
        .catch(() => app.toast('Kopyalanamadı.', 'warn'));
    };
  }

  return { renderOutput };
})();
