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

  const RANK_STRIP_RE = /^(?:(?:j\.?\s*)?(?:(?:asb|astsubay)\.?\s*)?(?:kd\.?\s*)?(?:bçvş|bcvs|üçvş|ucvs|çvş|cvs)|(?:j\.?\s*)?(?:uzm\.?\s*(?:j|çvş|cvs)|söz\.?\s*er)|(?:j\.?\s*)?(?:albay|alb|yarbay|yrb|yb|binbaşı|binbasi|bnb|yüzbaşı|yuzbasi|yzb|üsteğmen|ustegmen|ütğm|utgm|asteğmen|astegmen|astğm|astgm|teğmen|tegmen|tğm|tgm|onb|er)|(?:j\.?\s*)?(?:asb|astsubay))(?:\.\s*|\s+)/i;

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

    const rawQTokens = norm.replace(/[.]/g, ' ').split(/\s+/).filter(Boolean);
    const qTokens = rawQTokens.filter((t) => t.length >= 2);
    const scored = [];
    for (const p of active) {
      const pn = DOM.normalizeTr(p.adSoyad);
      const pTokens = pn.split(' ').filter((t) => t.length >= 2);
      let score = 0;

      // Token exact / reverse containment / initial-letter matching
      if (rawQTokens.length && pTokens.length) {
        const pSet = new Set(pTokens);
        const common = qTokens.filter((t) => pSet.has(t)).length;
        if (qTokens.length && common === pTokens.length && common === qTokens.length) score = 0.96;
        else if (qTokens.length && common === pTokens.length) score = 0.94;
        else if (qTokens.length >= 2 && common === qTokens.length) score = 0.88;
        else if (rawQTokens.length === 2 && rawQTokens[0].length === 1 && pTokens.length >= 2 &&
                 pTokens[0].startsWith(rawQTokens[0]) && pTokens[pTokens.length - 1] === rawQTokens[1]) {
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
    if (/\bheybet\b/.test(n) && /\bkomutan\w*\b/.test(n)) return { title: 'Nöbet', duty: 'HEYBET KOMUTANI' };
    if (/\bheybet\b/.test(n) && /\baksam\b/.test(n)) return { title: 'Heybet Akşam', duty: 'HEYBET' };
    if (/\bheybet\b/.test(n)) return { title: 'Heybet', duty: 'HEYBET' };
    if (/\bhazir\s+kita\b/.test(n)) return { title: 'Hazır Kıta', duty: 'HAZIR KITA' };
    if (/\bguluskur\b/.test(n)) return { title: 'Gülüşkür', duty: 'GÜLÜŞKÜR' };
    if (/\bmeti\b/.test(n)) return { title: 'METİ', duty: 'METİ' };
    if (/\bnob\.?\s*sb\.?(?:\s|$)/.test(n) || /\bnobetci\s+subay\w*\b/.test(n) || /\bnobet\s+subay\w*\b/.test(n)) return { title: 'Nöbet', duty: 'NÖB. SB.' };
    if (/\bmebs\b/.test(n)) return { title: 'Nöbet', duty: 'MEBS NÖB.' };
    if (/\bgaraj\b/.test(n)) return { title: 'Nöbet', duty: 'GARAJ NÖB.' };
    if (/\bttza\b/.test(n)) return { title: 'Nöbet', duty: 'TTZA NÖB.' };
    if (/\bkule\b/.test(n)) return { title: 'Nöbet', duty: 'KULE NÖB.' };
    if (/\bkazanci\b/.test(n)) return { title: 'Nöbet', duty: 'KAZANCI' };
    if (/\bnobet(?:ci)?\b/.test(n)) return { title: 'Nöbet', duty: 'NÖBETÇİ' };
    if (/\bizin(?:li)?\b/.test(n)) return { title: 'İzin', duty: 'İZİNLİ' };
    if (/\bistirahat(?:li)?\b/.test(n)) return { title: 'İstirahat', duty: 'İSTİRAHATLİ' };
    if (/\brapor(?:lu)?\b/.test(n)) return { title: 'Rapor', duty: 'RAPORLU' };
    if (/\b(?:devriye|ihtiyat|gorev(?:li)?)\b/.test(n)) return { title: 'Görev', duty: 'GÖREVLİ' };
    return null;
  }

  function extractDate(line, defaultDate) {
    const mIso = line.match(/\b(\d{4})[./-](\d{1,2})[./-](\d{1,2})\b/);
    if (mIso) {
      const cand = `${mIso[1]}-${mIso[2].padStart(2, '0')}-${mIso[3].padStart(2, '0')}`;
      if (DOM.isValidIsoDate(cand)) return cand;
    }
    const m1 = line.match(/\b(\d{1,2})[./-](\d{1,2})[./-](\d{4})\b/);
    if (m1) {
      const cand = `${m1[3]}-${m1[2].padStart(2, '0')}-${m1[1].padStart(2, '0')}`;
      if (DOM.isValidIsoDate(cand)) return cand;
    }
    const n = DOM.normalizeTr(line);
    const fallbackYear = (DOM.safeIsoDate(defaultDate)).slice(0, 4);
    for (let i = 0; i < I18N.MONTHS_TR.length; i++) {
      const mn = DOM.normalizeTr(I18N.MONTHS_TR[i]);
      const re = new RegExp(`\\b(\\d{1,2})\\s+${mn}(?:\\s+(\\d{4}))?\\b`);
      const m2 = n.match(re);
      if (m2) {
        const y = m2[2] || fallbackYear;
        const cand = `${y}-${String(i + 1).padStart(2, '0')}-${m2[1].padStart(2, '0')}`;
        if (DOM.isValidIsoDate(cand)) return cand;
      }
    }
    return null;
  }

  const WA_HEADER_RE = /^(?:\[\d{1,2}[./-]\d{1,2}[./-]\d{2,4}[,\s]+\d{1,2}[:.]\d{2}(?::\d{2})?\]|\[\d{1,2}[:.]\d{2}(?::\d{2})?(?:,\s*\d{1,2}[./-]\d{1,2}[./-]\d{2,4})?\]|\d{1,2}[./-]\d{1,2}[./-]\d{2,4}[,\s]+\d{1,2}[:.]\d{2}(?::\d{2})?|\d{1,2}[:.]\d{2}(?::\d{2})?(?:,\s*\d{1,2}[./-]\d{1,2}[./-]\d{2,4})?)\s*[-–]?\s*[^:\n]{1,35}:\s*/;

  const INLINE_WATCH_PREFIXES = [
    { re: /^(?:heybet\s+komutan\w*)\s*[:\-–]?\s+/i, duty: 'HEYBET KOMUTANI' },
    { re: /^(?:n[oö]b\.?\s*sb\.?|n[oö]bet[cç]i\s+subay\w*|n[oö]bet\s+subay\w*)\s*[:\-–]?\s+/i, duty: 'NÖB. SB.' },
    { re: /^(?:mebs(?:\s+n[oö]b\.?)?)\s*[:\-–]?\s+/i, duty: 'MEBS NÖB.' },
    { re: /^(?:garaj(?:\s+n[oö]b\.?)?)\s*[:\-–]?\s+/i, duty: 'GARAJ NÖB.' },
    { re: /^(?:ttza(?:\s+n[oö]b\.?)?)\s*[:\-–]?\s+/i, duty: 'TTZA NÖB.' },
    { re: /^(?:kule(?:\s+n[oö]b\.?)?)\s*[:\-–]?\s+/i, duty: 'KULE NÖB.' },
    { re: /^(?:kazanc[iı])\s*[:\-–]\s+/i, duty: 'KAZANCI' },
  ];

  function extractLeadingWatchDuty(line) {
    const cleaned = String(line || '').replace(/^\s*[-•●▪◦*>]+\s*/, '').replace(/^\s*\d{1,3}\s*[.):\-]\s*/, '').trim();
    for (const item of INLINE_WATCH_PREFIXES) {
      const m = cleaned.match(item.re);
      if (m) {
        const rest = cleaned.slice(m[0].length).trim();
        if (rest.length >= 3) return { duty: item.duty, rest };
      }
    }
    return null;
  }

  function parseBulkActivityText(raw, state, defaultDate) {
    const safeDef = DOM.safeIsoDate(defaultDate);
    const lines = String(raw || '').replace(/\r/g, '').split('\n')
      .map((l) => l.replace(WA_HEADER_RE, '').replace(/[*_~]/g, '').trim())
      .filter(Boolean);

    const blocks = [];
    let current = null;
    const ensureBlock = (title = 'Görev', duty = 'GÖREVLİ', date = safeDef) => {
      current = { id: blocks.length + 1, title, duty, date, rows: [] };
      blocks.push(current);
    };

    for (const line of lines) {
      if (/^toplam\s*[:=]?\s*\d+/i.test(line)) continue;
      const dt = extractDate(line, safeDef);
      const isNumberedRow = !dt && /^\s*(?:\d{1,3}\s*[.):\-](?!\d)\s*|[-•●▪◦*>]\s*)/.test(line);
      const timeM = line.match(/\b(\d{2}[:.]\d{2}\s*[-–]\s*\d{2}[:.]\d{2})\b/);
      const dutyHit = detectDutyFromTitle(line);
      const leadingWatch = extractLeadingWatchDuty(line);
      const { rank, name } = stripRankAndNumber(line);

      // Unnumbered personnel line whose surname happens to match a duty word (e.g. "Ali Kazancı", "Ali Kule")
      let isKnownPersonLine = false;
      if (!isNumberedRow && !leadingWatch && !dt && !timeM && !line.includes(':') && !rank && dutyHit && state) {
        const probe = matchPersonnel(name, state, null, null);
        if (probe.person && probe.confidence >= 0.85) isKnownPersonLine = true;
      }

      // Header line if not numbered, not a leading watch+person row, not a known person name, and has duty keyword
      const looksHeader = !isNumberedRow && !leadingWatch && !isKnownPersonLine && ((dutyHit && (!rank && name.split(' ').length <= 4)) || (dt && dutyHit));
      if (looksHeader) {
        ensureBlock(dutyHit.title, dutyHit.duty, dt || (current?.date || safeDef));
        continue;
      }
      if (!isNumberedRow && dt && !rank && line.length <= 28) {
        if (current && current.rows.length === 0) current.date = dt;
        else ensureBlock('Görev', 'GÖREVLİ', dt);
        continue;
      }

      if (!current) {
        if (leadingWatch) ensureBlock('Nöbet', 'NÖBETÇİ', dt || safeDef);
        else ensureBlock('Heybet', 'HEYBET', safeDef);
      }
      // Inline duty override only from leading watch prefix (never strips surnames like "Ali Kazancı")
      let rowDuty = current.duty;
      let cleanName = name;
      let rowRank = rank;
      if (leadingWatch && current.title === 'Nöbet') {
        rowDuty = leadingWatch.duty;
        const stripped = stripRankAndNumber(leadingWatch.rest);
        if (stripped.name) cleanName = stripped.name;
        if (stripped.rank) rowRank = stripped.rank;
      }
      if (!cleanName || cleanName.length < 3) continue;
      const match = matchPersonnel(cleanName, state, null, rowRank);
      current.rows.push({
        raw: line, parsedName: cleanName, parsedRank: rowRank, duty: rowDuty,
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
      const phoneM = line.match(/(?:\+?90|0)?\s*\(?\s*5\d{2}\s*\)?[\s.-]?\d{3}[\s.-]?\d{2}[\s.-]?\d{2}/);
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
