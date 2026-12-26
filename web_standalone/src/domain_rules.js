// Nizam Standalone v2 — 1:1 Flutter Domain Rules (Ranks, Squads, Coverage, Conflicts, Export Order)
window.NizamDomain = (() => {
  const I18N = window.NizamI18n;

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
    if (k.includes('YRB') || k.includes('YB')) return 'J.Yb.';
    if (k.includes('BNB')) return 'J.Bnb.';
    if (k.includes('YZB') || k.includes('YUZBASI')) return 'J.Yzb.';
    if (k.includes('UTGM')) return 'J.Ütğm.';
    if (k.includes('ASTGM')) return 'J.Astğm.';
    if (k.includes('TGM') || k.includes('TEGMEN')) return 'J.Tğm.';
    if (k.includes('KDBCVS')) return 'J.Asb.Kd.Bçvş.';
    if (k.includes('BCVS')) return 'J.Asb.Bçvş.';
    if (k.includes('KDUCVS')) return 'J.Asb.Kd.Üçvş.';
    if (k.includes('UCVS')) return 'J.Asb.Üçvş.';
    if (k.includes('KDCVS')) return 'J.Asb.Kd.Çvş.';
    if (k.includes('ASB') || k.includes('ASTSB')) return 'J.Asb.Çvş.';
    if (k.includes('UZMJ') || k.includes('UZMJANDARMA')) return 'Uzm.J.';
    if (k.includes('UZM')) return 'J.Uzm.Çvş.';
    if (k.includes('SOZER')) return 'J.Söz.Er';
    if (k === 'ER' || k === 'JER') return 'J.Er';
    return clean;
  }

  function getRankWeight(rank) {
    const nr = normalizeRank(rank);
    const idx = I18N.RANKS.indexOf(nr);
    if (idx >= 0 && nr !== 'DİĞER / ÖZEL RÜTBE') return (idx + 1) * 10;
    return 300;
  }

  function isOperationalDuty(duty) {
    const u = normKey(duty);
    if (!u) return false;
    return !(u.includes('IZIN') || u.includes('ISTIRAHAT') || u.includes('RAPOR') || u.includes('SEVK'));
  }

  const TWO_DAY_KEYS = new Set(['HAZIRKITA', 'GULUSKUR', 'NOBSB', 'GARAJNOB', 'TTZANOB', 'MEBSNOB', 'KAZANCI']);
  function isTwoDayDuty(duty) {
    return TWO_DAY_KEYS.has(normKey(duty));
  }

  function addDays(iso, delta) {
    const [y, m, d] = iso.split('-').map(Number);
    const dt = new Date(Date.UTC(y, m - 1, d + delta));
    return dt.toISOString().slice(0, 10);
  }

  function coveredDates(sourceIso, duty) {
    return isTwoDayDuty(duty) ? [sourceIso, addDays(sourceIso, 1)] : [sourceIso];
  }

  function getDutyColor(duty, isDark) {
    const u = normalizeTr(duty);
    if (u.includes('heybet') && u.includes('komutan')) return isDark ? '#6366F1' : '#4F46E5';
    if (u.includes('heybet') && u.includes('aksam')) return isDark ? '#60A5FA' : '#1D4ED8';
    for (const d of I18N.DUTY_TYPES) {
      if (normalizeTr(d.key) === u || (u.includes(normalizeTr(d.key)) && d.key.length >= 4)) {
        return isDark ? d.dark : d.light;
      }
    }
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
    return String(duty || '-').trim().slice(0, 4).toUpperCase();
  }

  function getDutyGroupCode(duty) {
    const k = normKey(duty);
    if (k.includes('HAZIRKITA')) return 'HAZIR_KITA';
    if (k.includes('GULUSKUR')) return 'GULUSKUR';
    if (k.includes('HEYBETKOMUTAN') || k.includes('NOBSB') || k.includes('NOBETSUBAY') ||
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
    if (k.includes('NOBSB') || k.includes('NOBETSUBAY')) return 20;
    if (k.includes('MEBS')) return 30;
    if (k.includes('GARAJ')) return 40;
    if (k.includes('TTZA')) return 50;
    if (k.includes('KULE')) return 60;
    return 999;
  }

  function getBolukName(timAdi) {
    const s = normalizeTr(timAdi);
    if (s.includes('meti')) return 'METİ Timi';
    const m = s.match(/\b(\d{1,2})\s*[-/ ]?\s*b\b/) || s.match(/\b(\d{1,2})\s*\.?\s*tim/);
    if (m) {
      const n = Number(m[1]);
      if (n >= 1 && n <= 4) return "1'inci Bl.";
      if (n >= 5 && n <= 8) return "2'nci Bl.";
      if (n >= 9 && n <= 12) return "3'üncü Bl.";
    }
    if (s.includes('1') && s.includes('bl')) return "1'inci Bl.";
    if (s.includes('2') && s.includes('bl')) return "2'nci Bl.";
    if (s.includes('3') && s.includes('bl')) return "3'üncü Bl.";
    if (s.includes('k.h') || s === 'kh') return 'K.H';
    return timAdi || 'Asayiş Timi';
  }

  function getSquadOrderWeight(name) {
    const n = normalizeTr(name);
    if (n === 'nobet heyeti') return 0;
    if (n === 'k.h' || n === 'kh') return 1;
    if (n === "1'inci bl.") return 2;
    if (n === "2'nci bl.") return 7;
    if (n === "3'üncü bl.") return 12;
    const idx = I18N.DEFAULT_SQUADS.findIndex((s) => normalizeTr(s) === n);
    return idx >= 0 ? idx + 1 : 100;
  }

  function orderDisplaySquads(squads) {
    return [...squads].sort((a, b) => {
      const sa = a.sortOrder ?? 999999;
      const sb = b.sortOrder ?? 999999;
      if (sa !== sb) return sa - sb;
      const wa = getSquadOrderWeight(a.timAdi);
      const wb = getSquadOrderWeight(b.timAdi);
      if (wa !== wb) return wa - wb;
      return String(a.timAdi || '').localeCompare(String(b.timAdi || ''), 'tr');
    });
  }

  function comparePersonnelWithinTeam(a, b) {
    const sa = a.sortOrder ?? 999999;
    const sb = b.sortOrder ?? 999999;
    if (sa !== sb) return sa - sb;
    const wa = getRankWeight(a.rutbe);
    const wb = getRankWeight(b.rutbe);
    if (wa !== wb) return wa - wb;
    const nc = String(a.adSoyad || '').localeCompare(String(b.adSoyad || ''), 'tr');
    return nc !== 0 ? nc : (a.id - b.id);
  }

  function getOfficialBirlikName(timOrBirlik, duty) {
    if (duty && getDutyGroupCode(duty) === 'NOBET_HEYETI') return 'Nöbet Heyeti';
    const raw = String(timOrBirlik || '').trim();
    if (!raw) return 'K.H';
    const s = normalizeTr(raw);
    if (s.includes('nobet heyeti')) return 'Nöbet Heyeti';
    for (const off of I18N.DEFAULT_SQUADS) {
      if (normalizeTr(off) === s) return off;
    }
    if ((s.includes('1') && s.includes('bl') && s.includes('k.h')) || s.includes('1.bl.k.h')) return "1'inci Bl. K.H";
    if ((s.includes('2') && s.includes('bl') && s.includes('k.h')) || s.includes('2.bl.k.h')) return "2'nci Bl. K.H";
    if ((s.includes('3') && s.includes('bl') && s.includes('k.h')) || s.includes('3.bl.k.h')) return "3'üncü Bl. K.H";
    if (s.includes('k.h') || s === 'kh' || s.includes('karargah')) return 'K.H';
    if (s.includes('meti')) return 'METİ Timi';
    const m = s.match(/(?:^|\D)(1[0-2]|[1-9])\s*(?:[-/]|(?:\.?\s*tim))/);
    if (m) return `${Number(m[1])}-B Timi`;
    return raw;
  }

  function getRosterBirlikName(duty, squadName, fallbackBirlik) {
    const g = getDutyGroupCode(duty);
    if (g === 'NOBET_HEYETI') return 'Nöbet Heyeti';
    const base = (squadName && squadName.trim()) ? squadName.trim() : (fallbackBirlik && fallbackBirlik.trim() ? fallbackBirlik.trim() : 'K.H');
    if (g === 'HAZIR_KITA' || g === 'GULUSKUR') return getBolukName(base);
    return getOfficialBirlikName(base, duty);
  }

  function getDigerCellText(duty, aciklama) {
    const g = getDutyGroupCode(duty);
    if (g === 'HAZIR_KITA') return 'HAZIR KITA';
    if (g === 'GULUSKUR') return 'GÜLÜŞKÜR';
    if (g === 'NOBET_HEYETI') return (aciklama && aciklama.trim()) ? aciklama.trim() : (duty || '');
    return '';
  }

  function orderAssignmentsForExport(items, squadMap, personMap) {
    return [...items].sort((a, b) => {
      const ca = getDutyCategoryOrder(a.gorevVeyaIzin);
      const cb = getDutyCategoryOrder(b.gorevVeyaIzin);
      if (ca !== cb) return ca - cb;
      if (ca === 10) {
        const na = getNobetHeyetiDutyOrder(a.gorevVeyaIzin);
        const nb = getNobetHeyetiDutyOrder(b.gorevVeyaIzin);
        if (na !== nb) return na - nb;
      } else {
        const sqA = a.gorevTimAdi || (squadMap.get(a.gorevTimId)?.timAdi) || (squadMap.get(personMap.get(a.personelId)?.timId)?.timAdi) || '';
        const sqB = b.gorevTimAdi || (squadMap.get(b.gorevTimId)?.timAdi) || (squadMap.get(personMap.get(b.personelId)?.timId)?.timAdi) || '';
        const bA = getRosterBirlikName(a.gorevVeyaIzin, sqA, personMap.get(a.personelId)?.birlik);
        const bB = getRosterBirlikName(b.gorevVeyaIzin, sqB, personMap.get(b.personelId)?.birlik);
        const wa = getSquadOrderWeight(bA);
        const wb = getSquadOrderWeight(bB);
        if (wa !== wb) return wa - wb;
        const bc = bA.localeCompare(bB, 'tr');
        if (bc !== 0) return bc;
      }
      const pA = personMap.get(a.personelId);
      const pB = personMap.get(b.personelId);
      const ra = getRankWeight(pA?.rutbe);
      const rb = getRankWeight(pB?.rutbe);
      if (ra !== rb) return ra - rb;
      const tA = squadMap.get(a.gorevTimId ?? pA?.timId)?.sortOrder ?? 999999;
      const tB = squadMap.get(b.gorevTimId ?? pB?.timId)?.sortOrder ?? 999999;
      if (tA !== tB) return tA - tB;
      const psA = (pA && pA.timId === a.gorevTimId) ? (pA.sortOrder ?? 999999) : 999999;
      const psB = (pB && pB.timId === b.gorevTimId) ? (pB.sortOrder ?? 999999) : 999999;
      if (psA !== psB) return psA - psB;
      const nc = String(pA?.adSoyad || '').localeCompare(String(pB?.adSoyad || ''), 'tr');
      return nc !== 0 ? nc : ((a.id || 0) - (b.id || 0));
    });
  }

  function checkConflicts(state, dateIso, personnelIds, duty, excludeActivityId = null) {
    const targetDates = new Set(coveredDates(dateIso, duty));
    const actMap = new Map(state.tables.activities.map((a) => [a.id, a]));
    const conflicts = new Map();
    const pidSet = new Set(personnelIds);

    for (const r of (state.tables.reports || [])) {
      if (!pidSet.has(r.personelId)) continue;
      for (const d of targetDates) {
        if (d >= r.raporBaslangic && d <= r.raporBitis) {
          conflicts.set(r.personelId, `Raporlu (${r.raporBaslangic} - ${r.raporBitis})`);
        }
      }
    }
    for (const asg of state.tables.assignments) {
      if (!pidSet.has(asg.personelId) || asg.durum === 'reddedildi') continue;
      if (excludeActivityId != null && asg.faaliyetId === excludeActivityId) continue;
      const act = actMap.get(asg.faaliyetId);
      if (!act) continue;
      const cov = coveredDates(act.tarih, asg.gorevVeyaIzin);
      if (cov.some((d) => targetDates.has(d))) {
        conflicts.set(asg.personelId, `${act.faaliyetAdi} (${asg.gorevVeyaIzin} · ${act.tarih})`);
      }
    }
    return conflicts;
  }

  function fmtDateTr(iso) {
    if (!iso || iso.length < 10) return iso || '';
    const [y, m, d] = iso.slice(0, 10).split('-');
    return `${d}.${m}.${y}`;
  }

  function todayIso() {
    const d = new Date();
    const p = (n) => String(n).padStart(2, '0');
    return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`;
  }

  function esc(s) {
    return String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  }

  return {
    normalizeTr, upperTr, normKey, normalizeRank, getRankWeight,
    isOperationalDuty, isTwoDayDuty, addDays, coveredDates,
    getDutyColor, getDutyShort, getDutyGroupCode, getDutyCategoryOrder,
    getNobetHeyetiDutyOrder, getBolukName, getSquadOrderWeight,
    orderDisplaySquads, comparePersonnelWithinTeam, getRosterBirlikName,
    getDigerCellText, orderAssignmentsForExport, checkConflicts,
    fmtDateTr, todayIso, esc,
  };
})();
