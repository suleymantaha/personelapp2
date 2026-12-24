// Nizam Standalone v2 — Bulk Text / WhatsApp Parser, Fuzzy Matcher, Bulk Personnel & Phone Parser
window.NizamBulkParser = (() => {
  const DOM = window.NizamDomain;
  const I18N = window.NizamI18n;

  function levenshtein(a, b) {
    if (a === b) return 0;
    const m = a.length, n = b.length;
    if (!m) return n; if (!n) return m;
    let prev = Array.from({ length: n + 1 }, (_, i) => i);
    for (let i = 1; i <= m; i++) {
      const cur = [i];
      for (let j = 1; j <= n; j++) {
        cur[j] = a[i - 1] === b[j - 1] ? prev[j - 1] : 1 + Math.min(prev[j - 1], prev[j], cur[j - 1]);
      }
      prev = cur;
    }
    return prev[n];
  }

  const RANK_STRIP_RE = /^(?:(?:j\.?\s*)?(?:asb\.?\s*|uzm\.?\s*|söz\.?\s*)?(?:kd\.?\s*)?(?:alb|yb|yrb|bnb|yzb|ütğm|utgm|tğm|tgm|astğm|astgm|bçvş|bcvs|üçvş|ucvs|çvş|cvs|onb|er|j)\.?\s*)+/i;

  function stripRankAndNumber(line) {
    let s = String(line || '').replace(/^\s*[-•●▪◦*>]+\s*/, '').replace(/^\s*\d{1,3}\s*[.):\-]\s*/, '').trim();
    const m = s.match(RANK_STRIP_RE);
    let rank = null;
    if (m && m[0].trim().length >= 2) {
      rank = DOM.normalizeRank(m[0].trim());
      s = s.slice(m[0].length).trim();
    }
    return { rank, name: s.replace(/\s*\([^)]*\)\s*/g, ' ').replace(/\s+/g, ' ').trim() };
  }

  function matchPersonnel(rawName, state, preferredSquadId = null, rankHint = null) {
    const active = state.tables.personnel.filter((p) => p.aktif !== false && !p.isDemo);
    const norm = DOM.normalizeTr(rawName);
    if (!norm || norm.length < 3) return { person: null, confidence: 0, candidates: [] };

    // 1. Exact full name (guards against alias hijacking)
    const exact = active.filter((p) => DOM.normalizeTr(p.adSoyad) === norm);
    if (exact.length === 1) return { person: exact[0], confidence: 1.0, candidates: exact };

    // 2. Learned alias
    const alias = (state.tables.aliases || []).find((a) => a.normalizeTakmaAd === norm);
    if (alias) {
      const p = active.find((x) => x.id === alias.personelId);
      if (p) return { person: p, confidence: 0.99, candidates: [p] };
    }

    const qTokens = norm.split(' ').filter((t) => t.length >= 2);
    const scored = [];
    for (const p of active) {
      const pn = DOM.normalizeTr(p.adSoyad);
      const pTokens = pn.split(' ').filter((t) => t.length >= 2);
      let score = 0;

      // Token exact / reverse containment
      if (qTokens.length && pTokens.length) {
        const pSet = new Set(pTokens);
        const qSet = new Set(qTokens);
        const common = qTokens.filter((t) => pSet.has(t)).length;
        if (common === pTokens.length && common === qTokens.length) score = 0.96;
        else if (common === pTokens.length) score = 0.94;
        else if (common === qTokens.length && qTokens.length >= 2) score = 0.88;
        else if (qTokens.length === 2 && qTokens[0].length === 1 && pTokens[0].startsWith(qTokens[0]) && pTokens[pTokens.length - 1] === qTokens[1]) {
          score = 0.90;
        } else if (common > 0) {
          score = Math.max(score, 0.55 + (common / Math.max(qTokens.length, pTokens.length)) * 0.25);
        }
      }
      // Levenshtein fuzzy
      const dist = levenshtein(norm, pn);
      const maxLen = Math.max(norm.length, pn.length);
      const sim = maxLen ? 1 - dist / maxLen : 0;
      if (sim >= 0.65) score = Math.max(score, sim * 0.92);

      if (score >= 0.62) {
        if (rankHint && DOM.normalizeRank(p.rutbe) === rankHint) score += 0.03;
        if (preferredSquadId != null && p.timId === preferredSquadId) score += 0.03;
        scored.push({ person: p, score: Math.min(1, score) });
      }
    }
    scored.sort((a, b) => b.score - a.score);
    if (!scored.length) return { person: null, confidence: 0, candidates: [] };
    const top = scored[0];
    const ambiguous = scored.length > 1 && (top.score - scored[1].score) < 0.06;
    return {
      person: ambiguous ? null : top.person,
      confidence: top.score,
      ambiguous,
      candidates: scored.slice(0, 5).map((x) => x.person),
    };
  }

  function detectDutyFromTitle(line) {
    const n = DOM.normalizeTr(line);
    if (n.includes('heybet') && n.includes('komutan')) return { title: 'Nöbet', duty: 'HEYBET KOMUTANI' };
    if (n.includes('heybet') && n.includes('aksam')) return { title: 'Heybet Akşam', duty: 'HEYBET' };
    if (n.includes('heybet')) return { title: 'Heybet', duty: 'HEYBET' };
    if (n.includes('hazir kita')) return { title: 'Hazır Kıta', duty: 'HAZIR KITA' };
    if (n.includes('guluskur')) return { title: 'Gülüşkür', duty: 'GÜLÜŞKÜR' };
    if (n.includes('meti')) return { title: 'METİ', duty: 'METİ' };
    if (n.includes('nob. sb') || n.includes('nobetci subay') || n.includes('nobet subay')) return { title: 'Nöbet', duty: 'NÖB. SB.' };
    if (n.includes('mebs')) return { title: 'Nöbet', duty: 'MEBS NÖB.' };
    if (n.includes('garaj')) return { title: 'Nöbet', duty: 'GARAJ NÖB.' };
    if (n.includes('ttza')) return { title: 'Nöbet', duty: 'TTZA NÖB.' };
    if (n.includes('kule')) return { title: 'Nöbet', duty: 'KULE NÖB.' };
    if (n.includes('kazanci')) return { title: 'Nöbet', duty: 'KAZANCI' };
    if (n.includes('nobet')) return { title: 'Nöbet', duty: 'NÖBETÇİ' };
    if (n.includes('izin')) return { title: 'İzin', duty: 'İZİNLİ' };
    if (n.includes('istirahat')) return { title: 'İstirahat', duty: 'İSTİRAHATLİ' };
    if (n.includes('rapor')) return { title: 'Rapor', duty: 'RAPORLU' };
    if (n.includes('devriye') || n.includes('ihtiyat') || n.includes('gorev')) return { title: 'Görev', duty: 'GÖREVLİ' };
    return null;
  }

  function extractDate(line, defaultDate) {
    const m1 = line.match(/\b(\d{1,2})[./-](\d{1,2})[./-](\d{4})\b/);
    if (m1) return `${m1[3]}-${m1[2].padStart(2, '0')}-${m1[1].padStart(2, '0')}`;
    const n = DOM.normalizeTr(line);
    for (let i = 0; i < I18N.MONTHS_TR.length; i++) {
      const mn = DOM.normalizeTr(I18N.MONTHS_TR[i]);
      const re = new RegExp(`\\b(\\d{1,2})\\s+${mn}(?:\\s+(\\d{4}))?\\b`);
      const m2 = n.match(re);
      if (m2) {
        const y = m2[2] || defaultDate.slice(0, 4);
        return `${y}-${String(i + 1).padStart(2, '0')}-${m2[1].padStart(2, '0')}`;
      }
    }
    return null;
  }

  function parseBulkActivityText(raw, state, defaultDate) {
    const lines = String(raw || '').replace(/\r/g, '').split('\n')
      .map((l) => l.replace(/^\[?\d{1,2}[:.]\d{2}(?:,\s*\d{1,2}[./]\d{1,2}[./]\d{2,4})?\]?\s*[-–]?\s*[^:]{0,35}:\s*/, '')
        .replace(/[*_~]/g, '').trim())
      .filter(Boolean);

    const blocks = [];
    let current = null;
    const ensureBlock = (title = 'Görev', duty = 'GÖREVLİ', date = defaultDate) => {
      current = { id: blocks.length + 1, title, duty, date, timeRange: '', rows: [] };
      blocks.push(current);
    };

    for (const line of lines) {
      if (/^toplam\s*[:=]?\s*\d+/i.test(line)) continue;
      const dt = extractDate(line, defaultDate);
      const timeM = line.match(/\b(\d{2}[:.]\d{2}\s*[-–]\s*\d{2}[:.]\d{2})\b/);
      const dutyHit = detectDutyFromTitle(line);
      const { rank, name } = stripRankAndNumber(line);

      // Header line if it has duty keyword and no clear person name or looks like title
      const looksHeader = (dutyHit && (!rank && name.split(' ').length <= 4)) || (dt && dutyHit);
      if (looksHeader) {
        ensureBlock(dutyHit.title, dutyHit.duty, dt || (current?.date || defaultDate));
        if (timeM) current.timeRange = timeM[1].replace(/\s+/g, '');
        continue;
      }
      if (dt && !rank && line.length <= 24) {
        if (current && current.rows.length === 0) current.date = dt;
        else ensureBlock('Görev', 'GÖREVLİ', dt);
        continue;
      }

      if (!current) ensureBlock('Heybet', 'HEYBET', defaultDate);
      // Inline duty override (e.g. "NÖB. SB. J.Ütğm. Ali Veli")
      let rowDuty = current.duty;
      let cleanName = name;
      const inlineDuty = detectDutyFromTitle(line);
      if (inlineDuty && current.title === 'Nöbet') {
        rowDuty = inlineDuty.duty;
        cleanName = stripRankAndNumber(line.replace(new RegExp(inlineDuty.duty.replace('.', '\\.'), 'i'), '')).name || name;
      }
      if (!cleanName || cleanName.length < 3) continue;
      const match = matchPersonnel(cleanName, state, null, rank);
      current.rows.push({
        raw: line, parsedName: cleanName, parsedRank: rank, duty: rowDuty,
        personId: match.person?.id ?? null, confidence: match.confidence,
        ambiguous: Boolean(match.ambiguous), candidates: match.candidates,
      });
    }
    return blocks.filter((b) => b.rows.length > 0);
  }

  function parseBulkPersonnelText(raw, defaultSquadId) {
    const lines = String(raw || '').replace(/\r/g, '').split('\n').map((l) => l.trim()).filter(Boolean);
    const results = [];
    for (const line of lines) {
      if (/^toplam/i.test(line)) continue;
      const { rank, name } = stripRankAndNumber(line);
      if (!name || name.length < 3) continue;
      results.push({
        adSoyad: name, rutbe: rank || 'J.Uzm.Çvş.', timId: defaultSquadId ?? null,
        selected: true,
      });
    }
    return results;
  }

  function normalizeTrPhone(raw) {
    const digits = String(raw || '').replace(/\D/g, '');
    let d = digits;
    if (d.startsWith('90') && d.length === 12) d = d.slice(2);
    if (d.startsWith('0') && d.length === 11) d = d.slice(1);
    if (!/^5\d{9}$/.test(d)) return null;
    return `${d.slice(0, 3)} ${d.slice(3, 6)} ${d.slice(6, 8)} ${d.slice(8, 10)}`;
  }

  function parseBulkPhoneText(raw, state) {
    const lines = String(raw || '').replace(/\r/g, '').split('\n').map((l) => l.trim()).filter(Boolean);
    return lines.map((line) => {
      const phoneM = line.match(/(?:\+?90|0)?\s*5\d{2}[\s.-]?\d{3}[\s.-]?\d{2}[\s.-]?\d{2}/);
      const formatted = phoneM ? normalizeTrPhone(phoneM[0]) : null;
      const namePart = phoneM ? line.replace(phoneM[0], '').replace(/[;,\t\-–]+/g, ' ').trim() : line;
      const { rank, name } = stripRankAndNumber(namePart);
      const m = matchPersonnel(name, state, null, rank);
      let status = 'unmatched';
      if (!formatted) status = 'invalidPhone';
      else if (m.ambiguous) status = 'ambiguous';
      else if (m.person) {
        if (m.person.telefon === formatted) status = 'alreadySame';
        else if (m.person.telefon) status = 'conflict';
        else status = 'matched';
      }
      return {
        raw: line, name, phone: formatted, status,
        personId: m.person?.id ?? null, candidates: m.candidates,
        selected: status === 'matched',
      };
    });
  }

  return { stripRankAndNumber, matchPersonnel, parseBulkActivityText, parseBulkPersonnelText, normalizeTrPhone, parseBulkPhoneText };
})();
