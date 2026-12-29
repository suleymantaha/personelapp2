// Nizam Standalone v2 — Monthly Matrix Day Sheet Modal (Inspect, Copy, Delete, Add Entry)
window.NizamMatrixDay = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const MX = window.NizamMatrix;
  const I18N = window.NizamI18n;

  function openDaySheet(app, person, day, ym, cell, onRefresh) {
    if (!person) return;
    const validYm = DOM.safeYm(ym, DOM.todayIso().slice(0, 7));
    const dateIso = `${validYm}-${String(day).padStart(2, '0')}`;
    const entries = cell ? cell.entries : [];
    const st = ST.get();
    const dayActs = st.tables.activities.filter((a) => a.tarih === dateIso);

    const listHtml = entries.map((e, i) => `<div class="card" style="padding:10px">
      <div class="row-between">
        <div>
          <strong>${DOM.esc(e.activityName)}</strong>
          <div class="muted small">${DOM.esc(e.duty)}${e.isContinuation ? ` (Devam günü · Kaynak: ${DOM.esc(DOM.fmtDateTr(e.sourceDate))})` : ''}${e.note ? ' · ' + DOM.esc(e.note) : ''}</div>
        </div>
        ${e.assignmentId ? `<div class="row">
          <button class="btn btn-sm" data-m-cp="${i}">Kopyala</button>
          <button class="btn btn-sm btn-danger" data-m-del="${i}">Sil</button>
        </div>` : `<div class="row">
          <span class="badge ${e.duty === 'RAPORLU' || e.duty === 'SEVK' ? 'badge-danger' : 'badge-leave'}">${DOM.esc(e.duty)}</span>
          ${e.reportId ? `<button class="btn btn-sm" data-m-rday="${e.reportId}">Bu Günü Sil</button><button class="btn btn-sm btn-danger" data-m-rdel="${e.reportId}">Tümünü Sil</button>` : ''}
        </div>`}
      </div>
    </div>`).join('') || '<div class="muted small">Bu günde kayıt yok.</div>';

    app.openModal(`${person.rutbe} ${person.adSoyad} — ${DOM.fmtDateTr(dateIso)}`, `
      ${listHtml}
      <div class="card mt-12">
        <div class="card-title">Bu Güne Kayıt Ekle</div>
        <div class="grid-2">
          <div class="field"><label>Faaliyet Kartı</label>
            <select class="select" id="md-act">
              <option value="new">+ Yeni Kart Oluştur</option>
              ${dayActs.map((a) => `<option value="${a.id}">${DOM.esc(a.faaliyetAdi)}</option>`).join('')}
            </select>
          </div>
          <div class="field"><label>Görev / Durum</label>
            <select class="select" id="md-duty">${I18N.DUTY_TYPES.map((d) => `<option value="${DOM.esc(d.key)}">${DOM.esc(d.key)}</option>`).join('')}</select>
          </div>
        </div>
        <div class="field" id="md-new-wrap"><label>Yeni Kart Adı</label><input class="input" id="md-new-name" value="Görev" /></div>
        <div class="field"><label>Not (Opsiyonel)</label><input class="input" id="md-note" /></div>
        <button class="btn btn-primary btn-block" id="md-add">Kaydet</button>
      </div>
    `, (box) => {
      const actSel = box.querySelector('#md-act');
      const newWrap = box.querySelector('#md-new-wrap');
      const syncWrap = () => { newWrap.style.display = actSel.value === 'new' ? 'flex' : 'none'; };
      actSel.onchange = syncWrap; syncWrap();
      box.querySelectorAll('[data-m-del]').forEach((btn) => {
        btn.onclick = () => {
          const e = entries[Number(btn.dataset.mDel)];
          if (!e || !e.assignmentId) return;
          if (e.isContinuation) {
            app.openModal('2 Günlük Görev Devamını Sil', `
              <div class="card" style="padding:12px">
                <strong>Dikkat: Bu kayıt 2 günlük görevin devam günüdür.</strong>
                <p class="muted small mt-8">
                  <strong>${DOM.esc(e.activityName)}</strong> (${DOM.esc(e.duty)}) ataması
                  <strong>${DOM.esc(DOM.fmtDateTr(e.sourceDate))}</strong> tarihli ana kayıttan devrediyor.
                  Silerseniz kaynak gündeki ana atama da kalıcı olarak kaldırılır.
                </p>
              </div>
              <div class="row mt-12" style="justify-content:flex-end">
                <button class="btn btn-sm" id="md-del-cancel">İptal</button>
                <button class="btn btn-sm btn-danger" id="md-del-ok">Ana Atamayı Sil</button>
              </div>
            `, (cbox) => {
              cbox.querySelector('#md-del-cancel').onclick = () => openDaySheet(app, person, day, validYm, cell, onRefresh);
              cbox.querySelector('#md-del-ok').onclick = () => {
                ST.deleteAssignment(e.assignmentId, { removeEmptyActivity: true });
                app.closeModal();
                app.toast('2 günlük ana atama silindi.', 'ok');
                onRefresh();
              };
            });
            return;
          }
          ST.deleteAssignment(e.assignmentId, { removeEmptyActivity: true });
          app.closeModal();
          app.toast(I18N.msg.deleted, 'ok');
          onRefresh();
        };
      });
      box.querySelectorAll('[data-m-rday]').forEach((btn) => {
        btn.onclick = () => {
          ST.trimOrSplitReports([person.id], dateIso, dateIso);
          app.closeModal();
          app.toast('Seçili gün rapordan çıkarıldı.', 'ok');
          onRefresh();
        };
      });
      box.querySelectorAll('[data-m-rdel]').forEach((btn) => {
        btn.onclick = () => {
          ST.deleteReport(Number(btn.dataset.mRdel));
          app.closeModal();
          app.toast(I18N.msg.deleted, 'ok');
          onRefresh();
        };
      });
      box.querySelectorAll('[data-m-cp]').forEach((btn) => {
        btn.onclick = () => {
          const e = entries[Number(btn.dataset.mCp)];
          if (!e) return;
          const maxDay = MX.daysInMonth(validYm);
          const defDay = Math.min(day + 1, maxDay);
          app.openModal(`Görevi Kopyala — ${e.duty}`, `
            <div class="field">
              <label>Hedef Gün (${DOM.esc(validYm)} · 1-${maxDay})</label>
              <input type="number" class="input" id="md-cp-day" min="1" max="${maxDay}" value="${defDay}" />
            </div>
            <div class="row mt-12" style="justify-content:flex-end">
              <button class="btn btn-sm" id="md-cp-cancel">İptal</button>
              <button class="btn btn-sm btn-primary" id="md-cp-ok">Kopyala</button>
            </div>
          `, (cbox) => {
            const inp = cbox.querySelector('#md-cp-day');
            inp?.focus();
            cbox.querySelector('#md-cp-cancel').onclick = () => openDaySheet(app, person, day, validYm, cell, onRefresh);
            cbox.querySelector('#md-cp-ok').onclick = () => {
              const dNum = Number(String(inp.value || '').trim());
              if (!Number.isInteger(dNum) || dNum < 1 || dNum > maxDay) {
                app.toast(`Geçerli bir gün girin (1-${maxDay}).`, 'warn');
                return;
              }
              const tIso = `${validYm}-${String(dNum).padStart(2, '0')}`;
              const ex = ST.get().tables.activities.find((a) => a.tarih === tIso && DOM.normalizeTr(a.faaliyetAdi) === DOM.normalizeTr(e.activityName));
              const conf = DOM.checkConflicts(ST.get(), tIso, [person.id], e.duty, ex?.id ?? null);
              if (conf.has(person.id)) {
                if (!confirm(`Çakışma uyarısı (${DOM.fmtDateTr(tIso)}): ${conf.get(person.id)}\nYine de kopyalamak istiyor musunuz?`)) return;
              }
              ST.createActivityWithAssignments({
                faaliyetAdi: e.activityName, tarih: tIso, mergeIntoId: ex?.id ?? null,
                items: [{ personelId: person.id, gorevTimId: e.gorevTimId, gorevVeyaIzin: e.duty, aciklama: e.note || null }],
              });
              app.closeModal();
              app.toast(`${DOM.fmtDateTr(tIso)} tarihine kopyalandı.`, 'ok');
              onRefresh();
            };
          });
        };
      });
      box.querySelector('#md-add').onclick = () => {
        const duty = box.querySelector('#md-duty').value;
        let mergeId = actSel.value === 'new' ? null : Number(actSel.value);
        const title = mergeId ? '' : (box.querySelector('#md-new-name').value.trim() || 'Görev');
        if (mergeId == null) {
          const sameName = ST.get().tables.activities.find((a) => a.tarih === dateIso && DOM.normalizeTr(a.faaliyetAdi) === DOM.normalizeTr(title));
          if (sameName) mergeId = sameName.id;
        }
        const conf = DOM.checkConflicts(ST.get(), dateIso, [person.id], duty, mergeId);
        if (conf.has(person.id)) {
          if (!confirm(`Çakışma uyarısı: ${conf.get(person.id)}\nYine de eklemek istiyor musunuz?`)) return;
        }
        ST.createActivityWithAssignments({
          faaliyetAdi: title, tarih: dateIso, mergeIntoId: mergeId,
          items: [{ personelId: person.id, gorevVeyaIzin: duty, aciklama: box.querySelector('#md-note').value.trim() || null }],
        });
        app.closeModal(); app.toast('Kayıt eklendi.', 'ok'); onRefresh();
      };
    });
  }

  return { openDaySheet };
})();
