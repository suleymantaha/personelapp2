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

  function isValidIso(s) { return window.NizamDomain.isValidIsoDate(s); }
  function localTodayIso() { return window.NizamDomain.todayIso(); }

  function isPosInt(v) {
    return typeof v === 'number' && Number.isInteger(v) && v > 0;
  }

  function assertUniqueIds(list, errMsg) {
    const seen = new Set();
    for (const item of list) {
      if (!isPosInt(item.id) || seen.has(item.id)) {
        throw new Error(errMsg);
      }
      seen.add(item.id);
    }
    return seen;
  }

  function parseAndValidate(rawInput) {
    const msg = window.NizamI18n.msg;
    const schemaErr = msg.backupInvalidSchema || msg.backupInvalidFormat;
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
    const ensureList = (k) => {
      if (t[k] !== undefined && !Array.isArray(t[k])) throw new Error(schemaErr);
      return Array.isArray(t[k]) ? t[k].filter(isPlainObj) : [];
    };
    const prefs = isPlainObj(payload.preferences) ? payload.preferences : {};
    let temCount = 0;
    if (typeof prefs.temgundrap_documents_v1 === 'string') {
      try {
        const docs = JSON.parse(prefs.temgundrap_documents_v1);
        if (Array.isArray(docs)) temCount = docs.length;
      } catch (_) {}
    }

    const rawUsers = ensureList('users');
    const rawSquads = ensureList('squads');
    const rawPersonnel = ensureList('personnel');
    const rawActivities = ensureList('activities');
    const rawAssignments = ensureList('assignments');
    const rawReports = ensureList('reports');
    const rawMembership = ensureList('membershipHistory');
    const rawAliases = ensureList('aliases');
    const rawBulk = ensureList('bulkImportHistory');

    const userIds = assertUniqueIds(rawUsers, schemaErr);
    const squadIds = assertUniqueIds(rawSquads, schemaErr);
    const personnelIds = assertUniqueIds(rawPersonnel, schemaErr);
    const activityIds = assertUniqueIds(rawActivities, schemaErr);
    assertUniqueIds(rawAssignments, schemaErr);
    assertUniqueIds(rawReports, schemaErr);
    assertUniqueIds(rawMembership, schemaErr);
    assertUniqueIds(rawAliases, schemaErr);

    for (const sq of rawSquads) {
      if (typeof sq.timAdi !== 'string' || !sq.timAdi.trim()) throw new Error(schemaErr);
    }
    for (const p of rawPersonnel) {
      if (typeof p.adSoyad !== 'string' || !p.adSoyad.trim()) throw new Error(schemaErr);
    }
    for (const act of rawActivities) {
      if (typeof act.faaliyetAdi !== 'string' || !act.faaliyetAdi.trim() || !isValidIso(act.tarih)) {
        throw new Error(schemaErr);
      }
    }
    for (const r of rawReports) {
      if (!isValidIso(r.raporBaslangic) || !isValidIso(r.raporBitis) || r.raporBitis < r.raporBaslangic) {
        throw new Error(schemaErr);
      }
    }

    const today = localTodayIso();
    const squadMap = new Map(rawSquads.map((s) => [s.id, s]));

    const users = rawUsers.map((u) => ({
      ...u,
      timId: u.timId != null && squadIds.has(u.timId) ? u.timId : null,
    }));
    const squads = rawSquads.map((s) => ({
      ...s,
      timAdi: s.timAdi.trim(),
      timKomutaniId: s.timKomutaniId != null && userIds.has(s.timKomutaniId) ? s.timKomutaniId : null,
    }));
    const personnel = rawPersonnel.map((p) => {
      const ktRaw = typeof p.kayitTarihi === 'string' ? p.kayitTarihi.slice(0, 10) : '';
      return {
        ...p,
        aktif: p.aktif !== false,
        isDemo: Boolean(p.isDemo),
        adSoyad: p.adSoyad.trim(),
        rutbe: (typeof p.rutbe === 'string' && p.rutbe.trim()) ? p.rutbe.trim() : 'J.Er',
        birlik: typeof p.birlik === 'string' ? p.birlik : '',
        timId: p.timId != null && squadIds.has(p.timId) ? p.timId : null,
        kayitTarihi: isValidIso(ktRaw) ? ktRaw : today,
      };
    });
    const activities = rawActivities.map((a) => ({
      ...a,
      faaliyetAdi: a.faaliyetAdi.trim(),
      ...(typeof a.bolge === 'string' && a.bolge.trim() ? { bolge: a.bolge.trim() } : { bolge: '' }),
      ...(typeof a.gorevSekli === 'string' && a.gorevSekli.trim() ? { gorevSekli: a.gorevSekli.trim() } : { gorevSekli: '' }),
    }));
    const assignments = rawAssignments
      .filter((a) => personnelIds.has(a.personelId) && activityIds.has(a.faaliyetId))
      .map((a) => {
        const validTimId = a.gorevTimId != null && squadIds.has(a.gorevTimId) ? a.gorevTimId : null;
        return {
          ...a,
          gorevTimId: validTimId,
          gorevTimAdi: validTimId != null ? ((typeof a.gorevTimAdi === 'string' && a.gorevTimAdi.trim()) || squadMap.get(validTimId)?.timAdi || null) : null,
          gorevVeyaIzin: (typeof a.gorevVeyaIzin === 'string' && a.gorevVeyaIzin.trim()) ? a.gorevVeyaIzin : 'GÖREVLİ',
          durum: a.durum || 'onaylandi',
          aciklama: a.aciklama ?? null,
        };
      });
    const reports = rawReports.filter((r) => personnelIds.has(r.personelId));
    const membershipHistory = rawMembership
      .filter((m) => personnelIds.has(m.personelId))
      .map((m) => ({
        ...m,
        timId: m.timId != null && squadIds.has(m.timId) ? m.timId : null,
      }));
    const aliases = rawAliases.filter((al) => personnelIds.has(al.personelId));

    const state = {
      databaseSchemaVersion: typeof payload.databaseSchemaVersion === 'number' ? payload.databaseSchemaVersion : 7,
      tables: {
        users,
        squads,
        personnel,
        activities,
        assignments,
        reports,
        membershipHistory,
        aliases,
        bulkImportHistory: rawBulk,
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
    const today = localTodayIso();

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
          kayitTarihi: p.kayitTarihi || today,
        })),
        activities: state.tables.activities.map((a) => ({
          id: a.id,
          faaliyetAdi: a.faaliyetAdi,
          tarih: a.tarih,
          ...(a.bolge ? { bolge: a.bolge } : {}),
          ...(a.gorevSekli ? { gorevSekli: a.gorevSekli } : {}),
          olusturanKullanici: a.olusturanKullanici || 'admin',
          olusturmaTarihi: a.olusturmaTarihi || new Date().toISOString(),
        })),
        assignments: state.tables.assignments
          .filter((a) => personnelIds.has(a.personelId) && activityIds.has(a.faaliyetId))
          .map((a) => {
            const validTimId = a.gorevTimId != null && squadIds.has(a.gorevTimId) ? a.gorevTimId : null;
            return {
              gorevTimId: validTimId,
              gorevTimAdi: validTimId != null ? (a.gorevTimAdi ?? null) : null,
              id: a.id,
              faaliyetId: a.faaliyetId,
              personelId: a.personelId,
              gorevVeyaIzin: a.gorevVeyaIzin || 'GÖREVLİ',
              durum: a.durum || 'onaylandi',
              aciklama: a.aciklama ?? null,
            };
          }),
        reports: (state.tables.reports || []).filter((r) => personnelIds.has(r.personelId)),
        membershipHistory: (state.tables.membershipHistory || [])
          .filter((m) => personnelIds.has(m.personelId))
          .map((m) => ({
            ...m,
            timId: m.timId != null && squadIds.has(m.timId) ? m.timId : null,
          })),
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
