// Persistent state store with localStorage (works on file://) + seed & domain helpers.
window.NizamStore = (() => {
  const STORAGE_KEY = 'nizam_standalone_state_v1';
  const THEME_KEY = 'nizam_standalone_theme';
  let state = null;
  let storageOk = true;
  const listeners = new Set();

  function todayIso(offsetDays = 0) {
    const d = new Date();
    d.setDate(d.getDate() + offsetDays);
    const p = (n) => String(n).padStart(2, '0');
    return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`;
  }

  function createSeedState() {
    const nowIso = new Date().toISOString();
    return {
      databaseSchemaVersion: 7,
      tables: {
        users: [{ id: 1, kullaniciAdi: 'admin', sifre: '', rol: 'yönetici', timId: null }],
        squads: window.NizamI18n.defaultSquads.map((name, idx) => ({
          sortOrder: idx + 1,
          id: idx + 1,
          timAdi: name,
          timKomutaniId: null,
          olusturmaTarihi: nowIso,
        })),
        personnel: [],
        activities: [],
        assignments: [],
        reports: [],
        membershipHistory: [],
        aliases: [],
        bulkImportHistory: [],
      },
      taskTeamRepairAudit: [],
      sqliteSequences: {},
      preferences: {},
    };
  }

  function load() {
    try {
      const raw = window.localStorage.getItem(STORAGE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw);
        if (parsed && parsed.tables && Array.isArray(parsed.tables.personnel)) {
          state = parsed;
          return state;
        }
      }
    } catch (_) {
      storageOk = false;
    }
    state = createSeedState();
    save();
    return state;
  }

  function save() {
    try {
      window.localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
      storageOk = true;
    } catch (_) {
      storageOk = false;
    }
    listeners.forEach((fn) => fn(state));
  }

  function nextId(tableKey) {
    const rows = state.tables[tableKey] || [];
    const maxRow = rows.reduce((m, r) => (typeof r.id === 'number' && r.id > m ? r.id : m), 0);
    return maxRow + 1;
  }

  function rankWeight(rutbe) {
    const idx = window.NizamI18n.ranks.indexOf((rutbe || '').trim());
    return idx >= 0 ? (idx + 1) * 10 : 300;
  }

  function sortPersonnel(list) {
    return [...list].sort((a, b) => {
      const wa = rankWeight(a.rutbe);
      const wb = rankWeight(b.rutbe);
      if (wa !== wb) return wa - wb;
      return (a.adSoyad || '').localeCompare(b.adSoyad || '', 'tr');
    });
  }

  function dutyInfo(code) {
    const raw = (code || '').trim();
    const found = window.NizamI18n.dutyTypes.find((d) => d.code === raw);
    if (found) return found;
    const up = raw.toUpperCase().replace(/İ/g, 'I').replace(/Ş/g, 'S');
    const isLeave = up.includes('IZIN') || up.includes('ISTIRAHAT') || up.includes('RAPOR') || up.includes('SEVK');
    return { code: raw || 'GÖREVLİ', short: isLeave ? 'İ' : 'X', cls: isLeave ? 'mc-I' : 'mc-X', countsX: !isLeave };
  }

  function getSigners() {
    const prefs = (getState().preferences) || {};
    if (typeof prefs.roster_signers_v1 === 'string') {
      try {
        const arr = JSON.parse(prefs.roster_signers_v1);
        if (Array.isArray(arr) && arr.length === 2) {
          return [
            { title: 'TANZİM EDEN', name: arr[0].name || '', rank: arr[0].rank || '', role: arr[0].role || '' },
            { title: 'TASDİK EDEN', name: arr[1].name || '', rank: arr[1].rank || '', role: arr[1].role || '' },
          ];
        }
      } catch (_) {}
    }
    return window.NizamI18n.defaultSigners.map((s) => ({ ...s }));
  }

  function setSigners(signers) {
    const st = getState();
    st.preferences = st.preferences || {};
    st.preferences.roster_signers_v1 = JSON.stringify(
      signers.slice(0, 2).map((s) => ({ name: s.name || '', rank: s.rank || '', role: s.role || '' })),
    );
    save();
  }

  function getState() { return state || load(); }
  function isStorageOk() { return storageOk; }
  function subscribe(fn) { listeners.add(fn); return () => listeners.delete(fn); }

  function replaceState(newState) {
    state = newState;
    if (state.preferences && state.preferences.app_theme_mode) {
      setTheme(state.preferences.app_theme_mode === 'dark' ? 'dark' : 'light');
    }
    save();
  }

  function getTheme() {
    try { return window.localStorage.getItem(THEME_KEY) || 'light'; } catch (_) { return 'light'; }
  }

  function setTheme(mode) {
    const normalized = mode === 'dark' ? 'dark' : 'light';
    document.documentElement.setAttribute('data-theme', normalized);
    try { window.localStorage.setItem(THEME_KEY, normalized); } catch (_) {}
    if (state) {
      state.preferences = state.preferences || {};
      state.preferences.app_theme_mode = normalized;
      try { window.localStorage.setItem(STORAGE_KEY, JSON.stringify(state)); } catch (_) {}
    }
  }

  function addPersonnel(data) {
    const item = {
      sortOrder: null,
      aktif: true,
      isDemo: false,
      id: nextId('personnel'),
      adSoyad: data.adSoyad.trim(),
      rutbe: data.rutbe.trim(),
      birlik: (data.birlik || '').trim(),
      telefon: data.telefon ? data.telefon.trim() : null,
      timId: data.timId ? Number(data.timId) : null,
      kayitTarihi: todayIso(),
    };
    state.tables.personnel.push(item);
    save();
    return item;
  }

  function updatePersonnel(id, patch) {
    const idx = state.tables.personnel.findIndex((p) => p.id === id);
    if (idx < 0) return;
    state.tables.personnel[idx] = { ...state.tables.personnel[idx], ...patch };
    save();
  }

  function deletePersonnel(id) {
    state.tables.personnel = state.tables.personnel.filter((p) => p.id !== id);
    state.tables.assignments = state.tables.assignments.filter((a) => a.personelId !== id);
    save();
  }

  function addSquad(name) {
    const item = {
      sortOrder: state.tables.squads.length + 1,
      id: nextId('squads'),
      timAdi: name.trim(),
      timKomutaniId: null,
      olusturmaTarihi: new Date().toISOString(),
    };
    state.tables.squads.push(item);
    save();
    return item;
  }

  function saveActivity(activityData, assignmentList) {
    let actId = activityData.id;
    if (actId) {
      const idx = state.tables.activities.findIndex((a) => a.id === actId);
      if (idx >= 0) {
        state.tables.activities[idx] = { ...state.tables.activities[idx], faaliyetAdi: activityData.faaliyetAdi, tarih: activityData.tarih };
      }
      state.tables.assignments = state.tables.assignments.filter((a) => a.faaliyetId !== actId);
    } else {
      actId = nextId('activities');
      state.tables.activities.push({
        id: actId,
        faaliyetAdi: activityData.faaliyetAdi.trim(),
        tarih: activityData.tarih,
        olusturanKullanici: 'admin',
        olusturmaTarihi: new Date().toISOString(),
      });
    }
    const squadMap = new Map(state.tables.squads.map((s) => [s.id, s.timAdi]));
    const personMap = new Map(state.tables.personnel.map((p) => [p.id, p]));
    let nextAsgId = nextId('assignments');
    for (const row of assignmentList) {
      const p = personMap.get(row.personelId);
      const tId = p ? p.timId : null;
      state.tables.assignments.push({
        gorevTimId: tId,
        gorevTimAdi: tId != null ? (squadMap.get(tId) || null) : null,
        id: nextAsgId++,
        faaliyetId: actId,
        personelId: row.personelId,
        gorevVeyaIzin: row.gorevVeyaIzin || 'GÖREVLİ',
        durum: 'onaylandi',
        aciklama: row.aciklama ? row.aciklama.trim() : null,
      });
    }
    save();
    return actId;
  }

  function deleteActivity(id) {
    state.tables.activities = state.tables.activities.filter((a) => a.id !== id);
    state.tables.assignments = state.tables.assignments.filter((a) => a.faaliyetId !== id);
    save();
  }

  function setMatrixCell(personelId, isoDate, dutyCode) {
    const dayActs = state.tables.activities.filter((a) => a.tarih === isoDate);
    const dayActIds = new Set(dayActs.map((a) => a.id));
    state.tables.assignments = state.tables.assignments.filter(
      (a) => !(a.personelId === personelId && dayActIds.has(a.faaliyetId)),
    );
    if (!dutyCode) {
      save();
      return;
    }
    let target = dayActs.find((a) => a.faaliyetAdi === 'Matris Kaydı') || dayActs[0];
    if (!target) {
      target = {
        id: nextId('activities'),
        faaliyetAdi: 'Matris Kaydı',
        tarih: isoDate,
        olusturanKullanici: 'admin',
        olusturmaTarihi: new Date().toISOString(),
      };
      state.tables.activities.push(target);
    }
    const person = state.tables.personnel.find((p) => p.id === personelId);
    const squad = person && person.timId != null ? state.tables.squads.find((s) => s.id === person.timId) : null;
    state.tables.assignments.push({
      gorevTimId: squad ? squad.id : null,
      gorevTimAdi: squad ? squad.timAdi : null,
      id: nextId('assignments'),
      faaliyetId: target.id,
      personelId,
      gorevVeyaIzin: dutyCode,
      durum: 'onaylandi',
      aciklama: null,
    });
    save();
  }

  return {
    load, getState, save, replaceState, subscribe, isStorageOk, todayIso,
    rankWeight, sortPersonnel, dutyInfo, getTheme, setTheme,
    getSigners, setSigners,
    addPersonnel, updatePersonnel, deletePersonnel, addSquad,
    saveActivity, deleteActivity, setMatrixCell,
  };
})();
