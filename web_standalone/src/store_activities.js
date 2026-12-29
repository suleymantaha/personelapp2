// Nizam Standalone v2 — Store Activities, Assignments, Reports, Aliases & Bulk Import History
(() => {
  const ST = window.NizamStore;
  const DOM = window.NizamDomain;

  const isPlainObject = (item) => Boolean(item && typeof item === 'object' && !Array.isArray(item));

  function cleanMetaText(v) {
    const s = String(v ?? '').replace(/\s+/g, ' ').trim().slice(0, DOM.RULES.MAX_TITLE_META_LEN);
    return s ? DOM.upperTr(s) : '';
  }

  function findInheritedTitleMeta(faaliyetAdi, beforeDate = null) {
    const norm = DOM.normalizeTr(faaliyetAdi);
    if (!norm) return null;
    const candidates = ST.get().tables.activities
      .filter((a) => DOM.normalizeTr(a.faaliyetAdi) === norm
        && ((typeof a.bolge === 'string' && a.bolge.trim()) || (typeof a.gorevSekli === 'string' && a.gorevSekli.trim()))
        && (!beforeDate || (a.tarih || '') <= beforeDate))
      .sort((a, b) => String(b.tarih || '').localeCompare(String(a.tarih || '')) || (Number(b.id) || 0) - (Number(a.id) || 0));
    if (!candidates.length) return null;
    const top = candidates[0];
    return { bolge: cleanMetaText(top.bolge), gorevSekli: cleanMetaText(top.gorevSekli) };
  }

  function setActivityTitleMeta(actIds, { bolge, gorevSekli } = {}) {
    const idSet = new Set((actIds || []).map(Number));
    const b = cleanMetaText(bolge);
    const g = cleanMetaText(gorevSekli);
    let changed = false;
    for (const act of ST.get().tables.activities) {
      if (idSet.has(Number(act.id))) {
        act.bolge = b;
        act.gorevSekli = g;
        changed = true;
      }
    }
    if (changed) ST.save();
  }

  function getTitleMetaHistory() {
    const bolgeSet = new Set();
    const gorevSet = new Set();
    const acts = [...ST.get().tables.activities].sort((a, b) => String(b.tarih || '').localeCompare(String(a.tarih || '')));
    for (const a of acts) {
      const b = cleanMetaText(a.bolge);
      const g = cleanMetaText(a.gorevSekli);
      if (b) bolgeSet.add(b);
      if (g) gorevSet.add(g);
    }
    return { bolge: [...bolgeSet], gorevSekli: [...gorevSet] };
  }

  function createActivityWithAssignments({ faaliyetAdi, tarih, items, mergeIntoId = null, bolge, gorevSekli }) {
    const st = ST.get();
    const sqMap = ST.getSquadMap();
    const pMap = ST.getPersonMap();
    let actId = mergeIntoId;
    if (actId == null) {
      actId = ST.nextId('activities');
      const hasExplicitMeta = bolge !== undefined || gorevSekli !== undefined;
      const inh = hasExplicitMeta
        ? { bolge: cleanMetaText(bolge), gorevSekli: cleanMetaText(gorevSekli) }
        : findInheritedTitleMeta(faaliyetAdi, tarih);
      st.tables.activities.push({
        id: actId, faaliyetAdi: faaliyetAdi.trim(), tarih,
        olusturanKullanici: 'admin', olusturmaTarihi: new Date().toISOString(),
        ...(inh ? { bolge: inh.bolge || '', gorevSekli: inh.gorevSekli || '' } : {}),
      });
    }
    for (const it of items) {
      const existing = st.tables.assignments.find((a) => a.faaliyetId === actId && a.personelId === it.personelId);
      if (existing) {
        existing.gorevVeyaIzin = it.gorevVeyaIzin || existing.gorevVeyaIzin;
        if (Object.prototype.hasOwnProperty.call(it, 'aciklama')) {
          existing.aciklama = it.aciklama;
        }
        if (it.gorevTimId !== undefined) {
          existing.gorevTimId = it.gorevTimId;
          existing.gorevTimAdi = it.gorevTimId ? (sqMap.get(it.gorevTimId)?.timAdi ?? null) : null;
        }
        existing.durum = it.durum || 'onaylandi';
      } else {
        const p = pMap.get(it.personelId);
        const tid = it.gorevTimId !== undefined ? it.gorevTimId : (p?.timId ?? null);
        st.tables.assignments.push({
          id: ST.nextId('assignments'), faaliyetId: actId, personelId: it.personelId,
          gorevTimId: tid, gorevTimAdi: tid ? (sqMap.get(tid)?.timAdi ?? null) : null,
          gorevVeyaIzin: it.gorevVeyaIzin || 'GÖREVLİ',
          durum: it.durum || 'onaylandi',
          aciklama: it.aciklama ?? null,
        });
      }
    }
    ST.save();
    return actId;
  }

  function removeFromCardOrder(st, dateIso, actId) {
    if (!dateIso || typeof ST.getCardOrder !== 'function') return;
    const orderKey = `activity_card_order_${dateIso}`;
    const existingOrder = ST.getCardOrder(dateIso);
    if (!existingOrder.length) return;
    const nextOrder = existingOrder.filter((id) => id !== actId);
    if (nextOrder.length) st.preferences[orderKey] = nextOrder.map(String);
    else delete st.preferences[orderKey];
  }

  function updateActivity(actId, patch) {
    const st = ST.get();
    const act = st.tables.activities.find((a) => a.id === actId);
    if (!act || !isPlainObject(patch)) return false;
    const oldDate = act.tarih;
    const nextPatch = { ...patch };
    if (Object.prototype.hasOwnProperty.call(nextPatch, 'tarih') && !DOM.isValidIsoDate(nextPatch.tarih)) {
      delete nextPatch.tarih;
    }
    if (Object.prototype.hasOwnProperty.call(nextPatch, 'faaliyetAdi')) {
      const trimmed = String(nextPatch.faaliyetAdi ?? '').trim();
      if (trimmed) nextPatch.faaliyetAdi = trimmed;
      else delete nextPatch.faaliyetAdi;
    }
    Object.assign(act, nextPatch);
    if (oldDate && act.tarih !== oldDate) removeFromCardOrder(st, oldDate, actId);
    ST.save();
    return true;
  }

  function copyActivityToDate(actId, targetDate) {
    const st = ST.get();
    const act = st.tables.activities.find((a) => a.id === actId);
    if (!act) return null;
    const activeIds = new Set(ST.getActivePersonnel().map((p) => p.id));
    const asgs = st.tables.assignments.filter((a) => a.faaliyetId === actId && a.durum !== 'reddedildi' && activeIds.has(a.personelId));
    return createActivityWithAssignments({
      faaliyetAdi: act.faaliyetAdi, tarih: targetDate,
      bolge: act.bolge || '',
      gorevSekli: act.gorevSekli || '',
      items: asgs.map((a) => ({
        personelId: a.personelId, gorevTimId: a.gorevTimId,
        gorevVeyaIzin: a.gorevVeyaIzin, aciklama: a.aciklama, durum: a.durum || 'onaylandi',
      })),
    });
  }

  function deleteActivity(actId) {
    const st = ST.get();
    const act = st.tables.activities.find((a) => a.id === actId);
    st.tables.activities = st.tables.activities.filter((a) => a.id !== actId);
    st.tables.assignments = st.tables.assignments.filter((a) => a.faaliyetId !== actId);
    if (act && act.tarih) removeFromCardOrder(st, act.tarih, actId);
    ST.save();
  }

  function updateAssignment(asgId, patch) {
    const st = ST.get();
    const a = st.tables.assignments.find((x) => x.id === asgId);
    if (!a || !isPlainObject(patch)) return false;
    const nextPatch = { ...patch };
    if (Object.prototype.hasOwnProperty.call(nextPatch, 'faaliyetId') && nextPatch.faaliyetId !== a.faaliyetId) {
      const dup = st.tables.assignments.some((x) => x.id !== asgId && x.faaliyetId === nextPatch.faaliyetId && x.personelId === a.personelId);
      if (dup) return false;
    }
    if (Object.prototype.hasOwnProperty.call(nextPatch, 'gorevTimId')) {
      const sqMap = ST.getSquadMap();
      const validTid = nextPatch.gorevTimId != null && sqMap.has(nextPatch.gorevTimId) ? nextPatch.gorevTimId : null;
      nextPatch.gorevTimId = validTid;
      if (!Object.prototype.hasOwnProperty.call(nextPatch, 'gorevTimAdi')) {
        nextPatch.gorevTimAdi = validTid != null ? (sqMap.get(validTid)?.timAdi ?? null) : null;
      }
    }
    Object.assign(a, nextPatch);
    ST.save();
    return true;
  }

  function deleteAssignment(asgId, { removeEmptyActivity = false } = {}) {
    const st = ST.get();
    const target = st.tables.assignments.find((a) => a.id === asgId);
    st.tables.assignments = st.tables.assignments.filter((a) => a.id !== asgId);
    if (removeEmptyActivity && target) {
      const stillHas = st.tables.assignments.some((a) => a.faaliyetId === target.faaliyetId);
      if (!stillHas) {
        const act = st.tables.activities.find((a) => a.id === target.faaliyetId);
        st.tables.activities = st.tables.activities.filter((a) => a.id !== target.faaliyetId);
        if (act && act.tarih) removeFromCardOrder(st, act.tarih, act.id);
      }
    }
    ST.save();
  }

  function trimOrSplitReports(personelIds, fromIso, toIso) {
    if (!DOM.isValidIsoDate(fromIso) || !DOM.isValidIsoDate(toIso)) return;
    const [startIso, endIso] = fromIso <= toIso ? [fromIso, toIso] : [toIso, fromIso];
    const pidSet = new Set(personelIds || []);
    if (!pidSet.size) return;
    const st = ST.get();
    const nextReports = [];
    for (const r of (st.tables.reports || [])) {
      if (!r || !pidSet.has(r.personelId) || !DOM.isValidIsoDate(r.raporBaslangic) || !DOM.isValidIsoDate(r.raporBitis) || r.raporBitis < startIso || r.raporBaslangic > endIso) {
        nextReports.push(r);
        continue;
      }
      const hasLeft = r.raporBaslangic < startIso;
      const hasRight = r.raporBitis > endIso;
      if (hasLeft) {
        nextReports.push({ ...r, raporBitis: DOM.addDays(startIso, -1) });
      }
      if (hasRight) {
        nextReports.push({
          ...r,
          id: hasLeft ? ST.nextId('reports') : r.id,
          raporBaslangic: DOM.addDays(endIso, 1),
        });
      }
    }
    st.tables.reports = nextReports;
    ST.save();
  }

  function deleteReport(reportId) {
    const st = ST.get();
    st.tables.reports = (st.tables.reports || []).filter((r) => r.id !== reportId);
    ST.save();
  }

  function addBulkImportHistory(entry = {}) {
    const st = ST.get();
    if (!Array.isArray(st.tables.bulkImportHistory)) st.tables.bulkImportHistory = [];
    const rec = {
      id: ST.nextId('bulkImportHistory'),
      tarih: new Date().toISOString(),
      ...entry,
    };
    st.tables.bulkImportHistory.push(rec);
    ST.save();
    return rec;
  }

  function approveAllForActivity(actId) {
    const st = ST.get();
    st.tables.assignments.forEach((a) => { if (a.faaliyetId === actId && a.durum === 'beklemede') a.durum = 'onaylandi'; });
    ST.save();
  }

  function learnAlias(rawName, personelId) {
    const st = ST.get();
    const norm = DOM.normalizeTr(rawName);
    if (!norm) return;
    const ex = st.tables.aliases.find((x) => x.normalizeTakmaAd === norm);
    if (ex) { ex.personelId = personelId; ex.gorunenTakmaAd = rawName; }
    else st.tables.aliases.push({
      id: ST.nextId('aliases'), normalizeTakmaAd: norm, gorunenTakmaAd: rawName,
      personelId, kayitTarihi: new Date().toISOString(),
    });
    ST.save();
  }

  Object.assign(ST, {
    createActivityWithAssignments, updateActivity, copyActivityToDate, deleteActivity,
    findInheritedTitleMeta, setActivityTitleMeta, getTitleMetaHistory,
    updateAssignment, deleteAssignment, trimOrSplitReports, deleteReport,
    addBulkImportHistory, approveAllForActivity, learnAlias,
  });
})();
