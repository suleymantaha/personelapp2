// Nizam Standalone v2 — Activity Archive Export Sheet Modal
window.NizamArchiveExport = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const I18N = window.NizamI18n;
  const ROS = window.NizamRoster;

  function openExportSheet(app, actIds, dateIso, label) {
    const signers = ST.getSigners();
    const prefs = ROS.getPrintPrefs();

    app.openModal(`Çıktı Al — ${label}`, `
      <div class="field">
        <label>Saat Aralığı (İsteğe Bağlı)</label>
        <div class="chip-row">
          ${I18N.TIME_PRESETS.map((t) => `<span class="chip" data-tp="${t}">${t}</span>`).join('')}
          <span class="chip" data-tp="">Temizle</span>
        </div>
        <input class="input mt-8" id="exp-time" placeholder="Örn: 06.00-08.00" />
      </div>
      <div class="grid-2">
        <div class="field"><label>A4 Yazdırma Stili</label>
          <select class="select" id="exp-style">
            <option value="verticalBlock" ${prefs.style === 'verticalBlock' ? 'selected' : ''}>Stil 1: Dikey Blok Mimarisi</option>
            <option value="smartPageChunk" ${prefs.style === 'smartPageChunk' ? 'selected' : ''}>Stil 2: Akıllı Sayfa Kırılımı</option>
            <option value="headerBand" ${prefs.style === 'headerBand' ? 'selected' : ''}>Stil 3: Askeri Şerit Başlık</option>
          </select>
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
      box.querySelectorAll('[data-tp]').forEach((el) => { el.onclick = () => { tInp.value = el.dataset.tp; }; });
      const getOpts = () => {
        const timeRange = tInp.value.trim();
        const style = box.querySelector('#exp-style').value;
        const includeSig = box.querySelector('#exp-sig').value === '1';
        const includeSummaryInPrint = !box.querySelector('#exp-no-sum').checked;
        const fitSinglePage = box.querySelector('#exp-fit1').checked;
        ROS.savePrintPrefs({ style, includeSummaryInPrint, fitSinglePage });
        const rows = ROS.buildRosterRows(ST.get(), actIds, { combinedUnit: false });
        return {
          title: ROS.formatOfficialTitle(dateIso, timeRange), rows, signers,
          style, includeSignatures: includeSig, includeSummaryInPrint, fitSinglePage, dateIso,
        };
      };
      box.querySelector('#exp-print').onclick = () => { app.closeModal(); ROS.printOfficialRoster(getOpts()); };
      box.querySelector('#exp-xls').onclick = () => { ROS.exportOfficialExcel(getOpts(), `${label.replace(/\s+/g, '_')}_${dateIso}.xls`); app.toast('Excel indirildi (Print_Area ayarlı).', 'ok'); };
      box.querySelector('#exp-png').onclick = () => { ROS.exportOfficialPng(getOpts(), `${label.replace(/\s+/g, '_')}_${dateIso}.png`); app.toast('PNG indirildi.', 'ok'); };
      box.querySelector('#exp-wa').onclick = () => {
        const txt = ROS.generateWhatsAppText(getOpts());
        if (!navigator.clipboard?.writeText) { app.toast('Pano erişimi desteklenmiyor.', 'warn'); return; }
        navigator.clipboard.writeText(txt).then(() => app.toast('WhatsApp metni panoya kopyalandı.', 'ok')).catch(() => app.toast('Kopyalanamadı.', 'warn'));
      };
    });
  }

  return { openExportSheet };
})();
