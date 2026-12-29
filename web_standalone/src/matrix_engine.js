// Nizam Standalone v2 — Monthly Matrix (2-day + Reports), 20-X Rule, PeriodDutyLedger & Command Cockpit
window.NizamMatrix = (() => {
  const DOM = window.NizamDomain;
  const R = DOM.RULES;

  function daysInMonth(ym) {
    if (!DOM.isValidYm(ym)) return 30;
    const [y, m] = ym.split('-').map(Number);
    return new Date(Date.UTC(y, m, 0)).getUTCDate();
  }

  function parseUtcMs(iso) {
    const [y, m, d] = String(iso || '').slice(0, 10).split('-').map(Number);
    return Date.UTC(y, m - 1, d);
  }

  function dowIndex(ym, day) {
    const [y, m] = String(ym || '').split('-').map(Number);
    return (new Date(Date.UTC(y, m - 1, day)).getUTCDay() + 6) % 7;
  }

  function shiftYm(ym, delta) {
    if (!DOM.isValidYm(ym)) return DOM.todayIso().slice(0, 7);
    const [y, m] = ym.split('-').map(Number);
    const dt = new Date(Date.UTC(y, m - 1 + delta, 1));
    return `${dt.getUTCFullYear()}-${String(dt.getUTCMonth() + 1).padStart(2, '0')}`;
  }

  function codeForDuty(duty, isPending) {
    if (isPending) return 'B';
    const k = DOM.normKey(duty);
    if (k.includes('IZIN')) return 'İZ';
    if (k.includes('ISTIRAHAT')) return 'İST';
    if (k.includes('RAPOR')) return 'RAP';
    if (k.includes('SEVK')) return 'SVK';
    return k ? 'X' : '-';
  }

  function buildMonthlyMatrix(state, ym) {
    const validYm = DOM.safeYm(ym, DOM.todayIso().slice(0, 7));
    const totalDays = daysInMonth(validYm);
    const startIso = `${validYm}-01`;
    const endIso = `${validYm}-${String(totalDays).padStart(2, '0')}`;
    const prevLastIso = DOM.addDays(startIso, -1);

    const actMap = new Map(state.tables.activities.map((a) => [a.id, a]));
    const activeP = state.tables.personnel.filter((p) => p.aktif !== false && !p.isDemo);
    const cellEntries = new Map(); // pid -> Map(day -> entries[])

    const pushEntry = (pid, day, entry) => {
      if (day < 1 || day > totalDays) return;
      if (!cellEntries.has(pid)) cellEntries.set(pid, new Map());
      const m = cellEntries.get(pid);
      if (!m.has(day)) m.set(day, []);
      m.get(day).push(entry);
    };

    for (const asg of state.tables.assignments) {
      if (asg.durum === 'reddedildi') continue;
      const act = actMap.get(asg.faaliyetId);
      if (!act || !DOM.isValidIsoDate(act.tarih) || act.tarih < prevLastIso || act.tarih > endIso) continue;
      const cov = DOM.coveredDates(act.tarih, asg.gorevVeyaIzin);
      cov.forEach((dIso, idx) => {
        if (dIso < startIso || dIso > endIso) return;
        const day = Number(dIso.slice(8, 10));
        pushEntry(asg.personelId, day, {
          assignmentId: asg.id, activityId: act.id, activityName: act.faaliyetAdi,
          duty: asg.gorevVeyaIzin, sourceDate: act.tarih, isContinuation: idx > 0,
          isPending: asg.durum === 'beklemede', note: asg.aciklama || '',
          gorevTimId: asg.gorevTimId,
        });
      });
    }

    const maxRepGuard = Math.min(totalDays, 40);
    for (const rep of (state.tables.reports || [])) {
      if (!rep || !DOM.isValidIsoDate(rep.raporBaslangic) || !DOM.isValidIsoDate(rep.raporBitis)) continue;
      if (rep.raporBaslangic > rep.raporBitis) continue;
      if (rep.raporBitis < startIso || rep.raporBaslangic > endIso) continue;
      const from = rep.raporBaslangic < startIso ? startIso : rep.raporBaslangic;
      const to = rep.raporBitis > endIso ? endIso : rep.raporBitis;
      const repDuty = rep.raporTuru || 'RAPORLU';
      for (let d = from, guard = 0; d <= to && guard < maxRepGuard; d = DOM.addDays(d, 1), guard++) {
        if (!DOM.isValidIsoDate(d)) break;
        pushEntry(rep.personelId, Number(d.slice(8, 10)), {
          assignmentId: null, reportId: rep.id, activityId: -rep.id, activityName: repDuty,
          duty: repDuty, sourceDate: d, isContinuation: false, isPending: false,
          note: rep.aciklama || '', isReport: true,
        });
      }
    }

    const cells = new Map(); // pid -> Map(day -> cell)
    const xTotals = new Map();
    for (const p of activeP) {
      const pMap = new Map();
      let xSum = 0;
      const rawMap = cellEntries.get(p.id) || new Map();
      for (const [day, list] of rawMap.entries()) {
        list.sort((a, b) => {
          const pa = a.isPending ? 1 : 0; const pb = b.isPending ? 1 : 0;
          if (pa !== pb) return pa - pb;
          const oa = DOM.isOperationalDuty(a.duty) ? 0 : 1;
          const ob = DOM.isOperationalDuty(b.duty) ? 0 : 1;
          if (oa !== ob) return oa - ob;
          return (a.activityId || 0) - (b.activityId || 0);
        });
        const primary = list.find((e) => !e.isPending) || list[0];
        const displayCode = codeForDuty(primary.duty, primary.isPending);
        if (displayCode === 'X') xSum++;
        pMap.set(day, {
          day, displayCode, primaryDuty: primary.duty, primary,
          entries: list, hasConflict: list.length > 1 || list.some((e) => e.isPending),
        });
      }
      cells.set(p.id, pMap);
      xTotals.set(p.id, xSum);
    }

    return { ym: validYm, totalDays, startIso, endIso, cells, xTotals };
  }

  function applyRosterMatrixXRule(state, dateIso, rows, rankOrdered = true, precomputedMx = null) {
    let mxArg = precomputedMx;
    let doRankOrder = rankOrdered;
    if (rankOrdered && typeof rankOrdered === 'object' && rankOrdered.cells instanceof Map) {
      mxArg = rankOrdered;
      doRankOrder = true;
    }
    const safeDate = DOM.safeIsoDate(dateIso, DOM.todayIso());
    const ym = safeDate.slice(0, 7);
    const throughDay = Number(safeDate.slice(8, 10));
    const mx = (mxArg && mxArg.ym === ym && mxArg.cells instanceof Map) ? mxArg : buildMonthlyMatrix(state, ym);
    const included = [];
    const excluded = [];
    for (const r of rows) {
      const pMap = mx.cells.get(r.personelId) || new Map();
      let xDays = 0;
      for (const [day, cell] of pMap.entries()) {
        if (day <= throughDay && cell.displayCode === 'X') xDays++;
      }
      if (xDays > R.MAX_X_LIMIT) excluded.push({ ...r, xDays });
      else included.push({ ...r, xDays });
    }
    if (doRankOrder) included.sort((a, b) => DOM.getRankWeight(a.rutbe) - DOM.getRankWeight(b.rutbe));
    included.forEach((r, i) => { r.sNu = i + 1; });
    return { included, excluded, throughDay, ym };
  }

  function computePeriodDutyLedger(state, startIso, endIso, scaleFilter = 'all') {
    const today = DOM.todayIso();
    let sIso = DOM.safeIsoDate(startIso, today);
    let eIso = DOM.safeIsoDate(endIso, sIso);
    if (sIso > eIso) { const tmp = sIso; sIso = eIso; eIso = tmp; }
    startIso = sIso;
    endIso = eIso;

    const squads = DOM.orderDisplaySquads(state.tables.squads);
    const activeP = state.tables.personnel.filter((p) => p.aktif !== false && !p.isDemo);
    const sqMap = new Map(squads.map((s) => [s.id, s]));
    const pMap = new Map(activeP.map((p) => [p.id, p]));
    const teamRosterCount = new Map();
    activeP.forEach((p) => { if (p.timId != null) teamRosterCount.set(p.timId, (teamRosterCount.get(p.timId) || 0) + 1); });

    const prevIso = DOM.addDays(startIso, -1);
    const actMap = new Map(state.tables.activities.map((a) => [a.id, a]));
    const totalDays = Math.max(1, Math.round((parseUtcMs(endIso) - parseUtcMs(startIso)) / 86400000) + 1);

    // Group assignments by (activityId, teamId) to classify team vs individual scale
    const actTeamCounts = new Map();
    for (const asg of state.tables.assignments) {
      if (asg.durum !== 'onaylandi' || !DOM.isOperationalDuty(asg.gorevVeyaIzin)) continue;
      if (!pMap.has(asg.personelId)) continue;
      const act = actMap.get(asg.faaliyetId);
      if (!act || !DOM.isValidIsoDate(act.tarih) || act.tarih < prevIso || act.tarih > endIso) continue;
      const tid = asg.gorevTimId ?? pMap.get(asg.personelId)?.timId ?? null;
      if (tid == null) continue;
      const k = `${act.id}_${tid}`;
      if (!actTeamCounts.has(k)) actTeamCounts.set(k, new Set());
      actTeamCounts.get(k).add(asg.personelId);
    }

    const personStats = new Map();
    activeP.forEach((p) => personStats.set(p.id, {
      person: p, dayOp: new Map(), xDates: new Set(), teamXDates: new Set(), indivXDates: new Set(),
      leaveDates: new Set(), dutyCounts: new Map(), assignments: 0, lastDutyDate: null,
    }));

    const dutyTotals = new Map(); // duty -> { xCount, people: Set }
    const teamDutyMatrix = new Map(); // tid -> Map(duty -> { x, people: Set, trips: Set })
    const dailyCounts = new Map(); // date -> count

    for (const asg of state.tables.assignments) {
      if (asg.durum !== 'onaylandi') continue;
      const act = actMap.get(asg.faaliyetId);
      if (!act || !DOM.isValidIsoDate(act.tarih) || act.tarih < prevIso || act.tarih > endIso) continue;
      const ps = personStats.get(asg.personelId);
      if (!ps) continue;

      const isOp = DOM.isOperationalDuty(asg.gorevVeyaIzin);
      const tid = asg.gorevTimId ?? ps.person.timId ?? null;
      const k = `${act.id}_${tid}`;
      const membersInAct = tid != null ? (actTeamCounts.get(k)?.size || 0) : 0;
      const rosterSz = tid != null ? (teamRosterCount.get(tid) || 0) : 0;
      const isTeamScale = tid != null && (membersInAct >= R.TEAM_SCALE_MIN_MEMBERS || (rosterSz >= R.TEAM_SCALE_MIN_ROSTER && membersInAct / rosterSz >= R.TEAM_SCALE_MIN_RATIO));

      if (isOp && scaleFilter === 'team' && !isTeamScale) continue;
      if (isOp && scaleFilter === 'individual' && isTeamScale) continue;

      const cov = DOM.coveredDates(act.tarih, asg.gorevVeyaIzin);
      let hit = false;
      for (const d of cov) {
        if (d < startIso || d > endIso) continue;
        hit = true;
        if (isOp) {
          const prevEntry = ps.dayOp.get(d);
          if (!prevEntry || (!prevEntry.isTeamScale && isTeamScale) || (prevEntry.isTeamScale === isTeamScale && act.id < prevEntry.actId)) {
            ps.dayOp.set(d, { isTeamScale, duty: asg.gorevVeyaIzin, tid, actId: act.id });
          }
        } else {
          ps.leaveDates.add(d);
        }
      }
      if (hit && isOp && act.tarih >= startIso) ps.assignments++;
    }

    for (const rep of (state.tables.reports || [])) {
      if (!rep || !DOM.isValidIsoDate(rep.raporBaslangic) || !DOM.isValidIsoDate(rep.raporBitis)) continue;
      if (rep.raporBaslangic > rep.raporBitis) continue;
      const ps = personStats.get(rep.personelId);
      if (!ps || rep.raporBitis < startIso || rep.raporBaslangic > endIso) continue;
      const from = rep.raporBaslangic < startIso ? startIso : rep.raporBaslangic;
      const to = rep.raporBitis > endIso ? endIso : rep.raporBitis;
      for (let d = from, guard = 0; d <= to && guard < totalDays; d = DOM.addDays(d, 1), guard++) {
        if (!DOM.isValidIsoDate(d)) break;
        ps.leaveDates.add(d);
      }
    }

    // Per-person deduplicated daily operational aggregation + derived metrics
    const people = [];
    for (const ps of personStats.values()) {
      for (const [d, entry] of ps.dayOp.entries()) {
        ps.xDates.add(d);
        if (entry.isTeamScale) ps.teamXDates.add(d); else ps.indivXDates.add(d);
        if (!ps.lastDutyDate || d > ps.lastDutyDate) ps.lastDutyDate = d;
        dailyCounts.set(d, (dailyCounts.get(d) || 0) + 1);
        const dk = entry.duty;
        ps.dutyCounts.set(dk, (ps.dutyCounts.get(dk) || 0) + 1);
        if (!dutyTotals.has(dk)) dutyTotals.set(dk, { duty: dk, xCount: 0, people: new Set() });
        dutyTotals.get(dk).xCount++;
        dutyTotals.get(dk).people.add(ps.person.id);

        const tmKey = entry.tid ?? 0;
        if (!teamDutyMatrix.has(tmKey)) teamDutyMatrix.set(tmKey, new Map());
        const tdm = teamDutyMatrix.get(tmKey);
        if (!tdm.has(dk)) tdm.set(dk, { x: 0, people: new Set(), trips: new Set() });
        const cell = tdm.get(dk);
        cell.x++; cell.people.add(ps.person.id); cell.trips.add(entry.actId);
      }
      for (const d of ps.xDates) ps.leaveDates.delete(d);

      const dates = [...ps.xDates].sort();
      let maxConsec = 0, cur = 0, prev = null;
      for (const d of dates) {
        if (prev && DOM.addDays(prev, 1) === d) cur++; else cur = 1;
        if (cur > maxConsec) maxConsec = cur;
        prev = d;
      }
      const xDays = ps.xDates.size;
      const leaveDays = Math.min(ps.leaveDates.size, Math.max(0, totalDays - xDays));
      people.push({
        person: ps.person, teamName: sqMap.get(ps.person.timId)?.timAdi || 'Tim Dışı',
        xDays, teamXDays: ps.teamXDates.size, indivXDays: ps.indivXDates.size,
        leaveDays, maxConsec, assignments: ps.assignments,
        effectiveRate: xDays / Math.max(1, totalDays - leaveDays),
        dutyCounts: ps.dutyCounts, lastDutyDate: ps.lastDutyDate,
      });
    }

    // Unit balance score
    const vals = people.map((p) => p.xDays);
    const mean = vals.length ? vals.reduce((a, b) => a + b, 0) / vals.length : 0;
    const variance = vals.length ? vals.reduce((a, b) => a + (b - mean) ** 2, 0) / vals.length : 0;
    const cv = mean > 0 ? Math.sqrt(variance) / mean : 0;
    const balanceScore = Math.max(0, Math.min(100, Math.round((1 - Math.min(1, cv)) * 100)));
    const balanceLabel = balanceScore >= 75 ? 'Dengeli' : (balanceScore >= 50 ? 'Orta' : 'Dengesiz');

    // Team aggregates (keep squads with permanent members OR task-level gorevTimId assignments)
    const teams = squads.map((sq) => {
      const members = people.filter((p) => p.person.timId === sq.id);
      const totalX = members.reduce((s, m) => s + m.xDays, 0);
      const teamX = members.reduce((s, m) => s + m.teamXDays, 0);
      const indivX = members.reduce((s, m) => s + m.indivXDays, 0);
      const avgX = members.length ? totalX / members.length : 0;
      const near20 = members.filter((m) => m.xDays >= R.NEAR_X_THRESHOLD).length;
      const lastDate = members.reduce((acc, m) => (!acc || (m.lastDutyDate && m.lastDutyDate > acc)) ? m.lastDutyDate : acc, null);
      const restDays = lastDate ? Math.max(0, Math.round((parseUtcMs(endIso) - parseUtcMs(lastDate)) / 86400000)) : 9999;
      return { squad: sq, members, count: members.length, totalX, teamX, indivX, avgX, near20, restDays };
    }).filter((t) => t.count > 0 || teamDutyMatrix.has(t.squad.id));

    // Recommendation (lowest avgX -> longest restDays -> fewest near20 -> lowest id; only staffed teams)
    const staffedTeams = teams.filter((t) => t.count > 0);
    let recommendation = null;
    if (staffedTeams.length >= 2) {
      recommendation = [...staffedTeams].sort((a, b) => {
        if (Math.abs(a.avgX - b.avgX) > 0.05) return a.avgX - b.avgX;
        if (a.restDays !== b.restDays) return b.restDays - a.restDays;
        if (a.near20 !== b.near20) return a.near20 - b.near20;
        return a.squad.id - b.squad.id;
      })[0];
    }

    // Warnings
    const warnings = [];
    const near20People = people.filter((p) => p.xDays >= R.NEAR_X_THRESHOLD);
    if (near20People.length) warnings.push({ level: 'danger', text: `${near20People.length} personel 20-X sınırına yakın (${R.NEAR_X_THRESHOLD}+ X).` });
    const consecPeople = people.filter((p) => p.maxConsec >= R.CONSEC_WARN_DAYS);
    if (consecPeople.length) warnings.push({ level: 'warn', text: `${consecPeople.length} personel ${R.CONSEC_WARN_DAYS}+ gün ardışık görev yaptı.` });
    if (mean >= 3) {
      const zeroP = people.filter((p) => p.xDays === 0);
      if (zeroP.length) warnings.push({ level: 'warn', text: `Birim ortalaması ${mean.toFixed(1)} X iken ${zeroP.length} personel 0 X.` });
    }
    staffedTeams.forEach((t) => {
      if (mean > 0 && t.avgX >= mean * 1.1) warnings.push({ level: 'warn', text: `${t.squad.timAdi} birim ortalamasının %10+ üzerinde (${t.avgX.toFixed(1)} X).` });
    });

    return {
      startIso, endIso, totalDays, people, teams, unitAvgX: mean,
      balanceScore, balanceLabel, recommendation, warnings,
      dutyTotals: [...dutyTotals.values()].sort((a, b) => b.xCount - a.xCount),
      teamDutyMatrix, dailyCounts,
    };
  }

  return { daysInMonth, dowIndex, shiftYm, codeForDuty, buildMonthlyMatrix, applyRosterMatrixXRule, computePeriodDutyLedger };
})();
