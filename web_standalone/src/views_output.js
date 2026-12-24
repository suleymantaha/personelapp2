// Nizam Standalone v2 — Output Center (2-Day Merge, 20-X Rule, Signers) + Monthly & Daily Batch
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
  let printStyle = 'verticalBlock';

  function renderOutput(root, app, params = {}) {
    if (params.date && params.date !== curDate) {
      curDate = params.date;
      selCurrent = []; selPrev = []; previewMode = false; ruleApplied = false;
    }
    const st = ST.get();
    const prevDate = DOM.addDays(curDate, -1);
    const curActs = st.tables.activities.filter((a) => a.tarih === curDate);
    const prevActs = st.tables.activities.filter((a) => a.tarih === prevDate);

    // Clean stale selections
    selCurrent = selCurrent.filter((id) => curActs.some((a) => a.id === id));
    selPrev = selPrev.filter((id) => prevActs.some((a) => a.id === id));
    const allSelectedIds = [...selCurrent, ...selPrev];

    if (previewMode && allSelectedIds.length > 0) {
      renderPreview(root, app, allSelectedIds);
      return;
    }

    const pSetCur = new Set();
    const pSetPrev = new Set();
    st.tables.assignments.forEach((a) => {
      if (a.durum !== 'onaylandi') return;
      if (selCurrent.includes(a.faaliyetId)) pSetCur.add(a.personelId);
      if (selPrev.includes(a.faaliyetId)) pSetPrev.add(a.personelId);
    });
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
            <div class="page-sub">Bugün ve önceki gün kartlarını birleştir</div>
          </div>
        </div>
        <button class="btn btn-sm btn-soft" id="ro-monthly-batch">📅 Ay Sonu Toplu</button>
      </div>

      <div class="card">
        <div class="row-between">
          <div class="row">
            <label style="font-weight:700">Çıktı Tarihi:</label>
            <input type="date" class="input" id="ro-date" value="${curDate}" style="width:auto" />
          </div>
          <div class="seg-bar">
            <button class="seg-btn ${dayTab === 'today' ? 'active' : ''}" id="ro-tab-cur">Bugün (${curActs.length})</button>
            <button class="seg-btn ${dayTab === 'prev' ? 'active' : ''}" id="ro-tab-prev">Önceki Gün (${prevActs.length})</button>
          </div>
        </div>
      </div>

      <div class="card mt-8">
        <div class="row-between">
          <strong>${dayTab === 'today' ? DOM.fmtDateTr(curDate) : DOM.fmtDateTr(prevDate)} Kartları</strong>
          <button class="btn btn-sm" id="ro-sel-all-tab">Bu Günün Tümünü Seç</button>
        </div>
        <div class="mt-8">
          ${listActs.map((a) => {
            const cnt = st.tables.assignments.filter((x) => x.faaliyetId === a.id && x.durum === 'onaylandi').length;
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
    root.querySelector('#ro-date').onchange = (e) => { curDate = e.target.value; selCurrent = []; selPrev = []; renderOutput(root, app); };
    root.querySelector('#ro-tab-cur').onclick = () => { dayTab = 'today'; renderOutput(root, app); };
    root.querySelector('#ro-tab-prev').onclick = () => { dayTab = 'prev'; renderOutput(root, app); };
    root.querySelector('#ro-sel-all-tab').onclick = () => {
      if (dayTab === 'today') selCurrent = curActs.map((a) => a.id);
      else selPrev = prevActs.map((a) => a.id);
      renderOutput(root, app);
    };
    root.querySelectorAll('[data-pick-act]').forEach((el) => {
      el.onclick = () => {
        const id = Number(el.dataset.pickAct);
        const arr = dayTab === 'today' ? selCurrent : selPrev;
        const idx = arr.indexOf(id);
        if (idx >= 0) arr.splice(idx, 1); else arr.push(id);
        renderOutput(root, app);
      };
    });
    root.querySelector('#ro-go-preview').onclick = () => { previewMode = true; ruleApplied = false; renderOutput(root, app); };
  }

  function renderPreview(root, app, actIds) {
    const st = ST.get();
    const baseRows = ROS.buildRosterRows(st, actIds, { combinedUnit: true, rankOrdered: true });
    const ruleRes = MX.applyRosterMatrixXRule(st, curDate, baseRows, true);
    const activeRows = ruleApplied ? ruleRes.included : baseRows;
    const signers = ST.getSigners();
    const title = ROS.formatOfficialTitle(curDate, timeRange);

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="rp-back">←</button>
          <div>
            <h1 class="page-title">Çıktı Önizleme</h1>
            <div class="page-sub">${DOM.fmtDateTr(curDate)} · ${activeRows.length} Personel · ${actIds.length} Kart</div>
          </div>
        </div>
      </div>

      <div class="card">
        <div class="row-between">
          <div>
            <span class="badge badge-danger">21+ X</span>
            <strong style="margin-left:6px">20-X Sınır Kuralı (1–${DOM.fmtDateTr(curDate)})</strong>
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
            <select class="select" id="rp-style">
              <option value="verticalBlock" ${printStyle === 'verticalBlock' ? 'selected' : ''}>Stil 1: Dikey Blok</option>
              <option value="smartPageChunk" ${printStyle === 'smartPageChunk' ? 'selected' : ''}>Stil 2: Akıllı Sayfa Kırılımı</option>
              <option value="headerBand" ${printStyle === 'headerBand' ? 'selected' : ''}>Stil 3: Askeri Şerit Başlık</option>
            </select>
          </div>
        </div>
        <div class="grid-4 mt-8">
          <button class="btn btn-primary" id="rp-print">🖨️ Yazdır / PDF</button>
          <button class="btn btn-ok" id="rp-xls">📊 Excel (.xls)</button>
          <button class="btn btn-soft" id="rp-png">🖼️ Tek PNG</button>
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

    root.querySelector('#rp-back').onclick = () => { previewMode = false; renderOutput(root, app); };
    root.querySelector('#rp-toggle-rule').onclick = () => { ruleApplied = !ruleApplied; renderPreview(root, app, actIds); };
    root.querySelector('#rp-time').oninput = (e) => { timeRange = e.target.value; };
    root.querySelectorAll('[data-rtp]').forEach((el) => { el.onclick = () => { timeRange = el.dataset.rtp; renderPreview(root, app, actIds); }; });
    root.querySelector('#rp-style').onchange = (e) => { printStyle = e.target.value; };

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

    const getOpts = () => ({ title: ROS.formatOfficialTitle(curDate, timeRange), rows: activeRows, signers, style: printStyle, includeSignatures: true, dateIso: curDate });
    root.querySelector('#rp-print').onclick = () => ROS.printOfficialRoster(getOpts());
    root.querySelector('#rp-xls').onclick = () => { ROS.exportOfficialExcel(getOpts(), `Secilen_Kartlar_${curDate}.xls`); app.toast('Excel indirildi.', 'ok'); };
    root.querySelector('#rp-png').onclick = () => { ROS.exportOfficialPng(getOpts(), `Secilen_Kartlar_${curDate}.png`); app.toast('PNG indirildi.', 'ok'); };
    root.querySelector('#rp-wa').onclick = () => navigator.clipboard?.writeText(ROS.generateWhatsAppText(getOpts())).then(() => app.toast('Panoya kopyalandı.', 'ok'));
  }

  function renderMonthlyBatch(root, app, params = {}) {
    let ym = params.ym || DOM.todayIso().slice(0, 7);
    let applyX = true;
    const draw = () => {
      const st = ST.get();
      const totalDays = MX.daysInMonth(ym);
      const signers = ST.getSigners();
      const plans = [];
      for (let d = 1; d <= totalDays; d++) {
        const dIso = `${ym}-${String(d).padStart(2, '0')}`;
        const prevIso = DOM.addDays(dIso, -1);
        const curActs = st.tables.activities.filter((a) => a.tarih === dIso);
        const prevActs = st.tables.activities.filter((a) => a.tarih === prevIso && !DOM.normKey(a.faaliyetAdi).includes('KULE') && (DOM.normKey(a.faaliyetAdi).includes('NOBET') || DOM.normKey(a.faaliyetAdi).includes('HAZIR') || DOM.normKey(a.faaliyetAdi).includes('GULUSKUR')));
        const ids = [...curActs.map((a) => a.id), ...prevActs.map((a) => a.id)];
        if (!ids.length) continue;
        let rows = ROS.buildRosterRows(st, ids, { combinedUnit: true, rankOrdered: true });
        let excl = 0;
        if (applyX) {
          const r = MX.applyRosterMatrixXRule(st, dIso, rows, true);
          rows = r.included; excl = r.excluded.length;
        }
        plans.push({ day: d, dIso, rows, excl, cards: ids.length });
      }

      root.innerHTML = `
        <div class="page-hdr">
          <div class="page-hdr-left">
            <button class="btn btn-icon" id="mb-back">←</button>
            <div><h1 class="page-title">Ay Sonu Toplu Çıktı</h1><div class="page-sub">${ym} · ${plans.length} aktif gün</div></div>
          </div>
        </div>
        <div class="card row-between">
          <div class="row">
            <input type="month" class="input" id="mb-ym" value="${ym}" style="width:auto" />
            <label class="row small" style="cursor:pointer"><input type="checkbox" id="mb-x" ${applyX ? 'checked' : ''} /> 20 Gün X Sınırı Uygula</label>
          </div>
          <div class="row">
            <button class="btn btn-ok" id="mb-xls" ${!plans.length ? 'disabled' : ''}>📊 Tek Çok-Sekmeli Excel</button>
            <button class="btn btn-primary" id="mb-print" ${!plans.length ? 'disabled' : ''}>🖨️ Tümünü Yazdır</button>
          </div>
        </div>
        <div class="card mt-8">
          ${plans.map((p) => `<div class="member-row">
            <div class="member-no">${String(p.day).padStart(2, '0')}</div>
            <div class="member-info"><strong>${DOM.fmtDateTr(p.dIso)}</strong> · ${p.cards} kart</div>
            <span class="badge badge-ok">${p.rows.length} kişi</span>
            ${p.excl ? `<span class="badge badge-danger">${p.excl} hariç</span>` : ''}
          </div>`).join('') || '<div class="empty-state">Bu ayda kayıtlı faaliyet yok.</div>'}
        </div>
      `;
      root.querySelector('#mb-back').onclick = () => app.back();
      root.querySelector('#mb-ym').onchange = (e) => { ym = e.target.value; draw(); };
      root.querySelector('#mb-x').onchange = (e) => { applyX = e.target.checked; draw(); };
      root.querySelector('#mb-xls').onclick = () => {
        ROS.exportMultiSheetRosterExcel(plans.map((p) => ({
          name: String(p.day).padStart(2, '0'),
          title: ROS.formatOfficialTitle(p.dIso, ''), rows: p.rows, signers, includeSignatures: true,
        })), `${ym}_Birlesik_Listeler.xls`);
        app.toast(`${plans.length} sekmeli Excel indirildi.`, 'ok');
      };
      root.querySelector('#mb-print').onclick = () => {
        const html = plans.map((p) => `<div style="page-break-after:always">${ROS.buildPrintHtml({ title: ROS.formatOfficialTitle(p.dIso, ''), rows: p.rows, signers, style: 'smartPageChunk', includeSignatures: true, dateIso: p.dIso })}</div>`).join('');
        ROS.printHtml(html, false);
      };
    };
    draw();
  }

  function renderDailyBatch(root, app, params = {}) {
    let date = params.date || DOM.todayIso();
    const groups = ST.getJsonPref('daily_output_groups_v1', I18N.OFFICIAL.defaultDailyGroups);
    const draw = () => {
      const st = ST.get();
      const signers = ST.getSigners();
      const acts = st.tables.activities.filter((a) => a.tarih === date);
      const matched = groups.map((g) => {
        const gActs = acts.filter((a) => {
          const u = DOM.upperTr(a.faaliyetAdi);
          const inc = g.include.some((k) => u.includes(k));
          const exc = (g.exclude || []).some((k) => u.includes(k));
          return inc && !exc;
        });
        const rows = ROS.buildRosterRows(st, gActs.map((a) => a.id), { combinedUnit: false });
        return { group: g, acts: gActs, rows };
      });

      root.innerHTML = `
        <div class="page-hdr">
          <div class="page-hdr-left">
            <button class="btn btn-icon" id="db-back">←</button>
            <div><h1 class="page-title">Günlük Toplu Çıktı</h1><div class="page-sub">${DOM.fmtDateTr(date)}</div></div>
          </div>
          <input type="date" class="input" id="db-date" value="${date}" style="width:auto" />
        </div>
        ${matched.map((m) => `<div class="card">
          <div class="row-between">
            <div><strong>${DOM.esc(m.group.name)}</strong><div class="muted small">${m.acts.map((a) => a.faaliyetAdi).join(', ') || 'Eşleşen kart yok'}</div></div>
            <span class="pill">${m.rows.length} kişi</span>
          </div>
        </div>`).join('')}
        <div class="card mt-8 row">
          <button class="btn btn-ok" id="db-xls" ${matched.every((m) => !m.rows.length) ? 'disabled' : ''}>📊 Gruplu Tek Excel (.xls)</button>
          <button class="btn btn-primary" id="db-print" ${matched.every((m) => !m.rows.length) ? 'disabled' : ''}>🖨️ Gruplu Yazdır</button>
        </div>
      `;
      root.querySelector('#db-back').onclick = () => app.back();
      root.querySelector('#db-date').onchange = (e) => { date = e.target.value; draw(); };
      root.querySelector('#db-xls').onclick = () => {
        const sheets = matched.filter((m) => m.rows.length).map((m) => ({
          name: m.group.name, title: ROS.formatOfficialTitle(date, ''), rows: m.rows, signers, includeSignatures: false,
        }));
        ROS.exportMultiSheetRosterExcel(sheets, `Gunluk_Toplu_${date}.xls`);
        app.toast('Gruplu Excel indirildi.', 'ok');
      };
      root.querySelector('#db-print').onclick = () => {
        const html = matched.filter((m) => m.rows.length).map((m) => `<div style="page-break-after:always">${ROS.buildPrintHtml({ title: ROS.formatOfficialTitle(date, ''), rows: m.rows, signers, style: 'verticalBlock', includeSignatures: false, dateIso: date })}</div>`).join('');
        ROS.printHtml(html, false);
      };
    };
    draw();
  }

  return { renderOutput, renderMonthlyBatch, renderDailyBatch };
})();
