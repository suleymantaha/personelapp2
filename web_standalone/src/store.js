// Nizam Standalone v2 — Persistent Local Store (100% .nizam v2 schema & preferences parity)
window.NizamStore = (() => {
  const STORAGE_KEY = 'nizam_standalone_state_v2';
  const LEGACY_KEY = 'nizam_standalone_state_v1';
  const I18N = window.NizamI18n;
  const DOM = window.NizamDomain;

  let state = null;
  const listeners = new Set();

  function createInitialState() {
    const now = new Date().toISOString();
    const squads = I18N.DEFAULT_SQUADS.map((timAdi, i) => ({
      id: i + 1, sortOrder: i, timAdi, timKomutaniId: null, olusturmaTarihi: now,
    }));
    return {
      databaseSchemaVersion: 7,
      tables: {
        users: [{ id: 1, kullaniciAdi: 'admin', sifre: '', rol: 'yönetici', timId: null }],
        squads,
        personnel: [],
        activities: [],
        assignments: [],
        reports: [],
        membershipHistory: [],
        aliases: [],
        bulkImportHistory: [],
      },
      taskTeamRepairAudit: [],
      sqliteSequences: { kullanici_table: 1, tim_table: squads.length },
      preferences: {
        app_theme_mode: 'light',
        roster_signers_v1: JSON.stringify(I18N.OFFICIAL.defaultSigners.map(({ name, rank, role }) => ({ name, rank, role }))),
      },
    };
  }

  function load() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY) || localStorage.getItem(LEGACY_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (parsed && parsed.tables && Array.isArray(parsed.tables.personnel)) {
          state = parsed;
          if (!state.preferences) state.preferences = {};
          if (!state.tables.reports) state.tables.reports = [];
          if (!state.tables.membershipHistory) state.tables.membershipHistory = [];
          if (!state.tables.aliases) state.tables.aliases = [];
          if (!state.tables.bulkImportHistory) state.tables.bulkImportHistory = [];
          return state;
        }
      }
    } catch (_) {}
    state = createInitialState();
    save();
    return state;
  }

  function save() {
    try { localStorage.setItem(STORAGE_KEY, JSON.stringify(state)); } catch (_) {}
    listeners.forEach((fn) => fn(state));
  }

  function subscribe(fn) { listeners.add(fn); return () => listeners.delete(fn); }
  function get() { return state || load(); }

  function nextId(tableKey) {
    const list = get().tables[tableKey] || [];
    let max = 0;
    for (const r of list) if (r && typeof r.id === 'number' && r.id > max) max = r.id;
    return max + 1;
  }

  function getActivePersonnel() {
    return get().tables.personnel.filter((p) => p.aktif !== false && !p.isDemo);
  }

  function getSquadMap() {
    return new Map(get().tables.squads.map((s) => [s.id, s]));
  }

  function getPersonMap() {
    return new Map(get().tables.personnel.map((p) => [p.id, p]));
  }

  function replaceAll(newState) {
    state = newState;
    save();
  }

  // Personnel CRUD
  function addPersonnel({ adSoyad, rutbe, birlik, telefon, timId }) {
    const st = get();
    const id = nextId('personnel');
    const today = DOM.todayIso();
    const sq = timId ? st.tables.squads.find((s) => s.id === timId) : null;
    const p = {
      id, sortOrder: null, aktif: true, isDemo: false,
      adSoyad: adSoyad.trim(),
      rutbe: DOM.normalizeRank(rutbe),
      birlik: (birlik && birlik.trim()) || (sq ? DOM.getBolukName(sq.timAdi) : 'Asayiş Timi'),
      telefon: telefon && telefon.trim() ? telefon.trim() : null,
      timId: timId ?? null,
      kayitTarihi: today,
    };
    st.tables.personnel.push(p);
    st.tables.membershipHistory.push({
      id: nextId('membershipHistory'), personelId: id, timId: p.timId,
      tarih: today, islem: p.timId == null ? 'çıkarıldı' : 'eklendi',
    });
    save();
    return p;
  }

  function updatePersonnel(id, patch) {
    const st = get();
    const p = st.tables.personnel.find((x) => x.id === id);
    if (!p) return null;
    const oldTim = p.timId;
    Object.assign(p, patch);
    if (oldTim !== p.timId) {
      p.sortOrder = null;
      st.tables.membershipHistory.push({
        id: nextId('membershipHistory'), personelId: id, timId: p.timId,
        tarih: DOM.todayIso(), islem: p.timId == null ? 'çıkarıldı' : 'eklendi',
      });
    }
    save();
    return p;
  }

  function deactivatePersonnel(id) {
    const st = get();
    const p = st.tables.personnel.find((x) => x.id === id);
    if (!p) return;
    p.aktif = false;
    if (p.timId != null) {
      st.tables.membershipHistory.push({
        id: nextId('membershipHistory'), personelId: id, timId: p.timId,
        tarih: DOM.todayIso(), islem: 'çıkarıldı',
      });
    }
    save();
  }

  function addSquad(timAdi) {
    const st = get();
    const sq = {
      id: nextId('squads'), sortOrder: st.tables.squads.length,
      timAdi: timAdi.trim(), timKomutaniId: null, olusturmaTarihi: new Date().toISOString(),
    };
    st.tables.squads.push(sq);
    save();
    return sq;
  }

  function saveDisplayOrder(squadIds, personnelOrderBySquad) {
    const st = get();
    squadIds.forEach((id, idx) => {
      const s = st.tables.squads.find((x) => x.id === id);
      if (s) s.sortOrder = idx;
    });
    for (const ids of Object.values(personnelOrderBySquad)) {
      ids.forEach((pid, idx) => {
        const p = st.tables.personnel.find((x) => x.id === pid);
        if (p) p.sortOrder = idx;
      });
    }
    save();
  }

  // Activities & Assignments
  function createActivityWithAssignments({ faaliyetAdi, tarih, items, mergeIntoId = null }) {
    const st = get();
    const sqMap = getSquadMap();
    const pMap = getPersonMap();
    let actId = mergeIntoId;
    if (actId == null) {
      actId = nextId('activities');
      st.tables.activities.push({
        id: actId, faaliyetAdi: faaliyetAdi.trim(), tarih,
        olusturanKullanici: 'admin', olusturmaTarihi: new Date().toISOString(),
      });
    }
    for (const it of items) {
      const existing = st.tables.assignments.find((a) => a.faaliyetId === actId && a.personelId === it.personelId);
      if (existing) {
        existing.gorevVeyaIzin = it.gorevVeyaIzin;
        existing.aciklama = it.aciklama ?? existing.aciklama;
        existing.durum = it.durum || 'onaylandi';
      } else {
        const p = pMap.get(it.personelId);
        const tid = it.gorevTimId !== undefined ? it.gorevTimId : (p?.timId ?? null);
        st.tables.assignments.push({
          id: nextId('assignments'), faaliyetId: actId, personelId: it.personelId,
          gorevTimId: tid, gorevTimAdi: tid ? (sqMap.get(tid)?.timAdi ?? null) : null,
          gorevVeyaIzin: it.gorevVeyaIzin || 'GÖREVLİ',
          durum: it.durum || 'onaylandi',
          aciklama: it.aciklama ?? null,
        });
      }
    }
    save();
    return actId;
  }

  function updateActivity(actId, patch) {
    const act = get().tables.activities.find((a) => a.id === actId);
    if (!act) return;
    Object.assign(act, patch);
    save();
  }

  function copyActivityToDate(actId, targetDate) {
    const st = get();
    const act = st.tables.activities.find((a) => a.id === actId);
    if (!act) return null;
    const asgs = st.tables.assignments.filter((a) => a.faaliyetId === actId && a.durum !== 'reddedildi');
    return createActivityWithAssignments({
      faaliyetAdi: act.faaliyetAdi, tarih: targetDate,
      items: asgs.map((a) => ({
        personelId: a.personelId, gorevTimId: a.gorevTimId,
        gorevVeyaIzin: a.gorevVeyaIzin, aciklama: a.aciklama, durum: 'onaylandi',
      })),
    });
  }

  function deleteActivity(actId) {
    const st = get();
    st.tables.activities = st.tables.activities.filter((a) => a.id !== actId);
    st.tables.assignments = st.tables.assignments.filter((a) => a.faaliyetId !== actId);
    save();
  }

  function updateAssignment(asgId, patch) {
    const a = get().tables.assignments.find((x) => x.id === asgId);
    if (!a) return;
    Object.assign(a, patch);
    save();
  }

  function deleteAssignment(asgId) {
    const st = get();
    st.tables.assignments = st.tables.assignments.filter((a) => a.id !== asgId);
    save();
  }

  function approveAllForActivity(actId) {
    const st = get();
    st.tables.assignments.forEach((a) => { if (a.faaliyetId === actId && a.durum === 'beklemede') a.durum = 'onaylandi'; });
    save();
  }

  function learnAlias(rawName, personelId) {
    const st = get();
    const norm = DOM.normalizeTr(rawName);
    if (!norm) return;
    const ex = st.tables.aliases.find((x) => x.normalizeTakmaAd === norm);
    if (ex) { ex.personelId = personelId; ex.gorunenTakmaAd = rawName; }
    else st.tables.aliases.push({
      id: nextId('aliases'), normalizeTakmaAd: norm, gorunenTakmaAd: rawName,
      personelId, kayitTarihi: new Date().toISOString(),
    });
    save();
  }

  // Preferences helpers
  function getPref(key, fallback = null) {
    const v = get().preferences?.[key];
    return v === undefined ? fallback : v;
  }
  function setPref(key, val) {
    get().preferences[key] = val;
    save();
  }
  function getJsonPref(key, fallback) {
    try {
      const raw = getPref(key);
      if (typeof raw === 'string') return JSON.parse(raw);
    } catch (_) {}
    return fallback;
  }
  function setJsonPref(key, obj) { setPref(key, JSON.stringify(obj)); }

  function getSigners() {
    const saved = getJsonPref('roster_signers_v1', null);
    return I18N.OFFICIAL.defaultSigners.map((def, i) => ({
      title: def.title,
      name: saved?.[i]?.name || def.name,
      rank: saved?.[i]?.rank || def.rank,
      role: saved?.[i]?.role || def.role,
    }));
  }

  function saveSigners(list) {
    setJsonPref('roster_signers_v1', list.map(({ name, rank, role }) => ({ name, rank, role })));
  }

  function getTemgundrapDocs() {
    const docs = getJsonPref('temgundrap_documents_v1', []);
    return Array.isArray(docs) ? docs : [];
  }
  function saveTemgundrapDocs(docs) { setJsonPref('temgundrap_documents_v1', docs); }

  function getCardOrder(dateIso) {
    const raw = getPref(`activity_card_order_${dateIso}`, null);
    if (Array.isArray(raw)) return raw.map(Number);
    if (typeof raw === 'string') { try { return JSON.parse(raw).map(Number); } catch (_) {} }
    return [];
  }
  function setCardOrder(dateIso, ids) { setPref(`activity_card_order_${dateIso}`, ids.map(String)); }

  function getTheme() { return getPref('app_theme_mode', 'light') === 'dark' ? 'dark' : 'light'; }
  function setTheme(mode) {
    setPref('app_theme_mode', mode);
    document.documentElement.setAttribute('data-theme', mode === 'dark' ? 'dark' : 'light');
  }

  return {
    load, get, save, subscribe, replaceAll, nextId,
    getActivePersonnel, getSquadMap, getPersonMap,
    addPersonnel, updatePersonnel, deactivatePersonnel, addSquad, saveDisplayOrder,
    createActivityWithAssignments, updateActivity, copyActivityToDate, deleteActivity,
    updateAssignment, deleteAssignment, approveAllForActivity, learnAlias,
    getPref, setPref, getJsonPref, setJsonPref,
    getSigners, saveSigners, getTemgundrapDocs, saveTemgundrapDocs,
    getCardOrder, setCardOrder, getTheme, setTheme,
  };
})();
