// Nizam Standalone v2 — Squad/Unit Naming, Display Ordering, Export Ordering & Conflict Engine
(() => {
  const I18N = window.NizamI18n;
  const DOM = window.NizamDomain;

  function getBolukName(timAdi) {
    const s = DOM.normalizeTr(timAdi);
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
    return timAdi || I18N.OFFICIAL.defaultUnitFallback;
  }

  function getSquadOrderWeight(name) {
    const n = DOM.normalizeTr(name);
    if (n === 'nobet heyeti') return 0;
    if (n === 'k.h' || n === 'kh') return 1;
    if (n === "1'inci bl.") return 2;
    if (n === "2'nci bl.") return 7;
    if (n === "3'üncü bl.") return 12;
    const idx = I18N.DEFAULT_SQUADS.findIndex((s) => DOM.normalizeTr(s) === n);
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
    const wa = DOM.getRankWeight(a.rutbe);
    const wb = DOM.getRankWeight(b.rutbe);
    if (wa !== wb) return wa - wb;
    const nc = String(a.adSoyad || '').localeCompare(String(b.adSoyad || ''), 'tr');
    return nc !== 0 ? nc : (a.id - b.id);
  }

  function getOfficialBirlikName(timOrBirlik, duty) {
    if (duty && DOM.getDutyGroupCode(duty) === 'NOBET_HEYETI') return 'Nöbet Heyeti';
    const raw = String(timOrBirlik || '').trim();
    if (!raw) return 'K.H';
    const s = DOM.normalizeTr(raw);
    if (s.includes('nobet heyeti')) return 'Nöbet Heyeti';
    for (const off of I18N.DEFAULT_SQUADS) {
      if (DOM.normalizeTr(off) === s) return off;
    }
    if ((s.includes('1') && s.includes('bl') && s.includes('k.h')) || s.includes('1.bl.k.h')) return "1'inci Bl. K.H";
    if ((s.includes('2') && s.includes('bl') && s.includes('k.h')) || s.includes('2.bl.k.h')) return "2'nci Bl. K.H";
    if ((s.includes('3') && s.includes('bl') && s.includes('k.h')) || s.includes('3.bl.k.h')) return "3'üncü Bl. K.H";
    if (s.includes('k.h') || s === 'kh' || s.includes('karargah')) return 'K.H';
    if (s.includes('meti')) return 'METİ Timi';
    const m = s.match(/(?:^|\D)(1[0-2]|[1-9])\s*(?:[-/]\s*b\b|\.\s*tim|\s+tim)/);
    if (m) return `${Number(m[1])}-B Timi`;
    return raw;
  }

  function getRosterBirlikName(duty, squadName, fallbackBirlik) {
    const g = DOM.getDutyGroupCode(duty);
    if (g === 'NOBET_HEYETI') return 'Nöbet Heyeti';
    const base = (squadName && squadName.trim()) ? squadName.trim() : (fallbackBirlik && fallbackBirlik.trim() ? fallbackBirlik.trim() : 'K.H');
    if (g === 'HAZIR_KITA' || g === 'GULUSKUR') return getBolukName(base);
    return getOfficialBirlikName(base, duty);
  }

  function getDigerCellText(duty, aciklama) {
    const g = DOM.getDutyGroupCode(duty);
    if (g === 'HAZIR_KITA') return 'HAZIR KITA';
    if (g === 'GULUSKUR') return 'GÜLÜŞKÜR';
    if (g === 'NOBET_HEYETI') return (aciklama && aciklama.trim()) ? aciklama.trim() : (duty || '');
    return '';
  }

  function orderAssignmentsForExport(items, squadMap, personMap) {
    return [...items].sort((a, b) => {
      const ca = DOM.getDutyCategoryOrder(a.gorevVeyaIzin);
      const cb = DOM.getDutyCategoryOrder(b.gorevVeyaIzin);
      if (ca !== cb) return ca - cb;
      if (ca === 10) {
        const na = DOM.getNobetHeyetiDutyOrder(a.gorevVeyaIzin);
        const nb = DOM.getNobetHeyetiDutyOrder(b.gorevVeyaIzin);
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
      const ra = DOM.getRankWeight(pA?.rutbe);
      const rb = DOM.getRankWeight(pB?.rutbe);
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
    const safeDate = DOM.safeIsoDate(dateIso);
    const targetDates = new Set(DOM.coveredDates(safeDate, duty));
    const actMap = new Map((state.tables.activities || []).map((a) => [a.id, a]));
    const conflicts = new Map();
    const pidSet = new Set(personnelIds);

    const appendConflict = (pid, text) => {
      const prev = conflicts.get(pid);
      if (!prev) conflicts.set(pid, text);
      else if (!prev.includes(text)) conflicts.set(pid, `${prev} + ${text}`);
    };

    for (const r of (state.tables.reports || [])) {
      if (!pidSet.has(r.personelId)) continue;
      if (!DOM.isValidIsoDate(r.raporBaslangic) || !DOM.isValidIsoDate(r.raporBitis)) continue;
      for (const d of targetDates) {
        if (d >= r.raporBaslangic && d <= r.raporBitis) {
          const tpl = (I18N.msg && I18N.msg.reportConflict) || 'Raporlu ({from} - {to})';
          appendConflict(r.personelId, tpl.replace('{from}', r.raporBaslangic).replace('{to}', r.raporBitis));
          break;
        }
      }
    }
    for (const asg of (state.tables.assignments || [])) {
      if (!pidSet.has(asg.personelId) || asg.durum === 'reddedildi') continue;
      if (excludeActivityId != null && asg.faaliyetId === excludeActivityId) continue;
      const act = actMap.get(asg.faaliyetId);
      if (!act || !DOM.isValidIsoDate(act.tarih)) continue;
      const cov = DOM.coveredDates(act.tarih, asg.gorevVeyaIzin);
      if (cov.some((d) => targetDates.has(d))) {
        appendConflict(asg.personelId, `${act.faaliyetAdi} (${asg.gorevVeyaIzin} · ${act.tarih})`);
      }
    }
    return conflicts;
  }

  Object.assign(DOM, {
    getBolukName, getSquadOrderWeight, orderDisplaySquads, comparePersonnelWithinTeam,
    getOfficialBirlikName, getRosterBirlikName, getDigerCellText, orderAssignmentsForExport, checkConflicts,
  });
})();
