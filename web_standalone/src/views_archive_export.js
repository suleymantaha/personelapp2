// Nizam Standalone v2 — Activity Archive Export Sheet Modal
window.NizamArchiveExport = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const I18N = window.NizamI18n;
  const ROS = window.NizamRoster;

  const PRINT_STYLES = [
    ['verticalBlock', 'Stil 1: Dikey Blok Mimarisi'],
    ['smartPageChunk', 'Stil 2: Akıllı Sayfa Kırılımı'],
    ['headerBand', 'Stil 3: Askeri Şerit Başlık'],
  ];

  function printStyleOptionsHtml(selectedStyle) {
    return PRINT_STYLES.map(([val, lbl]) => `<option value="${val}" ${selectedStyle === val ? 'selected' : ''}>${lbl}</option>`).join('');
  }

  function titleMetaFieldsHtml(prefix, meta = {}) {
    const hist = ST.getTitleMetaHistory?.() || { bolge: [], gorevSekli: [] };
    const areaDefaults = (I18N.TEMGUNDRAP_AREAS || []).map((a) => a.replace(/\s+BÖLGESİ$/i, '').trim()).filter(Boolean);
    const areaOpts = [...new Set([...(hist.bolge || []), ...areaDefaults])];
    const dutyOpts = [...new Set([...(hist.gorevSekli || []), ...(I18N.TITLE_DUTY_TYPES || [])])];
    return `
      <div class="grid-2 mt-8">
        <div class="field">
          <label>Bölge Adı (başlığa yazılır)</label>
          <input class="input" id="${prefix}-bolge" list="${prefix}-dl-bolge" maxlength="120" value="${DOM.esc(meta?.bolge || '')}" placeholder="Örn: HEYBET TEPE" />
          <datalist id="${prefix}-dl-bolge">${areaOpts.map((v) => `<option value="${DOM.esc(v)}"></option>`).join('')}</datalist>
        </div>
        <div class="field">
          <label>Görev Şekli</label>
          <input class="input" id="${prefix}-gorev" list="${prefix}-dl-gorev" maxlength="120" value="${DOM.esc(meta?.gorevSekli || '')}" placeholder="Örn: PUSU" />
          <datalist id="${prefix}-dl-gorev">${dutyOpts.map((v) => `<option value="${DOM.esc(v)}"></option>`).join('')}</datalist>
        </div>
      </div>
      <div class="muted small mt-8" id="${prefix}-title-prev"></div>
    `;
  }

  function readTitleMeta(box, prefix) {
    return {
      bolge: (box.querySelector(`#${prefix}-bolge`)?.value || '').trim(),
      gorevSekli: (box.querySelector(`#${prefix}-gorev`)?.value || '').trim(),
    };
  }

  function openExportSheet(app, actIds, dateIso, label) {
    const signers = ST.getSigners();
    const prefs = ROS.getPrintPrefs();
    const initMeta = ROS.resolveTitleMeta(ST.get(), actIds, { dateIso });

    app.openModal(`Çıktı Al — ${label}`, `
      <div class="field">
        <label>Saat Aralığı (İsteğe Bağlı)</label>
        <div class="chip-row">
          ${I18N.TIME_PRESETS.map((t) => `<span class="chip" data-tp="${t}">${t}</span>`).join('')}
          <span class="chip" data-tp="">Temizle</span>
        </div>
        <input class="input mt-8" id="exp-time" placeholder="Örn: 06.00-08.00" />
      </div>
      ${titleMetaFieldsHtml('exp', initMeta)}
      <div class="grid-2 mt-8">
        <div class="field"><label>A4 Yazdırma Stili</label>
          <select class="select" id="exp-style">${printStyleOptionsHtml(prefs.style)}</select>
        </div>
        <div class="field"><label>Alt Blok</label>
          <select class="select" id="exp-sig">
            <option value="0" selected>İmzasız (Dikey Birleştirme)</option>
            <option value="1">İmzalar (TANZİM / TASDİK · Tam Çizgili)</option>
          </select>
        </div>
      </div>
      <div class="card" style="padding:10px;margin-bottom:10px">
        <label class="row small" style="cursor:pointer"><input type="checkbox" id="exp-no-sum" ${!prefs.includeSummaryInPrint ? 'checked' : ''} /> Çıktı sonu bilgi/icmal satırlarını yazdırma dışı tut (Excel Print_Area dahil)</label>
        <label class="row small mt-8" style="cursor:pointer"><input type="checkbox" id="exp-fit1" ${prefs.fitSinglePage ? 'checked' : ''} /> Uygun listeleri tek A4 sayfasına otomatik sığdır</label>
      </div>
      <div class="grid-2 mt-8">
        <button class="btn btn-primary" id="exp-print">🖨️ Yazdır / PDF</button>
        <button class="btn btn-ok" id="exp-xls">📊 Excel (.xls)</button>
        <button class="btn btn-soft" id="exp-png">🖼️ Tek PNG</button>
        <button class="btn" id="exp-wa">💬 WhatsApp Metin</button>
      </div>
    `, (box) => {
      const tInp = box.querySelector('#exp-time');
      const prevEl = box.querySelector('#exp-title-prev');
      const updatePrev = () => {
        if (!prevEl) return;
        const meta = readTitleMeta(box, 'exp');
        prevEl.textContent = `Başlık: ${ROS.formatOfficialTitle(dateIso, tInp.value.trim(), meta)}`;
      };
      tInp.oninput = updatePrev;
      box.querySelector('#exp-bolge')?.addEventListener('input', updatePrev);
      box.querySelector('#exp-gorev')?.addEventListener('input', updatePrev);
      box.querySelectorAll('[data-tp]').forEach((el) => { el.onclick = () => { tInp.value = el.dataset.tp; updatePrev(); }; });
      updatePrev();
      const getOpts = () => {
        const timeRange = tInp.value.trim();
        const meta = readTitleMeta(box, 'exp');
        const stNow = ST.get();
        const sameDayIds = actIds.filter((id) => stNow.tables.activities.some((a) => a.id === id && a.tarih === dateIso));
        ST.setActivityTitleMeta(sameDayIds.length ? sameDayIds : actIds, meta);
        const style = box.querySelector('#exp-style').value;
        const includeSig = box.querySelector('#exp-sig').value === '1';
        const includeSummaryInPrint = !box.querySelector('#exp-no-sum').checked;
        const fitSinglePage = box.querySelector('#exp-fit1').checked;
        ROS.savePrintPrefs({ style, includeSummaryInPrint, fitSinglePage });
        const rows = ROS.buildRosterRows(ST.get(), actIds, { combinedUnit: false });
        return {
          title: ROS.formatOfficialTitle(dateIso, timeRange, meta), rows, signers,
          style, includeSignatures: includeSig, includeSummaryInPrint, fitSinglePage, dateIso,
        };
      };
      box.querySelector('#exp-print').onclick = () => { app.closeModal(); ROS.printOfficialRoster(getOpts()); };
      box.querySelector('#exp-xls').onclick = () => {
        const fname = `${DOM.sanitizeFilename(`${label}_${dateIso}`, 'Liste')}.xls`;
        ROS.exportOfficialExcel(getOpts(), fname);
        app.toast('Excel indirildi (Print_Area ayarlı).', 'ok');
      };
      box.querySelector('#exp-png').onclick = () => {
        const fname = `${DOM.sanitizeFilename(`${label}_${dateIso}`, 'Liste')}.png`;
        const res = ROS.exportOfficialPng(getOpts(), fname);
        if (res?.empty) { app.toast('Aktarılacak personel bulunamadı.', 'warn'); return; }
        if (!res?.truncated) app.toast('PNG indirildi.', 'ok');
      };
      box.querySelector('#exp-wa').onclick = () => {
        const txt = ROS.generateWhatsAppText(getOpts());
        if (!navigator.clipboard?.writeText) { app.toast('Pano erişimi desteklenmiyor.', 'warn'); return; }
        navigator.clipboard.writeText(txt).then(() => app.toast(I18N.msg.copied, 'ok')).catch(() => app.toast('Kopyalanamadı.', 'warn'));
      };
    });
  }

  return { openExportSheet, titleMetaFieldsHtml, readTitleMeta, printStyleOptionsHtml };
})();
