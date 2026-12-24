// Lossless .nizam (format: nizam-full-backup, version: 2) codec matching Dart AppBackupCodec.
window.NizamBackupCodec = (() => {
  const FORMAT = 'nizam-full-backup';
  const VERSION = 2;
  const SEQ_MAP = {
    kullanici_table: 'users',
    tim_table: 'squads',
    personel_table: 'personnel',
    gunluk_faaliyet_table: 'activities',
    faaliyet_personel_atama_table: 'assignments',
    rapor_kayit_table: 'reports',
    tim_uyelik_gecmisi_table: 'membershipHistory',
    personel_isim_takma_ad_table: 'aliases',
    toplu_aktarim_gecmisi_table: 'bulkImportHistory',
    task_team_repair_audit: 'taskTeamRepairAudit',
  };

  function sanitizeInput(raw) {
    let s = String(raw || '').trim();
    if (s.startsWith('\uFEFF')) s = s.slice(1).trim();
    if (s.startsWith('```')) {
      const lines = s.split('\n');
      if (lines.length >= 2 && lines[lines.length - 1].trim() === '```') {
        s = lines.slice(1, -1).join('\n').trim();
      }
    }
    if (s.startsWith('"') && s.endsWith('"') && s.length > 2) {
      try {
        const unescaped = JSON.parse(s);
        if (typeof unescaped === 'string') s = unescaped.trim();
      } catch (_) {}
    }
    return s;
  }

  function parseAndValidate(rawInput) {
    const msg = window.NizamI18n.msg;
    let decoded;
    try {
      decoded = JSON.parse(sanitizeInput(rawInput));
    } catch (_) {
      throw new Error(msg.backupInvalidJson);
    }
    if (!decoded || typeof decoded !== 'object' || decoded.format !== FORMAT || decoded.version !== VERSION) {
      throw new Error(msg.backupInvalidFormat);
    }
    const payload = decoded.payload;
    if (!payload || typeof payload !== 'object' || !payload.tables || typeof payload.tables !== 'object') {
      throw new Error(msg.backupInvalidFormat);
    }
    const expected = decoded.checksum;
    const canon = window.NizamCrypto.canonicalChecksum(payload);
    const legacy = window.NizamCrypto.legacyChecksum(payload);
    if (expected !== canon && expected !== legacy) {
      throw new Error(msg.backupChecksumError);
    }

    const t = payload.tables;
    const isPlainObj = (item) => Boolean(item && typeof item === 'object' && !Array.isArray(item));
    const ensureList = (k) => (Array.isArray(t[k]) ? t[k].filter(isPlainObj) : []);
    const prefs = isPlainObj(payload.preferences) ? payload.preferences : {};
    let temCount = 0;
    if (typeof prefs.temgundrap_documents_v1 === 'string') {
      try {
        const docs = JSON.parse(prefs.temgundrap_documents_v1);
        if (Array.isArray(docs)) temCount = docs.length;
      } catch (_) {}
    }

    const state = {
      databaseSchemaVersion: typeof payload.databaseSchemaVersion === 'number' ? payload.databaseSchemaVersion : 7,
      tables: {
        users: ensureList('users'),
        squads: ensureList('squads'),
        personnel: ensureList('personnel').map((p) => ({ aktif: true, isDemo: false, ...p })),
        activities: ensureList('activities'),
        assignments: ensureList('assignments'),
        reports: ensureList('reports'),
        membershipHistory: ensureList('membershipHistory'),
        aliases: ensureList('aliases'),
        bulkImportHistory: ensureList('bulkImportHistory'),
      },
      taskTeamRepairAudit: Array.isArray(payload.taskTeamRepairAudit) ? payload.taskTeamRepairAudit.filter(isPlainObj) : [],
      sqliteSequences: isPlainObj(payload.sqliteSequences) ? { ...payload.sqliteSequences } : {},
      preferences: { ...prefs },
    };

    return {
      state,
      preview: {
        exportedAt: decoded.exportedAt || '',
        personnelCount: state.tables.personnel.length,
        squadCount: state.tables.squads.length,
        activityCount: state.tables.activities.length,
        assignmentCount: state.tables.assignments.length,
        temgundrapCount: temCount,
      },
    };
  }

  function buildSequences(state) {
    const seq = { ...(state.sqliteSequences || {}) };
    for (const [sqlTable, key] of Object.entries(SEQ_MAP)) {
      const rows = key === 'taskTeamRepairAudit'
        ? (state.taskTeamRepairAudit || [])
        : ((state.tables && state.tables[key]) || []);
      let maxId = typeof seq[sqlTable] === 'number' ? seq[sqlTable] : 0;
      for (const r of rows) {
        if (r && typeof r.id === 'number' && r.id > maxId) maxId = r.id;
      }
      if (maxId > 0) seq[sqlTable] = maxId;
    }
    return seq;
  }

  function exportJson(state) {
    const squadIds = new Set(state.tables.squads.map((s) => s.id));
    const userIds = new Set(state.tables.users.map((u) => u.id));
    const personnelIds = new Set(state.tables.personnel.map((p) => p.id));
    const activityIds = new Set(state.tables.activities.map((a) => a.id));

    const payload = {
      databaseSchemaVersion: state.databaseSchemaVersion || 7,
      tables: {
        users: state.tables.users.map((u) => ({ ...u, timId: u.timId != null && squadIds.has(u.timId) ? u.timId : null })),
        squads: state.tables.squads.map((s) => ({ ...s, timKomutaniId: s.timKomutaniId != null && userIds.has(s.timKomutaniId) ? s.timKomutaniId : null })),
        personnel: state.tables.personnel.map((p) => ({
          sortOrder: p.sortOrder ?? null,
          aktif: p.aktif !== false,
          isDemo: Boolean(p.isDemo),
          id: p.id,
          adSoyad: p.adSoyad,
          rutbe: p.rutbe,
          birlik: p.birlik || '',
          telefon: p.telefon ?? null,
          timId: p.timId != null && squadIds.has(p.timId) ? p.timId : null,
          kayitTarihi: p.kayitTarihi || new Date().toISOString().slice(0, 10),
        })),
        activities: state.tables.activities.map((a) => ({
          id: a.id,
          faaliyetAdi: a.faaliyetAdi,
          tarih: a.tarih,
          olusturanKullanici: a.olusturanKullanici || 'admin',
          olusturmaTarihi: a.olusturmaTarihi || new Date().toISOString(),
        })),
        assignments: state.tables.assignments
          .filter((a) => personnelIds.has(a.personelId) && activityIds.has(a.faaliyetId))
          .map((a) => ({
            gorevTimId: a.gorevTimId != null && squadIds.has(a.gorevTimId) ? a.gorevTimId : null,
            gorevTimAdi: a.gorevTimAdi ?? null,
            id: a.id,
            faaliyetId: a.faaliyetId,
            personelId: a.personelId,
            gorevVeyaIzin: a.gorevVeyaIzin || 'GÖREVLİ',
            durum: a.durum || 'onaylandi',
            aciklama: a.aciklama ?? null,
          })),
        reports: (state.tables.reports || []).filter((r) => personnelIds.has(r.personelId)),
        membershipHistory: (state.tables.membershipHistory || []).filter((m) => personnelIds.has(m.personelId)),
        aliases: (state.tables.aliases || []).filter((al) => personnelIds.has(al.personelId)),
        bulkImportHistory: state.tables.bulkImportHistory || [],
      },
      taskTeamRepairAudit: state.taskTeamRepairAudit || [],
      sqliteSequences: buildSequences(state),
      preferences: state.preferences || {},
    };

    const envelope = {
      format: FORMAT,
      version: VERSION,
      exportedAt: new Date().toISOString(),
      checksum: window.NizamCrypto.canonicalChecksum(payload),
      payload,
    };
    return JSON.stringify(envelope, null, 2);
  }

  function makeBackupFilename() {
    const d = new Date();
    const p = (n) => String(n).padStart(2, '0');
    return `Nizam_Yedek_${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}_${p(d.getHours())}-${p(d.getMinutes())}.nizam`;
  }

  return { parseAndValidate, exportJson, makeBackupFilename };
})();
