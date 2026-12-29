// Nizam Standalone v2 — Personnel Modals (Leave/Report, Person Form, Bulk Import, Bulk Phone)
window.NizamViewPersonnelModals = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const I18N = window.NizamI18n;
  const BP = window.NizamBulkParser;

  const LEAVE_TYPES = ['İZİNLİ', 'İSTİRAHATLİ', 'RAPORLU', 'SEVK'];

  function openLeaveModal(app, person, onDone) {
    const st = ST.get();
    const today = DOM.todayIso();
    const personReports = (st.tables.reports || [])
      .filter((r) => r && r.personelId === person.id && DOM.isValidIsoDate(r.raporBaslangic) && DOM.isValidIsoDate(r.raporBitis))
      .sort((a, b) => a.raporBaslangic.localeCompare(b.raporBaslangic));
    const existing = personReports.find((r) => r.raporBaslangic <= today && r.raporBitis >= today)
      || personReports.find((r) => r.raporBitis >= today)
      || null;
    const upcomingHtml = personReports.filter((r) => r.raporBitis >= today).length > 1
      ? `<div class="muted small mb-8">Aktif/Planlı Kayıtlar: ${personReports.filter((r) => r.raporBitis >= today).map((r) => `${DOM.esc(r.raporTuru || 'RAPORLU')} (${DOM.esc(DOM.fmtDateTr(r.raporBaslangic))}–${DOM.esc(DOM.fmtDateTr(r.raporBitis))})`).join(' · ')}</div>`
      : '';
    const curType = existing?.raporTuru || 'İZİNLİ';
    const initStart = DOM.safeIsoDate(existing?.raporBaslangic, today);
    const initEnd = DOM.safeIsoDate(existing?.raporBitis, today);
    app.openModal(`İzin / Rapor Durumu — ${person.rutbe} ${person.adSoyad}`, `
      ${upcomingHtml}
      <div class="field"><label>Durum Türü</label>
        <select class="select" id="pl-type">
          ${LEAVE_TYPES.map((t) => `<option value="${t}" ${curType === t ? 'selected' : ''}>${t}</option>`).join('')}
        </select>
      </div>
      <div class="grid-2">
        <div class="field"><label>Başlangıç Tarihi</label><input type="date" class="input" id="pl-start" value="${DOM.esc(initStart)}" required /></div>
        <div class="field"><label>Bitiş Tarihi</label><input type="date" class="input" id="pl-end" value="${DOM.esc(initEnd)}" required /></div>
      </div>
      <div class="field"><label>Açıklama / Not</label><input class="input" id="pl-note" value="${DOM.esc(existing?.aciklama || '')}" placeholder="İsteğe bağlı açıklama..." /></div>
      <div class="grid-2 mt-8">
        <button class="btn btn-primary" id="pl-save">Kaydet</button>
        <button class="btn btn-danger" id="pl-clear">İzni / Raporu Temizle</button>
      </div>
    `, (box) => {
      box.querySelector('#pl-save').onclick = () => {
        const rawS = box.querySelector('#pl-start').value;
        const rawE = box.querySelector('#pl-end').value || rawS;
        if (!DOM.isValidIsoDate(rawS) || !DOM.isValidIsoDate(rawE)) {
          app.toast('Lütfen geçerli bir başlangıç ve bitiş tarihi giriniz.', 'warn');
          return;
        }
        const [from, to] = rawS <= rawE ? [rawS, rawE] : [rawE, rawS];
        const type = box.querySelector('#pl-type').value || 'İZİNLİ';
        const note = box.querySelector('#pl-note').value.trim() || null;
        ST.withBatch(() => {
          ST.trimOrSplitReports([person.id], from, to);
          const curSt = ST.get();
          curSt.tables.reports.push({
            id: ST.nextId('reports'),
            personelId: person.id,
            raporTuru: type,
            raporBaslangic: from,
            raporBitis: to,
            aciklama: note,
          });
          ST.save();
        });
        app.closeModal();
        app.toast(`${person.adSoyad} için ${type} kaydedildi.`, 'ok');
        onDone();
      };
      box.querySelector('#pl-clear').onclick = () => {
        const sVal = DOM.safeIsoDate(box.querySelector('#pl-start').value, today);
        const eVal = DOM.safeIsoDate(box.querySelector('#pl-end').value, sVal);
        const [from, to] = sVal <= eVal ? [sVal, eVal] : [eVal, sVal];
        ST.withBatch(() => {
          ST.trimOrSplitReports([person.id], from, to);
          const curSt = ST.get();
          const actDates = new Map(curSt.tables.activities.map((a) => [a.id, a.tarih]));
          curSt.tables.assignments = curSt.tables.assignments.filter((a) => {
            if (a.personelId !== person.id || DOM.isOperationalDuty(a.gorevVeyaIzin)) return true;
            const dt = actDates.get(a.faaliyetId);
            return !(dt && dt >= from && dt <= to);
          });
          ST.save();
        });
        app.closeModal();
        app.toast('İzin / rapor durumu temizlendi.', 'ok');
        onDone();
      };
    });
  }

  function openPersonForm(app, existing, onDone) {
    const squads = DOM.orderDisplaySquads(ST.get().tables.squads);
    const stdRank = existing ? (I18N.RANKS.includes(DOM.normalizeRank(existing.rutbe)) ? DOM.normalizeRank(existing.rutbe) : 'DİĞER / ÖZEL RÜTBE') : 'J.Uzm.Çvş.';
    app.openModal(existing ? 'Personel Düzenle' : 'Yeni Personel', `
      <div class="field"><label>Ad Soyad *</label><input class="input" id="pf-name" value="${DOM.esc(existing?.adSoyad || '')}" /></div>
      <div class="grid-2">
        <div class="field"><label>Rütbe *</label>
          <select class="select" id="pf-rank">${I18N.RANKS.map((r) => `<option value="${DOM.esc(r)}" ${stdRank === r ? 'selected' : ''}>${DOM.esc(r)}</option>`).join('')}</select>
        </div>
        <div class="field"><label>Telefon</label><input class="input" id="pf-phone" value="${DOM.esc(existing?.telefon || '')}" placeholder="5XX XXX XX XX" /></div>
      </div>
      <div class="field" id="pf-custom-wrap" style="display:${stdRank === 'DİĞER / ÖZEL RÜTBE' ? 'flex' : 'none'}">
        <label>Özel Rütbe</label><input class="input" id="pf-custom" value="${DOM.esc(existing?.rutbe || '')}" />
      </div>
      <div class="grid-2">
        <div class="field"><label>Bağlı Olduğu Tim</label>
          <select class="select" id="pf-sq">
            <option value="">Bağımsız / Tim Dışı</option>
            ${squads.map((s) => `<option value="${s.id}" ${existing?.timId === s.id ? 'selected' : ''}>${DOM.esc(s.timAdi)} (${DOM.esc(DOM.getBolukName(s.timAdi))})</option>`).join('')}
          </select>
        </div>
        <div class="field"><label>Birlik / Bölük</label><input class="input" id="pf-unit" value="${DOM.esc(existing?.birlik || '')}" placeholder="Otomatik bölük" /></div>
      </div>
      <button class="btn btn-primary btn-block mt-8" id="pf-save">Kaydet</button>
    `, (box) => {
      box.querySelector('#pf-rank').onchange = (e) => {
        box.querySelector('#pf-custom-wrap').style.display = e.target.value === 'DİĞER / ÖZEL RÜTBE' ? 'flex' : 'none';
      };
      const sqSel = box.querySelector('#pf-sq');
      const unitInp = box.querySelector('#pf-unit');
      let lastSquadDefault = existing?.timId != null
        ? DOM.getBolukName(squads.find((s) => s.id === existing.timId)?.timAdi || '')
        : '';
      sqSel.onchange = () => {
        const nextSq = squads.find((s) => String(s.id) === sqSel.value);
        const nextDefault = nextSq ? DOM.getBolukName(nextSq.timAdi) : '';
        const curUnit = unitInp.value.trim();
        if (!curUnit || (lastSquadDefault && curUnit === lastSquadDefault)) {
          unitInp.value = nextDefault;
        }
        lastSquadDefault = nextDefault;
      };
      box.querySelector('#pf-save').onclick = () => {
        const name = box.querySelector('#pf-name').value.trim();
        if (!name) { app.toast('Lütfen ad soyad giriniz.', 'warn'); return; }
        let rank = box.querySelector('#pf-rank').value;
        if (rank === 'DİĞER / ÖZEL RÜTBE') rank = box.querySelector('#pf-custom').value.trim() || 'J.Er';
        const sqVal = box.querySelector('#pf-sq').value;
        const payload = {
          adSoyad: name, rutbe: rank,
          telefon: box.querySelector('#pf-phone').value.trim() || null,
          timId: sqVal ? Number(sqVal) : null,
          birlik: box.querySelector('#pf-unit').value.trim(),
        };
        if (existing) ST.updatePersonnel(existing.id, payload);
        else ST.addPersonnel(payload);
        app.closeModal();
        app.toast(I18N.msg.saved, 'ok');
        onDone();
      };
    });
  }

  function openBulkPersonnelModal(app, onDone) {
    const squads = DOM.orderDisplaySquads(ST.get().tables.squads);
    app.openModal('Metinden Toplu Personel Ekle', `
      <div class="field"><label>Hedef Tim</label>
        <select class="select" id="bp-sq"><option value="">Tim Dışı</option>${squads.map((s) => `<option value="${s.id}">${DOM.esc(s.timAdi)}</option>`).join('')}</select>
      </div>
      <div class="field"><label>Personel Listesi (Her satıra 1 kişi)</label>
        <textarea class="textarea" id="bp-txt" placeholder="1. J.Ütğm. Ali Veli&#10;2. J.Uzm.Çvş. Mehmet Kaya"></textarea>
      </div>
      <button class="btn btn-primary btn-block" id="bp-go">Ayrıştır ve Ekle</button>
    `, (box) => {
      box.querySelector('#bp-go').onclick = () => {
        const sqVal = box.querySelector('#bp-sq').value;
        const items = BP.parseBulkPersonnelText(box.querySelector('#bp-txt').value, sqVal ? Number(sqVal) : null);
        if (!items.length) { app.toast('Geçerli personel satırı bulunamadı.', 'warn'); return; }
        const existingNames = new Set(ST.getActivePersonnel().map((p) => DOM.normalizeTr(p.adSoyad)));
        let added = 0;
        ST.withBatch(() => {
          for (const it of items) {
            const norm = DOM.normalizeTr(it.adSoyad);
            if (!norm || existingNames.has(norm)) continue;
            existingNames.add(norm);
            ST.addPersonnel(it);
            added++;
          }
        });
        app.closeModal();
        app.toast(`${added} yeni personel eklendi.`, 'ok');
        onDone();
      };
    });
  }

  function openBulkPhoneModal(app, onDone) {
    app.openModal('Toplu Telefon Numarası Ata', `
      <div class="field"><label>Ad Soyad & Telefon Satırları</label>
        <textarea class="textarea" id="bph-txt" placeholder="Ali Veli 0532 111 22 33&#10;Mehmet Kaya ; 5554443322"></textarea>
      </div>
      <button class="btn btn-primary btn-block" id="bph-go">Eşleştir ve Kaydet</button>
    `, (box) => {
      box.querySelector('#bph-go').onclick = () => {
        const rows = BP.parseBulkPhoneText(box.querySelector('#bph-txt').value, ST.get());
        let updated = 0;
        ST.withBatch(() => {
          for (const r of rows) {
            if (r.personId && r.phone && (r.status === 'matched' || r.status === 'conflict')) {
              ST.updatePersonnel(r.personId, { telefon: r.phone }); updated++;
            }
          }
        });
        app.closeModal();
        app.toast(`${updated} personelin telefonu güncellendi.`, 'ok');
        onDone();
      };
    });
  }

  return { openLeaveModal, openPersonForm, openBulkPersonnelModal, openBulkPhoneModal };
})();
