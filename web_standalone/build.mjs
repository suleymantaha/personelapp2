import fs from 'node:fs';
import path from 'node:path';

const SRC = path.resolve('web_standalone', 'src');
const DIST_DIR = path.resolve('web_standalone', 'dist');
const OUT = path.join(DIST_DIR, 'nizam.html');

const JS_ORDER = [
  'i18n.js',
  'sha256.js',
  'backup_codec.js',
  'domain_rules.js',
  'store.js',
  'matrix_engine.js',
  'roster_engine.js',
  'roster_exporters.js',
  'bulk_parser.js',
  'views_dashboard.js',
  'views_activity_form.js',
  'views_archive_export.js',
  'views_archive.js',
  'views_output.js',
  'views_batch.js',
  'views_personnel_modals.js',
  'views_personnel.js',
  'views_matrix_x.js',
  'views_matrix_bulk.js',
  'views_matrix.js',
  'views_analytics.js',
  'views_temgundrap.js',
  'views_modals.js',
  'date_picker.js',
  'app.js',
];

const css = [
  fs.readFileSync(path.join(SRC, 'styles.css'), 'utf8'),
  fs.readFileSync(path.join(SRC, 'styles_suite.css'), 'utf8'),
  fs.readFileSync(path.join(SRC, 'styles_datepicker.css'), 'utf8'),
].join('\n\n');

const scripts = JS_ORDER.map((file) => {
  const code = fs.readFileSync(path.join(SRC, file), 'utf8').replace(/<\/script>/gi, '<\\/script>');
  return `/* === ${file} === */\n${code}`;
}).join('\n\n');

const html = `<!DOCTYPE html>
<html lang="tr" data-theme="obsidian">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <meta name="color-scheme" content="dark light" />
  <title>Nizam — Çevrimdışı Tek Dosya Kurum Sürümü</title>
  <script>
    (function () {
      try {
        if (!window.name) window.name = "nizam_app";
        var s = localStorage.getItem("birlik_suite_theme") || localStorage.getItem("nizam_standalone_theme");
        if (s === "obsidian" || s === "tactical" || s === "light" || s === "warm") {
          document.documentElement.setAttribute("data-theme", s);
          return;
        }
        var raw = localStorage.getItem("nizam_standalone_state_v2") || localStorage.getItem("nizam_standalone_state_v1");
        if (raw) {
          var st = JSON.parse(raw);
          var mode = st && st.preferences && st.preferences.app_theme_mode === "dark" ? "obsidian" : "light";
          document.documentElement.setAttribute("data-theme", mode);
          return;
        }
      } catch (e) {}
      document.documentElement.setAttribute(
        "data-theme",
        window.matchMedia && window.matchMedia("(prefers-color-scheme: light)").matches ? "light" : "obsidian"
      );
    })();
  </script>
  <style>
${css}
  </style>
</head>
<body>
  <div class="flag-stripe no-print"></div>
  <header class="topbar no-print">
    <div class="topbar-inner">
      <div class="brand" id="btn-brand-home">
        <div class="brand-emblem" aria-hidden="true">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
        </div>
        <div>
          <div class="brand-title">Nizam</div>
          <div class="brand-sub" id="brand-sub">Yönetici</div>
        </div>
      </div>
      <div class="top-actions">
        <nav class="suite-nav" aria-label="Birlik Modül Geçişi">
          <a class="suite-link" href="./Ana_Menu.html" target="birlik_ana_menu" title="Birlik Ana Menü">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/></svg>
            <span>Ana Menü</span>
          </a>
          <a class="suite-link" href="./TEMGUNDRAP.html" target="temgundrap" title="TEMGÜNDRAP Operasyon Çizelgesi">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><polyline points="12 7 12 12 15.5 14"/></svg>
            <span>TEMGÜNDRAP</span>
          </a>
          <a class="suite-link" href="./Matbu_Studio.html" target="matbu_studio" title="Matbu Tutanak ve Tebliğ Stüdyosu">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="8" y1="13" x2="16" y2="13"/></svg>
            <span>Tutanak</span>
          </a>
        </nav>
        <div class="suite-swatches" role="group" aria-label="Birlik Ortak Tema Seçimi">
          <button type="button" class="suite-sw-btn" data-suite-sw="obsidian" title="Obsidyen Koyu" aria-label="Obsidyen Koyu" style="--sw:linear-gradient(135deg,#0f172a 50%,#8b5cf6 50%)"></button>
          <button type="button" class="suite-sw-btn" data-suite-sw="tactical" title="Taktik Zümrüt" aria-label="Taktik Zümrüt" style="--sw:linear-gradient(135deg,#0d2624 50%,#14b8a6 50%)"></button>
          <button type="button" class="suite-sw-btn" data-suite-sw="light" title="Safir Açık" aria-label="Safir Açık" style="--sw:linear-gradient(135deg,#ffffff 50%,#4f46e5 50%)"></button>
          <button type="button" class="suite-sw-btn" data-suite-sw="warm" title="Sıcak Kağıt" aria-label="Sıcak Kağıt" style="--sw:linear-gradient(135deg,#fcfaf5 50%,#0f766e 50%)"></button>
        </div>
        <button class="btn btn-sm btn-warn" id="btn-top-backup">Yedek Al</button>
        <button class="btn btn-sm btn-icon" id="btn-top-settings" title="Ayarlar" aria-label="Ayarlar">
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>
        </button>
      </div>
    </div>
  </header>

  <main class="container no-print" id="app-root"></main>
  <div id="modal-host" class="no-print"></div>
  <div id="toast-host" class="toast-host no-print"></div>
  <div id="print-host"></div>

  <script>
${scripts}
  </script>
</body>
</html>
`;

fs.mkdirSync(DIST_DIR, { recursive: true });
fs.writeFileSync(OUT, html, 'utf8');
console.log(`Built ${OUT} (${Buffer.byteLength(html, 'utf8')} bytes)`);
