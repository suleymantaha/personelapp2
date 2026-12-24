// Nizam Standalone v2 — App Router, Brand Topbar, Modal & Toast Host
window.NizamApp = (() => {
  const ST = window.NizamStore;
  const DOM = window.NizamDomain;

  const historyStack = [];
  let current = { route: 'dashboard', params: {} };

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
    const host = document.getElementById('modal-host');
    if (host) host.innerHTML = '';
  }

  function openModal(title, bodyHtml, onBind, large = false) {
    const host = document.getElementById('modal-host');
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
    host.querySelector('#m-bg').onclick = (e) => { if (e.target.id === 'm-bg') closeModal(); };
    if (onBind) onBind(host.querySelector('#m-body'));
  }

  function renderTopbar() {
    const lastIso = ST.getPref('nizam_last_backup_iso', null);
    const fresh = lastIso && ((Date.now() - new Date(lastIso).getTime()) / 86400000) <= 7;
    const pill = document.getElementById('btn-top-backup');
    if (pill) {
      pill.className = `btn btn-sm ${fresh ? 'btn-ok' : 'btn-warn'}`;
      pill.textContent = fresh ? '✓ Yedek' : '💾 Yedek Al';
    }
    const sub = document.getElementById('brand-sub');
    if (sub) sub.textContent = `${DOM.fmtDateTr(DOM.todayIso())} · Yönetici`;
  }

  function renderCurrent() {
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

    window.scrollTo(0, 0);
  }

  function go(route, params = {}) {
    if (current.route !== route || JSON.stringify(current.params) !== JSON.stringify(params)) {
      historyStack.push(current);
      if (historyStack.length > 30) historyStack.shift();
    }
    current = { route, params };
    renderCurrent();
  }

  function back() {
    current = historyStack.pop() || { route: 'dashboard', params: {} };
    renderCurrent();
  }

  function boot() {
    ST.load();
    ST.setTheme(ST.getTheme());
    const api = { go, back, refresh: renderCurrent, toast, openModal, closeModal };
    document.getElementById('btn-brand-home')?.addEventListener('click', () => { historyStack.length = 0; go('dashboard'); });
    document.getElementById('btn-top-backup')?.addEventListener('click', () => window.NizamModals.openBackup(api));
    document.getElementById('btn-top-settings')?.addEventListener('click', () => window.NizamModals.openSettings(api));
    window.addEventListener('resize', () => { if (current.route === 'monthly-matrix') renderCurrent(); });
    renderCurrent();
  }

  document.addEventListener('DOMContentLoaded', boot);
  return { go, back, refresh: renderCurrent, toast, openModal, closeModal };
})();
