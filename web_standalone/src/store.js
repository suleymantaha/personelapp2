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

  const isPlainObject = (item) => Boolean(item && typeof item === 'object' && !Array.isArray(item));
  const cleanObjectArray = (arr) => (Array.isArray(arr) ? arr.filter(isPlainObject) : []);

  function load() {
    try {
      const raw = localStorage.getItem(STORAGE_KEY) || localStorage.getItem(LEGACY_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (parsed && isPlainObject(parsed.tables) && Array.isArray(parsed.tables.personnel)) {
          state = parsed;
          if (!isPlainObject(state.preferences)) {
            state.preferences = {};
          }
          for (const k of ['users', 'squads', 'personnel', 'activities', 'assignments', 'reports', 'membershipHistory', 'aliases', 'bulkImportHistory']) {
            state.tables[k] = cleanObjectArray(state.tables[k]);
          }
          state.taskTeamRepairAudit = cleanObjectArray(state.taskTeamRepairAudit);
          if (!isPlainObject(state.sqliteSequences)) {
            state.sqliteSequences = {};
          }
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
    const nextPatch = { ...patch };
    if (Object.prototype.hasOwnProperty.call(nextPatch, 'birlik')) {
      const nextTimId = Object.prototype.hasOwnProperty.call(nextPatch, 'timId') ? nextPatch.timId : p.timId;
      const sq = nextTimId ? st.tables.squads.find((s) => s.id === nextTimId) : null;
      nextPatch.birlik = (nextPatch.birlik && nextPatch.birlik.trim()) || (sq ? DOM.getBolukName(sq.timAdi) : 'Asayiş Timi');
    }
    Object.assign(p, nextPatch);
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
    const raw = getJsonPref('roster_signers_v1', null);
    const saved = Array.isArray(raw) ? raw : [];
    return I18N.OFFICIAL.defaultSigners.map((def, i) => {
      const item = saved[i] && typeof saved[i] === 'object' ? saved[i] : null;
      return {
        title: def.title,
        name: (item && typeof item.name === 'string' && item.name) || def.name,
        rank: (item && typeof item.rank === 'string' && item.rank) || def.rank,
        role: (item && typeof item.role === 'string' && item.role) || def.role,
      };
    });
  }

  function saveSigners(list) {
    setJsonPref('roster_signers_v1', list.map(({ name, rank, role }) => ({ name, rank, role })));
  }

  function getTemgundrapDocs() {
    const docs = getJsonPref('temgundrap_documents_v1', []);
    if (!Array.isArray(docs)) return [];
    return docs
      .filter((d) => d && typeof d === 'object' && !Array.isArray(d))
      .map((d) => ({
        ...d,
        operations: Array.isArray(d.operations)
          ? d.operations.filter((op) => op && typeof op === 'object' && !Array.isArray(op))
          : [],
      }));
  }
  function saveTemgundrapDocs(docs) { setJsonPref('temgundrap_documents_v1', docs); }

  function getCardOrder(dateIso) {
    const raw = getPref(`activity_card_order_${dateIso}`, null);
    if (Array.isArray(raw)) return raw.map(Number).filter(Number.isFinite);
    if (typeof raw === 'string') {
      try {
        const arr = JSON.parse(raw);
        return Array.isArray(arr) ? arr.map(Number).filter(Number.isFinite) : [];
      } catch (_) {}
    }
    return [];
  }
  function setCardOrder(dateIso, ids) { setPref(`activity_card_order_${dateIso}`, ids.map(String)); }

  const SUITE_IDS = new Set((I18N.SUITE?.themes || []).map((t) => t.id));
  const isSuiteDark = (id) => id === 'obsidian' || id === 'tactical';

  function readStoredSuiteTheme() {
    try {
      if (typeof localStorage === 'undefined') return null;
      const raw = localStorage.getItem(I18N.SUITE.themeKey) || localStorage.getItem(I18N.SUITE.legacyThemeKey);
      if (raw && SUITE_IDS.has(raw)) return raw;
    } catch (_) {}
    return null;
  }

  function getSuiteTheme() {
    const stored = readStoredSuiteTheme();
    if (stored) return stored;
    const domAttr = typeof document !== 'undefined' ? document.documentElement?.getAttribute?.('data-theme') : null;
    if (domAttr && SUITE_IDS.has(domAttr)) return domAttr;
    return getPref('app_theme_mode', 'light') === 'dark' ? 'obsidian' : 'light';
  }

  function applyDomSuiteTheme(suiteId) {
    if (typeof document === 'undefined') return;
    document.documentElement?.setAttribute?.('data-theme', suiteId);
    if (typeof document.querySelectorAll === 'function') {
      document.querySelectorAll('[data-suite-sw]').forEach((btn) => {
        const active = btn.getAttribute('data-suite-sw') === suiteId;
        btn.classList.toggle('is-active', active);
        btn.setAttribute('aria-pressed', active ? 'true' : 'false');
      });
    }
  }

  function setSuiteTheme(suiteId, opts = {}) {
    const safe = SUITE_IDS.has(suiteId) ? suiteId : 'obsidian';
    const binary = isSuiteDark(safe) ? 'dark' : 'light';
    if (opts.persistSuite !== false) {
      try {
        if (typeof localStorage !== 'undefined') {
          localStorage.setItem(I18N.SUITE.themeKey, safe);
          localStorage.setItem(I18N.SUITE.legacyThemeKey, safe);
        }
      } catch (_) {}
    }
    if (opts.persistPref !== false && get().preferences?.app_theme_mode !== binary) {
      setPref('app_theme_mode', binary);
    } else if (get().preferences) {
      get().preferences.app_theme_mode = binary;
    }
    applyDomSuiteTheme(safe);
    return safe;
  }

  function syncFromSuiteStorage() {
    const stored = readStoredSuiteTheme();
    if (stored) {
      const curDom = typeof document !== 'undefined' ? document.documentElement?.getAttribute?.('data-theme') : null;
      const binary = isSuiteDark(stored) ? 'dark' : 'light';
      const changed = curDom !== stored || getPref('app_theme_mode', 'light') !== binary;
      setSuiteTheme(stored, { persistSuite: false });
      return changed;
    }
    setSuiteTheme(getSuiteTheme(), { persistSuite: true });
    return true;
  }

  function getTheme() { return isSuiteDark(getSuiteTheme()) ? 'dark' : 'light'; }
  function setTheme(mode) {
    if (SUITE_IDS.has(mode)) return setSuiteTheme(mode);
    const cur = getSuiteTheme();
    if (mode === 'dark') return setSuiteTheme(isSuiteDark(cur) ? cur : 'obsidian');
    return setSuiteTheme(!isSuiteDark(cur) ? cur : 'light');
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
    getSuiteTheme, setSuiteTheme, syncFromSuiteStorage,
  };
})();
