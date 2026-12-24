// Nizam Standalone v2 — Modern Custom Date Picker Popover
window.NizamDatePicker = (() => {
  const ISO_RE = /^(\d{4})-(\d{2})-(\d{2})$/;
  const CHEV_LEFT = '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="15 18 9 12 15 6"/></svg>';
  const CHEV_RIGHT = '<svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="9 18 15 12 9 6"/></svg>';
  const CHEV_DOWN = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="6 9 12 15 18 9"/></svg>';

  const MONTH_SHORT_FMT = new Intl.DateTimeFormat('tr-TR', { month: 'short', timeZone: 'UTC' });
  const MONTHS_ABBR = Array.from({ length: 12 }, (_, m) => {
    const raw = MONTH_SHORT_FMT.format(new Date(Date.UTC(2026, m, 1)));
    return raw.charAt(0).toLocaleUpperCase('tr-TR') + raw.slice(1);
  });

  let popover = null;
  let activeInput = null;
  let view = 'days';
  let viewYear = 2026;
  let viewMonth = 0;
  let initialized = false;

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
    const y = now.getFullYear();
    const m = String(now.getMonth() + 1).padStart(2, '0');
    const d = String(now.getDate()).padStart(2, '0');
    return `${y}-${m}-${d}`;
  }

  function parseIso(iso) {
    const m = ISO_RE.exec(String(iso || '').trim());
    if (!m) return null;
    const year = Number(m[1]);
    const month = Number(m[2]) - 1;
    const day = Number(m[3]);
    const d = new Date(Date.UTC(year, month, day));
    if (d.getUTCFullYear() !== year || d.getUTCMonth() !== month || d.getUTCDate() !== day) return null;
    return { year, month, day };
  }

  function toIso(year, month, day) {
    const d = new Date(Date.UTC(year, month, day));
    const y = d.getUTCFullYear();
    const m = String(d.getUTCMonth() + 1).padStart(2, '0');
    const dd = String(d.getUTCDate()).padStart(2, '0');
    return `${y}-${m}-${dd}`;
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

  function isDateInput(el) {
    return (
      el instanceof HTMLInputElement &&
      el.type === 'date' &&
      !el.disabled &&
      !el.readOnly &&
      el.dataset.nativeDate !== 'true'
    );
  }

  function close() {
    if (popover) {
      popover.remove();
      popover = null;
    }
    activeInput = null;
  }

  function reposition() {
    if (!popover || !activeInput) return;
    if (!document.contains(activeInput)) {
      close();
      return;
    }
    const rect = activeInput.getBoundingClientRect();
    const popRect = popover.getBoundingClientRect();
    const pad = 8;
    const width = popRect.width || 296;
    const height = popRect.height || 340;

    let left = rect.left;
    if (left + width > window.innerWidth - pad) {
      left = Math.max(pad, window.innerWidth - width - pad);
    }
    let top = rect.bottom + 6;
    if (top + height > window.innerHeight - pad && rect.top - height - 6 >= pad) {
      top = rect.top - height - 6;
    }
    if (top + height > window.innerHeight - pad) {
      top = Math.max(pad, window.innerHeight - height - pad);
    }
    popover.style.left = `${Math.round(left)}px`;
    popover.style.top = `${Math.round(top)}px`;
  }

  function shiftMonth(delta) {
    const d = new Date(Date.UTC(viewYear, viewMonth + delta, 1));
    viewYear = d.getUTCFullYear();
    viewMonth = d.getUTCMonth();
    render();
  }

  function commitValue(iso, closeAfter) {
    if (!activeInput) return;
    if (iso && isOutOfBounds(iso, activeInput.min || '', activeInput.max || '')) return;
    const changed = activeInput.value !== iso;
    activeInput.value = iso;
    if (changed) {
      activeInput.dispatchEvent(new Event('input', { bubbles: true }));
      activeInput.dispatchEvent(new Event('change', { bubbles: true }));
    }
    if (closeAfter) {
      const prev = activeInput;
      close();
      if (document.contains(prev)) prev.focus();
    }
  }

  function renderDays(selectedIso, todIso, min, max) {
    const wkHtml = weekdaysShort()
      .map((lbl, i) => `<div class="mdp-weekday${i >= 5 ? ' is-weekend' : ''}">${lbl}</div>`)
      .join('');
    const first = new Date(Date.UTC(viewYear, viewMonth, 1));
    const offset = (first.getUTCDay() + 6) % 7;
    const start = new Date(Date.UTC(viewYear, viewMonth, 1 - offset));
    const cells = [];
    for (let i = 0; i < 42; i += 1) {
      const d = new Date(start.getTime() + i * 86400000);
      const y = d.getUTCFullYear();
      const m = d.getUTCMonth();
      const day = d.getUTCDate();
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

  function renderMonths(selectedIso, todIso) {
    const sel = parseIso(selectedIso);
    const tod = parseIso(todIso);
    const cells = MONTHS_ABBR.map((lbl, m) => {
      const cls = ['mdp-cell-btn'];
      if (tod && tod.year === viewYear && tod.month === m) cls.push('is-current');
      if (sel && sel.year === viewYear && sel.month === m) cls.push('is-selected');
      return `<button type="button" class="${cls.join(' ')}" data-mdp-month="${m}">${lbl}</button>`;
    }).join('');
    return `<div class="mdp-grid-panel">${cells}</div>`;
  }

  function renderYears(selectedIso, todIso) {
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

  function render() {
    if (!popover || !activeInput) return;
    const L = labels();
    const selectedIso = parseIso(activeInput.value) ? activeInput.value : '';
    const todIso = todayIso();
    const min = activeInput.min || '';
    const max = activeInput.max || '';

    const titleText =
      view === 'days'
        ? `${monthsFull()[viewMonth]} ${viewYear}`
        : view === 'months'
          ? String(viewYear)
          : `${Math.floor(viewYear / 12) * 12} – ${Math.floor(viewYear / 12) * 12 + 11}`;

    const prevLabel = view === 'days' ? L.prevMonth : view === 'months' ? L.prevYear : L.prevYears;
    const nextLabel = view === 'days' ? L.nextMonth : view === 'months' ? L.nextYear : L.nextYears;
    const bodyHtml =
      view === 'days'
        ? renderDays(selectedIso, todIso, min, max)
        : view === 'months'
          ? renderMonths(selectedIso, todIso)
          : renderYears(selectedIso, todIso);

    const clearHtml = activeInput.required
      ? ''
      : `<button type="button" class="mdp-clear-btn" data-mdp-action="clear">${L.clear}</button>`;

    popover.innerHTML = `
      <div class="mdp-header">
        <button type="button" class="mdp-nav-btn" data-mdp-action="prev" aria-label="${prevLabel}">${CHEV_LEFT}</button>
        <button type="button" class="mdp-title-btn" data-mdp-action="cycle-view" aria-expanded="${view !== 'days'}">
          <span>${titleText}</span>${CHEV_DOWN}
        </button>
        <button type="button" class="mdp-nav-btn" data-mdp-action="next" aria-label="${nextLabel}">${CHEV_RIGHT}</button>
      </div>
      ${bodyHtml}
      <div class="mdp-footer">
        <div class="mdp-quick-group">
          <button type="button" class="mdp-quick-btn" data-mdp-quick="-1">${L.yesterday}</button>
          <button type="button" class="mdp-quick-btn is-primary" data-mdp-quick="0">${L.today}</button>
          <button type="button" class="mdp-quick-btn" data-mdp-quick="1">${L.tomorrow}</button>
        </div>
        ${clearHtml}
      </div>
    `;

    popover.onclick = (e) => {
      const btn = e.target && e.target.closest ? e.target.closest('button') : null;
      if (!btn || btn.disabled) return;
      const action = btn.dataset.mdpAction;
      if (action === 'prev') {
        if (view === 'days') shiftMonth(-1);
        else { viewYear -= view === 'months' ? 1 : 12; render(); }
        return;
      }
      if (action === 'next') {
        if (view === 'days') shiftMonth(1);
        else { viewYear += view === 'months' ? 1 : 12; render(); }
        return;
      }
      if (action === 'cycle-view') {
        view = view === 'days' ? 'months' : view === 'months' ? 'years' : 'days';
        render();
        return;
      }
      if (action === 'clear') { commitValue('', true); return; }
      if (btn.dataset.mdpDate) { commitValue(btn.dataset.mdpDate, true); return; }
      if (btn.dataset.mdpMonth !== undefined) { viewMonth = Number(btn.dataset.mdpMonth); view = 'days'; render(); return; }
      if (btn.dataset.mdpYear !== undefined) { viewYear = Number(btn.dataset.mdpYear); view = 'months'; render(); return; }
      if (btn.dataset.mdpQuick !== undefined) { commitValue(addDays(todIso, Number(btn.dataset.mdpQuick)), true); }
    };
    reposition();
  }

  function open(input) {
    close();
    activeInput = input;
    view = 'days';
    const parsed = parseIso(input.value) || parseIso(todayIso());
    viewYear = parsed.year;
    viewMonth = parsed.month;

    const el = document.createElement('div');
    el.className = 'mdp-popover';
    el.setAttribute('role', 'dialog');
    el.setAttribute('aria-label', labels().dialogLabel);
    el.dataset.mdpFor = input.id || '';
    el.addEventListener('mousedown', (ev) => ev.preventDefault());

    const host = input.closest('dialog[open]') || document.body;
    host.appendChild(el);
    popover = el;
    render();
    reposition();
    requestAnimationFrame(() => el.classList.add('is-open'));
  }

  function init() {
    if (initialized) return;
    initialized = true;

    document.addEventListener('click', (e) => {
      if (popover && e.target instanceof Node && popover.contains(e.target)) return;
      if (isDateInput(e.target)) {
        e.preventDefault();
        if (activeInput === e.target && popover) { close(); return; }
        e.target.focus();
        open(e.target);
        return;
      }
      if (popover) close();
    }, true);

    document.addEventListener('keydown', (e) => {
      if (popover && e.key === 'Escape') {
        e.preventDefault();
        e.stopPropagation();
        const prev = activeInput;
        close();
        if (prev && document.contains(prev)) prev.focus();
        return;
      }
      if (isDateInput(e.target)) {
        if (e.key === ' ' || e.key === 'Enter' || e.key === 'F4' || (e.altKey && e.key === 'ArrowDown')) {
          e.preventDefault();
          open(e.target);
          return;
        }
      }
      if (!popover || !activeInput || view !== 'days') return;
      if (e.target instanceof Node && !popover.contains(e.target)) return;

      const deltas = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -7, ArrowDown: 7 };
      if (e.key in deltas) {
        e.preventDefault();
        const base = parseIso(activeInput.value) ? activeInput.value : todayIso();
        const next = addDays(base, deltas[e.key]);
        commitValue(next, false);
        const p = parseIso(next);
        if (p) { viewYear = p.year; viewMonth = p.month; render(); }
      } else if (e.key === 'PageUp') {
        e.preventDefault(); shiftMonth(-1);
      } else if (e.key === 'PageDown') {
        e.preventDefault(); shiftMonth(1);
      } else if (e.key === 'Enter') {
        e.preventDefault(); close();
      }
    }, true);

    document.addEventListener('input', (e) => {
      if (!popover || e.target !== activeInput) return;
      const p = parseIso(activeInput.value);
      if (p) { viewYear = p.year; viewMonth = p.month; render(); }
    }, true);

    window.addEventListener('resize', reposition);
    window.addEventListener('scroll', reposition, true);
  }

  return { init, open, close };
})();
