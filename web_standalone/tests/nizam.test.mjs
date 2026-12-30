import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import vm from 'node:vm';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const SRC_DIR = path.resolve(__dirname, '..', 'src');

const CORE_MODULES = [
  'i18n.js',
  'sha256.js',
  'domain_rules.js',
  'domain_roster.js',
  'backup_codec.js',
  'store.js',
  'store_activities.js',
  'store_prefs.js',
  'matrix_engine.js',
  'roster_engine.js',
  'roster_metrics.js',
  'roster_print.js',
  'roster_exporters.js',
  'roster_png.js',
  'bulk_parser.js',
];

function createMockStorage(initial = {}) {
  const map = new Map(Object.entries(initial));
  let throwOnSet = null;
  return {
    _map: map,
    setThrowOnSet(err) { throwOnSet = err; },
    getItem(k) { return map.has(k) ? map.get(k) : null; },
    setItem(k, v) {
      if (throwOnSet) throw throwOnSet;
      map.set(String(k), String(v));
    },
    removeItem(k) { map.delete(String(k)); },
    clear() { map.clear(); },
  };
}

function createSandbox(initialStorage = {}) {
  const localStorage = createMockStorage(initialStorage);
  const ctx = {
    window: null,
    localStorage,
    console,
    Date,
    Math,
    JSON,
    Map,
    Set,
    Array,
    Object,
    String,
    Number,
    Boolean,
    RegExp,
    Error,
    Uint8Array,
    Uint32Array,
    DataView,
    TextEncoder,
    Intl,
    setTimeout,
    clearTimeout,
    document: {
      documentElement: {
        _attrs: {},
        getAttribute(k) { return this._attrs[k] ?? null; },
        setAttribute(k, v) { this._attrs[k] = String(v); },
      },
      querySelectorAll() { return []; },
    },
  };
  ctx.window = ctx;
  vm.createContext(ctx);
  for (const file of CORE_MODULES) {
    const code = fs.readFileSync(path.join(SRC_DIR, file), 'utf8');
    vm.runInContext(code, ctx, { filename: file });
  }
  return ctx;
}

function makeSignedEnvelope(ctx, payload) {
  return JSON.stringify({
    format: 'nizam-full-backup',
    version: 2,
    exportedAt: '2026-12-27T12:00:00.000Z',
    checksum: ctx.NizamCrypto.canonicalChecksum(payload),
    payload,
  });
}

// --- K-01, K-02: Store resilience, QuotaExceededError, rollback & corrupt rescue ---
test('K-01/K-02: store.save returns false on QuotaExceededError and triggers onStorageError', () => {
  const ctx = createSandbox();
  ctx.NizamStore.load();
  let capturedErr = null;
  ctx.NizamStore.onStorageError = (err) => { capturedErr = err; };
  const quotaErr = new Error('QuotaExceededError');
  quotaErr.name = 'QuotaExceededError';
  ctx.localStorage.setThrowOnSet(quotaErr);

  const ok = ctx.NizamStore.save();
  assert.equal(ok, false);
  assert.equal(capturedErr, quotaErr);
});

