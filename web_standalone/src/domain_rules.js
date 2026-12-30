// Nizam Standalone v2 — Core Domain Rules (Turkish Text, Ranks, Dates, Duty Classification)
window.NizamDomain = (() => {
  const I18N = window.NizamI18n;

  const RULES = Object.freeze({
    MAX_X_LIMIT: 20,
    NEAR_X_THRESHOLD: 18,
    CONSEC_WARN_DAYS: 4,
    TEAM_SCALE_MIN_MEMBERS: 3,
    TEAM_SCALE_MIN_ROSTER: 2,
    TEAM_SCALE_MIN_RATIO: 0.4,
    MAX_BATCH_DAYS: 31,
    MAX_TITLE_META_LEN: 120,
    MAX_UNIT_NAME_LEN: 200,
    MAX_HISTORY_STACK: 30,
  });

  function normalizeTr(s) {
    return String(s || '')
      .normalize('NFC')
      .replace(/İ/g, 'I').replace(/ı/g, 'i').replace(/Ş/g, 'S').replace(/ş/g, 's')
      .replace(/Ğ/g, 'G').replace(/ğ/g, 'g').replace(/Ü/g, 'U').replace(/ü/g, 'u')
      .replace(/Ö/g, 'O').replace(/ö/g, 'o').replace(/Ç/g, 'C').replace(/ç/g, 'c')
      .normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '')
      .toLowerCase().replace(/\s+/g, ' ').trim();
  }

  function upperTr(s) {
    return String(s || '')
      .normalize('NFC')
      .replace(/i\u0307?/g, 'İ').replace(/ı/g, 'I')
      .toUpperCase();
  }

  function normKey(s) {
    return normalizeTr(s).toUpperCase().replace(/[^A-Z0-9]/g, '');
  }

  function normalizeRank(raw) {
    const clean = String(raw || '').trim();
    if (!clean) return 'J.Er';
    const k = normKey(clean);
    for (const r of I18N.RANKS) {
      if (r === 'DİĞER / ÖZEL RÜTBE') continue;
      const rk = normKey(r);
      if (k === rk || k === rk.replace(/^J/, '') || ('J' + k) === rk) return r;
    }
    if (k.includes('ALB')) return 'J.Alb.';
    if (k.includes('YRB') || k.includes('YB') || k.includes('YARBAY')) return 'J.Yb.';
    if (k.includes('BNB') || k.includes('BINBASI')) return 'J.Bnb.';
    if (k.includes('YZB') || k.includes('YUZBASI')) return 'J.Yzb.';
    if (k.includes('UTGM') || k.includes('USTEGMEN')) return 'J.Ütğm.';
    if (k.includes('ASTGM') || k.includes('ASTEGMEN')) return 'J.Astğm.';
    if (k.includes('TGM') || k.includes('TEGMEN')) return 'J.Tğm.';
    if (k.includes('KDBCVS') || k.includes('KIDEMLIBASCAVUS') || k.includes('KDBASCAVUS')) return 'J.Asb.Kd.Bçvş.';
    if (k.includes('BCVS') || k.includes('BASCAVUS')) return 'J.Asb.Bçvş.';
    if (k.includes('KDUCVS') || k.includes('KIDEMLIUSTCAVUS') || k.includes('KDUSTCAVUS')) return 'J.Asb.Kd.Üçvş.';
    if (k.includes('UCVS') || k.includes('USTCAVUS')) return 'J.Asb.Üçvş.';
    if (k.includes('KDCVS') || k.includes('KIDEMLICAVUS') || k.includes('KDCAVUS')) return 'J.Asb.Kd.Çvş.';
    if (k.includes('ASB') || k.includes('ASTSB') || k.includes('ASTSUBAY')) return 'J.Asb.Çvş.';
    if (k.includes('UZMJ') || k.includes('UZMJANDARMA')) return 'Uzm.J.';
    if (k.includes('UZM')) return 'J.Uzm.Çvş.';
    if (k.includes('SOZER') || k.includes('SOZLESMELIER')) return 'J.Söz.Er';
    if (k === 'ER' || k === 'JER') return 'J.Er';
    return clean;
  }

  function getRankWeight(rank) {
    const nr = normalizeRank(rank);
    const idx = I18N.RANKS.indexOf(nr);
    if (idx >= 0 && nr !== 'DİĞER / ÖZEL RÜTBE') return (idx + 1) * 10;
    return 300;
  }

  function getRankBucket(rank) {
    const w = getRankWeight(rank);
    if (w <= 70) return 'officer';
    if (w <= 130) return 'nco';
    if (w === 140) return 'specialistGendarmerie';
    if (w === 150) return 'specialistSergeant';
    return 'enlisted';
  }

  function isValidIsoDate(s) {
    if (typeof s !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(s)) return false;
    const [y, m, d] = s.split('-').map(Number);
    if (m < 1 || m > 12 || d < 1 || d > 31) return false;
    const dt = new Date(Date.UTC(y, m - 1, d));
    return dt.getUTCFullYear() === y && (dt.getUTCMonth() + 1) === m && dt.getUTCDate() === d;
  }

  function isValidYm(s) {
    return typeof s === 'string' && /^\d{4}-(0[1-9]|1[0-2])$/.test(s);
  }

  function todayIso() {
    const d = new Date();
    const p = (n) => String(n).padStart(2, '0');
    return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`;
  }

  function safeIsoDate(s, fallback) {
    return isValidIsoDate(s) ? s : (fallback || todayIso());
  }

  function safeYm(s, fallback) {
    return isValidYm(s) ? s : (fallback || todayIso().slice(0, 7));
  }

  function shiftYm(ym, delta) {
    if (!isValidYm(ym)) return todayIso().slice(0, 7);
    const [y, m] = ym.split('-').map(Number);
    const dt = new Date(Date.UTC(y, m - 1 + delta, 1));
    return `${dt.getUTCFullYear()}-${String(dt.getUTCMonth() + 1).padStart(2, '0')}`;
  }

  function dowIndex(ym, day) {
    const [y, m] = String(ym || '').split('-').map(Number);
    return (new Date(Date.UTC(y, m - 1, day)).getUTCDay() + 6) % 7;
  }

  function fmtDateTr(iso) {
    const s = String(iso ?? '');
    if (isValidIsoDate(s.slice(0, 10))) {
      const [y, m, d] = s.slice(0, 10).split('-');
      return `${d}.${m}.${y}`;
    }
    return s;
  }

  function sanitizeFilename(name, fallback = 'dosya') {
    const cleaned = String(name ?? '')
      .replace(/[\\/:*?"<>|\s]+/g, '_')
      .replace(/^_+|_+$/g, '');
    return cleaned || fallback;
  }

  function excelSafeCell(v) {
    const s = String(v ?? '');
    return /^[=+\-@\t\r]/.test(s) ? `'${s}` : s;
  }

  function esc(s) {
    return String(s ?? '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function isOperationalDuty(duty) {
    const u = normKey(duty);
    if (!u) return false;
    return !(u.includes('IZIN') || u.includes('ISTIRAHAT') || u.includes('RAPOR') || u.includes('SEVK'));
  }

  const TWO_DAY_KEYS = new Set([
    'HAZIRKITA', 'GULUSKUR', 'NOBSB', 'NOBETCISUBAY', 'NOBETSUBAY', 'NOBETSUBAYI',
    'GARAJNOB', 'TTZANOB', 'MEBSNOB', 'KAZANCI',
  ]);
  function isTwoDayDuty(duty) {
    return TWO_DAY_KEYS.has(normKey(duty));
  }

  function addDays(iso, delta) {
    const base = isValidIsoDate(iso) ? iso : todayIso();
    const [y, m, d] = base.split('-').map(Number);
    const step = Number.isFinite(Number(delta)) ? Math.trunc(Number(delta)) : 0;
    const dt = new Date(Date.UTC(y, m - 1, d + step));
    return dt.toISOString().slice(0, 10);
  }

  function coveredDates(sourceIso, duty) {
    const base = safeIsoDate(sourceIso);
    return isTwoDayDuty(duty) ? [base, addDays(base, 1)] : [base];
  }

  function getDutyColor(duty, isDark) {
    const u = normalizeTr(duty);
    if (u.includes('heybet') && u.includes('komutan')) return isDark ? '#818CF8' : '#4F46E5';
    if (u.includes('heybet') && u.includes('aksam')) return isDark ? '#60A5FA' : '#1D4ED8';
    for (const d of I18N.DUTY_TYPES) {
      if (normalizeTr(d.key) === u || (u.includes(normalizeTr(d.key)) && d.key.length >= 4)) {
        return isDark ? d.dark : d.light;
      }
    }
    if (u === 'nobet') return isDark ? '#8B5CF6' : '#7C3AED';
    if (u === 'gorev') return isDark ? '#10B981' : '#059669';
    if (u.includes('dde')) return isDark ? '#14B8A6' : '#0D9488';
    if (u.includes('egitim')) return isDark ? '#A855F7' : '#9333EA';
    const pal = isDark ? I18N.TEAM_COLORS_DARK : I18N.TEAM_COLORS_LIGHT;
    let h = 0;
    for (let i = 0; i < u.length; i++) h = (h * 31 + u.charCodeAt(i)) >>> 0;
    return pal[h % pal.length];
  }

  function getDutyShort(duty) {
    const u = normalizeTr(duty);
    for (const d of I18N.DUTY_TYPES) {
      if (normalizeTr(d.key) === u) return d.short;
    }
    if (u.includes('heybet')) return 'HEY';
    if (u.includes('hazir')) return 'H.K';
    if (u.includes('guluskur')) return 'Gş';
    if (u.includes('meti')) return 'METİ';
    return upperTr(String(duty || '-').trim().slice(0, 4));
  }

  function getDutyGroupCode(duty) {
    const k = normKey(duty);
    if (k.includes('HAZIRKITA')) return 'HAZIR_KITA';
    if (k.includes('GULUSKUR')) return 'GULUSKUR';
    if (k.includes('HEYBETKOMUTAN') || k.includes('NOBSB') || k.includes('NOBETSUBAY') || k.includes('NOBETCISUBAY') ||
        k.includes('MEBS') || k.includes('GARAJ') || k.includes('TTZA') ||
        k.includes('KULE') || k.includes('KAZANCI') || k.includes('NOBETCI')) return 'NOBET_HEYETI';
    return 'DIGER';
  }

  function getDutyCategoryOrder(duty) {
    const g = getDutyGroupCode(duty);
    if (g === 'NOBET_HEYETI') return 10;
    if (g === 'DIGER') return 20;
    if (g === 'HAZIR_KITA') return 30;
    if (g === 'GULUSKUR') return 40;
    return 50;
  }

  function getNobetHeyetiDutyOrder(duty) {
    const k = normKey(duty);
    if (k.includes('HEYBETKOMUTAN')) return 10;
    if (k.includes('NOBSB') || k.includes('NOBETSUBAY') || k.includes('NOBETCISUBAY')) return 20;
    if (k.includes('MEBS')) return 30;
    if (k.includes('GARAJ')) return 40;
    if (k.includes('TTZA')) return 50;
    if (k.includes('KULE')) return 60;
    if (k.includes('KAZANCI')) return 70;
    if (k.includes('NOBETCI')) return 80;
    return 999;
  }

  function getContrastInk(hex) {
    const h = String(hex || '').trim().replace(/^#/, '');
    const full = h.length === 3 ? h.replace(/(.)/g, '$1$1') : h.slice(0, 6);
    if (!/^[0-9a-fA-F]{6}$/.test(full)) return '#F8FAFC';
    const lin = (c) => { const s = c / 255; return s <= 0.03928 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4); };
    const lum = 0.2126 * lin(parseInt(full.slice(0, 2), 16))
      + 0.7152 * lin(parseInt(full.slice(2, 4), 16))
      + 0.0722 * lin(parseInt(full.slice(4, 6), 16));
    return lum > 0.19 ? '#11161D' : '#F8FAFC';
  }

  return {
    RULES,
    normalizeTr, upperTr, normKey, normalizeRank, getRankWeight, getRankBucket,
    isValidIsoDate, isValidYm, safeIsoDate, safeYm, shiftYm, dowIndex,
    fmtDateTr, todayIso, sanitizeFilename, excelSafeCell, esc,
    isOperationalDuty, isTwoDayDuty, addDays, coveredDates,
    getDutyColor, getContrastInk, getDutyShort, getDutyGroupCode, getDutyCategoryOrder, getNobetHeyetiDutyOrder,
  };
})();
