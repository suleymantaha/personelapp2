// Nizam Standalone v2 — Turkish i18n, 18 DutyOrLeaveType, Ranks, Colors, Catalogs
window.NizamI18n = (() => {
  const RANKS = [
    'J.Alb.', 'J.Yb.', 'J.Bnb.', 'J.Yzb.', 'J.Ütğm.', 'J.Tğm.', 'J.Astğm.',
    'J.Asb.Kd.Bçvş.', 'J.Asb.Bçvş.', 'J.Asb.Kd.Üçvş.', 'J.Asb.Üçvş.', 'J.Asb.Kd.Çvş.', 'J.Asb.Çvş.',
    'Uzm.J.', 'J.Uzm.Çvş.', 'J.Söz.Er', 'J.Er', 'DİĞER / ÖZEL RÜTBE',
  ];

  const DEFAULT_SQUADS = [
    'K.H', "1'inci Bl. K.H", '1-B Timi', '2-B Timi', '3-B Timi', '4-B Timi',
    "2'nci Bl. K.H", '5-B Timi', '6-B Timi', '7-B Timi', '8-B Timi',
    "3'üncü Bl. K.H", '9-B Timi', '10-B Timi', '11-B Timi', '12-B Timi', 'METİ Timi',
  ];

  const DUTY_TYPES = [
    { key: 'HEYBET KOMUTANI', short: 'HEY', light: '#4F46E5', dark: '#818CF8', twoDay: false, op: true, adminOnly: true },
    { key: 'NÖB. SB.', short: 'N.SB', light: '#DC2626', dark: '#EF4444', twoDay: true, op: true, adminOnly: true },
    { key: 'MEBS NÖB.', short: 'MEB', light: '#DB2777', dark: '#EC4899', twoDay: true, op: true, adminOnly: true },
    { key: 'GARAJ NÖB.', short: 'GAR', light: '#EA580C', dark: '#F97316', twoDay: true, op: true, adminOnly: true },
    { key: 'TTZA NÖB.', short: 'TTZ', light: '#BE123C', dark: '#FB7185', twoDay: true, op: true, adminOnly: true },
    { key: 'KULE NÖB.', short: 'KUL', light: '#A21CAF', dark: '#C026D3', twoDay: false, op: true, adminOnly: true },
    { key: 'KAZANCI', short: 'KZN', light: '#92400E', dark: '#D97706', twoDay: true, op: true, adminOnly: true },
    { key: 'HEYBET', short: 'HEY', light: '#2563EB', dark: '#3B82F6', twoDay: false, op: true, adminOnly: false },
    { key: 'HAZIR KITA', short: 'H.K', light: '#D97706', dark: '#F59E0B', twoDay: true, op: true, adminOnly: false },
    { key: 'GÜLÜŞKÜR', short: 'Gş', light: '#0891B2', dark: '#06B6D4', twoDay: true, op: true, adminOnly: false },
    { key: 'METİ', short: 'METİ', light: '#4D8A1E', dark: '#65B32E', twoDay: false, op: true, adminOnly: false },
    { key: 'GÖREVLİ', short: 'GÖR', light: '#059669', dark: '#10B981', twoDay: false, op: true, adminOnly: false },
    { key: 'NÖBETÇİ', short: 'Nbt', light: '#7C3AED', dark: '#8B5CF6', twoDay: false, op: true, adminOnly: false },
    { key: 'DİĞER', short: 'DİĞ', light: '#475569', dark: '#94A3B8', twoDay: false, op: true, adminOnly: false },
    { key: 'İZİNLİ', short: 'İzn', light: '#64748B', dark: '#94A3B8', twoDay: false, op: false, adminOnly: false },
    { key: 'İSTİRAHATLİ', short: 'İst', light: '#71717A', dark: '#A1A1AA', twoDay: false, op: false, adminOnly: false },
    { key: 'RAPORLU', short: 'Rpr', light: '#6B7280', dark: '#9CA3AF', twoDay: false, op: false, adminOnly: false },
    { key: 'SEVK', short: 'Svk', light: '#475569', dark: '#CBD5E1', twoDay: false, op: false, adminOnly: false },
  ];

  const ACTIVITY_TEMPLATES = ['Heybet', 'Heybet Akşam', 'Hazır Kıta', 'Gülüşkür', 'Nöbet', 'METİ', 'Devriye', 'Görev', 'Diğer'];
  const TIME_PRESETS = ['06.00-08.00', '08.00-10.00', '20.00-08.00'];
  const WATCH_DUTIES = ['NÖB. SB.', 'MEBS NÖB.', 'GARAJ NÖB.', 'TTZA NÖB.'];

  const OFFICIAL = {
    unitName: '[BİRLİK ADI]',
    defaultMemberUnit: '[ALT BİRLİK ADI]',
    defaultUnitFallback: 'Asayiş Timi',
    defaultActivityName: 'GÜNLÜK FAALİYET',
    temgundrapUnitTitle: '[BİRLİK KOMUTANLIĞI]',
    temgundrapIssuingUnit: '[İL / ÜST KOMUTANLIK]\n[BİRLİK KOMUTANLIĞI]',
    defaultSigners: [
      { title: 'TANZİM EDEN', name: '[AD SOYAD]', rank: '[RÜTBE]', role: '[GÖREV UNVANI]' },
      { title: 'TASDİK EDEN', name: '[AD SOYAD]', rank: '[RÜTBE]', role: '[BİRLİK KOMUTANI]' },
    ],
    defaultDailyGroups: [
      { id: 'heybet', name: 'Heybet', include: ['HEYBET'], exclude: ['AKŞAM', 'GECE'] },
      { id: 'nobet_hk', name: 'Nöbet-Hazır Kıta-Gülüşkür-Heybet Akşam', include: ['NÖBET', 'NÖBETÇİ', 'HAZIR KITA', 'GÜLÜŞKÜR', 'HEYBET AKŞAM', 'KULE'], exclude: [] },
    ],
  };

  const TEMGUNDRAP_AREAS = [
    'HEYBET TEPE BÖLGESİ', 'GÜLÜŞKÜR KÖPRÜSÜ', 'KOVANCILAR İLÇE MERKEZİ', 'PALU İLÇE MERKEZİ',
    'KARAKOÇAN İLÇE MERKEZİ', 'ARICAK İLÇE MERKEZİ', 'ALACAKAYA İLÇE MERKEZİ', 'MADEN İLÇE MERKEZİ',
    'SİVRİCE İLÇE MERKEZİ', 'BASKİL İLÇE MERKEZİ', 'KEBAN İLÇE MERKEZİ', 'AĞIN İLÇE MERKEZİ',
    'ELAZIĞ MERKEZ', 'TABUR KIŞLA BÖLGESİ', 'D-300 KARAYOLU', 'KONTROL NOKTASI',
  ];

  const TEMGUNDRAP_PURPOSES = [
    'GÖREVLENDİRME', 'PUSU / KEŞİF', 'YOL EMNİYETİ', 'KONTROL NOKTASI', 'DEVRİYE',
    'HAZIR KITA', 'ASAYİŞ', 'ARAMA / TARAMA', 'KORUMA', 'NAKİL EMNİYETİ', 'EĞİTİM / TATBİKAT',
  ];

  const TITLE_DUTY_TYPES = [
    'PUSU', 'KEŞİF', 'PUSU / KEŞİF', 'DEVRİYE', 'ARAMA / TARAMA', 'YOL EMNİYETİ',
    'KONTROL NOKTASI', 'HAZIR KITA', 'NÖBET', 'KORUMA', 'ASAYİŞ',
  ];

  const TEMGUNDRAP_VEHICLES = [
    'KİRPİ-II', 'COBRA-II', 'EJDER YALÇIN', 'VURAN', 'URAL', 'SHORTLAND',
    'FORD RANGER', 'TOYOTA HILUX', 'MİNİBÜS', 'OTOBÜS', 'KAMYONET',
  ];

  const TEAM_COLORS_LIGHT = ['#5048C8', '#0891B2', '#059669', '#D97706', '#DC2626', '#9333EA', '#EA580C'];
  const TEAM_COLORS_DARK = ['#A8A3FF', '#22D3EE', '#34D399', '#FBBF24', '#F87171', '#C084FC', '#FB923C'];

  const MONTHS_TR = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
  ];
  const DAYS_SHORT = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

  const SUITE = {
    windowName: 'nizam_app',
    themeKey: 'birlik_suite_theme',
    portalLegacyThemeKey: 'birlik_portal_theme_v2',
    legacyThemeKey: 'nizam_standalone_theme',
    themes: [
      { id: 'obsidian', label: 'Obsidyen Koyu', mode: 'dark', sw: 'linear-gradient(135deg,#181D27 52%,#6C9BF5 52%)' },
      { id: 'tactical', label: 'Taktik Zümrüt', mode: 'dark', sw: 'linear-gradient(135deg,#17221E 52%,#5CC09B 52%)' },
      { id: 'light', label: 'Safir Açık', mode: 'light', sw: 'linear-gradient(135deg,#EDF1F6 52%,#2558B8 52%)' },
      { id: 'warm', label: 'Sıcak Kağıt', mode: 'light', sw: 'linear-gradient(135deg,#EFEAE0 52%,#875119 52%)' },
    ],
    themeColors: {
      obsidian: '#11141B',
      tactical: '#101715',
      light: '#EDF1F6',
      warm: '#EFEAE0',
    },
    adminRoleLabel: 'Yönetici',
    backupFresh: 'Yedek Güncel',
    backupTake: 'Yedek Al',
    settingsTitle: 'Ayarlar',
    suiteThemeTitle: 'Birlik Ortak Teması (Tüm Modüllerle Eşzamanlı)',
  };

  const msg = {
    backupInvalidJson: 'Geçersiz JSON dosyası.',
    backupInvalidFormat: 'Desteklenmeyen yedek formatı (nizam-full-backup v2 gerekli).',
    backupChecksumError: 'Yedek doğrulama özeti (SHA-256) uyuşmuyor; dosya bozulmuş olabilir.',
    backupInvalidSchema: 'Yedek içeriğinde geçersiz tablo, kimlik veya tarih verisi bulundu.',
    storageQuotaError: 'Tarayıcı depolama alanına yazılamadı (kota dolu veya erişim engelli). Lütfen .nizam yedeği alın.',
    corruptStorageRescued: 'Bozuk yerel veritabanı tespit edildi; kurtarma kopyası ayrıldı ve sistem güvenli açıldı.',
    reportConflict: 'Raporlu ({from} - {to})',
    saved: 'Kaydedildi.',
    deleted: 'Silindi.',
    copied: 'Panoya kopyalandı.',
    restored: 'Yedek başarıyla geri yüklendi.',
  };

  const DATE_PICKER = {
    dialogLabel: 'Tarih Seçici',
    prevMonth: 'Önceki ay',
    nextMonth: 'Sonraki ay',
    prevYear: 'Önceki yıl',
    nextYear: 'Sonraki yıl',
    prevYears: 'Önceki yıllar',
    nextYears: 'Sonraki yıllar',
    yesterday: 'Dün',
    today: 'Bugün',
    tomorrow: 'Yarın',
    clear: 'Temizle',
  };

  return {
    RANKS, DEFAULT_SQUADS, DUTY_TYPES, ACTIVITY_TEMPLATES, TIME_PRESETS,
    WATCH_DUTIES, OFFICIAL, TEMGUNDRAP_AREAS, TEMGUNDRAP_PURPOSES, TITLE_DUTY_TYPES, TEMGUNDRAP_VEHICLES,
    TEAM_COLORS_LIGHT, TEAM_COLORS_DARK, MONTHS_TR, DAYS_SHORT, SUITE, msg, DATE_PICKER,
  };
})();