test('K-01: replaceAll rolls back in-memory state when localStorage.setItem throws', () => {
  const ctx = createSandbox();
  const initial = ctx.NizamStore.load();
  ctx.NizamStore.addPersonnel({ adSoyad: 'Ahmet Yılmaz', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const prevCount = ctx.NizamStore.get().tables.personnel.length;
  assert.equal(prevCount, 1);

  ctx.localStorage.setThrowOnSet(new Error('QuotaExceededError'));
  const replacement = {
    ...initial,
    tables: { ...initial.tables, personnel: [] },
  };
  const ok = ctx.NizamStore.replaceAll(replacement);
  assert.equal(ok, false);
  assert.equal(ctx.NizamStore.get().tables.personnel.length, 1);
});

test('K-02: corrupt v2 JSON is rescued to nizam_standalone_state_v2_corrupt and falls back to v1', () => {
  const v1State = {
    databaseSchemaVersion: 7,
    tables: {
      users: [{ id: 1, kullaniciAdi: 'admin', sifre: '', rol: 'yönetici', timId: null }],
      squads: [{ id: 1, sortOrder: 0, timAdi: '1-B Timi', timKomutaniId: null }],
      personnel: [{ id: 10, adSoyad: 'Kurtarılan Personel', rutbe: 'J.Uzm.Çvş.', aktif: true, isDemo: false, timId: 1 }],
      activities: [],
      assignments: [],
      reports: [],
      membershipHistory: [],
      aliases: [],
      bulkImportHistory: [],
    },
    taskTeamRepairAudit: [],
    sqliteSequences: { personel_table: 10 },
    preferences: {},
  };
  const corruptRaw = '{broken_json:::';
  const ctx = createSandbox({
    nizam_standalone_state_v2: corruptRaw,
    nizam_standalone_state_v1: JSON.stringify(v1State),
  });
  const loaded = ctx.NizamStore.load();
  assert.equal(ctx.localStorage.getItem('nizam_standalone_state_v2_corrupt'), corruptRaw);
  assert.equal(loaded.tables.personnel.length, 1);
  assert.equal(loaded.tables.personnel[0].adSoyad, 'Kurtarılan Personel');
});

// --- K-06, Y-01, O-01, O-02: Bulk parser & fuzzy matcher ---
test('K-06: stripRankAndNumber preserves names starting with rank-like substrings', () => {
  const ctx = createSandbox();
  const { stripRankAndNumber } = ctx.NizamBulkParser;

  const r1 = stripRankAndNumber('Erkan Yılmaz');
  assert.equal(r1.name, 'Erkan Yılmaz');
  assert.equal(r1.rank, null);

  const r2 = stripRankAndNumber('J.Uzm.Çvş. Erkan Yılmaz');
  assert.equal(r2.name, 'Erkan Yılmaz');
  assert.equal(r2.rank, 'J.Uzm.Çvş.');

  const r3 = stripRankAndNumber('Albayrak Mehmet');
  assert.equal(r3.name, 'Albayrak Mehmet');
  assert.equal(r3.rank, null);
});

test('Y-01/O-01/O-02: parseBulkActivityText keeps numbered names, matches initials, validates dates & strips WA headers', () => {
  const ctx = createSandbox();
  ctx.NizamStore.load();
  const p1 = ctx.NizamStore.addPersonnel({ adSoyad: 'Ahmet Yılmaz', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const p2 = ctx.NizamStore.addPersonnel({ adSoyad: 'Mehmet Metin', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const p3 = ctx.NizamStore.addPersonnel({ adSoyad: 'Ali Kazancı', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const st = ctx.NizamStore.get();

  const blocks = ctx.NizamBulkParser.parseBulkActivityText(
    '1. Ahmet Yılmaz\n2. Mehmet Metin\n3. Ali Kazancı',
    st,
    '2026-12-27'
  );
  assert.equal(blocks.length, 1);
  assert.equal(blocks[0].rows.length, 3);
  assert.deepEqual(
    Array.from(blocks[0].rows, (r) => r.personId),
    [p1.id, p2.id, p3.id]
  );

  // Initial-letter matching "A. Yılmaz"
  const initialMatch = ctx.NizamBulkParser.matchPersonnel('A. Yılmaz', st);
  assert.equal(initialMatch.person?.id, p1.id);

  // ISO date parsing + WhatsApp header stripping
  const waBlocks = ctx.NizamBulkParser.parseBulkActivityText(
    '[27.12.2026 14:30] Ad: 2026-12-28 Heybet\n[27.12.2026 14:31] Ad: 1. Ahmet Yılmaz',
    st,
    '2026-12-20'
  );
  assert.equal(waBlocks.length, 1);
  assert.equal(waBlocks[0].date, '2026-12-28');
  assert.equal(waBlocks[0].rows.length, 1);
  assert.equal(waBlocks[0].rows[0].personId, p1.id);

  // Reject invalid date 32.15.2026 (falls back to defaultDate)
  const badDateBlocks = ctx.NizamBulkParser.parseBulkActivityText(
    '32.15.2026 Heybet\n1. Ahmet Yılmaz',
    st,
    '2026-12-20'
  );
  assert.equal(badDateBlocks.length, 1);
  assert.equal(badDateBlocks[0].date, '2026-12-20');
});

test('O-02: parseBulkPhoneText & normalizeTrPhone parse 0 (532) 123 45 67', () => {
  const ctx = createSandbox();
  ctx.NizamStore.load();
  const p = ctx.NizamStore.addPersonnel({ adSoyad: 'Ahmet Yılmaz', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  assert.equal(ctx.NizamBulkParser.normalizeTrPhone('0 (532) 123 45 67'), '532 123 45 67');

  const rows = ctx.NizamBulkParser.parseBulkPhoneText('Ahmet Yılmaz 0 (532) 123 45 67', ctx.NizamStore.get());
  assert.equal(rows.length, 1);
  assert.equal(rows[0].phone, '532 123 45 67');
  assert.equal(rows[0].personId, p.id);
  assert.equal(rows[0].status, 'matched');
});

// --- Y-02, Y-04, O-05: Domain rules ---
test('Y-02/Y-04/O-05: normalizeRank, isTwoDayDuty, addDays, isValidIsoDate, esc, checkConflicts', () => {
  const ctx = createSandbox();
  const DOM = ctx.NizamDomain;

  assert.equal(DOM.normalizeRank('Üsteğmen'), 'J.Ütğm.');
  assert.equal(DOM.normalizeRank('Asteğmen'), 'J.Astğm.');
  assert.ok(ctx.NizamI18n.RANKS.includes(DOM.normalizeRank('Asteğmen')));

  assert.equal(DOM.isTwoDayDuty('NÖBETÇİ SUBAY'), true);
  assert.doesNotThrow(() => DOM.addDays('invalid', 1));
  assert.equal(DOM.isValidIsoDate(DOM.addDays('invalid', 1)), true);
  assert.equal(DOM.isValidIsoDate('2026-02-31'), false);
  assert.ok(DOM.esc("a'b").includes('&#39;'));

  // checkConflicts preserves Raporlu alongside duty
  ctx.NizamStore.load();
  const p = ctx.NizamStore.addPersonnel({ adSoyad: 'Kemal Kaya', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const st = ctx.NizamStore.get();
  st.tables.reports.push({
    id: 1, personelId: p.id, raporBaslangic: '2026-12-20', raporBitis: '2026-12-25', raporTuru: 'RAPORLU',
  });
  ctx.NizamStore.createActivityWithAssignments({
    faaliyetAdi: 'Heybet', tarih: '2026-12-22',
    items: [{ personelId: p.id, gorevVeyaIzin: 'HEYBET' }],
  });
  const conflicts = DOM.checkConflicts(ctx.NizamStore.get(), '2026-12-22', [p.id], 'GÖREVLİ');
  const txt = conflicts.get(p.id) || '';
  assert.ok(txt.includes('Raporlu'), `Expected Raporlu in conflict text: ${txt}`);
  assert.ok(txt.includes('Heybet'), `Expected Heybet in conflict text: ${txt}`);
});

// --- Y-03, O-03, O-04: Backup codec & SHA-256 prototype safety ---
test('Y-03/O-03/O-04: backup_codec rejects invalid schema/dates, exportJson clears orphan gorevTimAdi, canonicalize is __proto__-safe', () => {
  const ctx = createSandbox();
  const { parseAndValidate, exportJson } = ctx.NizamBackupCodec;

  // Reject invalid date in activity
  const badDatePayload = {
    databaseSchemaVersion: 7,
    tables: {
      users: [], squads: [{ id: 1, timAdi: '1-B Timi' }], personnel: [],
      activities: [{ id: 1, faaliyetAdi: 'Heybet', tarih: '2026-02-31' }],
      assignments: [], reports: [], membershipHistory: [], aliases: [], bulkImportHistory: [],
    },
    preferences: {},
  };
  assert.throws(() => parseAndValidate(makeSignedEnvelope(ctx, badDatePayload)));

  // Reject duplicate IDs
  const dupIdPayload = {
    databaseSchemaVersion: 7,
    tables: {
      users: [], squads: [{ id: 1, timAdi: '1-B Timi' }, { id: 1, timAdi: '2-B Timi' }],
      personnel: [], activities: [], assignments: [], reports: [],
      membershipHistory: [], aliases: [], bulkImportHistory: [],
    },
    preferences: {},
  };
  assert.throws(() => parseAndValidate(makeSignedEnvelope(ctx, dupIdPayload)));

  // exportJson clears gorevTimAdi when gorevTimId is null
  ctx.NizamStore.load();
  const p = ctx.NizamStore.addPersonnel({ adSoyad: 'Veli Demir', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const actId = ctx.NizamStore.createActivityWithAssignments({
    faaliyetAdi: 'Devriye', tarih: '2026-12-27',
    items: [{ personelId: p.id, gorevTimId: null, gorevVeyaIzin: 'GÖREVLİ' }],
  });
  const st = ctx.NizamStore.get();
  const asg = st.tables.assignments.find((a) => a.faaliyetId === actId);
  asg.gorevTimId = null;
  asg.gorevTimAdi = 'HAYALET TİM';

  const exported = JSON.parse(exportJson(st));
  assert.equal(exported.payload.tables.assignments[0].gorevTimId, null);
  assert.equal(exported.payload.tables.assignments[0].gorevTimAdi, null);

  // canonicalize is safe against __proto__
  const hostile = JSON.parse('{"__proto__":{"polluted":true},"a":1}');
  const canon = ctx.NizamCrypto.canonicalize(hostile);
  assert.equal(Object.getPrototypeOf(canon), null);
  assert.equal(({}).polluted, undefined);
});

// --- Y-05, Y-06, Y-09, K-04: nextId, roster_engine, matrix_engine ---
test('Y-05: store.nextId respects sqliteSequences', () => {
  const ctx = createSandbox();
  const st = ctx.NizamStore.load();
  st.sqliteSequences.personel_table = 42;
  const id = ctx.NizamStore.nextId('personnel');
  assert.equal(id, 43);
  assert.equal(st.sqliteSequences.personel_table, 43);
});

test('Y-06: roster_engine.buildRosterRows excludes inactive and demo personnel', () => {
  const ctx = createSandbox();
  ctx.NizamStore.load();
  const active = ctx.NizamStore.addPersonnel({ adSoyad: 'Aktif Personel', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const inactive = ctx.NizamStore.addPersonnel({ adSoyad: 'Pasif Personel', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const demo = ctx.NizamStore.addPersonnel({ adSoyad: 'Demo Personel', rutbe: 'J.Uzm.Çvş.', timId: 1 });

  const st = ctx.NizamStore.get();
  st.tables.personnel.find((x) => x.id === inactive.id).aktif = false;
  st.tables.personnel.find((x) => x.id === demo.id).isDemo = true;

  const actId = ctx.NizamStore.createActivityWithAssignments({
    faaliyetAdi: 'Heybet', tarih: '2026-12-27',
    items: [
      { personelId: active.id, gorevVeyaIzin: 'HEYBET' },
      { personelId: inactive.id, gorevVeyaIzin: 'HEYBET' },
      { personelId: demo.id, gorevVeyaIzin: 'HEYBET' },
    ],
  });

  const rows = ctx.NizamRoster.buildRosterRows(ctx.NizamStore.get(), [actId]);
  assert.equal(rows.length, 1);
  assert.equal(rows[0].personelId, active.id);
});

test('Y-09/K-04: matrix_engine guards malformed report dates & deduplicates same-day duties and leaves', () => {
  const ctx = createSandbox();
  ctx.NizamStore.load();
  const p1 = ctx.NizamStore.addPersonnel({ adSoyad: 'Personel Bir', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const p2 = ctx.NizamStore.addPersonnel({ adSoyad: 'Personel İki', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const p3 = ctx.NizamStore.addPersonnel({ adSoyad: 'Personel Üç', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const st = ctx.NizamStore.get();

  // Malformed report date (2026-5-10) should not hang
  st.tables.reports.push({
    id: 1, personelId: p1.id, raporBaslangic: '2026-5-10', raporBitis: '2026-05-15', raporTuru: 'RAPORLU',
  });
  // Valid report on same day as operational duty -> xDates must be excluded from leaveDates
  st.tables.reports.push({
    id: 2, personelId: p1.id, raporBaslangic: '2026-05-10', raporBitis: '2026-05-11', raporTuru: 'RAPORLU',
  });

  // Team-scale activity (3 members in squad 1) on 2026-05-10
  ctx.NizamStore.createActivityWithAssignments({
    faaliyetAdi: 'Tim Görevi', tarih: '2026-05-10',
    items: [
      { personelId: p1.id, gorevTimId: 1, gorevVeyaIzin: 'HEYBET' },
      { personelId: p2.id, gorevTimId: 1, gorevVeyaIzin: 'HEYBET' },
      { personelId: p3.id, gorevTimId: 1, gorevVeyaIzin: 'HEYBET' },
    ],
  });
  // Individual-scale activity on SAME day 2026-05-10 for p1
  ctx.NizamStore.createActivityWithAssignments({
    faaliyetAdi: 'Bireysel Nöbet', tarih: '2026-05-10',
    items: [{ personelId: p1.id, gorevTimId: null, gorevVeyaIzin: 'KULE NÖB.' }],
  });

  const mx = ctx.NizamMatrix.buildMonthlyMatrix(ctx.NizamStore.get(), '2026-05');
  assert.equal(mx.ym, '2026-05');

  const ledger = ctx.NizamMatrix.computePeriodDutyLedger(ctx.NizamStore.get(), '2026-05-01', '2026-05-31');
  const p1Stat = ledger.people.find((x) => x.person.id === p1.id);
  assert.equal(p1Stat.xDays, 1);
  assert.ok(p1Stat.teamXDays + p1Stat.indivXDays <= p1Stat.xDays);
  assert.equal(p1Stat.teamXDays, 1);
  assert.equal(p1Stat.indivXDays, 0);
  // 2026-05-10 is an xDate so only 2026-05-11 remains in leaveDates
  assert.equal(p1Stat.leaveDays, 1);

  const team1 = ledger.teams.find((t) => t.squad.id === 1);
  assert.ok(team1.teamX + team1.indivX <= team1.totalX);
});

// --- O-11: Excel injection guard, filename sanitization & empty sheet guard ---
test('O-11: excelSafeCell, sanitizeFilename and exportMultiSheetRosterExcel empty guard', () => {
  const ctx = createSandbox();
  assert.equal(ctx.NizamDomain.excelSafeCell('=SUM(A1)'), "'=SUM(A1)");
  assert.equal(ctx.NizamDomain.excelSafeCell('+1+2'), "'+1+2");
  assert.equal(ctx.NizamDomain.excelSafeCell('Normal'), 'Normal');

  const safe = ctx.NizamDomain.sanitizeFilename('PUSU / KEŞİF:1?');
  assert.equal(/[\\/:*?"<>|]/.test(safe), false);
  assert.ok(safe.includes('PUSU'));

  assert.equal(ctx.NizamRoster.exportMultiSheetRosterExcel([]), false);
});

// --- Y-07: No real-looking unit/signer names in OFFICIAL defaults ---
test('Y-07: NizamI18n.OFFICIAL contains no real-looking unit or signer names', () => {
  const ctx = createSandbox();
  const serialized = JSON.stringify(ctx.NizamI18n.OFFICIAL);
  for (const forbidden of ['KOVANCILAR', 'ELAZIĞ', 'İhsan', 'Serdar']) {
    assert.equal(
      serialized.toLocaleLowerCase('tr-TR').includes(forbidden.toLocaleLowerCase('tr-TR')),
      false,
      `Found forbidden string "${forbidden}" in NizamI18n.OFFICIAL`
    );
  }
});

// --- Custom unit & sub-unit name preferences ---
test('getUnitName/setUnitName and getSubUnitName/setSubUnitName trim, fallback and feed roster', () => {
  const ctx = createSandbox();
  const ST = ctx.NizamStore;
  const ROS = ctx.NizamRoster;
  const OFF = ctx.NizamI18n.OFFICIAL;
  ST.load();

  assert.equal(ST.getUnitName(), OFF.unitName);
  assert.equal(ST.getSubUnitName(), OFF.defaultMemberUnit);

  ST.setUnitName('   ÖRNEK ANA BİRLİK   ');
  ST.setSubUnitName('   ÖRNEK ALT BİRLİK   ');
  assert.equal(ST.getUnitName(), 'ÖRNEK ANA BİRLİK');
  assert.equal(ST.getSubUnitName(), 'ÖRNEK ALT BİRLİK');
  assert.ok(ROS.formatOfficialTitle('2026-12-28', '').startsWith('ÖRNEK ANA BİRLİK '));

  ST.setUnitName('   ');
  ST.setSubUnitName('');
  assert.equal(ST.getUnitName(), OFF.unitName);
  assert.equal(ST.getSubUnitName(), OFF.defaultMemberUnit);
});

// --- Activity title metadata (bolge / gorevSekli) ---
test('Activity bolge/gorevSekli format title, resolve conflicts, inherit on next day, and export', () => {
  const ctx = createSandbox();
  const ST = ctx.NizamStore;
  const ROS = ctx.NizamRoster;
  const { exportJson } = ctx.NizamBackupCodec;
  ST.load();

  // formatOfficialTitle behavior
  const t1 = ROS.formatOfficialTitle('2026-12-28', '', { bolge: 'heybet tepe', gorevSekli: 'pusu' });
  assert.ok(t1.includes('HEYBET TEPE PUSU FAALİYETİ PERSONEL İSİM LİSTESİ'), t1);

  const t2 = ROS.formatOfficialTitle('2026-12-28', '', null);
  assert.ok(t2.includes('GÜNLÜK FAALİYET PERSONEL İSİM LİSTESİ'), t2);

  const t3 = ROS.formatOfficialTitle('2026-12-28', '', { bolge: 'ÖRNEK TEPE', gorevSekli: 'PUSU FAALİYETİ' });
  assert.ok(t3.includes('ÖRNEK TEPE PUSU FAALİYETİ PERSONEL İSİM LİSTESİ'), t3);
  assert.equal(t3.includes('FAALİYETİ FAALİYETİ'), false, t3);

  // setActivityTitleMeta + resolveTitleMeta
  const p = ST.addPersonnel({ adSoyad: 'Örnek Personel', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const a1 = ST.createActivityWithAssignments({
    faaliyetAdi: 'Örnek Görev', tarih: '2026-12-27',
    items: [{ personelId: p.id, gorevVeyaIzin: 'GÖREVLİ' }],
  });
  ST.setActivityTitleMeta([a1], { bolge: '  heybet   tepe ', gorevSekli: ' pusu ' });
  const m1 = ROS.resolveTitleMeta(ST.get(), [a1], { dateIso: '2026-12-27' });
  assert.deepEqual({ ...m1 }, { bolge: 'HEYBET TEPE', gorevSekli: 'PUSU' });

  // Different regions on same date -> bolge becomes ''
  const a2 = ST.createActivityWithAssignments({
    faaliyetAdi: 'Başka Görev', tarih: '2026-12-27',
    items: [{ personelId: p.id, gorevVeyaIzin: 'GÖREVLİ' }],
  });
  ST.setActivityTitleMeta([a2], { bolge: 'ÖRNEK BÖLGE', gorevSekli: 'PUSU' });
  const mMix = ROS.resolveTitleMeta(ST.get(), [a1, a2], { dateIso: '2026-12-27' });
  assert.deepEqual({ ...mMix }, { bolge: '', gorevSekli: 'PUSU' });

  // Inheritance on new day with same activity name
  const a3 = ST.createActivityWithAssignments({
    faaliyetAdi: 'örnek görev', tarih: '2026-12-28',
    items: [{ personelId: p.id, gorevVeyaIzin: 'GÖREVLİ' }],
  });
  const mInh = ROS.resolveTitleMeta(ST.get(), [a3], { dateIso: '2026-12-28' });
  assert.deepEqual({ ...mInh }, { bolge: 'HEYBET TEPE', gorevSekli: 'PUSU' });

  // exportJson preserves bolge & gorevSekli
  const exported = JSON.parse(exportJson(ST.get()));
  const expAct1 = exported.payload.tables.activities.find((a) => a.id === a1);
  assert.equal(expAct1.bolge, 'HEYBET TEPE');
  assert.equal(expAct1.gorevSekli, 'PUSU');
});

// --- Wave 2A TDD Tests ---
test('Wave2A-1: bulk_parser strips Nöbet short forms & preserves unnumbered names containing duty words', () => {
  const ctx = createSandbox();
  ctx.NizamStore.load();
  const p1 = ctx.NizamStore.addPersonnel({ adSoyad: 'Ali Veli', rutbe: 'J.Ütğm.', timId: 1 });
  const p2 = ctx.NizamStore.addPersonnel({ adSoyad: 'Ahmet Yılmaz', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const p3 = ctx.NizamStore.addPersonnel({ adSoyad: 'Mehmet Metin', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const p4 = ctx.NizamStore.addPersonnel({ adSoyad: 'Ali Kazancı', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const p5 = ctx.NizamStore.addPersonnel({ adSoyad: 'Ali Kule', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const st = ctx.NizamStore.get();

  const nobetText = [
    'Nöbet',
    '1. Nöbetçi Subay J.Ütğm. Ali Veli',
    '2. MEBS Ahmet Yılmaz',
    '3. Garaj Mehmet Metin',
    '4. TTZA Ali Kazancı',
    '5. Kule Ali Kule',
  ].join('\n');
  const blocks = ctx.NizamBulkParser.parseBulkActivityText(nobetText, st, '2026-12-28');
  assert.equal(blocks.length, 1);
  assert.equal(blocks[0].rows.length, 5);
  assert.deepEqual(
    Array.from(blocks[0].rows, (r) => [r.personId, r.duty]),
    [
      [p1.id, 'NÖB. SB.'],
      [p2.id, 'MEBS NÖB.'],
      [p3.id, 'GARAJ NÖB.'],
      [p4.id, 'TTZA NÖB.'],
      [p5.id, 'KULE NÖB.'],
    ]
  );
  assert.equal(blocks[0].rows[0].parsedRank, 'J.Ütğm.');

  // Unnumbered names with duty-like surnames (Kazancı, Kule) must not be dropped as headers
  const unnumbered = ctx.NizamBulkParser.parseBulkActivityText(
    'Heybet\nAli Kazancı\nAli Kule',
    st,
    '2026-12-28'
  );
  assert.equal(unnumbered.length, 1);
  assert.equal(unnumbered[0].title, 'Heybet');
  assert.deepEqual(
    Array.from(unnumbered[0].rows, (r) => r.personId),
    [p4.id, p5.id]
  );
});

test('Wave2A-2: matrix_engine excludes inactive/demo from actTeamCounts, preserves 0-member task teams, adds reportId', () => {
  const ctx = createSandbox();
  ctx.NizamStore.load();
  const active = ctx.NizamStore.addPersonnel({ adSoyad: 'Aktif Bir', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const inactive = ctx.NizamStore.addPersonnel({ adSoyad: 'Pasif İki', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const demo = ctx.NizamStore.addPersonnel({ adSoyad: 'Demo Üç', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const st = ctx.NizamStore.get();
  st.tables.personnel.find((x) => x.id === inactive.id).aktif = false;
  st.tables.personnel.find((x) => x.id === demo.id).isDemo = true;

  // Squad 2 has 0 permanent members; active person performs a task under gorevTimId: 2 on another day
  ctx.NizamStore.createActivityWithAssignments({
    faaliyetAdi: 'Tek Aktif Kartı', tarih: '2026-06-10',
    items: [
      { personelId: active.id, gorevTimId: 1, gorevVeyaIzin: 'HEYBET' },
      { personelId: inactive.id, gorevTimId: 1, gorevVeyaIzin: 'HEYBET' },
      { personelId: demo.id, gorevTimId: 1, gorevVeyaIzin: 'HEYBET' },
    ],
  });
  ctx.NizamStore.createActivityWithAssignments({
    faaliyetAdi: 'Görev Timi 2', tarih: '2026-06-12',
    items: [{ personelId: active.id, gorevTimId: 2, gorevVeyaIzin: 'GÖREVLİ' }],
  });
  st.tables.reports.push({
    id: 77, personelId: active.id, raporBaslangic: '2026-06-15', raporBitis: '2026-06-16', raporTuru: 'İZİNLİ',
  });

  const ledger = ctx.NizamMatrix.computePeriodDutyLedger(ctx.NizamStore.get(), '2026-06-01', '2026-06-30');
  const pStat = ledger.people.find((x) => x.person.id === active.id);
  // Only 1 active person in squad 1 (rosterSz=1 -> not >=2 and membersInAct=1 < 3) => individual scale!
  assert.equal(pStat.teamXDays, 0);
  assert.equal(pStat.indivXDays, 2);

  // Squad 2 has 0 permanent members but has a task assignment -> preserved in ledger.teams
  const sq2 = ledger.teams.find((t) => t.squad.id === 2);
  assert.ok(sq2, 'Expected 0-permanent-member squad with task assignments to be present in ledger.teams');
  assert.equal(sq2.count, 0);

  // Report entry in monthly matrix must include reportId
  const mx = ctx.NizamMatrix.buildMonthlyMatrix(ctx.NizamStore.get(), '2026-06');
  const cell15 = mx.cells.get(active.id)?.get(15);
  assert.equal(cell15?.primary?.reportId, 77);
});

test('Wave2A-3: store backdated meta inheritance, copyActivityToDate hygiene, syncFromSuiteStorage idempotence & trimOrSplitReports', () => {
  const ctx = createSandbox();
  const ST = ctx.NizamStore;
  ST.load();
  const active = ST.addPersonnel({ adSoyad: 'Aktif Kişi', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const inactive = ST.addPersonnel({ adSoyad: 'Pasif Kişi', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const pendingP = ST.addPersonnel({ adSoyad: 'Bekleyen Kişi', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  ST.deactivatePersonnel(inactive.id);

  // Future activity on 2026-12-28 with bolge/gorevSekli
  const futureId = ST.createActivityWithAssignments({
    faaliyetAdi: 'Heybet', tarih: '2026-12-28',
    items: [
      { personelId: active.id, gorevVeyaIzin: 'HEYBET', durum: 'onaylandi' },
      { personelId: inactive.id, gorevVeyaIzin: 'HEYBET', durum: 'onaylandi' },
      { personelId: pendingP.id, gorevVeyaIzin: 'HEYBET', durum: 'beklemede' },
    ],
  });
  ST.setActivityTitleMeta([futureId], { bolge: 'GELECEK BÖLGE', gorevSekli: 'PUSU' });

  // Backdated activity on 2026-11-10 MUST NOT inherit from 2026-12-28
  const pastId = ST.createActivityWithAssignments({
    faaliyetAdi: 'Heybet', tarih: '2026-11-10',
    items: [{ personelId: active.id, gorevVeyaIzin: 'HEYBET' }],
  });
  const pastAct = ST.get().tables.activities.find((a) => a.id === pastId);
  assert.equal(pastAct.bolge || '', '');
  assert.equal(pastAct.gorevSekli || '', '');

  // copyActivityToDate: filters inactive, preserves pending durum, carries source bolge/gorevSekli
  const copiedId = ST.copyActivityToDate(futureId, '2026-12-29');
  const copiedAct = ST.get().tables.activities.find((a) => a.id === copiedId);
  assert.equal(copiedAct.bolge, 'GELECEK BÖLGE');
  assert.equal(copiedAct.gorevSekli, 'PUSU');
  const copiedAsgs = ST.get().tables.assignments.filter((a) => a.faaliyetId === copiedId);
  assert.equal(copiedAsgs.some((a) => a.personelId === inactive.id), false);
  assert.equal(copiedAsgs.find((a) => a.personelId === pendingP.id)?.durum, 'beklemede');

  // syncFromSuiteStorage returns false on repeated calls even when storage throws
  ctx.localStorage.removeItem('birlik_suite_theme');
  ctx.localStorage.removeItem('birlik_portal_theme_v2');
  ctx.localStorage.removeItem('nizam_standalone_theme');
  ctx.localStorage.setThrowOnSet(new Error('SecurityError'));
  ST.syncFromSuiteStorage();
  assert.equal(ST.syncFromSuiteStorage(), false);
  ctx.localStorage.setThrowOnSet(null);

  // trimOrSplitReports: splits middle cleanly & keeps sqliteSequences in sync
  const st = ST.get();
  st.tables.reports.push({
    id: 5, personelId: active.id, raporBaslangic: '2026-12-01', raporBitis: '2026-12-10', raporTuru: 'RAPORLU',
  });
  st.sqliteSequences.rapor_kayit_table = 5;
  ST.trimOrSplitReports([active.id], '2026-12-04', '2026-12-06');
  const reps = ST.get().tables.reports.filter((r) => r.personelId === active.id).sort((a, b) => a.raporBaslangic.localeCompare(b.raporBaslangic));
  assert.equal(reps.length, 2);
  assert.equal(reps[0].id, 5);
  assert.equal(reps[0].raporBaslangic, '2026-12-01');
  assert.equal(reps[0].raporBitis, '2026-12-03');
  assert.equal(reps[1].raporBaslangic, '2026-12-07');
  assert.equal(reps[1].raporBitis, '2026-12-10');
  assert.equal(reps[1].id, ST.get().sqliteSequences.rapor_kayit_table);

  // Trimming only left edge keeps existing ID without bumping sequence unnecessarily
  const seqBefore = ST.get().sqliteSequences.rapor_kayit_table;
  ST.trimOrSplitReports([active.id], '2026-12-07', '2026-12-08');
  const rightRep = ST.get().tables.reports.find((r) => r.raporBitis === '2026-12-10');
  assert.equal(rightRep.raporBaslangic, '2026-12-09');
  assert.equal(rightRep.id, reps[1].id);
  assert.equal(ST.get().sqliteSequences.rapor_kayit_table, seqBefore);
});

test('Wave2A-4: domain_rules fmtDateTr raw fallback, getDutyColor templates, getOfficialBirlikName 1-A Timi, normalizeRank & RULES', () => {
  const ctx = createSandbox();
  const DOM = ctx.NizamDomain;

  assert.equal(DOM.fmtDateTr('2026-12-28'), '28.12.2026');
  assert.equal(DOM.fmtDateTr("A & 'B'"), "A & 'B'");

  assert.equal(DOM.getDutyColor('Nöbet', false), '#7C3AED');
  assert.equal(DOM.getDutyColor('Nöbet', true), '#8B5CF6');
  assert.equal(DOM.getDutyColor('Görev', false), '#059669');
  assert.equal(DOM.getDutyColor('Görev', true), '#10B981');

  assert.equal(DOM.getOfficialBirlikName('1-A Timi', 'HEYBET'), '1-A Timi');
  assert.equal(DOM.getOfficialBirlikName('10-B Timi', 'HEYBET'), '10-B Timi');
  assert.equal(DOM.getOfficialBirlikName('1. Tim', 'HEYBET'), '1-B Timi');

  assert.equal(DOM.normalizeRank('Kıdemli Başçavuş'), 'J.Asb.Kd.Bçvş.');
  assert.equal(DOM.normalizeRank('Sözleşmeli Er'), 'J.Söz.Er');

  assert.equal(DOM.RULES.MAX_X_LIMIT, 20);
  assert.equal(DOM.RULES.NEAR_X_THRESHOLD, 18);
  assert.equal(DOM.RULES.CONSEC_WARN_DAYS, 4);
  assert.equal(DOM.RULES.TEAM_SCALE_MIN_MEMBERS, 3);
  assert.equal(DOM.RULES.TEAM_SCALE_MIN_RATIO, 0.4);
});

test('Wave2A-5: store updateActivity cleans old card order, addBulkImportHistory increments, xmlEsc encodes newlines', () => {
  const ctx = createSandbox();
  const ST = ctx.NizamStore;
  const ROS = ctx.NizamRoster;
  ST.load();
  const p = ST.addPersonnel({ adSoyad: 'Test Kişi', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const a1 = ST.createActivityWithAssignments({
    faaliyetAdi: 'Heybet', tarih: '2026-12-20',
    items: [{ personelId: p.id, gorevVeyaIzin: 'HEYBET' }],
  });
  ST.setCardOrder('2026-12-20', [a1]);
  ST.updateActivity(a1, { tarih: '2026-12-21' });
  assert.deepEqual(Array.from(ST.getCardOrder('2026-12-20')), []);

  const rec = ST.addBulkImportHistory({ source: 'whatsapp', rowCount: 3, blockCount: 1 });
  assert.equal(rec.id, 1);
  assert.equal(ST.get().tables.bulkImportHistory.length, 1);

  assert.equal(ROS.xmlEsc('Satır 1\nSatır 2'), 'Satır 1&#10;Satır 2');
});

// =========================================================================
// Wave 1 TDD Regression Tests (Audit P0/P1/P2 Fixes)
// =========================================================================

function createMockElement(tag = 'div', id = '') {
  const listeners = new Map();
  const attrs = new Map();
  const el = {
    tagName: tag.toUpperCase(),
    id,
    type: '',
    value: '',
    checked: false,
    disabled: false,
    readOnly: false,
    required: false,
    min: '',
    max: '',
    style: {},
    dataset: {},
    innerHTML: '',
    textContent: '',
    className: '',
    children: [],
    classList: {
      _set: new Set(),
      add(c) { this._set.add(c); },
      remove(c) { this._set.delete(c); },
      toggle(c, on) { if (on === undefined) { if (this._set.has(c)) this._set.delete(c); else this._set.add(c); } else if (on) this._set.add(c); else this._set.delete(c); },
      contains(c) { return this._set.has(c); },
    },
    setAttribute(k, v) { attrs.set(k, String(v)); },
    getAttribute(k) { return attrs.has(k) ? attrs.get(k) : null; },
    addEventListener(type, fn) {
      if (!listeners.has(type)) listeners.set(type, []);
      listeners.get(type).push(fn);
    },
    dispatchEvent(ev) {
      ev.target = ev.target || el;
      const list = listeners.get(ev.type) || [];
      for (const fn of list) fn(ev);
      return true;
    },
    appendChild(child) { this.children.push(child); child.parentNode = this; return child; },
    remove() { if (this.parentNode) this.parentNode.children = this.parentNode.children.filter((c) => c !== this); },
    contains(node) { return node === this || this.children.some((c) => c === node || (c.contains && c.contains(node))); },
    closest() { return null; },
    focus() {},
    getBoundingClientRect() { return { left: 10, top: 10, right: 160, bottom: 44, width: 150, height: 34 }; },
    querySelector() { return null; },
    querySelectorAll() { return []; },
  };
  return el;
}

function loadExtraModules(ctx, files) {
  for (const file of files) {
    const code = fs.readFileSync(path.join(SRC_DIR, file), 'utf8');
    vm.runInContext(code, ctx, { filename: file });
  }
}

test('W1-P0: fmtDateTr returns raw string on invalid input without HTML double-escaping', () => {
  const ctx = createSandbox();
  const DOM = ctx.NizamDomain;
  assert.equal(DOM.fmtDateTr('2026-12-28'), '28.12.2026');
  assert.equal(DOM.fmtDateTr('A & B'), 'A & B');
  assert.equal(DOM.esc(DOM.fmtDateTr('A & B')), 'A &amp; B');
});

test('W1-P0: bulk_parser preserves duty-like surnames in Nöbet block and parses unnumbered ranked watch lines', () => {
  const ctx = createSandbox();
  ctx.NizamStore.load();
  const p1 = ctx.NizamStore.addPersonnel({ adSoyad: 'Mehmet Yılmaz', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const p2 = ctx.NizamStore.addPersonnel({ adSoyad: 'Ali Kazancı', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const p3 = ctx.NizamStore.addPersonnel({ adSoyad: 'Ali Veli', rutbe: 'J.Ütğm.', timId: 1 });
  const st = ctx.NizamStore.get();

  const b1 = ctx.NizamBulkParser.parseBulkActivityText(
    'Nöbet\n1. Mehmet Yılmaz\n2. Ali Kazancı',
    st,
    '2026-12-28'
  );
  assert.equal(b1.length, 1);
  assert.equal(b1[0].rows.length, 2);
  assert.equal(b1[0].rows[1].personId, p2.id);
  assert.equal(b1[0].rows[1].parsedName, 'Ali Kazancı');
  assert.equal(b1[0].rows[1].duty, 'NÖBETÇİ');

  const b2 = ctx.NizamBulkParser.parseBulkActivityText(
    'NÖB. SB. J.Ütğm. Ali Veli',
    st,
    '2026-12-28'
  );
  assert.equal(b2.length, 1);
  assert.equal(b2[0].title, 'Nöbet');
  assert.equal(b2[0].rows.length, 1);
  assert.equal(b2[0].rows[0].duty, 'NÖB. SB.');
  assert.equal(b2[0].rows[0].personId, p3.id);
});

test('W1-P0: date_picker arrow/Home/End navigation does not emit premature change event before commit', () => {
  const ctx = createSandbox();
  const docListeners = new Map();
  const winListeners = new Map();
  class MockEvent {
    constructor(type, opts = {}) { this.type = type; this.bubbles = Boolean(opts.bubbles); this.defaultPrevented = false; }
    preventDefault() { this.defaultPrevented = true; }
    stopPropagation() {}
  }
  class MockHTMLInputElement {}
  const body = createMockElement('body');
  const input = Object.assign(new MockHTMLInputElement(), createMockElement('input', 'test-date'), {
    type: 'date',
    value: '2026-12-15',
  });
  body.appendChild(input);

  ctx.Event = MockEvent;
  ctx.Node = Object;
  ctx.HTMLInputElement = MockHTMLInputElement;
  ctx.innerWidth = 1280;
  ctx.innerHeight = 800;
  ctx.requestAnimationFrame = (fn) => fn();
  ctx.addEventListener = (t, fn) => { if (!winListeners.has(t)) winListeners.set(t, []); winListeners.get(t).push(fn); };
  ctx.document = {
    body,
    documentElement: ctx.document.documentElement,
    createElement(tag) { return createMockElement(tag); },
    contains(node) { return body.contains(node); },
    addEventListener(t, fn) { if (!docListeners.has(t)) docListeners.set(t, []); docListeners.get(t).push(fn); },
    querySelectorAll() { return []; },
  };

  loadExtraModules(ctx, ['date_picker_grid.js', 'date_picker.js']);
  ctx.NizamDatePicker.init();

  let changeCount = 0;
  let inputCount = 0;
  input.addEventListener('change', () => {
    changeCount++;
    // Simulate view re-render detaching the old input on change
    input.remove();
  });
  input.addEventListener('input', () => { inputCount++; });

  ctx.NizamDatePicker.open(input);
  assert.equal(body.children.filter((c) => c.className === 'mdp-popover').length, 1);

  const fireKey = (key) => {
    const ev = new MockEvent('keydown');
    ev.key = key;
    ev.target = input;
    for (const fn of (docListeners.get('keydown') || [])) fn(ev);
  };

  fireKey('ArrowRight');
  assert.equal(changeCount, 0, 'ArrowRight must not dispatch change while navigating');
  assert.equal(input.value, '2026-12-16');
  assert.equal(body.children.filter((c) => c.className === 'mdp-popover').length, 1, 'Popover must remain open');

  fireKey('Enter');
  assert.equal(changeCount, 1, 'Enter must commit and dispatch change');
  assert.equal(input.value, '2026-12-16');
  assert.equal(body.children.filter((c) => c.className === 'mdp-popover').length, 0, 'Popover must close on commit');
});

test('W1-P1: store.withBatch does not save on throw; title meta respects beforeDate & copy; update guards', () => {
  const ctx = createSandbox();
  const ST = ctx.NizamStore;
  ST.load();

  // withBatch must NOT save if fn throws
  let saveCalls = 0;
  const origSetItem = ctx.localStorage.setItem.bind(ctx.localStorage);
  ctx.localStorage.setItem = (k, v) => { saveCalls++; return origSetItem(k, v); };
  assert.throws(() => {
    ST.withBatch(() => {
      ST.addPersonnel({ adSoyad: 'Yarım Kalan', rutbe: 'J.Er', timId: 1 });
      throw new Error('boom');
    });
  }, /boom/);
  assert.equal(saveCalls, 0, 'withBatch must not persist when callback throws');

  // findInheritedTitleMeta uses beforeDate (tarih)
  const p = ST.addPersonnel({ adSoyad: 'Test Personel', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const aFuture = ST.createActivityWithAssignments({
    faaliyetAdi: 'Devriye', tarih: '2026-12-28',
    items: [{ personelId: p.id, gorevVeyaIzin: 'GÖREVLİ' }],
  });
  ST.setActivityTitleMeta([aFuture], { bolge: 'GELECEK BÖLGE', gorevSekli: 'KEŞİF' });

  const aPast = ST.createActivityWithAssignments({
    faaliyetAdi: 'Devriye', tarih: '2026-12-10',
    items: [{ personelId: p.id, gorevVeyaIzin: 'GÖREVLİ' }],
  });
  const pastObj = ST.get().tables.activities.find((a) => a.id === aPast);
  assert.equal(pastObj.bolge || '', '', 'Retroactive activity must not inherit future bolge');

  // copyActivityToDate preserves explicit bolge/gorevSekli
  ST.setActivityTitleMeta([aPast], { bolge: 'ESKİ BÖLGE', gorevSekli: 'PUSU' });
  const aCopy = ST.copyActivityToDate(aPast, '2026-12-11');
  const copyObj = ST.get().tables.activities.find((a) => a.id === aCopy);
  assert.equal(copyObj.bolge, 'ESKİ BÖLGE');
  assert.equal(copyObj.gorevSekli, 'PUSU');

  // updatePersonnel ignores NaN sortOrder
  ST.updatePersonnel(p.id, { sortOrder: 'not-a-number' });
  assert.equal(ST.getPersonMap().get(p.id).sortOrder, null);

  // updateAssignment syncs gorevTimAdi and prevents duplicate person on target activity
  const asgPast = ST.get().tables.assignments.find((a) => a.faaliyetId === aPast && a.personelId === p.id);
  ST.updateAssignment(asgPast.id, { gorevTimId: 3 });
  assert.equal(asgPast.gorevTimAdi, ST.getSquadMap().get(3).timAdi);
  // Moving p into aFuture (where p already has an assignment) must not create duplicate
  const moveRes = ST.updateAssignment(asgPast.id, { faaliyetId: aFuture });
  assert.equal(moveRes, false);
  const inFuture = ST.get().tables.assignments.filter((a) => a.faaliyetId === aFuture && a.personelId === p.id);
  assert.equal(inFuture.length, 1);
});

test('W1-P1: backup_codec normalizes null aktif/isDemo and missing rutbe/birlik', () => {
  const ctx = createSandbox();
  const payload = {
    databaseSchemaVersion: 7,
    tables: {
      users: [],
      squads: [{ id: 1, timAdi: '1-B Timi' }],
      personnel: [{ id: 1, adSoyad: 'Ali Demir', aktif: null, isDemo: null, timId: 1 }],
      activities: [], assignments: [], reports: [],
      membershipHistory: [], aliases: [], bulkImportHistory: [],
    },
    preferences: {},
  };
  const res = ctx.NizamBackupCodec.parseAndValidate(makeSignedEnvelope(ctx, payload));
  const p = res.state.tables.personnel[0];
  assert.equal(p.aktif, true);
  assert.equal(p.isDemo, false);
  assert.equal(p.rutbe, 'J.Er');
  assert.equal(p.birlik, '');
});

test('W1-P1: matrix_engine excludes inactive/demo personnel from team-scale actTeamCounts', () => {
  const ctx = createSandbox();
  const ST = ctx.NizamStore;
  ST.load();
  const active1 = ST.addPersonnel({ adSoyad: 'Aktif Bir', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const active2 = ST.addPersonnel({ adSoyad: 'Aktif İki', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const active3 = ST.addPersonnel({ adSoyad: 'Aktif Üç', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const inactive1 = ST.addPersonnel({ adSoyad: 'Pasif Bir', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const demo1 = ST.addPersonnel({ adSoyad: 'Demo Bir', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const st = ST.get();
  st.tables.personnel.find((x) => x.id === inactive1.id).aktif = false;
  st.tables.personnel.find((x) => x.id === demo1.id).isDemo = true;

  // Squad 1 has 3 active members; only 1 active + 1 inactive + 1 demo assigned -> active ratio 1/3 < 0.4 and count 1 < 3 => MUST be individual!
  ST.createActivityWithAssignments({
    faaliyetAdi: 'Tek Kişi Nöbet', tarih: '2026-12-10',
    items: [
      { personelId: active1.id, gorevTimId: 1, gorevVeyaIzin: 'KULE NÖB.' },
      { personelId: inactive1.id, gorevTimId: 1, gorevVeyaIzin: 'KULE NÖB.' },
      { personelId: demo1.id, gorevTimId: 1, gorevVeyaIzin: 'KULE NÖB.' },
    ],
  });
  // Keep active2 & active3 referenced so squad size is 3
  assert.ok(active2.id && active3.id);
  const ledger = ctx.NizamMatrix.computePeriodDutyLedger(ST.get(), '2026-12-01', '2026-12-31');
  const stat = ledger.people.find((x) => x.person.id === active1.id);
  assert.equal(stat.indivXDays, 1);
  assert.equal(stat.teamXDays, 0);
});

test('W1-P0/P1: views_matrix_bulk report splitting keeps sqliteSequences in sync and preserves ID on right-tail-only trim', () => {
  const ctx = createSandbox();
  const ST = ctx.NizamStore;
  ST.load();
  const p1 = ST.addPersonnel({ adSoyad: 'Ahmet Yılmaz', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const p2 = ST.addPersonnel({ adSoyad: 'Mehmet Demir', rutbe: 'J.Uzm.Çvş.', timId: 1 });
  const st = ST.get();
  st.tables.reports.push(
    { id: 1, personelId: p1.id, raporTuru: 'RAPORLU', raporBaslangic: '2026-12-01', raporBitis: '2026-12-20' },
    { id: 2, personelId: p2.id, raporTuru: 'RAPORLU', raporBaslangic: '2026-12-12', raporBitis: '2026-12-20' },
  );
  st.sqliteSequences.rapor_kayit_table = 2;
  ST.save();

  loadExtraModules(ctx, ['views_matrix_bulk.js']);

  // Build mock modal box wiring for #mbx-clear
  const sday = createMockElement('input', 'mbx-sday'); sday.value = '10';
  const eday = createMockElement('input', 'mbx-eday'); eday.value = '15';
  const chk1 = createMockElement('input'); chk1.value = String(p1.id); chk1.checked = true;
  const chk2 = createMockElement('input'); chk2.value = String(p2.id); chk2.checked = true;
  const clearBtn = createMockElement('button', 'mbx-clear');
  const applyBtn = createMockElement('button', 'mbx-apply');
  const allBtn = createMockElement('button', 'mbx-all');
  const noneBtn = createMockElement('button', 'mbx-none');
  const box = {
    querySelector(sel) {
      return { '#mbx-sday': sday, '#mbx-eday': eday, '#mbx-clear': clearBtn, '#mbx-apply': applyBtn, '#mbx-all': allBtn, '#mbx-none': noneBtn }[sel] || null;
    },
    querySelectorAll(sel) {
      if (sel === '[data-mbx-p]:checked' || sel === '[data-mbx-p]') return [chk1, chk2];
      return [];
    },
  };
  const mockApp = {
    openModal(_t, _h, onBind) { onBind(box); },
    closeModal() {},
    toast() {},
  };

  ctx.NizamMatrixBulk.openBulkModal(mockApp, '2026-12', [{ id: 1, name: '1-B Timi', mems: [p1, p2] }], () => {});
  clearBtn.onclick();

  const reps = ST.get().tables.reports;
  const p1Reps = reps.filter((r) => r.personelId === p1.id).sort((a, b) => a.raporBaslangic.localeCompare(b.raporBaslangic));
  assert.equal(p1Reps.length, 2);
  assert.equal(p1Reps[0].raporBitis, '2026-12-09');
  assert.equal(p1Reps[1].raporBaslangic, '2026-12-16');
  const maxId = Math.max(...reps.map((r) => r.id));
  assert.ok(ST.get().sqliteSequences.rapor_kayit_table >= maxId,
    `sqliteSequences (${ST.get().sqliteSequences.rapor_kayit_table}) must be >= max report id (${maxId})`);
  const p2Rep = reps.find((r) => r.personelId === p2.id);
  assert.equal(p2Rep.id, 2, 'Right-tail-only trim should preserve original report id');
  assert.equal(p2Rep.raporBaslangic, '2026-12-16');
});

test('W1-P1: views_temgundrap formats Turkish DTG months (NİS/EKİ) and preserves custom purpose in editor', () => {
  const ctx = createSandbox();
  ctx.NizamStore.load();
  loadExtraModules(ctx, ['views_temgundrap_export.js', 'views_temgundrap.js']);

  let printedHtml = '';
  ctx.NizamRoster.printHtml = (html) => { printedHtml = html; };

  const doc = {
    id: 'tem_1', date: '2026-04-15', unitTitle: '[BİRLİK]',
    approverName: 'A', approverRank: 'B', approverDuty: 'C', isDraft: true,
    operations: [{
      id: 'op_1', issuingUnit: 'U', operationArea: 'BÖLGE',
      commander: { name: 'Ali', rank: 'J.Ütğm.', phone: '' },
      strength: { officer: 1, nco: 0, specialistGendarmerie: 0, specialistSergeant: 0, enlisted: 0 },
      vehicles: [], startAt: '2026-04-15T08:00', endAt: '2026-10-15T17:00',
      purpose: 'ÖZEL KEŞİF', description: 'Test',
    }],
  };
  ctx.NizamStore.saveTemgundrapDocs([doc]);

  // Trigger print button on hub view
  const prtBtn = createMockElement('button'); prtBtn.dataset = { tmPrt: 'tem_1' };
  const dummy = createMockElement('button');
  const root = {
    innerHTML: '',
    querySelector() { return dummy; },
    querySelectorAll(sel) { return sel === '[data-tm-prt]' ? [prtBtn] : []; },
  };
  let capturedModalHtml = '';
  const mockApp = {
    back() {},
    toast() {},
    openModal(_t, html) { capturedModalHtml = html; },
    closeModal() {},
  };

  ctx.NizamViewTemgundrap.render(root, mockApp);
  prtBtn.onclick();
  assert.ok(printedHtml.includes('15 0800 NİS 26'), `Expected Turkish NİS in DTG, got: ${printedHtml}`);
  assert.ok(printedHtml.includes('15 1700 EKİ 26'), `Expected Turkish EKİ in DTG, got: ${printedHtml}`);

  // Open doc form and click edit on op_0 to verify custom purpose is preserved in <select id="oe-purp">
  const openCard = createMockElement('div'); openCard.dataset = { tmOpen: 'tem_1' };
  const edBtn = createMockElement('button'); edBtn.dataset = { opEd: '0' };
  const root2 = {
    innerHTML: '',
    querySelector() { return dummy; },
    querySelectorAll(sel) {
      if (sel === '[data-tm-open]') return [openCard];
      if (sel === '[data-op-ed]') return [edBtn];
      return [];
    },
  };
  ctx.NizamViewTemgundrap.render(root2, mockApp);
  openCard.onclick({ target: { closest: () => null } });
  edBtn.onclick();
  assert.ok(capturedModalHtml.includes('ÖZEL KEŞİF'), 'Custom op.purpose must be preserved in editor dropdown');
});

test('W1-P1: views_personnel_modals deduplicates same-paste names in one batch; views_modals logs bulkImportHistory', () => {
  const ctx = createSandbox();
  const ST = ctx.NizamStore;
  ST.load();
  loadExtraModules(ctx, ['views_personnel_modals.js', 'views_modals.js']);

  let setItemCalls = 0;
  const origSetItem = ctx.localStorage.setItem.bind(ctx.localStorage);
  ctx.localStorage.setItem = (k, v) => { setItemCalls++; return origSetItem(k, v); };

  // Bulk personnel modal with duplicate name in same paste
  const sqSel = createMockElement('select', 'bp-sq'); sqSel.value = '1';
  const txtArea = createMockElement('textarea', 'bp-txt'); txtArea.value = '1. Ahmet Yılmaz\n2. Ahmet Yılmaz\n3. Mehmet Demir';
  const goBtn = createMockElement('button', 'bp-go');
  const bpBox = {
    querySelector(sel) { return { '#bp-sq': sqSel, '#bp-txt': txtArea, '#bp-go': goBtn }[sel] || null; },
    querySelectorAll() { return []; },
  };
  const mockApp = {
    openModal(_t, _h, onBind) { if (onBind) onBind(bpBox); },
    closeModal() {},
    toast() {},
    refresh() {},
  };
  setItemCalls = 0;
  ctx.NizamViewPersonnelModals.openBulkPersonnelModal(mockApp, () => {});
  goBtn.onclick();
  assert.equal(ST.getActivePersonnel().length, 2, 'Duplicate pasted names must be skipped');
  assert.equal(setItemCalls, 1, 'Bulk personnel insert should persist in a single batch');

  // Bulk activity import logs bulkImportHistory
  const biDate = createMockElement('input', 'bi-date'); biDate.value = '2026-12-28';
  const biRaw = createMockElement('textarea', 'bi-raw'); biRaw.value = '28.12.2026 Heybet\n1. Ahmet Yılmaz\n2. Mehmet Demir';
  const biParse = createMockElement('button', 'bi-parse');
  const biBack = createMockElement('button', 'bi-back');
  const biCommit = createMockElement('button', 'bi-commit');
  const biBox = {
    querySelector(sel) { return { '#bi-date': biDate, '#bi-raw': biRaw, '#bi-parse': biParse, '#bi-back': biBack, '#bi-commit': biCommit }[sel] || null; },
    querySelectorAll() { return []; },
  };
  const mockApp2 = {
    openModal(_t, _h, onBind) { if (onBind) onBind(biBox); },
    closeModal() {},
    toast() {},
    refresh() {},
  };
  ctx.NizamModals.openBulkImport(mockApp2, '2026-12-28');
  biParse.onclick();
  setItemCalls = 0;
  biCommit.onclick();
  assert.equal(ST.get().tables.bulkImportHistory.length, 1, 'Bulk import must append to bulkImportHistory');
  assert.equal(setItemCalls, 1, 'Bulk import commit should persist in a single batch');
});

test('W1-P2: domain_rules full Turkish NCO rank normalization & KAZANCI/NÖBETÇİ ordering', () => {
  const ctx = createSandbox();
  const DOM = ctx.NizamDomain;
  assert.equal(DOM.normalizeRank('Astsubay Kıdemli Başçavuş'), 'J.Asb.Kd.Bçvş.');
  assert.equal(DOM.normalizeRank('Başçavuş'), 'J.Asb.Bçvş.');
  assert.equal(DOM.normalizeRank('Kıdemli Üstçavuş'), 'J.Asb.Kd.Üçvş.');
  assert.equal(DOM.normalizeRank('Üstçavuş'), 'J.Asb.Üçvş.');
  assert.equal(DOM.normalizeRank('Kıdemli Çavuş'), 'J.Asb.Kd.Çvş.');
  assert.ok(DOM.getNobetHeyetiDutyOrder('KAZANCI') < DOM.getNobetHeyetiDutyOrder('NÖBETÇİ'));
});

test('Wave2A-6: rebuilt dist/nizam.html has valid JS syntax, offline compliance, Suite Contract, and all src files <= 350 lines without BOM', () => {
  const distPath = path.resolve(__dirname, '..', 'dist', 'nizam.html');
  const html = fs.readFileSync(distPath, 'utf8');
  const scripts = [...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map((m) => m[1]);
  assert.ok(scripts.length >= 2, 'Expected early-theme and main bundle <script> blocks');
  for (let i = 0; i < scripts.length; i++) {
    assert.doesNotThrow(() => new vm.Script(scripts[i], { filename: `nizam.html#script-${i}` }));
  }
  const mainScript = scripts[scripts.length - 1];
  const domIdx = mainScript.indexOf('/* === domain_rules.js === */');
  const bakIdx = mainScript.indexOf('/* === backup_codec.js === */');
  assert.ok(domIdx > 0 && bakIdx > domIdx, 'domain_rules.js must load before backup_codec.js');

  // Offline compliance: zero external URLs (allow only inline SVG XML namespace)
  const urls = (html.match(/https?:\/\/[^\s"'<>)]+/gi) || []).filter((u) => !u.startsWith('http://www.w3.org/2000/svg'));
  assert.deepEqual(urls, [], `Unexpected external URLs in dist/nizam.html: ${urls.join(', ')}`);

  // Suite Contract invariants
  for (const token of ['birlik_suite_theme', 'obsidian', 'tactical', 'light', 'warm', 'nizam_app', 'nizam_standalone_state_v2']) {
    assert.ok(html.includes(token), `Missing Suite Contract token: ${token}`);
  }

  // Modularity & BOM check across all src/ files
  const srcFiles = fs.readdirSync(SRC_DIR).filter((f) => /\.(js|css)$/i.test(f));
  for (const f of srcFiles) {
    const buf = fs.readFileSync(path.join(SRC_DIR, f));
    assert.equal(buf.length >= 3 && buf[0] === 0xef && buf[1] === 0xbb && buf[2] === 0xbf, false, `BOM in src/${f}`);
    const lineCount = buf.toString('utf8').split(/\r?\n/).length;
    assert.ok(lineCount <= 350, `src/${f} exceeds 350 lines (${lineCount})`);
  }
});

test('Wave2A-7: views_temgundrap Excel widths/&#10;/draft reuse, views_analytics params.ym/Excel, views_personnel_modals leave trim', () => {
  const ctx = createSandbox();
  const ST = ctx.NizamStore;
  ST.load();
  loadExtraModules(ctx, ['views_temgundrap_export.js', 'views_temgundrap.js', 'views_analytics.js', 'views_personnel_modals.js']);

  let capturedXml = '';
  ctx.NizamRoster.downloadBlob = (content) => { capturedXml = String(content); };

  const p = ST.addPersonnel({ adSoyad: 'Komutan Ali', rutbe: 'J.Ütğm.', telefon: '532 111 22 33', timId: 1 });
  ST.createActivityWithAssignments({
    faaliyetAdi: 'Heybet', tarih: '2026-11-15',
    items: [{ personelId: p.id, gorevVeyaIzin: 'HEYBET' }],
  });

  // 1) TEMGUNDRAP reuses existing same-day draft + Excel emits Column widths and &#10;
  ST.saveTemgundrapDocs([{
    id: 'tem_existing', date: '2026-11-15', unitTitle: 'TEST BİRLİK',
    approverName: 'A', approverRank: 'B', approverDuty: 'C', isDraft: true,
    operations: [{
      id: 'op_manual', issuingUnit: 'Satır A\nSatır B', operationArea: 'BÖLGE',
      commander: { name: 'Komutan Ali', rank: 'J.Ütğm.', phone: '532 111 22 33' },
      strength: { officer: 1, nco: 0, specialistGendarmerie: 0, specialistSergeant: 0, enlisted: 0 },
      vehicles: ['KİRPİ-II'], startAt: '2026-11-15T08:00', endAt: '2026-11-15T17:00',
      purpose: 'PUSU', description: 'Manuel Op',
    }],
  }]);
  const tfXls = createMockElement('button', 'tf-xls');
  const dummy = createMockElement('button');
  const temRoot = {
    innerHTML: '',
    querySelector(sel) { return sel === '#tf-xls' ? tfXls : dummy; },
    querySelectorAll() { return []; },
  };
  const mockApp = { back() {}, go() {}, toast() {}, openModal() {}, closeModal() {} };
  ctx.NizamViewTemgundrap.render(temRoot, mockApp, { importDate: '2026-11-15' });
  assert.ok(temRoot.innerHTML.includes('2 operasyon'), 'Expected existing same-day draft to merge imported ops');
  tfXls.onclick();
  assert.ok(capturedXml.includes('<Column ss:Width="'), 'TEMGUNDRAP Excel must include Column widths');
  assert.ok(capturedXml.includes('Satır A&#10;Satır B'), 'TEMGUNDRAP Excel must encode newlines as &#10;');

  // 2) views_analytics honors params.ym and exports Column widths + Print_Area
  capturedXml = '';
  const anXls = createMockElement('button', 'an-xls');
  const anRoot = {
    innerHTML: '',
    querySelector(sel) { return sel === '#an-xls' ? anXls : dummy; },
    querySelectorAll() { return []; },
  };
  ctx.NizamViewAnalytics.renderAnalytics(anRoot, mockApp, { ym: '2026-11' });
  assert.ok(anRoot.innerHTML.includes('2026-11'), 'renderAnalytics must respect params.ym');
  anXls.onclick();
  assert.ok(capturedXml.includes('<Column ss:Width="'), 'Analytics Excel must include Column widths');
  assert.ok(capturedXml.includes('Print_Area'), 'Analytics Excel must include Print_Area');

  // 3) openLeaveModal trims overlapping report instead of wiping full range
  const st = ST.get();
  st.tables.reports.push({
    id: 20, personelId: p.id, raporTuru: 'RAPORLU', raporBaslangic: '2026-12-01', raporBitis: '2026-12-10',
  });
  st.sqliteSequences.rapor_kayit_table = 20;
  ST.save();
  const plStart = createMockElement('input', 'pl-start'); plStart.value = '2026-12-05';
  const plEnd = createMockElement('input', 'pl-end'); plEnd.value = '2026-12-06';
  const plClear = createMockElement('button', 'pl-clear');
  const plSave = createMockElement('button', 'pl-save');
  const plBox = {
    querySelector(sel) { return { '#pl-start': plStart, '#pl-end': plEnd, '#pl-clear': plClear, '#pl-save': plSave }[sel] || null; },
    querySelectorAll() { return []; },
  };
  ctx.NizamViewPersonnelModals.openLeaveModal({
    openModal(_t, _h, onBind) { onBind(plBox); },
    closeModal() {},
    toast() {},
  }, p, () => {});
  plClear.onclick();
  const trimmed = ST.get().tables.reports.filter((r) => r.personelId === p.id).sort((a, b) => a.raporBaslangic.localeCompare(b.raporBaslangic));
  assert.equal(trimmed.length, 2, 'Clearing middle of a 10-day report must preserve both remaining edges');
  assert.equal(trimmed[0].raporBitis, '2026-12-04');
  assert.equal(trimmed[1].raporBaslangic, '2026-12-07');
});

test('Export-Parity: roster_metrics, 7-col Excel with 3-box summary, A4 print footer/styles & 11-col TEMGUNDRAP', () => {
  const ctx = createSandbox();
  const ROS = ctx.NizamRoster;
  const ST = ctx.NizamStore;
  ST.load();
  loadExtraModules(ctx, ['views_temgundrap_export.js', 'views_matrix_x_export.js']);

  // 1) roster_metrics height & pagination planner
  const shortH = ROS.estimateTitleRowHeight('TEST LİSTE');
  const longH = ROS.estimateTitleRowHeight('ÖRNEK JANDARMA KOMANDO BÖLÜK KOMUTANLIĞI 30 ARALIK 2026 TARİHİ (06.00-18.00 SAATLERİ ARASI) UZUN BAŞLIKLI OPERASYONEL FAALİYETİ PERSONEL İSİM LİSTESİ');
  assert.ok(shortH >= 32, 'Title height minimum must be 32pt');
  assert.ok(longH > shortH, 'Wrapped multi-line title height must exceed single-line title');

  const smallPlan = ROS.planExcelPrint(new Array(20).fill(18), 56, new Set(), { fixedScale: true });
  assert.equal(smallPlan.scale, null, '20-row roster should fit single page via FitToPage');
  assert.deepEqual(Array.from(smallPlan.breaks), []);

  const twoPageHeights = new Array(60).fill(20);
  const inside = new Set([28, 29, 30, 31, 32]);
  const twoPagePlan = ROS.planExcelPrint(twoPageHeights, 56, inside, { fixedScale: true });
  assert.ok(twoPagePlan.scale >= 84 && twoPagePlan.scale <= 90, `Expected 84..90 scale, got ${twoPagePlan.scale}`);
  assert.equal(twoPagePlan.breaks.length, 1, 'Expected single break for 2-page roster');
  assert.equal(inside.has(twoPagePlan.breaks[0]), false, 'Break must respect merged group boundary');

  // 2) 7-column Excel with 3-box summary & page break splitting of merged unit block
  const sampleRows = Array.from({ length: 80 }, (_, i) => ({
    sNu: i + 1,
    birligi: i < 65 ? '1-B TİMİ' : '2-B TİMİ',
    rutbe: 'J.Uzm.Çvş.',
    adSoyad: `PERSONEL ${i + 1}`,
    diger: i >= 65 ? 'HAZIR KITA' : 'NÖBET',
    groupCode: i >= 65 ? 'HAZIR_KITA' : 'DIGER',
  }));
  const wsXml = ROS.buildRosterWorksheetXml('Liste', {
    title: 'TEST 7 SÜTUN LİSTESİ',
    rows: sampleRows,
    signers: ST.getSigners(),
    includeSignatures: false,
    fitSinglePage: true,
  });
  assert.ok(wsXml.includes('C7"'), 'Print_Area must span 7 columns (C7)');
  assert.ok(wsXml.includes('HAZIR KITA') && wsXml.includes('GÜLÜŞKÜR') && wsXml.includes('Diğer Tüm Personel'), 'Excel must include 3-box Rank Summary');
  assert.ok(wsXml.includes('<PageBreaks') && wsXml.includes('<Scale>'), 'Multi-page Excel must include Scale and PageBreaks');
  const mergeMatches = wsXml.match(/ss:Index="2" ss:MergeDown="/g) || [];
  assert.ok(mergeMatches.length >= 2, 'Merged 1-B TİMİ spanning page break must split and repeat across pages');

  // 3) A4 Print HTML includes footer, table-layout:fixed, and supports headerBand + signed mode
  const printHtml = ROS.buildPrintHtml({
    title: 'TEST A4',
    rows: sampleRows.slice(0, 10),
    signers: ST.getSigners(),
    dateIso: '2026-12-30',
    style: 'headerBand',
    includeSignatures: false,
    includeSummaryInPrint: true,
  });
  assert.ok(printHtml.includes('Sayfa 1 / 1 · 30.12.2026'), 'Print HTML must include page footer with date');
  assert.ok(printHtml.includes('table-layout:fixed'), 'Print HTML must use fixed table layout');
  assert.ok(printHtml.includes('background:#EEEEEE;'), 'headerBand style must apply stripe background');

  const signedHtml = ROS.buildPrintHtml({
    title: 'TEST İMZALI',
    rows: sampleRows.slice(0, 5),
    signers: ST.getSigners(),
    dateIso: '2026-12-30',
    style: 'verticalBlock',
    includeSignatures: true,
  });
  assert.ok(signedHtml.includes('TANZİM EDEN') && signedHtml.includes('TASDİK EDEN'), 'Signed print must render signer blocks');

  // 4) TEMGUNDRAP 11-col nested header in both Excel & Print HTML
  let capturedTemXml = '';
  let capturedTemPrint = '';
  const origDownload = ROS.downloadBlob;
  const origPrint = ROS.printHtml;
  ROS.downloadBlob = (content) => { capturedTemXml = String(content); };
  ROS.printHtml = (html) => { capturedTemPrint = String(html); };
  try {
    const doc = {
      date: '2026-12-30',
      unitTitle: 'TEST BİRLİK',
      approverName: 'KOMUTAN',
      approverRank: 'J.Yzb.',
      approverDuty: 'Bl.K.',
      operations: [{
        issuingUnit: '1-B TİMİ',
        operationArea: 'HEYBET TEPE',
        commander: { name: 'Ali Veli', rank: 'J.Ütğm.', phone: '532 000 00 00' },
        strength: { officer: 1, nco: 2, specialistGendarmerie: 3, specialistSergeant: 4, enlisted: 0 },
        vehicles: ['KİRPİ-II'],
        startAt: '2026-12-30T08:00',
        endAt: '2026-12-30T17:00',
        purpose: 'PUSU',
        description: 'Test görev',
      }],
    };
    ctx.NizamTemgundrapExport.exportTemgundrapExcel(doc);
    assert.ok(capturedTemXml.includes('C11"'), 'TEMGUNDRAP Excel Print_Area must span 11 columns');
    assert.ok(capturedTemXml.includes('R1:R3"'), 'TEMGUNDRAP Excel Print_Titles must repeat 3 header rows');
    assert.ok(capturedTemXml.includes('ss:MergeAcross="3"') && capturedTemXml.includes('MEVCUDU'), 'TEMGUNDRAP Excel must emit nested KUVVETİ/MEVCUDU header');
    assert.ok(capturedTemXml.includes('SUBAY&#10;ASTSUBAY') && capturedTemXml.includes('TOPLAM'), 'TEMGUNDRAP Excel must split MEVCUDU labels and counts');

    ctx.NizamTemgundrapExport.printTemgundrap(doc);
    assert.ok(capturedTemPrint.includes('colspan="4"') && capturedTemPrint.includes('rowspan="2"'), 'TEMGUNDRAP print must use 2-tier nested header');
    assert.ok(capturedTemPrint.includes('tg-lbl') && capturedTemPrint.includes('tg-cnt'), 'TEMGUNDRAP print must split MEVCUDU label/count columns');
  } finally {
    ROS.downloadBlob = origDownload;
    ROS.printHtml = origPrint;
  }

  // 5) 20-X Excel & Print use mobile DocumentPalette (#4A5D36 / #C8E6C9 / #E0E0E0 / #FFCDD2)
  let captured20X = '';
  let captured20XPrint = '';
  ROS.downloadBlob = (content) => { captured20X = String(content); };
  ROS.printHtml = (html) => { captured20XPrint = String(html); };
  try {
    const p = ST.addPersonnel({ adSoyad: 'Test Kişi', rutbe: 'J.Uzm.Çvş.', timId: 1 });
    ctx.NizamMatrixXExport.export20XExcel('2026-12', [{ name: '1-B Timi', mems: [p] }]);
    assert.ok(captured20X.includes('#4A5D36') && captured20X.includes('#C8E6C9') && captured20X.includes('#E0E0E0') && captured20X.includes('#FFCDD2'), '20-X Excel must use mobile DocumentPalette');
    ctx.NizamMatrixXExport.print20XSchedule('2026-12', [{ name: '1-B Timi', mems: [p] }]);
    assert.ok(captured20XPrint.includes('table-layout:fixed') && captured20XPrint.includes('#4A5D36'), '20-X print must use fixed layout and olive header');
  } finally {
    ROS.downloadBlob = origDownload;
    ROS.printHtml = origPrint;
  }
});
