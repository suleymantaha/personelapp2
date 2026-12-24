import fs from 'node:fs';
import path from 'node:path';

const SRC = path.resolve('web_standalone', 'src');
const DIST_DIR = path.resolve('web_standalone', 'dist');
const OUT = path.join(DIST_DIR, 'nizam.html');

const JS_ORDER = [
  'i18n.js',
  'sha256.js',
  'backup_codec.js',
  'store.js',
  'exporters.js',
  'roster_engine.js',
  'views_dashboard.js',
  'views_personnel.js',
  'views_activities.js',
  'views_output.js',
  'views_bulk_text.js',
  'views_matrix.js',
  'views_backup.js',
  'app.js',
];

const css = fs.readFileSync(path.join(SRC, 'styles.css'), 'utf8');
const scripts = JS_ORDER.map((file) => {
  const code = fs.readFileSync(path.join(SRC, file), 'utf8').replace(/<\/script>/gi, '<\\/script>');
  return `/* === ${file} === */\n${code}`;
}).join('\n\n');

const html = `<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Nizam — Çevrimdışı Kurum Sürümü</title>
  <style>
${css}
  </style>
</head>
<body>
  <header class="topbar no-print">
    <div class="brand" id="btn-brand-home" style="cursor:pointer">
      <div class="brand-badge">☪</div>
      <div>
        <div class="brand-title">Nizam</div>
        <div class="brand-sub">Çevrimdışı Tek Dosya Kurum Sürümü</div>
      </div>
    </div>
    <div class="top-actions">
      <button class="btn btn-warning btn-sm" id="btn-top-backup">💾 Yedek Al / Yükle</button>
      <button class="btn btn-sm" id="btn-theme">🌙 Koyu Tema</button>
    </div>
  </header>

  <main class="container no-print" id="app-root"></main>
  <div id="modal-host" class="no-print"></div>
  <div id="toast-host" class="toast-host no-print"></div>

  <script>
${scripts}
  </script>
</body>
</html>
`;

fs.mkdirSync(DIST_DIR, { recursive: true });
fs.writeFileSync(OUT, html, 'utf8');
console.log(`Built ${OUT} (${Buffer.byteLength(html, 'utf8')} bytes)`);
