// Nizam Standalone v2 — TEMGUNDRAP (Hub + Form + Auto-Import from Activities + A4 Landscape Print/Excel)
window.NizamViewTemgundrap = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const ROS = window.NizamRoster;
  const I18N = window.NizamI18n;

  let tab = 'drafts'; // drafts | archive
  let editingDoc = null;

  function defaultApprover() {
    return ST.getJsonPref('temgundrap_approver_defaults_v1', {
      unitTitle: I18N.OFFICIAL.temgundrapUnitTitle,
      name: I18N.OFFICIAL.defaultSigners[1].name,
      rank: I18N.OFFICIAL.defaultSigners[1].rank,
      duty: I18N.OFFICIAL.defaultSigners[1].role,
    });
  }

  function convertActivitiesToOps(state, dateIso) {
    const acts = state.tables.activities.filter((a) => a.tarih === dateIso);
    const pMap = ST.getPersonMap();
    const ops = [];
    for (const act of acts) {
      const asgs = state.tables.assignments.filter((a) => a.faaliyetId === act.id && a.durum === 'onaylandi' && DOM.isOperationalDuty(a.gorevVeyaIzin));
      if (!asgs.length) continue;
      const people = asgs.map((a) => pMap.get(a.personelId)).filter(Boolean).sort((a, b) => DOM.getRankWeight(a.rutbe) - DOM.getRankWeight(b.rutbe));
      const str = { officer: 0, nco: 0, specialistGendarmerie: 0, specialistSergeant: 0 };
      people.forEach((p) => {
        const w = DOM.getRankWeight(p.rutbe);
        if (w <= 70) str.officer++;
        else if (w <= 130) str.nco++;
        else if (w === 140) str.specialistGendarmerie++;
        else str.specialistSergeant++;
      });
      const cmd = people[0];
      const u = DOM.upperTr(act.faaliyetAdi);
      const area = I18N.TEMGUNDRAP_AREAS.find((ar) => u.includes(ar.split(' ')[0])) || 'HEYBET TEPE BÖLGESİ';
      const purpose = u.includes('HEYBET') ? 'PUSU / KEŞİF' : u.includes('HAZIR') ? 'HAZIR KITA' : u.includes('DEVRİYE') ? 'DEVRİYE' : 'GÖREVLENDİRME';
      ops.push({
        id: 'op_' + Date.now() + '_' + act.id,
        issuingUnit: I18N.OFFICIAL.temgundrapIssuingUnit,
        operationArea: area,
        commander: { personnelId: cmd?.id ?? null, name: cmd?.adSoyad || '', rank: cmd?.rutbe || '', phone: cmd?.telefon || '' },
        strength: str,
        vehicles: [],
        startAt: `${dateIso}T08:00`,
        endAt: `${dateIso}T17:00`,
        purpose,
        description: act.faaliyetAdi,
      });
    }
    return ops;
  }

  function totalStrength(s) {
    return (s?.officer || 0) + (s?.nco || 0) + (s?.specialistGendarmerie || 0) + (s?.specialistSergeant || 0);
  }

  function fmtDtg(isoDt) {
    if (!isoDt || !/^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}/.test(String(isoDt))) return isoDt || '';
    const d = isoDt.slice(8, 10), m = Number(isoDt.slice(5, 7)), y = isoDt.slice(2, 4);
    const hh = isoDt.slice(11, 13), mm = isoDt.slice(14, 16);
    return `${d} ${hh}${mm} ${(I18N.MONTHS_TR[m - 1] || '').slice(0, 3).toUpperCase()} ${y}`;
  }

  function formatVehicles(vehicles) {
    return (vehicles || [])
      .map((v) => (typeof v === 'string' ? v.trim() : `${v?.model || ''} ${v?.plate || ''}`.trim()))
      .filter(Boolean)
      .join(', ');
  }

  function printTemgundrap(doc) {
    const title = `${doc.unitTitle} ${DOM.fmtDateTr(doc.date)} TARİHİNDE PLANLANAN OPERASYON TAKİP ÇİZELGESİ`;
    const rows = (doc.operations || []).map((op, i) => {
      const tot = totalStrength(op.strength);
      const veh = formatVehicles(op.vehicles);
      return `<tr>
        <td style="text-align:center">${i + 1}</td>
        <td>${DOM.esc(op.issuingUnit).replace(/\n/g, '<br/>')}</td>
        <td>${DOM.esc(op.operationArea)}</td>
        <td>(${tot}) PERSONEL${veh ? '<br/>' + DOM.esc(veh) : ''}</td>
        <td>${DOM.esc(op.commander?.rank || '')} ${DOM.esc(op.commander?.name || '')}${op.commander?.phone ? '<br/>' + DOM.esc(op.commander.phone) : ''}</td>
        <td>SB:${op.strength?.officer || 0} ASB:${op.strength?.nco || 0}<br/>U.J:${op.strength?.specialistGendarmerie || 0} U.Ç:${op.strength?.specialistSergeant || 0}</td>
        <td style="text-align:center">${DOM.esc(fmtDtg(op.startAt))}</td>
        <td style="text-align:center">${DOM.esc(fmtDtg(op.endAt))}</td>
        <td>${DOM.esc(op.purpose)}</td>
        <td>${DOM.esc(op.description)}</td>
      </tr>`;
    }).join('');
    const html = `<div style="font-family:Roboto,Arial,sans-serif;color:#000;font-size:8.5pt">
      <div style="text-align:center;font-weight:700;font-size:11pt;margin-bottom:8px">${DOM.esc(title)}</div>
      <table style="width:100%;border-collapse:collapse">
        <thead><tr style="background:#D9D9D9;font-weight:700">
          <th>S.NU</th><th>ÇIKARAN BİRLİK</th><th>OPERASYON BÖLGESİ</th><th>KUVVETİ</th><th>KOMUTAN</th><th>MEVCUT</th><th>BAŞLAMA</th><th>BİTİŞ</th><th>MAKSAT</th><th>AÇIKLAMA</th>
        </tr></thead>
        <tbody>${rows}</tbody>
      </table>
      <style>#print-host th,#print-host td{border:1px solid #444;padding:4px;vertical-align:middle}</style>
      <div style="text-align:right;margin-top:20px;font-size:9.5pt">
        <div style="display:inline-block;text-align:center;min-width:200px">
          <div>(İMZALI)</div><div style="height:22px"></div>
          <strong>${DOM.esc(doc.approverName)}</strong><br/>${DOM.esc(doc.approverRank)}<br/>${DOM.esc(doc.approverDuty)}
        </div>
      </div>
    </div>`;
    ROS.printHtml(html, true);
  }

  function exportTemgundrapExcel(doc) {
    const hdr = ['S.NU', 'ÇIKARAN BİRLİK', 'OPERASYON BÖLGESİ', 'KUVVETİ', 'KOMUTAN', 'MEVCUT', 'BAŞLAMA', 'BİTİŞ', 'MAKSAT', 'AÇIKLAMA'];
    const rXml = (doc.operations || []).map((op, i) => {
      const tot = totalStrength(op.strength);
      const veh = formatVehicles(op.vehicles);
      const forceText = `(${tot}) PERSONEL${veh ? '\n' + veh : ''}`;
      const cmdText = `${op.commander?.rank || ''} ${op.commander?.name || ''}${op.commander?.phone ? '\n' + op.commander.phone : ''}`.trim();
      return `<Row>
      <Cell ss:StyleID="cellC"><Data ss:Type="Number">${i + 1}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${ROS.xmlEsc(op.issuingUnit)}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${ROS.xmlEsc(op.operationArea)}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${ROS.xmlEsc(forceText)}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${ROS.xmlEsc(cmdText)}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">SB:${op.strength?.officer || 0} ASB:${op.strength?.nco || 0} UJ:${op.strength?.specialistGendarmerie || 0} UÇ:${op.strength?.specialistSergeant || 0}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${ROS.xmlEsc(fmtDtg(op.startAt))}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${ROS.xmlEsc(fmtDtg(op.endAt))}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${ROS.xmlEsc(op.purpose)}</Data></Cell>
      <Cell ss:StyleID="cell"><Data ss:Type="String">${ROS.xmlEsc(op.description)}</Data></Cell>
    </Row>`;
    }).join('');
    const ops = doc.operations || [];
    const pb = ROS.buildLandscapePrintBlock('TEMGÜNDRAP', ops.length + 1, hdr.length, 'R1:R1');
    const ws = `<Worksheet ss:Name="TEMGÜNDRAP">${pb.names}<Table><Row ss:Height="22">${hdr.map((h) => `<Cell ss:StyleID="hdr"><Data ss:Type="String">${ROS.xmlEsc(h)}</Data></Cell>`).join('')}</Row>${rXml}</Table>${pb.options}</Worksheet>`;
    ROS.downloadBlob(ROS.wrapSpreadsheetXml(ws), `TEMGUNDRAP_${doc.date}.xls`, 'application/vnd.ms-excel;charset=utf-8');
  }

  function reset() {
    editingDoc = null;
  }

  function render(root, app, params = {}) {
    if (params.importDate) {
      const importDate = params.importDate;
      delete params.importDate;
      const def = defaultApprover();
      editingDoc = {
        id: 'tem_' + Date.now(), date: importDate, unitTitle: def.unitTitle,
        approverName: def.name, approverRank: def.rank, approverDuty: def.duty,
        operations: convertActivitiesToOps(ST.get(), importDate), isDraft: true,
        updatedAt: new Date().toISOString(),
      };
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
    root.querySelectorAll('[data-tm-xls]').forEach((b) => { b.onclick = () => { const d = docs.find((x) => x.id === b.dataset.tmXls); if (d) exportTemgundrapExcel(d); }; });
    root.querySelectorAll('[data-tm-prt]').forEach((b) => { b.onclick = () => { const d = docs.find((x) => x.id === b.dataset.tmPrt); if (d) printTemgundrap(d); }; });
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
          <button class="btn btn-sm btn-ok" id="tf-xls">Excel</button>
          <button class="btn btn-sm btn-primary" id="tf-prt">Yazdır</button>
        </div>
      </div>

      <div class="card">
        <div class="grid-2">
          <div class="field"><label>Birlik Başlığı</label><input class="input" id="tf-unit" value="${DOM.esc(doc.unitTitle)}" /></div>
          <div class="field"><label>Tarih</label><input type="date" class="input" id="tf-date" value="${DOM.esc(doc.date)}" /></div>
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
            Komutan: ${DOM.esc(op.commander?.rank || '')} ${DOM.esc(op.commander?.name || '-')} · Mevcut: ${totalStrength(op.strength)} kişi · ${DOM.esc(fmtDtg(op.startAt))} → ${DOM.esc(fmtDtg(op.endAt))}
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
      if (!/^\d{4}-\d{2}-\d{2}$/.test(e.target.value)) { e.target.value = doc.date; return; }
      doc.date = e.target.value;
      renderForm(root, app);
    };
    root.querySelector('#tf-an').oninput = (e) => { doc.approverName = e.target.value; };
    root.querySelector('#tf-ar').oninput = (e) => { doc.approverRank = e.target.value; };
    root.querySelector('#tf-ad').oninput = (e) => { doc.approverDuty = e.target.value; };
    root.querySelector('#tf-draft').onchange = (e) => { doc.isDraft = e.target.checked; };
    root.querySelector('#tf-import').onclick = () => {
      const ops = convertActivitiesToOps(ST.get(), doc.date);
      if (!ops.length) { app.toast('Bu tarihte onaylı faaliyet bulunamadı.', 'warn'); return; }
      doc.operations.push(...ops);
      app.toast(`${ops.length} faaliyet operasyona dönüştürüldü.`, 'ok');
      renderForm(root, app);
    };
    root.querySelector('#tf-add-op').onclick = () => openOpEditor(app, doc, -1, () => renderForm(root, app));
    root.querySelectorAll('[data-op-ed]').forEach((b) => { b.onclick = () => openOpEditor(app, doc, Number(b.dataset.opEd), () => renderForm(root, app)); });
    root.querySelectorAll('[data-op-del]').forEach((b) => { b.onclick = () => { doc.operations.splice(Number(b.dataset.opDel), 1); renderForm(root, app); }; });
    root.querySelector('#tf-xls').onclick = () => exportTemgundrapExcel(doc);
    root.querySelector('#tf-prt').onclick = () => printTemgundrap(doc);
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
      strength: { officer: 0, nco: 0, specialistGendarmerie: 0, specialistSergeant: 0 },
      vehicles: [], startAt: `${doc.date}T08:00`, endAt: `${doc.date}T17:00`,
      purpose: I18N.TEMGUNDRAP_PURPOSES[0], description: '',
    };
    app.openModal(idx >= 0 ? 'Operasyonu Düzenle' : 'Yeni Operasyon', `
      <div class="grid-2">
        <div class="field"><label>Bölge</label><input class="input" id="oe-area" list="dl-areas" value="${DOM.esc(op.operationArea)}" /><datalist id="dl-areas">${I18N.TEMGUNDRAP_AREAS.map((a) => `<option value="${DOM.esc(a)}">`).join('')}</datalist></div>
        <div class="field"><label>Maksat</label><select class="select" id="oe-purp">${I18N.TEMGUNDRAP_PURPOSES.map((p) => `<option ${op.purpose === p ? 'selected' : ''}>${DOM.esc(p)}</option>`).join('')}</select></div>
      </div>
      <div class="grid-3">
        <div class="field"><label>Komutan Rütbe</label><input class="input" id="oe-cr" value="${DOM.esc(op.commander?.rank || '')}" /></div>
        <div class="field"><label>Komutan Ad Soyad</label><input class="input" id="oe-cn" value="${DOM.esc(op.commander?.name || '')}" /></div>
        <div class="field"><label>Telefon</label><input class="input" id="oe-cp" value="${DOM.esc(op.commander?.phone || '')}" /></div>
      </div>
      <div class="grid-4">
        <div class="field"><label>SB</label><input type="number" class="input" id="oe-sb" value="${op.strength?.officer || 0}" /></div>
        <div class="field"><label>ASB</label><input type="number" class="input" id="oe-asb" value="${op.strength?.nco || 0}" /></div>
        <div class="field"><label>UZM.J.</label><input type="number" class="input" id="oe-uj" value="${op.strength?.specialistGendarmerie || 0}" /></div>
        <div class="field"><label>UZM.ÇVŞ.</label><input type="number" class="input" id="oe-uc" value="${op.strength?.specialistSergeant || 0}" /></div>
      </div>
      <div class="grid-2">
        <div class="field"><label>Başlama</label><input type="datetime-local" class="input" id="oe-st" value="${DOM.esc(op.startAt)}" /></div>
        <div class="field"><label>Bitiş</label><input type="datetime-local" class="input" id="oe-en" value="${DOM.esc(op.endAt)}" /></div>
      </div>
      <div class="field"><label>Açıklama</label><textarea class="textarea" id="oe-desc" style="min-height:70px">${DOM.esc(op.description)}</textarea></div>
      <button class="btn btn-primary btn-block" id="oe-ok">Uygula</button>
    `, (box) => {
      box.querySelector('#oe-ok').onclick = () => {
        const next = {
          ...op,
          operationArea: box.querySelector('#oe-area').value.trim() || op.operationArea,
          purpose: box.querySelector('#oe-purp').value,
          commander: { rank: box.querySelector('#oe-cr').value.trim(), name: box.querySelector('#oe-cn').value.trim(), phone: box.querySelector('#oe-cp').value.trim() },
          strength: {
            officer: Number(box.querySelector('#oe-sb').value) || 0,
            nco: Number(box.querySelector('#oe-asb').value) || 0,
            specialistGendarmerie: Number(box.querySelector('#oe-uj').value) || 0,
            specialistSergeant: Number(box.querySelector('#oe-uc').value) || 0,
          },
          startAt: box.querySelector('#oe-st').value,
          endAt: box.querySelector('#oe-en').value,
          description: box.querySelector('#oe-desc').value.trim(),
        };
        if (idx >= 0) doc.operations[idx] = next; else doc.operations.push(next);
        app.closeModal(); onDone();
      };
    });
  }

  return { render, reset };
})();
