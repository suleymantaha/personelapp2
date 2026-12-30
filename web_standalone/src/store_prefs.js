// Nizam Standalone v2 — Store Preferences, Official Unit/Signers, TEMGUNDRAP Docs & Suite Theme Sync
(() => {
  const ST = window.NizamStore;
  const I18N = window.NizamI18n;
  const DOM = window.NizamDomain;

  const UNIT_NAME_PREF = 'official_unit_name_v1';
  const SUB_UNIT_NAME_PREF = 'official_sub_unit_name_v1';

  function getPref(key, fallback = null) {
    const v = ST.get().preferences?.[key];
    return v === undefined ? fallback : v;
  }

  function setPref(key, val) {
    ST.get().preferences[key] = val;
    ST.save();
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

  function readTextPref(key, fallback) {
    const v = getPref(key, '');
    return (typeof v === 'string' && v.trim()) ? v.trim() : fallback;
  }

  function writeTextPref(key, name) {
    const v = String(name ?? '').trim().slice(0, DOM.RULES.MAX_UNIT_NAME_LEN);
    if (v) setPref(key, v); else { delete ST.get().preferences[key]; ST.save(); }
  }

  function getUnitName() { return readTextPref(UNIT_NAME_PREF, I18N.OFFICIAL.unitName); }
  function setUnitName(n) { writeTextPref(UNIT_NAME_PREF, n); }
  function getSubUnitName() { return readTextPref(SUB_UNIT_NAME_PREF, I18N.OFFICIAL.defaultMemberUnit); }
  function setSubUnitName(n) { writeTextPref(SUB_UNIT_NAME_PREF, n); }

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

  const SUITE_THEMES = I18N.SUITE?.themes || [];
  const SUITE_IDS = new Set(SUITE_THEMES.map((t) => t.id));
  const DARK_THEME_IDS = new Set(SUITE_THEMES.filter((t) => t.mode === 'dark').map((t) => t.id));
  const isSuiteDark = (id) => DARK_THEME_IDS.has(id);

  function readStoredSuiteTheme() {
    try {
      if (typeof localStorage === 'undefined') return null;
      const raw = localStorage.getItem(I18N.SUITE.themeKey)
        || (I18N.SUITE.portalLegacyThemeKey && localStorage.getItem(I18N.SUITE.portalLegacyThemeKey))
        || localStorage.getItem(I18N.SUITE.legacyThemeKey);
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
    const tc = I18N.SUITE?.themeColors?.[suiteId];
    if (tc && typeof document.querySelector === 'function') {
      const mc = document.querySelector('meta[name="theme-color"]');
      if (mc) mc.setAttribute('content', tc);
    }
    if (typeof document.querySelectorAll === 'function') {
      document.querySelectorAll('[data-suite-sw]').forEach((btn) => {
        const active = btn.getAttribute('data-suite-sw') === suiteId;
        btn.classList.toggle('is-active', active);
        btn.setAttribute('aria-pressed', active ? 'true' : 'false');
      });
      document.querySelectorAll('[data-st-suite]').forEach((btn) => {
        const active = btn.getAttribute('data-st-suite') === suiteId;
        btn.classList.toggle('is-active', active);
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
    if (opts.persistPref !== false && ST.get().preferences?.app_theme_mode !== binary) {
      setPref('app_theme_mode', binary);
    } else if (ST.get().preferences) {
      ST.get().preferences.app_theme_mode = binary;
    }
    applyDomSuiteTheme(safe);
    return safe;
  }

  function syncFromSuiteStorage() {
    const stored = readStoredSuiteTheme();
    const curDom = typeof document !== 'undefined' ? document.documentElement?.getAttribute?.('data-theme') : null;
    const prevBinary = getPref('app_theme_mode', 'light');
    if (stored) {
      const binary = isSuiteDark(stored) ? 'dark' : 'light';
      const changed = curDom !== stored || prevBinary !== binary;
      setSuiteTheme(stored, { persistSuite: false });
      return changed;
    }
    const target = getSuiteTheme();
    const binary = isSuiteDark(target) ? 'dark' : 'light';
    const changed = curDom !== target || prevBinary !== binary;
    setSuiteTheme(target, { persistSuite: true });
    return changed;
  }

  function getTheme() { return isSuiteDark(getSuiteTheme()) ? 'dark' : 'light'; }
  function setTheme(mode) {
    if (SUITE_IDS.has(mode)) return setSuiteTheme(mode);
    const cur = getSuiteTheme();
    if (mode === 'dark') return setSuiteTheme(isSuiteDark(cur) ? cur : 'obsidian');
    return setSuiteTheme(!isSuiteDark(cur) ? cur : 'light');
  }

  Object.assign(ST, {
    getPref, setPref, getJsonPref, setJsonPref,
    getSigners, saveSigners, getUnitName, setUnitName, getSubUnitName, setSubUnitName,
    getTemgundrapDocs, saveTemgundrapDocs, getCardOrder, setCardOrder,
    getTheme, setTheme, getSuiteTheme, setSuiteTheme, syncFromSuiteStorage,
  });
})();
