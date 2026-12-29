// Nizam Standalone v2 — Team Duty Analytics (Command Cockpit) + Watch Roster Screen 1:1
window.NizamViewAnalytics = (() => {
  const DOM = window.NizamDomain;
  const ST = window.NizamStore;
  const MX = window.NizamMatrix;
  const ROS = window.NizamRoster;
  const I18N = window.NizamI18n;

  let curYm = DOM.todayIso().slice(0, 7);
  let scaleFilter = 'all'; // all | team | individual
  let activeTab = 'balance'; // balance | matrix | people
  let peopleSort = 'most'; // most | near20 | consec | least

  function exportAnalyticsExcel(ledger) {
    const mkSheet = (name, headers, rows, widths) => {
      const pb = ROS.buildLandscapePrintBlock(name, rows.length + 1, headers.length, 'R1:R1');
      const colsXml = (widths || []).map((w) => `<Column ss:Width="${w}"/>`).join('');
      return `<Worksheet ss:Name="${ROS.xmlEsc(name)}">${pb.names}<Table>${colsXml}
      <Row ss:Height="20">${headers.map((h) => `<Cell ss:StyleID="hdr"><Data ss:Type="String">${ROS.xmlEsc(DOM.excelSafeCell(h))}</Data></Cell>`).join('')}</Row>
      ${rows.map((r) => `<Row>${r.map((v) => (typeof v === 'number' && Number.isFinite(v)
        ? `<Cell ss:StyleID="cell"><Data ss:Type="Number">${v}</Data></Cell>`
        : `<Cell ss:StyleID="cell"><Data ss:Type="String">${ROS.xmlEsc(DOM.excelSafeCell(v))}</Data></Cell>`)).join('')}</Row>`).join('')}
    </Table>${pb.options}</Worksheet>`;
    };

    const s1 = mkSheet('Özet', ['Metrik', 'Değer'], [
      ['Dönem', `${ledger.startIso} / ${ledger.endIso}`],
      ['Aktif Kadro', ledger.people.length],
      ['Birim Ort. X', Number(ledger.unitAvgX.toFixed(2))],
      ['Denge Skoru', `${ledger.balanceScore}/100 (${ledger.balanceLabel})`],
      ['Sıradaki Tim Önerisi', ledger.recommendation ? ledger.recommendation.squad.timAdi : '-'],
    ], [160, 220]);
    const s2 = mkSheet('Görevler', ['Görev Türü', 'Toplam X', 'Farklı Kişi'],
      ledger.dutyTotals.map((d) => [d.duty, d.xCount, d.people.size]), [180, 90, 95]);
    const s3 = mkSheet('Personel X', ['S.No', 'Rütbe', 'Adı Soyadı', 'Tim', 'Net X', 'Tim X', 'Ferdi X', 'Ardışık', 'İzin'],
      ledger.people.map((p, i) => [i + 1, p.person.rutbe, p.person.adSoyad, p.teamName, p.xDays, p.teamXDays, p.indivXDays, p.maxConsec, p.leaveDays]),
      [40, 88, 165, 110, 56, 56, 62, 62, 52]);

    const fname = `${DOM.sanitizeFilename(`aylik_analiz_${ledger.startIso}_${ledger.endIso}`, 'aylik_analiz')}.xls`;
    ROS.downloadBlob(ROS.wrapSpreadsheetXml(s1 + s2 + s3), fname, 'application/vnd.ms-excel;charset=utf-8');
  }

  function printBriefing(ledger) {
    const html = `<div style="font-family:Roboto,Arial,sans-serif;color:#000">
      <div style="background:#17365D;color:#FFF;padding:10px 14px;font-weight:700;font-size:13pt">
        AYLIK GÖREV, TİM VE ÇARPI (X) BRİFİNG RAPORU · ${DOM.esc(DOM.fmtDateTr(ledger.startIso))} – ${DOM.esc(DOM.fmtDateTr(ledger.endIso))}
      </div>
      <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:8px;margin:10px 0">
        <div style="border:1px solid #333;padding:8px"><strong>BİRİM ORT. X</strong><div style="font-size:16pt">${ledger.unitAvgX.toFixed(1)}</div></div>
        <div style="border:1px solid #333;padding:8px"><strong>DENGE SKORU</strong><div style="font-size:16pt">${ledger.balanceScore}/100 (${ledger.balanceLabel})</div></div>
        <div style="border:1px solid #333;padding:8px"><strong>AKTİF KADRO</strong><div style="font-size:16pt">${ledger.people.length}</div></div>
        <div style="border:1px solid #333;padding:8px"><strong>SIRADAKİ TİM</strong><div style="font-size:13pt">${DOM.esc(ledger.recommendation?.squad.timAdi || '-')}</div></div>
      </div>
      <table style="width:100%;border-collapse:collapse;font-size:9pt">
        <thead><tr style="background:#17365D;color:#FFF"><th style="padding:5px;border:1px solid #333">Tim</th><th style="padding:5px;border:1px solid #333">Kadro</th><th style="padding:5px;border:1px solid #333">Ort. X</th><th style="padding:5px;border:1px solid #333">Tim X</th><th style="padding:5px;border:1px solid #333">Ferdi X</th><th style="padding:5px;border:1px solid #333">18+ X</th></tr></thead>
        <tbody>${ledger.teams.map((t) => `<tr><td style="padding:4px;border:1px solid #666"><strong>${DOM.esc(t.squad.timAdi)}</strong></td><td style="padding:4px;border:1px solid #666;text-align:center">${t.count}</td><td style="padding:4px;border:1px solid #666;text-align:center">${t.avgX.toFixed(1)}</td><td style="padding:4px;border:1px solid #666;text-align:center">${t.teamX}</td><td style="padding:4px;border:1px solid #666;text-align:center">${t.indivX}</td><td style="padding:4px;border:1px solid #666;text-align:center">${t.near20}</td></tr>`).join('')}</tbody>
      </table>
    </div>`;
    ROS.printHtml(html, true);
  }

  function renderAnalytics(root, app, params = {}) {
    if (params && params.ym) curYm = DOM.safeYm(params.ym, curYm);
    const st = ST.get();
    const days = MX.daysInMonth(curYm);
    const ledger = MX.computePeriodDutyLedger(st, `${curYm}-01`, `${curYm}-${String(days).padStart(2, '0')}`, scaleFilter);
    const isDark = ST.getTheme() === 'dark';

    let tabBody = '';
    if (activeTab === 'balance') {
      const staffedTeams = ledger.teams.filter((t) => t.count > 0);
      const maxAvg = Math.max(1, ...staffedTeams.map((t) => t.avgX), ledger.unitAvgX * 1.15);
      const avgPct = Math.min(100, (ledger.unitAvgX / maxAvg) * 100);
      tabBody = staffedTeams.map((t) => {
        const isRec = ledger.recommendation && ledger.recommendation.squad.id === t.squad.id;
        const teamPct = (t.count ? (t.teamX / t.count) / maxAvg : 0) * 100;
        const indivPct = (t.count ? (t.indivX / t.count) / maxAvg : 0) * 100;
        return `<div class="card" style="${isRec ? 'border-color:var(--ok)' : ''}">
          <div class="row-between">
            <div>
              <strong>${DOM.esc(t.squad.timAdi)}</strong> <span class="muted small">(${t.count} kişi)</span>
              ${isRec ? '<span class="badge badge-ok" style="margin-left:6px">Önerilen Tim</span>' : ''}
            </div>
            <strong>${t.avgX.toFixed(1)} X / kişi</strong>
          </div>
          <div class="dual-bar-track">
            <div class="dual-bar-team" style="width:${teamPct.toFixed(1)}%" title="Tim Seferi"></div>
            <div class="dual-bar-indiv" style="width:${indivPct.toFixed(1)}%" title="Ferdi Nöbet"></div>
            <div class="dual-bar-avg" style="left:${avgPct.toFixed(1)}%" title="Birim Ort: ${ledger.unitAvgX.toFixed(1)}"></div>
          </div>
          <div class="row-between small muted">
            <span>Tim Seferi: ${t.teamX} · Ferdi: ${t.indivX}</span>
            <span>${t.near20 ? `<span class="badge badge-danger">${t.near20} kişi 18+</span>` : 'İstirahat: ' + (t.restDays >= 9999 ? '∞' : t.restDays + 'g')}</span>
          </div>
        </div>`;
      }).join('') || '<div class="empty-state">Analiz için personel/tim kaydı bulunamadı.</div>';
    } else if (activeTab === 'matrix') {
      const duties = ledger.dutyTotals.slice(0, 10).map((d) => d.duty);
      const matrixRows = ledger.teams.map((t) => ({ id: t.squad.id, name: t.squad.timAdi }));
      const unassignedMap = ledger.teamDutyMatrix.get(0);
      if (unassignedMap && duties.some((d) => (unassignedMap.get(d)?.x || 0) > 0)) {
        matrixRows.push({ id: 0, name: 'Tim Dışı' });
      }
      tabBody = `<div class="card">
        <div class="row-between"><strong>Görev × Tim Isı Matrisi</strong><button class="btn btn-sm btn-soft" id="an-go-watch">🕒 Nöbet Çizelgesi →</button></div>
        <div class="table-wrap mt-8"><table class="tbl">
          <thead><tr><th>Tim</th>${duties.map((d) => `<th>${DOM.esc(DOM.getDutyShort(d))}</th>`).join('')}<th>Toplam</th></tr></thead>
          <tbody>${matrixRows.map((row) => {
            const m = ledger.teamDutyMatrix.get(row.id) || new Map();
            let rowSum = 0;
            const tds = duties.map((d) => {
              const c = m.get(d);
              const val = c ? c.x : 0;
              rowSum += val;
              const col = DOM.getDutyColor(d, isDark);
              return `<td style="${val ? `background:${col}28;font-weight:700` : 'color:var(--muted)'}">${val || '-'}</td>`;
            }).join('');
            return `<tr><td><strong>${DOM.esc(row.name)}</strong></td>${tds}<td><strong>${rowSum}</strong></td></tr>`;
          }).join('')}</tbody>
        </table></div>
      </div>`;
    } else {
      let list = [...ledger.people];
      if (peopleSort === 'most') list.sort((a, b) => b.xDays - a.xDays);
      else if (peopleSort === 'near20') list = list.filter((p) => p.xDays >= DOM.RULES.NEAR_X_THRESHOLD).sort((a, b) => b.xDays - a.xDays);
      else if (peopleSort === 'consec') list = list.filter((p) => p.maxConsec >= DOM.RULES.CONSEC_WARN_DAYS).sort((a, b) => b.maxConsec - a.maxConsec);
      else list.sort((a, b) => a.xDays - b.xDays);

      tabBody = `
        <div class="chip-row mb-8">
          <span class="chip ${peopleSort === 'most' ? 'active' : ''}" data-ps="most">En Çok Yük</span>
          <span class="chip ${peopleSort === 'near20' ? 'active' : ''}" data-ps="near20">20-X Yakın (${DOM.RULES.NEAR_X_THRESHOLD}+)</span>
          <span class="chip ${peopleSort === 'consec' ? 'active' : ''}" data-ps="consec">Ardışık (${DOM.RULES.CONSEC_WARN_DAYS}+ Gün)</span>
          <span class="chip ${peopleSort === 'least' ? 'active' : ''}" data-ps="least">En Az / 0 X</span>
        </div>
        <div class="card mt-8">
          ${list.map((p, i) => `<div class="member-row">
            <div class="member-no">${i + 1}.</div>
            <div class="member-info">
              <div class="member-name">${DOM.esc(p.person.adSoyad)} ${p.xDays >= DOM.RULES.NEAR_X_THRESHOLD ? `<span class="badge badge-danger">${DOM.RULES.NEAR_X_THRESHOLD}+</span>` : ''}</div>
              <div class="member-sub">${DOM.esc(p.person.rutbe)} · ${DOM.esc(p.teamName)} · Tim ${p.teamXDays} / Ferdi ${p.indivXDays}${p.maxConsec >= DOM.RULES.CONSEC_WARN_DAYS ? ' · Ardışık ' + p.maxConsec + 'g' : ''}</div>
            </div>
            <span class="pill">${p.xDays} X</span>
          </div>`).join('') || '<div class="empty-state">Bu filtreye uyan personel yok.</div>'}
        </div>
      `;
    }

    root.innerHTML = `
      <div class="page-hdr">
        <div class="page-hdr-left">
          <button class="btn btn-icon" id="an-back">←</button>
          <div><h1 class="page-title">Tim Görev Analizi</h1><div class="page-sub">Komuta Karar Kokpiti · ${DOM.esc(curYm)}</div></div>
        </div>
        <div class="page-actions">
          <button class="btn btn-sm" id="an-watch">🕒 Nöbetler</button>
          <button class="btn btn-sm btn-ok" id="an-xls">📊 Excel</button>
          <button class="btn btn-sm btn-primary" id="an-pdf">🖨️ Brifing</button>
        </div>
      </div>

      <div class="card">
        <div class="row-between">
          <div>
            <div class="muted small" style="font-weight:700">SIRADAKİ TİM GÖREVİ ÖNERİSİ</div>
            <div style="font-size:18px;font-weight:800;color:var(--ok)">${DOM.esc(ledger.recommendation?.squad.timAdi || 'Yeterli veri yok')}</div>
          </div>
          ${ledger.warnings.length ? `<button class="btn btn-sm btn-warn" id="an-warns">${ledger.warnings.length} Uyarı ▸</button>` : '<span class="badge badge-ok">Uyarı Yok</span>'}
        </div>
        <div class="grid-3 mt-8">
          <div style="padding:8px;border:1px solid var(--border);border-radius:10px"><div class="muted small">Birim Ort.</div><strong>${ledger.unitAvgX.toFixed(1)} X</strong></div>
          <div style="padding:8px;border:1px solid var(--border);border-radius:10px"><div class="muted small">Denge Skoru</div><strong>${ledger.balanceScore}/100 · ${ledger.balanceLabel}</strong></div>
          <div style="padding:8px;border:1px solid var(--border);border-radius:10px"><div class="muted small">Aktif Kadro</div><strong>${ledger.people.length} Kişi</strong></div>
        </div>
        <div class="row-between mt-12">
          <input type="month" class="input" id="an-ym" value="${DOM.esc(curYm)}" style="width:auto" />
          <div class="seg-bar">
            <button class="seg-btn ${scaleFilter === 'all' ? 'active' : ''}" data-sc="all">Tümü</button>
            <button class="seg-btn ${scaleFilter === 'team' ? 'active' : ''}" data-sc="team">Tim</button>
            <button class="seg-btn ${scaleFilter === 'individual' ? 'active' : ''}" data-sc="individual">Ferdi</button>
          </div>
        </div>
      </div>

      <div class="tabs mt-12">
        <button class="tab-btn ${activeTab === 'balance' ? 'active' : ''}" data-at="balance">Tim Dengesi</button>
        <button class="tab-btn ${activeTab === 'matrix' ? 'active' : ''}" data-at="matrix">Görev × Tim</button>
        <button class="tab-btn ${activeTab === 'people' ? 'active' : ''}" data-at="people">Personel & 20-X</button>
      </div>
      ${tabBody}
    `;

    root.querySelector('#an-back').onclick = () => app.back();
    root.querySelector('#an-watch').onclick = () => app.go('watch-roster', { ym: curYm });
    root.querySelector('#an-go-watch')?.addEventListener('click', () => app.go('watch-roster', { ym: curYm }));
    root.querySelector('#an-xls').onclick = () => { exportAnalyticsExcel(ledger); app.toast('Analiz Excel indirildi.', 'ok'); };
    root.querySelector('#an-pdf').onclick = () => printBriefing(ledger);
    root.querySelector('#an-ym').onchange = (e) => {
      if (!DOM.isValidYm(e.target.value)) { e.target.value = curYm; return; }
      curYm = e.target.value;
      renderAnalytics(root, app);
    };
    root.querySelectorAll('[data-sc]').forEach((el) => { el.onclick = () => { scaleFilter = el.dataset.sc; renderAnalytics(root, app); }; });
    root.querySelectorAll('[data-at]').forEach((el) => { el.onclick = () => { activeTab = el.dataset.at; renderAnalytics(root, app); }; });
    root.querySelectorAll('[data-ps]').forEach((el) => { el.onclick = () => { peopleSort = el.dataset.ps; renderAnalytics(root, app); }; });
    root.querySelector('#an-warns')?.addEventListener('click', () => {
      app.openModal('Komuta Uyarıları', ledger.warnings.map((w) => `<div class="card"><span class="badge ${w.level === 'danger' ? 'badge-danger' : 'badge-warn'}">${DOM.esc(w.text)}</span></div>`).join(''));
    });
  }

  function renderWatchRoster(root, app, params = {}) {
    let ym = DOM.safeYm(params.ym, curYm);
    const draw = () => {
      const st = ST.get();
      const pMap = ST.getPersonMap();
      const actMap = new Map(st.tables.activities.map((a) => [a.id, a]));
      const watchSet = new Set(I18N.WATCH_DUTIES.map((d) => DOM.normKey(d)));
      const byDate = new Map();

      for (const a of st.tables.assignments) {
        if (a.durum !== 'onaylandi' || !watchSet.has(DOM.normKey(a.gorevVeyaIzin))) continue;
        const act = actMap.get(a.faaliyetId);
        if (!act || !act.tarih || !act.tarih.startsWith(ym)) continue;
        const p = pMap.get(a.personelId);
        if (!p || p.aktif === false || p.isDemo) continue;
        if (!byDate.has(act.tarih)) byDate.set(act.tarih, {});
        const dk = I18N.WATCH_DUTIES.find((w) => DOM.normKey(w) === DOM.normKey(a.gorevVeyaIzin));
        if (!dk) continue;
        if (!byDate.get(act.tarih)[dk]) byDate.get(act.tarih)[dk] = [];
        const label = `${p.rutbe} ${p.adSoyad}`;
        if (!byDate.get(act.tarih)[dk].includes(label)) byDate.get(act.tarih)[dk].push(label);
      }
      const dates = [...byDate.keys()].sort();
      const cellText = (d, k) => {
        const list = byDate.get(d)?.[k];
        return list && list.length ? list.join(', ') : '-';
      };

      root.innerHTML = `
        <div class="page-hdr">
          <div class="page-hdr-left">
            <button class="btn btn-icon" id="wr-back">←</button>
            <div><h1 class="page-title">Nöbet Çizelgesi</h1><div class="page-sub">${DOM.esc(ym)} · ${dates.length} gün kayıtlı</div></div>
          </div>
          <div class="row">
            <input type="month" class="input" id="wr-ym" value="${DOM.esc(ym)}" style="width:auto" />
            <button class="btn btn-sm btn-primary" id="wr-print">🖨️ Yazdır</button>
          </div>
        </div>
        <div class="table-wrap"><table class="tbl">
          <thead><tr><th>Tarih</th>${I18N.WATCH_DUTIES.map((d) => `<th>${DOM.esc(d)}</th>`).join('')}</tr></thead>
          <tbody>${dates.map((d) => `<tr><td><strong>${DOM.esc(DOM.fmtDateTr(d))}</strong></td>${I18N.WATCH_DUTIES.map((k) => `<td>${DOM.esc(cellText(d, k))}</td>`).join('')}</tr>`).join('') || '<tr><td colspan="5" class="muted" style="text-align:center;padding:20px">Bu ayda nöbet heyeti kaydı yok.</td></tr>'}</tbody>
        </table></div>
      `;
      root.querySelector('#wr-back').onclick = () => app.back();
      root.querySelector('#wr-ym').onchange = (e) => {
        if (!DOM.isValidYm(e.target.value)) { e.target.value = ym; return; }
        ym = e.target.value;
        draw();
      };
      root.querySelector('#wr-print').onclick = () => {
        const html = `<h3 style="text-align:center">${DOM.esc(ym)} NÖBET ÇİZELGESİ</h3><table style="width:100%;border-collapse:collapse;font-size:9pt"><thead><tr style="background:#D9D9D9"><th style="border:1px solid #444;padding:4px">Tarih</th>${I18N.WATCH_DUTIES.map((d) => `<th style="border:1px solid #444;padding:4px">${DOM.esc(d)}</th>`).join('')}</tr></thead><tbody>${dates.map((d) => `<tr><td style="border:1px solid #555;padding:4px">${DOM.esc(DOM.fmtDateTr(d))}</td>${I18N.WATCH_DUTIES.map((k) => `<td style="border:1px solid #555;padding:4px">${DOM.esc(cellText(d, k))}</td>`).join('')}</tr>`).join('')}</tbody></table>`;
        ROS.printHtml(html, true);
      };
    };
    draw();
  }

  return { renderAnalytics, renderWatchRoster };
})();
