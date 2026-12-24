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
  'views_archive.js',
  'views_output.js',
  'views_batch.js',
  'views_personnel.js',
  'views_matrix_x.js',
  'views_matrix.js',
  'views_analytics.js',
  'views_temgundrap.js',
  'views_modals.js',
  'app.js',
];

const css = fs.readFileSync(path.join(SRC, 'styles.css'), 'utf8');
const scripts = JS_ORDER.map((file) => {
  const code = fs.readFileSync(path.join(SRC, file), 'utf8').replace(/<\/script>/gi, '<\\/script>');
  return `/* === ${file} === */\n${code}`;
}).join('\n\n');

const html = `<!DOCTYPE html>
<html lang="tr" data-theme="light">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Nizam — Çevrimdışı Tek Dosya Kurum Sürümü</title>
  <style>
${css}
  </style>
</head>
<body>
  <div class="flag-stripe no-print"></div>
  <header class="topbar no-print">
    <div class="topbar-inner">
      <div class="brand" id="btn-brand-home">
        <div class="brand-emblem">☾★</div>
        <div>
          <div class="brand-title">Nizam</div>
          <div class="brand-sub" id="brand-sub">Yönetici</div>
        </div>
      </div>
      <div class="top-actions">
        <button class="btn btn-sm btn-warn" id="btn-top-backup">💾 Yedek Al</button>
        <button class="btn btn-sm btn-icon" id="btn-top-settings" title="Ayarlar">⚙️</button>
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
