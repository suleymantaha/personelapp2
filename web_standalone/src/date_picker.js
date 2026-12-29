// Nizam Standalone v2 — Modern Custom Date Picker Popover Controller
window.NizamDatePicker = (() => {
  const G = window.NizamDatePickerGrid;

  let popover = null;
  let activeInput = null;
  let openedValue = '';
  let view = 'days';
  let viewYear = 2026;
  let viewMonth = 0;
  let initialized = false;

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
    if (iso && G.isOutOfBounds(iso, activeInput.min || '', activeInput.max || '')) return;
    const valueChanged = activeInput.value !== iso;
    activeInput.value = iso;
    if (valueChanged) {
      activeInput.dispatchEvent(new Event('input', { bubbles: true }));
    }
    if (closeAfter) {
      const prev = activeInput;
      const shouldDispatchChange = iso !== openedValue;
      openedValue = iso;
      close();
      if (shouldDispatchChange) {
        prev.dispatchEvent(new Event('change', { bubbles: true }));
      }
      if (document.contains(prev)) prev.focus();
    }
  }

  function render() {
    if (!popover || !activeInput) return;
    const selectedIso = G.parseIso(activeInput.value) ? activeInput.value : '';
    const todIso = G.todayIso();
    popover.innerHTML = G.buildPopoverHtml({
      view, viewYear, viewMonth, selectedIso, todIso,
      min: activeInput.min || '', max: activeInput.max || '', required: activeInput.required,
    });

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
      if (btn.dataset.mdpQuick !== undefined) { commitValue(G.addDays(todIso, Number(btn.dataset.mdpQuick)), true); }
    };
    reposition();
  }

  function open(input) {
    close();
    activeInput = input;
    openedValue = input.value || '';
    view = 'days';
    const parsed = G.parseIso(input.value) || G.parseIso(G.todayIso());
    viewYear = parsed.year;
    viewMonth = parsed.month;

    const el = document.createElement('div');
    el.className = 'mdp-popover';
    el.setAttribute('role', 'dialog');
    el.setAttribute('aria-label', G.labels().dialogLabel);
    el.dataset.mdpFor = input.id || '';
    el.addEventListener('mousedown', (ev) => ev.preventDefault());

    const host = input.closest('dialog[open]') || document.body;
    host.appendChild(el);
    popover = el;
    render();
    reposition();
    requestAnimationFrame(() => el.classList.add('is-open'));
  }

  function handleKeydown(e) {
    if (popover && e.key === 'Escape') {
      e.preventDefault();
      e.stopPropagation();
      const prev = activeInput;
      close();
      if (prev && document.contains(prev)) prev.focus();
      return;
    }
    if (isDateInput(e.target)) {
      if (popover && activeInput === e.target && e.key === 'Enter') {
        e.preventDefault();
        const cur = G.parseIso(activeInput.value) ? activeInput.value : '';
        if (cur) commitValue(cur, true);
        else close();
        return;
      }
      if (e.key === ' ' || e.key === 'Enter' || e.key === 'F4' || (e.altKey && e.key === 'ArrowDown')) {
        e.preventDefault();
        open(e.target);
        return;
      }
    }
    if (!popover || !activeInput || view !== 'days') return;
    if (e.target !== activeInput && (!(e.target instanceof Node) || !popover.contains(e.target))) return;

    const deltas = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -7, ArrowDown: 7 };
    if (e.key in deltas) {
      e.preventDefault();
      const base = G.parseIso(activeInput.value) ? activeInput.value : G.todayIso();
      const next = G.addDays(base, deltas[e.key]);
      if (!G.isOutOfBounds(next, activeInput.min || '', activeInput.max || '')) {
        commitValue(next, false);
        const p = G.parseIso(next);
        if (p) { viewYear = p.year; viewMonth = p.month; render(); }
      }
    } else if (e.key === 'Home') {
      e.preventDefault();
      const firstDay = G.toIso(viewYear, viewMonth, 1);
      if (!G.isOutOfBounds(firstDay, activeInput.min || '', activeInput.max || '')) {
        commitValue(firstDay, false);
        render();
      }
    } else if (e.key === 'End') {
      e.preventDefault();
      const lastDay = G.toIso(viewYear, viewMonth + 1, 0);
      if (!G.isOutOfBounds(lastDay, activeInput.min || '', activeInput.max || '')) {
        commitValue(lastDay, false);
        render();
      }
    } else if (e.key === 'PageUp') {
      e.preventDefault(); shiftMonth(-1);
    } else if (e.key === 'PageDown') {
      e.preventDefault(); shiftMonth(1);
    } else if (e.key === 'Enter') {
      e.preventDefault();
      const cur = G.parseIso(activeInput.value) ? activeInput.value : '';
      if (cur) commitValue(cur, true);
      else close();
    }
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

    document.addEventListener('keydown', handleKeydown, true);

    document.addEventListener('input', (e) => {
      if (!popover || e.target !== activeInput) return;
      const p = G.parseIso(activeInput.value);
      if (p) { viewYear = p.year; viewMonth = p.month; render(); }
    }, true);

    window.addEventListener('resize', reposition);
    window.addEventListener('scroll', reposition, true);
  }

  return { init, open, close };
})();
