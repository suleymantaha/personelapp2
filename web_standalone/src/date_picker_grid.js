// Nizam Standalone v2 — Custom Date Picker Date Helpers & Popover Grid Renderers
window.NizamDatePickerGrid = (() => {
  const ISO_RE = /^(\d{4})-(\d{2})-(\d{2})$/;
  const CHEV_LEFT = '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="15 18 9 12 15 6"/></svg>';
  const CHEV_RIGHT = '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="9 18 15 12 9 6"/></svg>';
  const CHEV_DOWN = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="6 9 12 15 18 9"/></svg>';

  const MONTH_SHORT_FMT = new Intl.DateTimeFormat('tr-TR', { month: 'short', timeZone: 'UTC' });
  const MONTHS_ABBR = Array.from({ length: 12 }, (_, m) => {
    const raw = MONTH_SHORT_FMT.format(new Date(Date.UTC(2026, m, 1)));
    return raw.charAt(0).toLocaleUpperCase('tr-TR') + raw.slice(1);
  });

  const esc = (s) => (window.NizamDomain?.esc
    ? window.NizamDomain.esc(s)
    : String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c])));

  function labels() {
    return (window.NizamI18n && window.NizamI18n.DATE_PICKER) || {
      dialogLabel: 'Tarih Seçici',
      prevMonth: 'Önceki ay',
      nextMonth: 'Sonraki ay',
      prevYear: 'Önceki yıl',
      nextYear: 'Sonraki yıl',
      prevYears: 'Önceki yıllar',
      nextYears: 'Sonraki yıllar',
      yesterday: 'Dün',
      today: 'Bugün',
      tomorrow: 'Yarın',
      clear: 'Temizle',
    };
  }

  function monthsFull() {
    return (window.NizamI18n && window.NizamI18n.MONTHS_TR) || MONTHS_ABBR;
  }

  function weekdaysShort() {
    return (window.NizamI18n && window.NizamI18n.DAYS_SHORT) || ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  }

  function todayIso() {
    if (window.NizamDomain && typeof window.NizamDomain.todayIso === 'function') {
      return window.NizamDomain.todayIso();
    }
    const now = new Date();
    return `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`;
  }

  function parseIso(iso) {
    const m = ISO_RE.exec(String(iso || '').trim());
    if (!m) return null;
    const year = Number(m[1]), month = Number(m[2]) - 1, day = Number(m[3]);
    const d = new Date(Date.UTC(year, month, day));
    if (d.getUTCFullYear() !== year || d.getUTCMonth() !== month || d.getUTCDate() !== day) return null;
    return { year, month, day };
  }

  function toIso(year, month, day) {
    const d = new Date(Date.UTC(year, month, day));
    return `${d.getUTCFullYear()}-${String(d.getUTCMonth() + 1).padStart(2, '0')}-${String(d.getUTCDate()).padStart(2, '0')}`;
  }

  function addDays(iso, delta) {
    const p = parseIso(iso) || parseIso(todayIso());
    return toIso(p.year, p.month, p.day + delta);
  }

  function isOutOfBounds(iso, min, max) {
    if (min && ISO_RE.test(min) && iso < min) return true;
    if (max && ISO_RE.test(max) && iso > max) return true;
    return false;
  }

  function renderDays(viewYear, viewMonth, selectedIso, todIso, min, max) {
    const wkHtml = weekdaysShort()
      .map((lbl, i) => `<div class="mdp-weekday${i >= 5 ? ' is-weekend' : ''}">${esc(lbl)}</div>`)
      .join('');
    const first = new Date(Date.UTC(viewYear, viewMonth, 1));
    const offset = (first.getUTCDay() + 6) % 7;
    const start = new Date(Date.UTC(viewYear, viewMonth, 1 - offset));
    const cells = [];
    for (let i = 0; i < 42; i += 1) {
      const d = new Date(start.getTime() + i * 86400000);
      const y = d.getUTCFullYear(), m = d.getUTCMonth(), day = d.getUTCDate();
      const iso = toIso(y, m, day);
      const cls = ['mdp-day'];
      if (m !== viewMonth) cls.push('is-outside');
      if (i % 7 >= 5) cls.push('is-weekend');
      if (iso === todIso) cls.push('is-today');
      if (iso === selectedIso) cls.push('is-selected');
      const disabled = isOutOfBounds(iso, min, max);
      if (disabled) cls.push('is-disabled');
      cells.push(`<button type="button" class="${cls.join(' ')}" data-mdp-date="${iso}"${disabled ? ' disabled' : ''}>${day}</button>`);
    }
    return `<div class="mdp-weekdays">${wkHtml}</div><div class="mdp-days">${cells.join('')}</div>`;
  }

  function renderMonths(viewYear, selectedIso, todIso) {
    const sel = parseIso(selectedIso);
    const tod = parseIso(todIso);
    const cells = MONTHS_ABBR.map((lbl, m) => {
      const cls = ['mdp-cell-btn'];
      if (tod && tod.year === viewYear && tod.month === m) cls.push('is-current');
      if (sel && sel.year === viewYear && sel.month === m) cls.push('is-selected');
      return `<button type="button" class="${cls.join(' ')}" data-mdp-month="${m}">${esc(lbl)}</button>`;
    }).join('');
    return `<div class="mdp-grid-panel">${cells}</div>`;
  }

  function renderYears(viewYear, selectedIso, todIso) {
    const sel = parseIso(selectedIso);
    const tod = parseIso(todIso);
    const startYear = Math.floor(viewYear / 12) * 12;
    const cells = Array.from({ length: 12 }, (_, idx) => {
      const y = startYear + idx;
      const cls = ['mdp-cell-btn'];
      if (tod && tod.year === y) cls.push('is-current');
      if (sel && sel.year === y) cls.push('is-selected');
      return `<button type="button" class="${cls.join(' ')}" data-mdp-year="${y}">${y}</button>`;
    }).join('');
    return `<div class="mdp-grid-panel">${cells}</div>`;
  }

  function buildPopoverHtml({ view, viewYear, viewMonth, selectedIso, todIso, min, max, required }) {
    const L = labels();
    const titleText = view === 'days'
      ? `${monthsFull()[viewMonth]} ${viewYear}`
      : view === 'months'
        ? String(viewYear)
        : `${Math.floor(viewYear / 12) * 12} – ${Math.floor(viewYear / 12) * 12 + 11}`;
    const prevLabel = view === 'days' ? L.prevMonth : view === 'months' ? L.prevYear : L.prevYears;
    const nextLabel = view === 'days' ? L.nextMonth : view === 'months' ? L.nextYear : L.nextYears;
    const bodyHtml = view === 'days'
      ? renderDays(viewYear, viewMonth, selectedIso, todIso, min, max)
      : view === 'months'
        ? renderMonths(viewYear, selectedIso, todIso)
        : renderYears(viewYear, selectedIso, todIso);
    const clearHtml = required
      ? ''
      : `<button type="button" class="mdp-clear-btn" data-mdp-action="clear">${esc(L.clear)}</button>`;
    const quickItems = [
      { delta: -1, label: L.yesterday, cls: 'mdp-quick-btn' },
      { delta: 0, label: L.today, cls: 'mdp-quick-btn is-primary' },
      { delta: 1, label: L.tomorrow, cls: 'mdp-quick-btn' },
    ];
    const quickHtml = quickItems.map((item) => {
      const qDisabled = isOutOfBounds(addDays(todIso, item.delta), min, max);
      return `<button type="button" class="${item.cls}${qDisabled ? ' is-disabled' : ''}" data-mdp-quick="${item.delta}"${qDisabled ? ' disabled aria-disabled="true"' : ''}>${esc(item.label)}</button>`;
    }).join('');

    return `
      <div class="mdp-header">
        <button type="button" class="mdp-nav-btn" data-mdp-action="prev" aria-label="${esc(prevLabel)}">${CHEV_LEFT}</button>
        <button type="button" class="mdp-title-btn" data-mdp-action="cycle-view" aria-expanded="${view !== 'days'}">
          <span>${esc(titleText)}</span>${CHEV_DOWN}
        </button>
        <button type="button" class="mdp-nav-btn" data-mdp-action="next" aria-label="${esc(nextLabel)}">${CHEV_RIGHT}</button>
      </div>
      ${bodyHtml}
      <div class="mdp-footer">
        <div class="mdp-quick-group">${quickHtml}</div>
        ${clearHtml}
      </div>
    `;
  }

  return { labels, todayIso, parseIso, toIso, addDays, isOutOfBounds, buildPopoverHtml };
})();
