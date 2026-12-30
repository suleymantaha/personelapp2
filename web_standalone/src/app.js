// Nizam Standalone v2 — App Router, Brand Topbar, Modal & Toast Host
window.NizamApp = (() => {
  const ST = window.NizamStore;
  const DOM = window.NizamDomain;

  const historyStack = [];
  let current = { route: 'dashboard', params: {} };

  const VALID_ROUTES = new Set([
    'dashboard', 'activity-form', 'activity-archive', 'activity-detail',
    'roster-output', 'monthly-batch', 'daily-batch', 'monthly-matrix',
    'team-analytics', 'watch-roster', 'temgundrap', 'personnel', 'pending-approvals',
  ]);

  function parseHashRoute(hashStr) {
    const raw = String(hashStr || '').replace(/^#/, '').trim();
    if (!raw) return null;
    const sp = new URLSearchParams(raw.startsWith('?') ? raw.slice(1) : raw);
    const view = sp.get('view');
    if (!view) return null;
    if (view === 'squad') {
      return { route: 'personnel', params: { squadName: sp.get('name') || '' } };
    }
    if (!VALID_ROUTES.has(view)) return null;
    const params = {};
    if (view === 'personnel') params.squadName = sp.get('name') || '';
    if (sp.get('tab')) params.tab = sp.get('tab');
    if (sp.get('action')) params.action = sp.get('action');
    if (sp.get('name')) params.squadName = sp.get('name');
    const rawDate = sp.get('date');
    if (rawDate && DOM.isValidIsoDate(rawDate)) params.date = rawDate;
    const rawImportDate = sp.get('importDate');
    if (rawImportDate && DOM.isValidIsoDate(rawImportDate)) params.importDate = rawImportDate;
    const rawActId = Number(sp.get('activityId'));
    if (Number.isInteger(rawActId) && rawActId > 0) params.activityId = rawActId;
    const rawYm = sp.get('ym');
    if (rawYm && DOM.isValidYm(rawYm)) params.ym = rawYm;
    if (sp.get('format')) params.format = sp.get('format');
    if (sp.get('template')) { params.template = sp.get('template'); params._fresh = true; }
    return { route: view, params };
  }

  function toast(text, type = 'ok') {
    const host = document.getElementById('toast-host');
    if (!host) return;
    const el = document.createElement('div');
    el.className = `toast ${type}`;
    el.textContent = text;
    host.appendChild(el);
    setTimeout(() => el.remove(), 3200);
  }

  function closeModal() {
    window.NizamDatePicker?.close?.();
    const host = document.getElementById('modal-host');
    if (host) host.innerHTML = '';
  }

  function openModal(title, bodyHtml, onBind, large = false) {
    const host = document.getElementById('modal-host');
    if (!host) return;
    host.innerHTML = `<div class="modal-backdrop" id="m-bg">
      <div class="modal-box ${large ? 'modal-lg' : ''}">
        <div class="modal-hdr">
          <h2 class="modal-title">${DOM.esc(title)}</h2>
          <button class="btn btn-sm btn-icon" id="m-close">✕</button>
        </div>
        <div id="m-body">${bodyHtml}</div>
      </div>
    </div>`;
    host.querySelector('#m-close').onclick = closeModal;
    const bg = host.querySelector('#m-bg');
    let downOnBg = false;
    bg.onmousedown = (e) => { downOnBg = e.target.id === 'm-bg'; };
    bg.onclick = (e) => { if (downOnBg && e.target.id === 'm-bg') closeModal(); downOnBg = false; };
    if (onBind) onBind(host.querySelector('#m-body'));
  }

  const CHECK_SVG = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="20 6 9 17 4 12"/></svg>';
  const SAVE_SVG = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>';

  function renderTopbar() {
    const suite = window.NizamI18n.SUITE;
    const lastIso = ST.getPref('nizam_last_backup_iso', null);
    const fresh = lastIso && ((Date.now() - new Date(lastIso).getTime()) / 86400000) <= 7;
    const pill = document.getElementById('btn-top-backup');
    if (pill) {
      pill.className = `btn btn-sm ${fresh ? 'btn-ok' : 'btn-warn'}`;
      pill.innerHTML = `${fresh ? CHECK_SVG : SAVE_SVG}<span>${DOM.esc(fresh ? suite.backupFresh : suite.backupTake)}</span>`;
    }
    const sub = document.getElementById('brand-sub');
    if (sub) sub.textContent = `${DOM.fmtDateTr(DOM.todayIso())} · ${suite.adminRoleLabel}`;
    const activeSuite = ST.getSuiteTheme();
    document.querySelectorAll('[data-suite-sw]').forEach((btn) => {
      const active = btn.getAttribute('data-suite-sw') === activeSuite;
      btn.classList.toggle('is-active', active);
      btn.setAttribute('aria-pressed', active ? 'true' : 'false');
    });
  }

  function renderCurrent(opts = {}) {
    renderTopbar();
    const root = document.getElementById('app-root');
    if (!root) return;
    const { route, params } = current;
    root.className = (route === 'monthly-matrix' || route === 'team-analytics')
      ? 'container container-wide no-print' : 'container no-print';

    const api = { go, back, refresh: renderCurrent, toast, openModal, closeModal };
    if (route === 'dashboard') window.NizamViewDashboard.render(root, api);
    else if (route === 'activity-form') window.NizamViewActivityForm.render(root, api, params);
    else if (route === 'activity-archive') window.NizamViewArchive.renderArchive(root, api, params);
    else if (route === 'activity-detail') window.NizamViewArchive.renderDetail(root, api, params);
    else if (route === 'roster-output') window.NizamViewOutput.renderOutput(root, api, params);
    else if (route === 'monthly-batch') window.NizamViewOutput.renderMonthlyBatch(root, api, params);
    else if (route === 'daily-batch') window.NizamViewOutput.renderDailyBatch(root, api, params);
    else if (route === 'monthly-matrix') window.NizamViewMatrix.render(root, api, params);
    else if (route === 'team-analytics') window.NizamViewAnalytics.renderAnalytics(root, api, params);
    else if (route === 'watch-roster') window.NizamViewAnalytics.renderWatchRoster(root, api, params);
    else if (route === 'temgundrap') window.NizamViewTemgundrap.render(root, api, params);
    else if (route === 'personnel') window.NizamViewPersonnel.render(root, api, params);
    else if (route === 'pending-approvals') window.NizamModals.renderPendingApprovals(root, api);
    else window.NizamViewDashboard.render(root, api);

    if (!opts.preserveScroll) window.scrollTo(0, 0);
  }

  function go(route, params = {}) {
    window.NizamDatePicker?.close?.();
    if (current.route === 'temgundrap' && route !== 'temgundrap') {
      window.NizamViewTemgundrap?.reset?.();
    }
    if (current.route !== route || JSON.stringify(current.params) !== JSON.stringify(params)) {
      historyStack.push(current);
      if (historyStack.length > DOM.RULES.MAX_HISTORY_STACK) historyStack.shift();
    }
    current = { route, params };
    renderCurrent();
  }

  function back() {
    window.NizamDatePicker?.close?.();
    const next = historyStack.pop() || { route: 'dashboard', params: {} };
    if (current.route === 'temgundrap' && next.route !== 'temgundrap') {
      window.NizamViewTemgundrap?.reset?.();
    }
    current = next;
    renderCurrent();
  }

  function boot() {
    if (!window.name) window.name = window.NizamI18n.SUITE.windowName;
    ST.onStorageError = () => toast(window.NizamI18n.msg.storageQuotaError, 'err');
    ST.load();
    if (ST.getCorruptBackup()) {
      toast(window.NizamI18n.msg.corruptStorageRescued, 'err');
    }
    ST.syncFromSuiteStorage();
    const api = { go, back, refresh: renderCurrent, toast, openModal, closeModal };
    document.getElementById('btn-brand-home')?.addEventListener('click', () => { historyStack.length = 0; go('dashboard'); });
    document.getElementById('btn-top-backup')?.addEventListener('click', () => window.NizamModals.openBackup(api));
    document.getElementById('btn-top-settings')?.addEventListener('click', () => window.NizamModals.openSettings(api));
    document.querySelectorAll('[data-suite-sw]').forEach((btn) => {
      btn.addEventListener('click', () => {
        ST.setSuiteTheme(btn.getAttribute('data-suite-sw'));
        renderCurrent();
      });
    });
    const syncExternalTheme = () => {
      if (ST.syncFromSuiteStorage()) renderCurrent();
    };
    window.addEventListener('storage', (e) => {
      const suite = window.NizamI18n.SUITE;
      if ((e.key === suite.themeKey || e.key === suite.portalLegacyThemeKey) && e.newValue) {
        ST.setSuiteTheme(e.newValue, { persistSuite: false });
        renderCurrent();
      }
    });
    window.addEventListener('focus', syncExternalTheme);
    window.addEventListener('pageshow', syncExternalTheme);
    document.addEventListener('visibilitychange', () => {
      if (document.visibilityState === 'visible') syncExternalTheme();
    });
    let resizeTimer = null;
    window.addEventListener('resize', () => {
      if (current.route !== 'monthly-matrix') return;
      clearTimeout(resizeTimer);
      resizeTimer = setTimeout(() => {
        if (current.route === 'monthly-matrix') renderCurrent({ preserveScroll: true });
      }, 150);
    });
    document.addEventListener('keydown', (e) => {
      if (e.key !== 'Escape') return;
      if (document.querySelector('.mdp-popover')) return;
      const host = document.getElementById('modal-host');
      if (host && host.querySelector('#m-bg, .modal-backdrop')) {
        e.preventDefault();
        closeModal();
      }
    });
    if (window.NizamDatePicker) window.NizamDatePicker.init();
    const initialTarget = parseHashRoute(window.location.hash);
    if (initialTarget) current = initialTarget;
    window.addEventListener('hashchange', () => {
      const target = parseHashRoute(window.location.hash);
      if (target) {
        closeModal();
        go(target.route, target.params);
      }
    });
    renderCurrent();
  }

  document.addEventListener('DOMContentLoaded', boot);
  return { go, back, refresh: renderCurrent, toast, openModal, closeModal };
})();
