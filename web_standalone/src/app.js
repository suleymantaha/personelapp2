window.NizamApp = (() => {
  const ui = {};
  let currentRoute = 'dashboard';

  function esc(v) {
    return String(v ?? '')
      .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;').replace(/'/g, '&#39;');
  }

  function toast(text, type = 'info') {
    const host = document.getElementById('toast-host');
    if (!host) return;
    const el = document.createElement('div');
    el.className = `toast ${type}`;
    el.textContent = text;
    host.appendChild(el);
    setTimeout(() => el.remove(), 3400);
  }

  function closeModal() {
    const host = document.getElementById('modal-host');
    if (host) host.innerHTML = '';
  }

  function openModal(title, bodyHtml, onBind) {
    const host = document.getElementById('modal-host');
    if (!host) return;
    host.innerHTML = `
      <div class="modal-backdrop" id="modal-backdrop">
        <div class="modal" role="dialog" aria-modal="true">
          <div class="row-between mb-12">
            <h3 style="margin:0">${esc(title)}</h3>
            <button class="btn btn-sm" data-close-modal>✕</button>
          </div>
          ${bodyHtml}
        </div>
      </div>
    `;
    const modal = host.querySelector('.modal');
    host.querySelectorAll('[data-close-modal]').forEach((b) => b.addEventListener('click', closeModal));
    host.querySelector('#modal-backdrop').addEventListener('click', (e) => {
      if (e.target.id === 'modal-backdrop') closeModal();
    });
    if (onBind) onBind(modal);
  }

  function navigate(route) {
    currentRoute = window.NizamViews[route] ? route : 'dashboard';
    render();
  }

  function render() {
    const root = document.getElementById('app-root');
    if (!root) return;
    const themeBtn = document.getElementById('btn-theme');
    if (themeBtn) {
      themeBtn.textContent = window.NizamStore.getTheme() === 'dark' ? '☀ Açık Tema' : '🌙 Koyu Tema';
    }
    const view = window.NizamViews[currentRoute] || window.NizamViews.dashboard;
    view(root, api);
  }

  function init() {
    window.NizamStore.load();
    window.NizamStore.setTheme(window.NizamStore.getTheme());
    document.getElementById('btn-brand-home')?.addEventListener('click', () => navigate('dashboard'));
    document.getElementById('btn-top-backup')?.addEventListener('click', () => navigate('backup'));
    document.getElementById('btn-theme')?.addEventListener('click', () => {
      const next = window.NizamStore.getTheme() === 'dark' ? 'light' : 'dark';
      window.NizamStore.setTheme(next);
      render();
    });
    document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeModal(); });
    render();
  }

  const api = { ui, esc, toast, openModal, closeModal, navigate, render, init };
  return api;
})();

document.addEventListener('DOMContentLoaded', () => window.NizamApp.init());
