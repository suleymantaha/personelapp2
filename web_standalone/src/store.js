// Nizam Standalone v2 — Persistent Local Store Core (Persistence, Batching, Personnel & Squad CRUD)
window.NizamStore = (() => {
  const STORAGE_KEY = 'nizam_standalone_state_v2';
  const LEGACY_KEY = 'nizam_standalone_state_v1';
  const CORRUPT_KEY = 'nizam_standalone_state_v2_corrupt';
  const I18N = window.NizamI18n;
  const DOM = window.NizamDomain;

  const TABLE_TO_SEQ = {
    users: 'kullanici_table',
    squads: 'tim_table',
    personnel: 'personel_table',
    activities: 'gunluk_faaliyet_table',
    assignments: 'faaliyet_personel_atama_table',
    reports: 'rapor_kayit_table',
    membershipHistory: 'tim_uyelik_gecmisi_table',
    aliases: 'personel_isim_takma_ad_table',
    bulkImportHistory: 'toplu_aktarim_gecmisi_table',
    taskTeamRepairAudit: 'task_team_repair_audit',
  };

  let state = null;
  let batchDepth = 0;
  let batchDirty = false;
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

  function parseStateRaw(raw) {
    if (!raw || typeof raw !== 'string') return null;
    try {
      const parsed = JSON.parse(raw);
      if (parsed && isPlainObject(parsed.tables) && Array.isArray(parsed.tables.personnel)) {
        if (!isPlainObject(parsed.preferences)) parsed.preferences = {};
        for (const k of ['users', 'squads', 'personnel', 'activities', 'assignments', 'reports', 'membershipHistory', 'aliases', 'bulkImportHistory']) {
          parsed.tables[k] = cleanObjectArray(parsed.tables[k]);
        }
        parsed.taskTeamRepairAudit = cleanObjectArray(parsed.taskTeamRepairAudit);
        if (!isPlainObject(parsed.sqliteSequences)) parsed.sqliteSequences = {};
        return parsed;
      }
    } catch (_) {}
    return null;
  }

  function getCorruptBackup() {
    try { return localStorage.getItem(CORRUPT_KEY); } catch (_) { return null; }
  }

  function clearCorruptBackup() {
    try { localStorage.removeItem(CORRUPT_KEY); } catch (_) {}
  }

  function load() {
    let rawV2 = null;
    try { rawV2 = localStorage.getItem(STORAGE_KEY); } catch (_) {}
    if (rawV2) {
      const parsedV2 = parseStateRaw(rawV2);
      if (parsedV2) {
        state = parsedV2;
        return state;
      }
      try { localStorage.setItem(CORRUPT_KEY, rawV2); } catch (_) {}
    }

    let rawV1 = null;
    try { rawV1 = localStorage.getItem(LEGACY_KEY); } catch (_) {}
    if (rawV1) {
      const parsedV1 = parseStateRaw(rawV1);
      if (parsedV1) {
        state = parsedV1;
        save();
        return state;
      }
    }

    state = createInitialState();
    save();
    return state;
  }

  function save() {
    if (batchDepth > 0) {
      batchDirty = true;
      return true;
    }
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch (err) {
      if (typeof api.onStorageError === 'function') {
        try { api.onStorageError(err); } catch (_) {}
      }
      return false;
    }
    listeners.forEach((fn) => fn(state));
    return true;
  }

  function withBatch(fn) {
    batchDepth += 1;
    let succeeded = false;
    try {
      fn();
      succeeded = true;
    } finally {
      batchDepth -= 1;
      if (!succeeded && batchDepth === 0) batchDirty = false;
    }
    if (succeeded && batchDepth === 0 && batchDirty) {
      batchDirty = false;
      return save();
    }
    return succeeded;
  }

  function subscribe(fn) { listeners.add(fn); return () => listeners.delete(fn); }
  function get() { return state || load(); }

  function nextId(tableKey) {
    const st = get();
    const list = st.tables[tableKey] || [];
    let max = 0;
    for (const r of list) {
      if (r && typeof r.id === 'number' && Number.isFinite(r.id) && r.id > max) max = r.id;
    }
    const seqKey = TABLE_TO_SEQ[tableKey];
    if (seqKey && isPlainObject(st.sqliteSequences) && typeof st.sqliteSequences[seqKey] === 'number' && Number.isFinite(st.sqliteSequences[seqKey])) {
      if (st.sqliteSequences[seqKey] > max) max = st.sqliteSequences[seqKey];
    }
    const next = max + 1;
    if (seqKey) {
      if (!isPlainObject(st.sqliteSequences)) st.sqliteSequences = {};
      st.sqliteSequences[seqKey] = next;
    }
    return next;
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
    if (!isPlainObject(newState) || !isPlainObject(newState.tables) || !Array.isArray(newState.tables.personnel)) {
      return false;
    }
    const prevState = state;
    try {
      const serialized = JSON.stringify(newState);
      localStorage.setItem(STORAGE_KEY, serialized);
    } catch (err) {
      state = prevState;
      if (typeof api.onStorageError === 'function') {
        try { api.onStorageError(err); } catch (_) {}
      }
      return false;
    }
    state = newState;
    listeners.forEach((fn) => fn(state));
    return true;
  }

  function addPersonnel({ adSoyad, rutbe, birlik, telefon, timId }) {
    const st = get();
    const id = nextId('personnel');
    const today = DOM.todayIso();
    const sq = timId ? st.tables.squads.find((s) => s.id === timId) : null;
    const p = {
      id, sortOrder: null, aktif: true, isDemo: false,
      adSoyad: adSoyad.trim(),
      rutbe: DOM.normalizeRank(rutbe),
      birlik: (birlik && birlik.trim()) || (sq ? DOM.getBolukName(sq.timAdi) : I18N.OFFICIAL.defaultUnitFallback),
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
    if (!p || !isPlainObject(patch)) return null;
    const oldTim = p.timId;
    const nextPatch = {};
    if (Object.prototype.hasOwnProperty.call(patch, 'adSoyad')) {
      const trimmed = String(patch.adSoyad ?? '').trim();
      if (trimmed) nextPatch.adSoyad = trimmed;
    }
    if (Object.prototype.hasOwnProperty.call(patch, 'rutbe')) {
      nextPatch.rutbe = DOM.normalizeRank(patch.rutbe);
    }
    if (Object.prototype.hasOwnProperty.call(patch, 'telefon')) {
      const t = String(patch.telefon ?? '').trim();
      nextPatch.telefon = t || null;
    }
    if (Object.prototype.hasOwnProperty.call(patch, 'timId')) {
      nextPatch.timId = patch.timId ?? null;
    }
    if (Object.prototype.hasOwnProperty.call(patch, 'aktif')) {
      nextPatch.aktif = Boolean(patch.aktif);
    }
    if (Object.prototype.hasOwnProperty.call(patch, 'sortOrder')) {
      if (patch.sortOrder == null || patch.sortOrder === '') nextPatch.sortOrder = null;
      else {
        const num = Number(patch.sortOrder);
        nextPatch.sortOrder = Number.isFinite(num) ? num : null;
      }
    }
    if (Object.prototype.hasOwnProperty.call(patch, 'kayitTarihi') && DOM.isValidIsoDate(patch.kayitTarihi)) {
      nextPatch.kayitTarihi = patch.kayitTarihi;
    }
    if (Object.prototype.hasOwnProperty.call(patch, 'birlik')) {
      const nextTimId = Object.prototype.hasOwnProperty.call(nextPatch, 'timId') ? nextPatch.timId : p.timId;
      const sq = nextTimId ? st.tables.squads.find((s) => s.id === nextTimId) : null;
      const b = String(patch.birlik ?? '').trim();
      nextPatch.birlik = b || (sq ? DOM.getBolukName(sq.timAdi) : I18N.OFFICIAL.defaultUnitFallback);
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
    const clean = String(timAdi || '').trim();
    if (!clean) return null;
    const st = get();
    const normNew = DOM.normalizeTr(clean);
    if (st.tables.squads.some((s) => DOM.normalizeTr(s.timAdi) === normNew)) return null;
    const sq = {
      id: nextId('squads'), sortOrder: st.tables.squads.length,
      timAdi: clean, timKomutaniId: null, olusturmaTarihi: new Date().toISOString(),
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

  const api = {
    onStorageError: null,
    load, get, save, withBatch, subscribe, replaceAll, nextId,
    getCorruptBackup, clearCorruptBackup,
    getActivePersonnel, getSquadMap, getPersonMap,
    addPersonnel, updatePersonnel, deactivatePersonnel, addSquad, saveDisplayOrder,
  };
  return api;
})();
