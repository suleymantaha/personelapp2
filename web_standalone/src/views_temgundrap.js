// Nizam Standalone v2 — TEMGUNDRAP Hub, Form & Operation Editor
window.NizamViewTemgundrap = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const I18N = window.NizamI18n;
  const TE = window.NizamTemgundrapExport;

  let tab = 'drafts'; // drafts | archive
  let editingDoc = null;

  function defaultApprover() {
    const signers = ST.getSigners ? ST.getSigners() : I18N.OFFICIAL.defaultSigners;
    const approver = signers[1] || I18N.OFFICIAL.defaultSigners[1];
    return ST.getJsonPref('temgundrap_approver_defaults_v1', {
      unitTitle: ST.getUnitName ? ST.getUnitName() : I18N.OFFICIAL.temgundrapUnitTitle,
      name: approver.name,
      rank: approver.rank,
      duty: approver.role,
    });
  }

  function reset() {
    editingDoc = null;
  }

  function render(root, app, params = {}) {
    if (params.importDate) {
      const importDate = DOM.safeIsoDate(params.importDate, DOM.todayIso());
      delete params.importDate;
      const existingDraft = ST.getTemgundrapDocs().find((d) => d.date === importDate && d.isDraft !== false);
      const importedOps = TE.convertActivitiesToOps(ST.get(), importDate);
      if (existingDraft) {
        editingDoc = JSON.parse(JSON.stringify(existingDraft));
        const existingActIds = new Set(editingDoc.operations.map((o) => o.sourceActivityId).filter((id) => id != null));
        const existingKeys = new Set(editingDoc.operations.map((o) => `${DOM.normalizeTr(o.description)}|${o.startAt || ''}`));
        const fresh = importedOps.filter((o) => {
          if (o.sourceActivityId != null && existingActIds.has(o.sourceActivityId)) return false;
          return !existingKeys.has(`${DOM.normalizeTr(o.description)}|${o.startAt || ''}`);
        });
        if (fresh.length) editingDoc.operations.push(...fresh);
      } else {
        const def = defaultApprover();
        editingDoc = {
          id: 'tem_' + Date.now(), date: importDate, unitTitle: def.unitTitle,
          approverName: def.name, approverRank: def.rank, approverDuty: def.duty,
          operations: importedOps, isDraft: true,
          updatedAt: new Date().toISOString(),
        };
      }
    }
    if (editingDoc) { renderForm(root, app); return; }

    const docs = ST.getTemgundrapDocs().sort((a, b) => String(b.date || '').localeCompare(String(a.date || '')));
    const drafts = docs.filter((d) => d.isDraft !== false);
    const archived = docs.filter((d) => d.isDraft === false);
    const list = tab === 'drafts' ? drafts : archived;

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="tm-back">←</button>
          <div><h1 class="page-title">TEMGÜNDRAP</h1><div class="page-sub">Günlük Operasyon Takip Çizelgesi</div></div>
        </div>
        <button class="btn btn-sm btn-primary" id="tm-new">+ Yeni Çizelge</button>
      </div>
      <div class="tabs">
        <button class="tab-btn ${tab === 'drafts' ? 'active' : ''}" id="tm-t-d">Günlük Çizelge (${drafts.length})</button>
        <button class="tab-btn ${tab === 'archive' ? 'active' : ''}" id="tm-t-a">Arşiv (${archived.length})</button>
      </div>
      ${list.map((d) => `<div class="act-card" data-tm-open="${DOM.esc(d.id)}">
        <div>
          <strong>${DOM.esc(DOM.fmtDateTr(d.date))} · ${DOM.esc(d.unitTitle)}</strong>
          <div class="muted small">${(d.operations || []).length} operasyon · ${d.isDraft !== false ? 'Taslak' : 'Arşiv'}</div>
        </div>
        <div class="row">
          <button class="btn btn-sm btn-soft" data-tm-json="${DOM.esc(d.id)}" title="TEMGÜNDRAP.html uyumlu JSON dışa aktar">JSON</button>
          <button class="btn btn-sm btn-ok" data-tm-xls="${DOM.esc(d.id)}">Excel</button>
          <button class="btn btn-sm btn-primary" data-tm-prt="${DOM.esc(d.id)}">Yazdır</button>
          <button class="btn btn-sm btn-danger" data-tm-del="${DOM.esc(d.id)}">Sil</button>
        </div>
      </div>`).join('') || '<div class="empty-state">Kayıtlı TEMGÜNDRAP çizelgesi yok. "+ Yeni Çizelge" ile oluşturup günün faaliyetlerini tek tıkla aktarabilirsiniz.</div>'}
    `;

    root.querySelector('#tm-back').onclick = () => app.back();
    root.querySelector('#tm-t-d').onclick = () => { tab = 'drafts'; render(root, app); };
    root.querySelector('#tm-t-a').onclick = () => { tab = 'archive'; render(root, app); };
    root.querySelector('#tm-new').onclick = () => {
      const def = defaultApprover();
      editingDoc = {
        id: 'tem_' + Date.now(), date: DOM.todayIso(), unitTitle: def.unitTitle,
        approverName: def.name, approverRank: def.rank, approverDuty: def.duty,
        operations: [], isDraft: true, updatedAt: new Date().toISOString(),
      };
      renderForm(root, app);
    };
    root.querySelectorAll('[data-tm-open]').forEach((el) => {
      el.onclick = (e) => {
        if (e.target.closest('button')) return;
        const found = docs.find((x) => x.id === el.dataset.tmOpen);
        if (found) { editingDoc = JSON.parse(JSON.stringify(found)); renderForm(root, app); }
      };
    });
    root.querySelectorAll('[data-tm-json]').forEach((b) => { b.onclick = () => { const d = docs.find((x) => x.id === b.dataset.tmJson); if (d) { TE.exportTemgundrapJson(d); app.toast('TEMGÜNDRAP JSON dışa aktarıldı.', 'ok'); } }; });
    root.querySelectorAll('[data-tm-xls]').forEach((b) => { b.onclick = () => { const d = docs.find((x) => x.id === b.dataset.tmXls); if (d) TE.exportTemgundrapExcel(d); }; });
    root.querySelectorAll('[data-tm-prt]').forEach((b) => { b.onclick = () => { const d = docs.find((x) => x.id === b.dataset.tmPrt); if (d) TE.printTemgundrap(d); }; });
    root.querySelectorAll('[data-tm-del]').forEach((b) => {
      b.onclick = () => {
        if (!confirm('Bu TEMGÜNDRAP çizelgesi silinsin mi?')) return;
        ST.saveTemgundrapDocs(docs.filter((x) => x.id !== b.dataset.tmDel));
        render(root, app);
      };
    });
  }

  function renderForm(root, app) {
    const doc = editingDoc;
    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="tf-back">←</button>
          <div><h1 class="page-title">TEMGÜNDRAP Düzenle</h1><div class="page-sub">${DOM.esc(DOM.fmtDateTr(doc.date))} · ${doc.operations.length} operasyon</div></div>
        </div>
        <div class="page-actions">
          <button class="btn btn-sm btn-soft" id="tf-json" title="TEMGÜNDRAP.html uyumlu JSON dışa aktar">TEMGÜNDRAP JSON</button>
          <button class="btn btn-sm btn-ok" id="tf-xls">Excel</button>
          <button class="btn btn-sm btn-primary" id="tf-prt">Yazdır</button>
        </div>
      </div>

      <div class="card">
        <div class="grid-2">
          <div class="field"><label>Birlik Başlığı</label><input class="input" id="tf-unit" value="${DOM.esc(doc.unitTitle)}" /></div>
          <div class="field"><label>Tarih</label><input type="date" class="input" id="tf-date" value="${DOM.esc(doc.date)}" required /></div>
        </div>
        <div class="row">
          <button class="btn btn-sm btn-soft" id="tf-import">⚡ Faaliyetlerden İçe Aktar</button>
          <button class="btn btn-sm" id="tf-add-op">+ Operasyon Ekle</button>
        </div>
      </div>

      <div class="mt-8">
        ${doc.operations.map((op, i) => `<div class="card">
          <div class="row-between">
            <strong>${i + 1}. ${DOM.esc(op.operationArea)} — ${DOM.esc(op.purpose)}</strong>
            <div class="row">
              <button class="btn btn-sm" data-op-ed="${i}">Düzenle</button>
              <button class="btn btn-sm btn-danger" data-op-del="${i}">Sil</button>
            </div>
          </div>
          <div class="muted small mt-8">
            Komutan: ${DOM.esc(op.commander?.rank || '')} ${DOM.esc(op.commander?.name || '-')} · Mevcut: ${TE.totalStrength(op.strength)} kişi · ${DOM.esc(TE.fmtDtg(op.startAt))} → ${DOM.esc(TE.fmtDtg(op.endAt))}
          </div>
          <div class="small mt-8">${DOM.esc(op.description)}</div>
        </div>`).join('') || '<div class="empty-state">Henüz operasyon eklenmedi. "Faaliyetlerden İçe Aktar" butonuna tıklayarak bugünkü faaliyetleri otomatik dönüştürebilirsiniz.</div>'}
      </div>

      <div class="card mt-8">
        <div class="card-title">Onaylayan & Kayıt</div>
        <div class="grid-3">
          <div class="field"><label>Ad Soyad</label><input class="input" id="tf-an" value="${DOM.esc(doc.approverName)}" /></div>
          <div class="field"><label>Rütbe</label><input class="input" id="tf-ar" value="${DOM.esc(doc.approverRank)}" /></div>
          <div class="field"><label>Görevi</label><input class="input" id="tf-ad" value="${DOM.esc(doc.approverDuty)}" /></div>
        </div>
        <div class="row-between">
          <label class="row small"><input type="checkbox" id="tf-draft" ${doc.isDraft !== false ? 'checked' : ''} /> Taslak olarak kaydet</label>
          <button class="btn btn-primary" id="tf-save">Kaydet</button>
        </div>
      </div>
    `;

    root.querySelector('#tf-back').onclick = () => { editingDoc = null; render(root, app); };
    root.querySelector('#tf-unit').oninput = (e) => { doc.unitTitle = e.target.value; };
    root.querySelector('#tf-date').onchange = (e) => {
      if (!DOM.isValidIsoDate(e.target.value)) { e.target.value = doc.date; return; }
      doc.date = e.target.value;
      renderForm(root, app);
    };
    root.querySelector('#tf-an').oninput = (e) => { doc.approverName = e.target.value; };
    root.querySelector('#tf-ar').oninput = (e) => { doc.approverRank = e.target.value; };
    root.querySelector('#tf-ad').oninput = (e) => { doc.approverDuty = e.target.value; };
    root.querySelector('#tf-draft').onchange = (e) => { doc.isDraft = e.target.checked; };
    root.querySelector('#tf-import').onclick = () => {
      const ops = TE.convertActivitiesToOps(ST.get(), doc.date);
      if (!ops.length) { app.toast('Bu tarihte onaylı faaliyet bulunamadı.', 'warn'); return; }
      const existingActIds = new Set(doc.operations.map((o) => o.sourceActivityId).filter((id) => id != null));
      const existingKeys = new Set(doc.operations.map((o) => `${DOM.normalizeTr(o.description)}|${o.startAt || ''}`));
      const fresh = ops.filter((o) => {
        if (o.sourceActivityId != null && existingActIds.has(o.sourceActivityId)) return false;
        return !existingKeys.has(`${DOM.normalizeTr(o.description)}|${o.startAt || ''}`);
      });
      if (!fresh.length) { app.toast('Bu tarihteki faaliyetler zaten aktarılmış.', 'warn'); return; }
      doc.operations.push(...fresh);
      app.toast(`${fresh.length} yeni faaliyet operasyona dönüştürüldü.`, 'ok');
      renderForm(root, app);
    };
    root.querySelector('#tf-add-op').onclick = () => openOpEditor(app, doc, -1, () => renderForm(root, app));
    root.querySelectorAll('[data-op-ed]').forEach((b) => { b.onclick = () => openOpEditor(app, doc, Number(b.dataset.opEd), () => renderForm(root, app)); });
    root.querySelectorAll('[data-op-del]').forEach((b) => { b.onclick = () => { doc.operations.splice(Number(b.dataset.opDel), 1); renderForm(root, app); }; });
    root.querySelector('#tf-json').onclick = () => { TE.exportTemgundrapJson(doc); app.toast('TEMGÜNDRAP JSON dışa aktarıldı.', 'ok'); };
    root.querySelector('#tf-xls').onclick = () => TE.exportTemgundrapExcel(doc);
    root.querySelector('#tf-prt').onclick = () => TE.printTemgundrap(doc);
    root.querySelector('#tf-save').onclick = () => {
      doc.approverName = root.querySelector('#tf-an').value.trim();
      doc.approverRank = root.querySelector('#tf-ar').value.trim();
      doc.approverDuty = root.querySelector('#tf-ad').value.trim();
      doc.isDraft = root.querySelector('#tf-draft').checked;
      doc.updatedAt = new Date().toISOString();
      ST.setJsonPref('temgundrap_approver_defaults_v1', { unitTitle: doc.unitTitle, name: doc.approverName, rank: doc.approverRank, duty: doc.approverDuty });
      const all = ST.getTemgundrapDocs().filter((x) => x.id !== doc.id);
      all.unshift(doc);
      ST.saveTemgundrapDocs(all);
      editingDoc = null;
      app.toast('TEMGÜNDRAP kaydedildi.', 'ok');
      render(root, app);
    };
  }

  function openOpEditor(app, doc, idx, onDone) {
    const op = idx >= 0 ? doc.operations[idx] : {
      id: 'op_' + Date.now(), issuingUnit: I18N.OFFICIAL.temgundrapIssuingUnit,
      operationArea: I18N.TEMGUNDRAP_AREAS[0], commander: { name: '', rank: '', phone: '' },
      strength: { officer: 0, nco: 0, specialistGendarmerie: 0, specialistSergeant: 0, enlisted: 0 },
      vehicles: [], startAt: `${doc.date}T08:00`, endAt: `${doc.date}T17:00`,
      purpose: I18N.TEMGUNDRAP_PURPOSES[0], description: '',
    };
    const clampNonNeg = (v) => Math.max(0, Math.floor(Number(v) || 0));
    const purposeOpts = op.purpose && !I18N.TEMGUNDRAP_PURPOSES.includes(op.purpose)
      ? [op.purpose, ...I18N.TEMGUNDRAP_PURPOSES]
      : I18N.TEMGUNDRAP_PURPOSES;
    app.openModal(idx >= 0 ? 'Operasyonu Düzenle' : 'Yeni Operasyon', `
      <div class="field"><label>Çıkaran Birlik</label><textarea class="textarea" id="oe-unit" style="min-height:54px">${DOM.esc(op.issuingUnit || '')}</textarea></div>
      <div class="grid-2">
        <div class="field"><label>Bölge</label><input class="input" id="oe-area" list="dl-areas" value="${DOM.esc(op.operationArea)}" /><datalist id="dl-areas">${I18N.TEMGUNDRAP_AREAS.map((a) => `<option value="${DOM.esc(a)}">`).join('')}</datalist></div>
        <div class="field"><label>Maksat</label><select class="select" id="oe-purp">${purposeOpts.map((p) => `<option value="${DOM.esc(p)}" ${op.purpose === p ? 'selected' : ''}>${DOM.esc(p)}</option>`).join('')}</select></div>
      </div>
      <div class="grid-3">
        <div class="field"><label>Komutan Rütbe</label><input class="input" id="oe-cr" value="${DOM.esc(op.commander?.rank || '')}" /></div>
        <div class="field"><label>Komutan Ad Soyad</label><input class="input" id="oe-cn" value="${DOM.esc(op.commander?.name || '')}" /></div>
        <div class="field"><label>Telefon</label><input class="input" id="oe-cp" value="${DOM.esc(op.commander?.phone || '')}" /></div>
      </div>
      <div class="grid-4">
        <div class="field"><label>SB</label><input type="number" min="0" class="input" id="oe-sb" value="${clampNonNeg(op.strength?.officer)}" /></div>
        <div class="field"><label>ASB</label><input type="number" min="0" class="input" id="oe-asb" value="${clampNonNeg(op.strength?.nco)}" /></div>
        <div class="field"><label>UZM.J.</label><input type="number" min="0" class="input" id="oe-uj" value="${clampNonNeg(op.strength?.specialistGendarmerie)}" /></div>
        <div class="field"><label>UZM.ÇVŞ.</label><input type="number" min="0" class="input" id="oe-uc" value="${clampNonNeg(op.strength?.specialistSergeant)}" /></div>
      </div>
      <div class="grid-2">
        <div class="field"><label>ER / SÖZ.ER</label><input type="number" min="0" class="input" id="oe-er" value="${clampNonNeg(op.strength?.enlisted)}" /></div>
        <div class="field"><label>Araçlar (virgülle ayırın)</label><input class="input" id="oe-veh" list="dl-vehicles" value="${DOM.esc(TE.formatVehicles(op.vehicles))}" placeholder="Örn: COBRA 23 JAA 001, KİRPİ" /><datalist id="dl-vehicles">${(I18N.TEMGUNDRAP_VEHICLES || []).map((v) => `<option value="${DOM.esc(v)}">`).join('')}</datalist></div>
      </div>
      <div class="grid-2">
        <div class="field"><label>Başlama</label><input type="datetime-local" class="input" id="oe-st" value="${DOM.esc(op.startAt)}" /></div>
        <div class="field"><label>Bitiş</label><input type="datetime-local" class="input" id="oe-en" value="${DOM.esc(op.endAt)}" /></div>
      </div>
      <div class="field"><label>Açıklama</label><textarea class="textarea" id="oe-desc" style="min-height:70px">${DOM.esc(op.description)}</textarea></div>
      <button class="btn btn-primary btn-block" id="oe-ok">Uygula</button>
    `, (box) => {
      box.querySelector('#oe-ok').onclick = () => {
        const startAt = box.querySelector('#oe-st').value;
        const endAt = box.querySelector('#oe-en').value;
        if (startAt && endAt && endAt < startAt) {
          app.toast('Bitiş zamanı başlama zamanından önce olamaz.', 'warn');
          return;
        }
        const vehList = box.querySelector('#oe-veh').value
          .split(/[,;\n]/)
          .map((s) => s.trim())
          .filter(Boolean);
        const next = {
          ...op,
          issuingUnit: box.querySelector('#oe-unit').value.trim() || op.issuingUnit,
          operationArea: box.querySelector('#oe-area').value.trim() || op.operationArea,
          purpose: box.querySelector('#oe-purp').value,
          commander: { rank: box.querySelector('#oe-cr').value.trim(), name: box.querySelector('#oe-cn').value.trim(), phone: box.querySelector('#oe-cp').value.trim() },
          strength: {
            officer: clampNonNeg(box.querySelector('#oe-sb').value),
            nco: clampNonNeg(box.querySelector('#oe-asb').value),
            specialistGendarmerie: clampNonNeg(box.querySelector('#oe-uj').value),
            specialistSergeant: clampNonNeg(box.querySelector('#oe-uc').value),
            enlisted: clampNonNeg(box.querySelector('#oe-er').value),
          },
          vehicles: vehList,
          startAt,
          endAt,
          description: box.querySelector('#oe-desc').value.trim(),
        };
        if (idx >= 0) doc.operations[idx] = next; else doc.operations.push(next);
        app.closeModal(); onDone();
      };
    });
  }

  return { render, reset };
})();
