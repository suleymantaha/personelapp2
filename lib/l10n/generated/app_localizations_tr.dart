// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get watchOfficer => 'NÖB. SB.';

  @override
  String get watchMebs => 'MEBS NÖB.';

  @override
  String get watchGarage => 'GARAJ NÖB.';

  @override
  String get watchTtza => 'TTZA NÖB.';

  @override
  String get watchExportAction => 'Dışa aktar';

  @override
  String get watchExportExcel => 'Excel';

  @override
  String get watchExportPdf => 'PDF';

  @override
  String get watchExportPng => 'Uzun görsel (PNG)';

  @override
  String get watchExportCalendar => 'Aylık Çizelge';

  @override
  String get watchExportDetails => 'Nöbet Detayı';

  @override
  String watchExportTitle(String month) {
    return '$month Nöbet Çizelgesi';
  }

  @override
  String get watchExportLegend => '* Onaylı nöbet kaydı bulunan gün';

  @override
  String get watchExportDuty => 'Nöbet türü';

  @override
  String get watchExportPerson => 'Personel';

  @override
  String get watchExportTeam => 'Tim';

  @override
  String get watchExportUnknownTeam => 'Timi bilinmiyor';

  @override
  String get watchExportFailed => 'Çizelge dışa aktarılamadı. Tekrar deneyin.';

  @override
  String get guardImportReviewTitle => 'Eski nöbet kayıtları';

  @override
  String guardImportReviewCounts(int move, int skip) {
    return '$move atama Nöbet kartına taşınacak. İnceleme gereken $skip kayıt bu aktarımda atlanacak.';
  }

  @override
  String guardImportReviewRow(String name, String date, String duty) {
    return '$name · $date · $duty';
  }

  @override
  String get guardImportMove => 'Taşınacak';

  @override
  String get guardImportSkip => 'İnceleme gerekiyor';

  @override
  String get guardImportChanged =>
      'Nöbet kayıtları önizlemeden sonra değişti. Kaydetmeden önce listeyi yeniden kontrol edin.';

  @override
  String get bulkImportHeybetEveningCard => 'Heybet Akşam';

  @override
  String bulkImportCardCountLabel(int count) {
    return '$count kart';
  }

  @override
  String bulkImportRecordDutySummary(int count, String duty) {
    return '$count personel • $duty';
  }

  @override
  String get bulkImportDutyUnspecified => 'Görev belirtilmedi';

  @override
  String get bulkImportImageRosterCard => 'Nöbet';

  @override
  String get bulkImportImageCardExplanation =>
      'Nöbet görevleri aynı tarihin Nöbet kartında toplanır; Heybet Akşam kendi kartına, diğer görevler ise kendi faaliyet kartlarına eklenir.';

  @override
  String get rosterImageAction => 'Uzun görsel olarak kaydet';

  @override
  String get rosterImageSubtitle =>
      'Excel görünümünde listenin tamamı, tek PNG';

  @override
  String get rosterImageSaving => 'Uzun görsel hazırlanıyor…';

  @override
  String get rosterImageSaved => 'Görsel kaydedildi.';

  @override
  String get rosterImageTooLarge =>
      'Liste okunaklı tek görsel için çok uzun. Daha az kart seçerek tekrar deneyin.';

  @override
  String get appTitle => 'Nizam';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonCancel => 'İptal';

  @override
  String get commonDismiss => 'Vazgeç';

  @override
  String get commonReset => 'Sıfırla';

  @override
  String get commonClose => 'Kapat';

  @override
  String get commonBack => 'Geri';

  @override
  String get commonDelete => 'Sil';

  @override
  String get commonEdit => 'Düzenle';

  @override
  String get commonAdd => 'Ekle';

  @override
  String get commonSelect => 'Seç';

  @override
  String get commonSearch => 'Ara...';

  @override
  String get commonFilter => 'Filtrele';

  @override
  String get commonClear => 'Temizle';

  @override
  String get commonSuccess => 'Başarılı';

  @override
  String get commonError => 'Hata';

  @override
  String get commonWarning => 'Uyarı';

  @override
  String get commonInfo => 'Bilgi';

  @override
  String get commonConfirm => 'Onayla';

  @override
  String get commonYes => 'Evet';

  @override
  String get commonNo => 'Hayır';

  @override
  String get commonOk => 'Tamam';

  @override
  String get commonAll => 'Tümü';

  @override
  String get commonRequired => 'Zorunlu alan';

  @override
  String get commonLoading => 'Yükleniyor...';

  @override
  String get commonNoData => 'Kayıt bulunamadı';

  @override
  String get commonActivity => 'Faaliyet';

  @override
  String get commonApprove => 'Onayla';

  @override
  String get commonReject => 'Reddet';

  @override
  String get commonUnauthorized => 'Bu sayfaya erişim yetkiniz bulunmuyor.';

  @override
  String get activitySelectDutyTitle => 'Görev veya İzin Seçin';

  @override
  String get activityCommonDuty => 'Ortak Görev';

  @override
  String get activityPersonalDuty => 'Kişisel Görev';

  @override
  String get activitySelectPersonalDuty => 'Özel Görev Seç';

  @override
  String get activityDutyChangeTitle => 'Görev / Durum Değiştir';

  @override
  String get activityDutyChangeSubtitle =>
      'Seçilen personel için geçerli görev veya izin durumunu güncelleyin.';

  @override
  String get activityUpdateSuccess => 'Görev başarıyla güncellendi';

  @override
  String get activityScheduleTitle => 'Faaliyet Çizelgesi';

  @override
  String get activityAddPersonnel => 'Personel Ekle';

  @override
  String get activityArchive => 'Faaliyet Arşivi';

  @override
  String get activityDate => 'Tarih';

  @override
  String get activityPersonnelCount => 'Personel Sayısı';

  @override
  String get activityDuty => 'Görev';

  @override
  String get activityShift => 'Vardiya';

  @override
  String get activityNotes => 'Notlar';

  @override
  String get activitySelectDutyHint => 'Bir görev türü seçiniz';

  @override
  String get activitySearchDutyHint => 'Görev ara...';

  @override
  String get activityLeaveType => 'İzin Türü';

  @override
  String get activityDutyChange => 'Görev Değişikliği';

  @override
  String get activityDutyOrLeaveType => 'Görev / İzin Türü';

  @override
  String get activityDutyNoteOptional => 'Açıklama / Not (İsteğe Bağlı)';

  @override
  String get activityDutyNoteHint => 'Örn: Gece nöbeti, özel devriye vb.';

  @override
  String get activityAssignCommonDuty => 'Ortak Görev';

  @override
  String get activityAssignDutyToSelected => 'Seçilen personele görev ata';

  @override
  String get activitySelectCommonDuty => 'Ortak görev seç';

  @override
  String get activityUseCommonDuty => 'Ortak görevi kullan';

  @override
  String activitySquadDutyAssignTitle(String squadName) {
    return '$squadName timine görev ata';
  }

  @override
  String activityPersonnelDutyTitle(String name) {
    return '$name için görev';
  }

  @override
  String activityPersonnelNoteTitle(String name) {
    return '$name için not';
  }

  @override
  String get activitySelectDifferentDuty => 'Farklı görev seç';

  @override
  String get activityDutyNotSelected => 'Görev seçilmedi';

  @override
  String get activityAddOrEditNote => 'Not ekle veya düzenle';

  @override
  String get activityNoNote => 'Not yok';

  @override
  String get activityOptionalNoteHint => 'İsteğe bağlı not';

  @override
  String get activityPreviewHint =>
      'Bilgileri kontrol ettikten sonra görevlendirme önizlemesine geçebilirsiniz.';

  @override
  String activitySelectedPersonnelCount(int count) {
    return '$count personel seçildi';
  }

  @override
  String get activityChange => 'Değiştir';

  @override
  String get activityCommonDutyHelper => 'Tüm seçilen personele uygular';

  @override
  String get activityPersonalDutyLabel => 'Kişiye özel görev';

  @override
  String get activityOutsideSquad => 'Tim Dışı';

  @override
  String get activityAdminAddNotice =>
      'Seçilen personel bu faaliyete eklenecek.';

  @override
  String get activityUserAddNotice =>
      'Personel eklendikten sonra admin onayına gönderilecek.';

  @override
  String get activityCloseNote => 'Notu kapat';

  @override
  String get activityAddNote => 'Not ekle';

  @override
  String get activityEditNote => 'Notu düzenle';

  @override
  String get activityGeneralDutyNoteHint => 'Görevle ilgili not';

  @override
  String get personnelManagementTitle => 'Personel Yönetimi';

  @override
  String get personnelListTitle => 'Personel Listesi';

  @override
  String get personnelAddTitle => 'Yeni Personel Ekle';

  @override
  String get personnelEditTitle => 'Personeli Düzenle';

  @override
  String get personnelName => 'Ad';

  @override
  String get personnelSurname => 'Soyad';

  @override
  String get personnelFullName => 'Ad Soyad';

  @override
  String get personnelRank => 'Rütbe';

  @override
  String get personnelBranch => 'Sınıf / Kuvvet';

  @override
  String get personnelPhone => 'Telefon';

  @override
  String get personnelRole => 'Rol';

  @override
  String get personnelStatus => 'Durum';

  @override
  String get personnelActive => 'Aktif';

  @override
  String get personnelInactive => 'Pasif';

  @override
  String get personnelWarningEnterName => 'Lütfen ad soyad giriniz.';

  @override
  String get personnelWarningSelectRank => 'Lütfen rütbe seçiniz.';

  @override
  String personnelErrorSaveFailed(String error) {
    return 'Personel kaydedilemedi: $error';
  }

  @override
  String personnelEditNamed(String name) {
    return '$name - Düzenle';
  }

  @override
  String get personnelSelectRankHint => 'Rütbe Seçiniz';

  @override
  String get personnelCustomRankLabel => 'Özel Rütbe Metni';

  @override
  String get personnelCustomRankHint => 'Örn: J.Uz.Çvş. (Kıd.Kd.Çvş)';

  @override
  String get personnelSquadLabel => 'Bağlı Olduğu Tim';

  @override
  String get personnelIndependentSquad => 'Bağımsız / Tim Dışı';

  @override
  String get personnelUnitLabel => 'Birlik / Bölük';

  @override
  String get personnelSelectUnitTooltip => 'Birlik seç';

  @override
  String get personnelSelectUnitTitle => 'Birlik seç';

  @override
  String get personnelFrequentlyUsedUnits => 'Sık kullanılan birlikler';

  @override
  String get personnelSearchHint => 'Personel ad, rütbe veya birlik ara...';

  @override
  String get personnelSquadFilter => 'Tim Filtresi';

  @override
  String get personnelNewSquad => 'Yeni Tim';

  @override
  String get personnelAllPersonnel => 'Tüm Personel';

  @override
  String get personnelUnassignedOrOffRoster => 'Boşta / Kadro Dışı';

  @override
  String personnelAuthorizedSquad(String squadName) {
    return 'Yetkili Olduğunuz Tim: $squadName';
  }

  @override
  String get personnelAllUnit => 'Tüm Birlik';

  @override
  String get personnelNoSubscription => 'Abonelik Yok';

  @override
  String get personnelNoCriteriaMatches =>
      'Kriterlere uygun personel bulunamadı.';

  @override
  String get commonSaving => 'Kaydediliyor…';

  @override
  String get commonRetry => 'TEKRAR DENE';

  @override
  String get authLoginTitle => 'Giriş Yap';

  @override
  String get authUsername => 'Kullanıcı Adı';

  @override
  String get authPassword => 'Şifre';

  @override
  String get authLoginButton => 'GİRİŞ YAP';

  @override
  String get authLogoutButton => 'Çıkış Yap';

  @override
  String get authSessionExpired => 'Oturum süresi doldu';

  @override
  String get authInvalidCredentials => 'Geçersiz kullanıcı adı veya parola!';

  @override
  String get authMissionManagement => 'Görev Yönetimi';

  @override
  String get authFirstLoginTitle => 'İlk Giriş: Parola Belirleyin';

  @override
  String authFirstLoginSubtitle(String username) {
    return 'Sayın $username, hesabınız için yeni bir parola belirleyiniz.';
  }

  @override
  String get authNewPassword => 'Yeni Parola';

  @override
  String get authNewPasswordRepeat => 'Yeni Parola (Tekrar)';

  @override
  String get authPasswordsDoNotMatch => 'Parolalar eşleşmiyor!';

  @override
  String get authSavePasswordAndLogin => 'PAROLAYI KAYDET VE GİRİŞ YAP';

  @override
  String get dashboardTitle => 'Ana Sayfa';

  @override
  String get dashboardQuickActions => 'Hızlı İşlemler';

  @override
  String get dashboardStatistics => 'İstatistikler';

  @override
  String get dashboardRecentActivities => 'Son Faaliyetler';

  @override
  String get dashboardActivitySchedule => 'Faaliyet Çizelgesi';

  @override
  String get dashboardDailyDutyEntry => 'Günlük görev gir';

  @override
  String get dashboardMonthlyMatrix => 'Aylık Matris';

  @override
  String get dashboardExcelDistribution => 'Excel / Dağıtım';

  @override
  String get dashboardTemgundrapSubtitle => 'Çizelge oluştur ve yönet';

  @override
  String get dashboardPersonnelAndSquad => 'Personel & Tim';

  @override
  String get dashboardRegisterAndAuth => 'Kayıt ve Yetki';

  @override
  String get dashboardRosterStatus => 'Kadro Durumu';

  @override
  String get dashboardBulkImportText => 'Metinden Toplu Aktar';

  @override
  String get dashboardWhatsAppListUpload => 'WhatsApp / Liste Yükle';

  @override
  String get dashboardBulkImportImage => 'Görselden Toplu Aktar';

  @override
  String get dashboardOcrNameMatch => 'OCR ile isim eşleştir';

  @override
  String get dashboardOcrPlatformWarning =>
      'Görselden aktarım Android ve iOS cihazlarda kullanılabilir.';

  @override
  String get dashboardThemeMilitaryLight => 'Askeri Haki (Açık)';

  @override
  String get dashboardThemeMilitaryDark => 'Taktik Gece (Koyu)';

  @override
  String get dashboardThemeSystem => 'Sistem Teması';

  @override
  String get dashboardSettingsTitle => 'Uygulama Ayarları';

  @override
  String get dashboardThemeMode => 'Tema Modu';

  @override
  String get dashboardPendingAssignments => 'Onay Bekleyen Görevler';

  @override
  String dashboardPendingAssignmentsDesc(int count) {
    return '$count personelin görev değişikliği onay bekliyor';
  }

  @override
  String get dashboardOperations => 'İşlemler';

  @override
  String dashboardPendingConflictsNotice(int count) {
    return '$count Görevlendirmede Çakışma / Rapor Var!';
  }

  @override
  String get dashboardPendingTapToReview =>
      'Onaylamak veya reddetmek için dokunun.';

  @override
  String get dashboardSearchAndReview => 'Arama ve İnceleme';

  @override
  String get settingsChangePassword => 'Şifremi Değiştir';

  @override
  String get settingsNewPassword => 'Yeni Şifreniz';

  @override
  String get settingsPasswordUpdated => 'Şifreniz başarıyla güncellendi!';

  @override
  String settingsUserAccount(String username) {
    return 'Hesap: $username';
  }

  @override
  String get settingsRoleAdmin => 'Rol: Birlik Yöneticisi (Admin)';

  @override
  String get settingsRoleCommander => 'Rol: Tim Komutanı';

  @override
  String get settingsAppTheme => 'Uygulama Teması';

  @override
  String get settingsThemeLight => 'Açık';

  @override
  String get settingsThemeDark => 'Koyu';

  @override
  String get settingsThemeSystem => 'Sistem';

  @override
  String get settingsFullBackup => 'Tam Yedekleme';

  @override
  String get settingsFullBackupSubtitle =>
      'Tüm uygulama verilerini cihazda sakla veya geri yükle';

  @override
  String get settingsUpdate => 'GÜNCELLE';

  @override
  String get matrixTitle => 'Matris ve Çizelge';

  @override
  String get reportTitle => 'Raporlar';

  @override
  String get rosterOutputTitle => 'Çıktı Hazırla';

  @override
  String get rosterSelectCardsHint =>
      'Yazdırılacak kartları seçin. Önceki gün kartları listenin sonunda yer alır. Aynı kişi bir kez yazılır.';

  @override
  String get rosterReload => 'Yeniden yükle';

  @override
  String rosterIncludedItemsCount(int count) {
    return 'Çıktıya Eklenecekler ($count)';
  }

  @override
  String get rosterReorderHint =>
      'Sırayı tutamaçtan sürükleyerek değiştirebilirsiniz.';

  @override
  String get rosterSameDayOutputOrder => 'Aynı Gün — Çıktı Sırası';

  @override
  String get rosterPreviousDayOutputOrder => 'Önceki Gün — Çıktı Sırası';

  @override
  String get rosterSameDayCards => 'Aynı Günün Kartları';

  @override
  String get rosterPreviousDayCards => 'Önceki Günün Kartları';

  @override
  String get rosterNoCardsForDay => 'Bu güne ait kart bulunamadı.';

  @override
  String get rosterAllCardsAdded => 'Bu güne ait tüm kartlar çıktıya eklendi.';

  @override
  String get rosterPreparing => 'Hazırlanıyor…';

  @override
  String rosterPreviewWithCount(int count) {
    return 'Önizle ($count)';
  }

  @override
  String get rosterNoApprovedPersonnel =>
      'Seçilen kartlarda dışa aktarılacak onaylı personel bulunamadı.';

  @override
  String get activityArchiveTitle => 'Faaliyet Arşivi';

  @override
  String get activityArchiveTeamTitle => 'Tim Faaliyet Arşivi';

  @override
  String activityArchiveSelectedCount(int count) {
    return '$count faaliyet seçildi';
  }

  @override
  String get activityArchiveCloseSelection => 'Seçimi Kapat';

  @override
  String get activityArchiveExportSelectedTooltip => 'Seçilenleri Dışa Aktar';

  @override
  String get activityArchiveSelectButton => 'Seç';

  @override
  String get activityArchiveMenuTooltip => 'Arşiv işlemleri';

  @override
  String get activityArchiveMenuHeader => 'Arşiv İşlemleri';

  @override
  String get activityArchiveMenuSubtitle => 'Görünüm ve arşiv araçları';

  @override
  String get activityArchivePrepareOutputTitle => 'Çıktı Hazırla';

  @override
  String get activityArchivePrepareOutputSubtitle =>
      'Kartları seç, sırala ve imzalı çıktı al';

  @override
  String get activityArchiveExportPrintTitle => 'Dışa Aktar / Yazdır';

  @override
  String get activityArchiveExportPrintSubtitle =>
      'Görüntülenen günü paylaş veya yazdır';

  @override
  String get activityArchiveSelectOptionTitle => 'Faaliyet seç';

  @override
  String get activityArchiveSelectOptionSubtitle =>
      'Birden fazla kayıt üzerinde çalış';

  @override
  String get activityArchiveFinishReorder => 'Sıralamayı bitir';

  @override
  String get activityArchiveMoveCards => 'Kartları taşı';

  @override
  String get activityArchiveExitReorderSubtitle => 'Sürükleme modundan çık';

  @override
  String get activityArchiveMoveCardsSubtitle =>
      'Kartları sürükleyerek yeniden sırala';

  @override
  String get activityArchiveResetOrder => 'Sıralamayı sıfırla';

  @override
  String get activityArchiveResetOrderSubtitle => 'Varsayılan sıralamaya dön';

  @override
  String get activityArchiveReturnToday => 'Bugüne dön';

  @override
  String get activityArchiveReturnTodaySubtitle => 'Güncel faaliyetleri göster';

  @override
  String get activityArchiveAuditTitle => 'Çakışmaları denetle';

  @override
  String get activityArchiveAuditSubtitle =>
      'Personel görevlendirmelerini kontrol et';

  @override
  String get activityArchiveFilterByDate => 'Tarihe göre süz';

  @override
  String get activityArchiveFilterByDateSubtitle =>
      'Belirli bir günün arşivini aç';

  @override
  String activityArchiveNoRecordsFound(String date) {
    return '$date tarihine ait faaliyet kaydı bulunamadı.';
  }

  @override
  String get activityArchiveReorderHint =>
      'Kartları tutamaçtan sürükleyerek taşıyın. Sıralama bu güne kaydedilir.';

  @override
  String get activityArchiveConflictAuditTitle =>
      'Geçmiş Kayıt Çakışma Denetimi';

  @override
  String get activityArchiveConflictAuditNone =>
      'Çakışan geçmiş kayıt bulunamadı.';

  @override
  String get activityArchiveConflictAuditReadOnly =>
      'Bu liste salt okunurdur; hiçbir kayıt silinmedi.';

  @override
  String get activityArchiveSaveOrderFailed => 'Sıralama kaydedilemedi.';

  @override
  String get activityArchiveResetOrderFailed => 'Sıralama sıfırlanamadı.';

  @override
  String get activityArchiveOrderResetSuccess =>
      'Kart sıralaması varsayılana döndürüldü.';

  @override
  String get activityArchiveNoActivitiesToExport =>
      'Dışa aktarılacak faaliyet bulunamadı.';

  @override
  String get activityArchiveAllActivitiesDefaultName =>
      'GÜNLÜK TÜM FAALİYETLER';

  @override
  String activityArchiveExportFailed(String error) {
    return 'Dışa aktarılamadı: $error';
  }

  @override
  String get matrixSearchHint => 'Personel veya rütbe ara';

  @override
  String get matrixClearSearchTooltip => 'Aramayı temizle';

  @override
  String get matrixPreviousMonth => 'Önceki ay';

  @override
  String get matrixNextMonth => 'Sonraki ay';

  @override
  String get matrixCloseSearchTooltip => 'Aramayı kapat';

  @override
  String get matrixSearchPersonnelTooltip => 'Personel ara';

  @override
  String get matrixExportExcel => 'Excel\'e Aktar';

  @override
  String get matrixTeamDutyCalendar => 'Tim Görev Takvimi';

  @override
  String get matrixMonthlyTitle => 'Aylık Matris';

  @override
  String get matrixMonthlySubtitle => 'Personel görev ve durum çizelgesi';

  @override
  String get matrixNoMatchingPersonnel =>
      'Aramanızla eşleşen personel bulunamadı';

  @override
  String get matrixNoPersonnelToShow =>
      'Gösterilecek kayıtlı personel bulunmuyor.';

  @override
  String matrixExportFailed(String error) {
    return 'Çizelge dışa aktarılamadı: $error';
  }

  @override
  String get matrixUnassignedTeam => 'Timsiz Personel';

  @override
  String get matrixUnknownTeam => 'Bilinmeyen Tim';

  @override
  String matrixPersonnelCount(int count) {
    return '$count Personel';
  }

  @override
  String get matrixOrderNumberShort => 'S.N.';

  @override
  String get matrixTotalShort => 'Top.';

  @override
  String matrixDaysCount(int count) {
    return '$count gün';
  }

  @override
  String matrixMonthlyScheduleDays(int count) {
    return 'Aylık çizelge · $count gün';
  }

  @override
  String get temgundrapTitle => 'TEMGÜNDRAP Çizelgeleri';

  @override
  String get temgundrapDailyTitle => 'Günlük TEMGÜNDRAP';

  @override
  String get temgundrapArchiveTitle => 'TEMGÜNDRAP Arşivi';

  @override
  String temgundrapFailedToLoad(String error) {
    return 'Çizelgeler yüklenemedi: $error';
  }

  @override
  String get temgundrapArchivedSuccess => 'Çizelge arşive taşındı.';

  @override
  String get temgundrapUnarchivedSuccess => 'Çizelge yeniden taslağa alındı.';

  @override
  String temgundrapUpdateFailed(String error) {
    return 'Çizelge güncellenemedi: $error';
  }

  @override
  String get temgundrapDeleteTitle => 'Çizelgeyi sil';

  @override
  String get temgundrapDeleteContent =>
      'Bu TEMGÜNDRAP çizelgesi kalıcı olarak silinecek.';

  @override
  String temgundrapDeleteFailed(String error) {
    return 'Çizelge silinemedi: $error';
  }

  @override
  String get temgundrapPickDateTooltip => 'Tarih seç';

  @override
  String get temgundrapNewDocument => 'Yeni Çizelge';

  @override
  String get temgundrapEditDocument => 'Çizelgeyi Düzenle';

  @override
  String get temgundrapFailedToLoadDocs => 'Kayıtlar yüklenemedi';

  @override
  String get temgundrapActionsTitle => 'Çizelge İşlemleri';

  @override
  String get temgundrapEditSubtitle => 'Çizelge bilgilerini güncelle';

  @override
  String get temgundrapArchiveOption => 'Arşivle';

  @override
  String get temgundrapArchiveSubtitle => 'Çizelgeyi tamamla ve arşive taşı';

  @override
  String get temgundrapRestoreOption => 'Taslağa al';

  @override
  String get temgundrapRestoreSubtitle => 'Çizelgeyi yeniden düzenlemeye aç';

  @override
  String get temgundrapDeleteSubtitle => 'Bu çizelgeyi kalıcı olarak kaldır';

  @override
  String temgundrapDailyWithCount(int count) {
    return 'Günlük Çizelge ($count)';
  }

  @override
  String temgundrapArchiveWithCount(int count) {
    return 'Arşiv ($count)';
  }

  @override
  String get temgundrapPreviousDay => 'Önceki gün';

  @override
  String get temgundrapNextDay => 'Sonraki gün';

  @override
  String get temgundrapBackToToday => 'BUGÜNE DÖN';

  @override
  String temgundrapOperationsCount(int count) {
    return '$count operasyon';
  }

  @override
  String get temgundrapBadgeDraft => 'TASLAK';

  @override
  String get temgundrapBadgeArchived => 'ARŞİVDE';

  @override
  String get temgundrapNoDailyDraftTitle => 'Bu güne ait taslak çizelge yok';

  @override
  String get temgundrapNoArchivedDocTitle =>
      'Bu tarihte arşivlenmiş çizelge yok';

  @override
  String temgundrapNoDailyDraftMessage(String date) {
    return '$date için yeni bir TEMGÜNDRAP çizelgesi oluşturun.';
  }

  @override
  String get temgundrapNoArchivedDocMessage =>
      'Başka bir tarih seçebilir veya tamamlanan bir taslağı arşivleyebilirsiniz.';

  @override
  String get temgundrapNewDocButton => 'YENİ ÇİZELGE';

  @override
  String get temgundrapPickDateButton => 'TARİH SEÇ';

  @override
  String temgundrapApproverDefaultsLoadFailed(String error) {
    return 'Onay bilgileri yüklenemedi: $error';
  }

  @override
  String get temgundrapAtLeastOneOperationRequired =>
      'En az bir operasyon ekleyin.';

  @override
  String temgundrapSaveFailed(String error) {
    return 'Çizelge kaydedilemedi: $error';
  }

  @override
  String get temgundrapUnitTitle => 'Birlik başlığı';

  @override
  String get temgundrapDocumentDate => 'Çizelge tarihi';

  @override
  String get temgundrapOperations => 'Operasyonlar';

  @override
  String get temgundrapAddOperation => 'Operasyon Ekle';

  @override
  String get temgundrapNoOperationsAddedYet => 'Henüz operasyon eklenmedi.';

  @override
  String get temgundrapEditOperationTooltip => 'Operasyonu düzenle';

  @override
  String get temgundrapDeleteOperationTooltip => 'Operasyonu sil';

  @override
  String get temgundrapApprovalInfo => 'Onay Bilgileri';

  @override
  String get temgundrapApproverName => 'Onaylayan ad soyad';

  @override
  String get temgundrapApproverDuty => 'Görevi';

  @override
  String get temgundrapSaveAsDraft => 'Taslak olarak kaydet';

  @override
  String get temgundrapSaveDocumentButton => 'ÇİZELGEYİ KAYDET';

  @override
  String get temgundrapRequiredField => 'Bu alan zorunludur.';

  @override
  String get temgundrapImportFromActivities => 'Faaliyetlerden İçe Aktar';

  @override
  String get temgundrapImportDialogTitle => 'Faaliyetlerden İçe Aktar';

  @override
  String get temgundrapImportDialogSubtitle =>
      'Günün faaliyetlerini TEMGÜNDRAP operasyonlarına dönüştürün';

  @override
  String get temgundrapImportDialogNoActivities =>
      'Bu tarihte kayıtlı faaliyet bulunamadı.';

  @override
  String temgundrapImportDialogSubmit(int count) {
    return 'FORMA AKTAR ($count)';
  }

  @override
  String temgundrapImportSuccess(int count) {
    return '$count faaliyet forma aktarıldı.';
  }

  @override
  String get activityArchiveExportToTemgundrap => 'TEMGÜNDRAP Olarak Aç';

  @override
  String get activityArchiveExportToTemgundrapSubtitle =>
      'Seçilen faaliyetlerle TEMGÜNDRAP taslağı oluştur';

  @override
  String get pendingApprovalsTitle => 'Bekleyen Görev Onayları';

  @override
  String get pendingApprovalsEmptyTitle => 'Bekleyen Onay Yok';

  @override
  String get pendingApprovalsEmptyDesc =>
      'Onay bekleyen veya çakışan görev kaydı bulunmuyor.';

  @override
  String pendingApprovalsAssignmentConflict(int id) {
    return 'Görevlendirme #$id (ÇAKIŞMA VAR)';
  }

  @override
  String get pendingApprovalsPersonnelLabel => 'Personel';

  @override
  String get pendingApprovalsRequestedDutyLabel => 'Talep Edilen Görev';

  @override
  String pendingApprovalsDescriptionLabel(String description) {
    return 'Açıklama: $description';
  }

  @override
  String get pendingApprovalsApprove => 'ONAYLA';

  @override
  String get pendingApprovalsReject => 'REDDET';

  @override
  String pendingApprovalsApprovalFailed(String reason) {
    return 'Onaylanamadı: $reason';
  }

  @override
  String get activityDeleteTitle => 'Faaliyeti Sil';

  @override
  String activityDeleteConfirm(String name, String date) {
    return '$name ($date) faaliyet kaydı silinecektir. Emin misiniz?';
  }

  @override
  String get activityRenameTitle => 'Faaliyet Adını Değiştir';

  @override
  String get activityRenameLabel => 'Faaliyet adı';

  @override
  String get activityRenameHint => 'Örn. Gece nöbeti';

  @override
  String get activityActionsTitle => 'Faaliyet İşlemleri';

  @override
  String get activityActionsSubtitle =>
      'Bu faaliyet için kullanılabilir işlemler';

  @override
  String get activityApproveAllTitle => 'Tümünü onayla';

  @override
  String get activityApproveAllSubtitle => 'Bekleyen tüm atamaları onayla';

  @override
  String get activityRenameOptionTitle => 'Faaliyet adını değiştir';

  @override
  String get activityRenameOptionSubtitle => 'Kart başlığını yeniden adlandır';

  @override
  String get activityChangeDateOptionTitle => 'Tarihi değiştir';

  @override
  String get activityChangeDateOptionSubtitle =>
      'Faaliyeti başka bir güne taşı';

  @override
  String get activityDeleteOptionTitle => 'Faaliyeti sil';

  @override
  String get activityDeleteOptionSubtitle => 'Bu işlem geri alınamaz';

  @override
  String activityApproveAllSuccess(int count) {
    return '$count atama onaylandı.';
  }

  @override
  String activityApproveAllWithConflicts(
      int approvedCount, int blockedCount, String reasons) {
    return '$approvedCount onaylandı, $blockedCount çakışma nedeniyle beklemede kaldı: $reasons';
  }

  @override
  String activityCreatedBy(String user) {
    return 'Yazan: $user';
  }

  @override
  String get activityStatusApproved => 'ONAYLANDI';

  @override
  String get activityStatusPendingAdmin => 'ADMIN ONAYI BEKLİYOR';

  @override
  String get activityStatusConflictOrRejected => 'ÇAKIŞMA / RED';

  @override
  String get activityChangeDateTitle => 'Faaliyet Tarihini Değiştir';

  @override
  String get activityChangeDateAlreadyOnDate =>
      'Faaliyet zaten seçilen tarihte.';

  @override
  String get activityChangeDatePrepareFailed =>
      'Tarih değişikliği hazırlanamadı.';

  @override
  String activityChangeDatePersonnelCountNotice(int count) {
    return '$count personel yeni tarihe taşınacak.';
  }

  @override
  String activityChangeDatePendingNotice(int count) {
    return '$count personel rapor/görev çakışması nedeniyle yeniden onaya alınacak.';
  }

  @override
  String get activityChangeDateSubmit => 'TARİHİ DEĞİŞTİR';

  @override
  String activityChangeDateMovedNotice(int count, String date) {
    return '$count personel $date tarihine taşındı.';
  }

  @override
  String activityChangeDatePendingCountNotice(int count) {
    return '$count personel yeniden onay bekliyor.';
  }

  @override
  String get activityChangeDateFailed =>
      'Tarih değiştirilemedi. Hedef tarih yeniden kontrol edilmelidir.';

  @override
  String get activityRenameSuccess => 'Faaliyet adı güncellendi.';

  @override
  String activityRenameFailed(String error) {
    return 'Faaliyet adı değiştirilemedi: $error';
  }

  @override
  String get settingsUserNotFound => 'Kullanıcı bulunamadı.';

  @override
  String settingsPasswordUpdateFailed(String error) {
    return 'Şifre güncellenemedi: $error';
  }

  @override
  String get settingsAddTestPersonnelTitle => '10\'ar Test Personeli Ekle';

  @override
  String get settingsAddTestPersonnelSubtitle =>
      'Her time 10 adet sahte personel oluşturur';

  @override
  String settingsTestPersonnelAddedSuccess(int count) {
    return '$count adet test personeli başarıyla eklendi!';
  }

  @override
  String get settingsClearTestPersonnelTitle => 'Test Personellerini Temizle';

  @override
  String get settingsClearTestPersonnelSubtitle =>
      'Yalnızca işaretlenmiş test personellerini temizler';

  @override
  String get settingsDeletePersonnelConfirmTitle => 'Personelleri Sil';

  @override
  String get settingsDeleteTestPersonnelConfirmMessage =>
      'Yalnızca test olarak işaretlenmiş personel kayıtları silinecektir. Emin misiniz?';

  @override
  String get settingsTestPersonnelCleared =>
      'İşaretlenmiş test personelleri temizlendi!';

  @override
  String activityArchiveSelectedActivitiesCount(String dateTitle, int count) {
    return '$dateTitle • $count Seçili Faaliyet';
  }

  @override
  String activityArchiveFallbackPersonnelName(int id) {
    return 'Personel #$id';
  }

  @override
  String get activityArchiveUnknownTeamHistory => 'Tim geçmişi bilinmiyor';

  @override
  String get backupRestoreTitle => 'Yedekleme ve Geri Yükleme';

  @override
  String get backupExportTab => 'Dışa Aktar';

  @override
  String get backupImportTab => 'İçe Aktar';

  @override
  String get backupExportSuccess => 'Tam uygulama yedeği dışa aktarıldı.';

  @override
  String get backupSaveCancelled => 'Kaydetme işlemi iptal edildi.';

  @override
  String backupExportFailed(String error) {
    return 'Yedek dışa aktarılamadı: $error';
  }

  @override
  String get backupImportSuccess => 'Yedek başarıyla geri yüklendi.';

  @override
  String backupImportFailed(String error) {
    return 'Yedek geri yüklenemedi: $error';
  }

  @override
  String backupFilePickerError(String error) {
    return 'Dosya seçilemedi: $error';
  }

  @override
  String get backupInvalidJson => 'Geçerli bir JSON yedek verisi giriniz.';

  @override
  String get backupVerifyButton => 'Yedeği Doğrula';

  @override
  String get backupRestoreConfirmTitle => 'Yedeği Geri Yükle';

  @override
  String get backupRestoreConfirmMessage =>
      'Mevcut tüm veriler yedekteki verilerle değiştirilecektir. Bu işlem geri alınamaz. Devam etmek istiyor musunuz?';

  @override
  String get backupRestoreButton => 'GERİ YÜKLE';

  @override
  String get backupExportSubtitle =>
      'Uygulamanın tam yedeğini cihazınıza kaydedin veya paylaşın.';

  @override
  String get backupImportSubtitle =>
      'Daha önce alınmış bir yedeği yükleyerek verilerinizi geri yükleyin.';

  @override
  String get backupStatsPersonnel => 'Personel Sayısı';

  @override
  String get backupStatsActivities => 'Faaliyet Sayısı';

  @override
  String get backupStatsAssignments => 'Atama Sayısı';

  @override
  String get backupStatsTemgundrap => 'TEMGÜNDRAP Kayıtları';

  @override
  String get backupExportDate => 'Yedek Tarihi';

  @override
  String get backupCopyJson => 'JSON Kopyala';

  @override
  String get backupJsonCopied => 'Yedek verisi panoya kopyalandı.';

  @override
  String get backupDownloadFile => 'Dosya Olarak Kaydet';

  @override
  String get addPersonnelDialogTitle => 'Personel Ekle';

  @override
  String get addPersonnelResultTitle => 'Ekleme sonucu';

  @override
  String addPersonnelResultContent(int added, int already, int conflict) {
    return '$added personel eklendi.\n$already personel zaten kayıtlı.\n$conflict personel çakışma nedeniyle eklenemedi.';
  }

  @override
  String addPersonnelFailed(String error) {
    return 'Personel eklenemedi: $error';
  }

  @override
  String addPersonnelSelectedCount(int count) {
    return '$count personel seçildi';
  }

  @override
  String get addPersonnelLoadError =>
      'Personel bilgileri yüklenemedi. Ekranı kapatıp yeniden deneyin.';

  @override
  String get addPersonnelNoAvailable => 'Eklenebilecek personel bulunamadı.';

  @override
  String get addPersonnelAlreadyRegistered => 'Bu faaliyette zaten kayıtlı';

  @override
  String get addPersonnelStepPersonnel => 'Personel';

  @override
  String get addPersonnelStepDuty => 'Görev';

  @override
  String get addPersonnelAddToActivity => 'Faaliyete Ekle';

  @override
  String get addPersonnelContinue => 'Devam et';

  @override
  String get conflictPersonnelTitle => 'Bazı personeller eklenmedi';

  @override
  String conflictPersonnelMessage(int count) {
    return 'Kayıt tamamlandı. Aynı gün için başka kaydı bulunan $count personel atlandı.';
  }

  @override
  String get conflictPersonnelUnderstood => 'ANLADIM';

  @override
  String get conflictPersonnelFallback => 'Çakışan kayıt';

  @override
  String get conflictPersonnelDetail =>
      'Bu tarihte başka bir faaliyet kaydı bulunuyor.';

  @override
  String get transferPersonnelTitle => 'Personel Taşı';

  @override
  String transferPersonnelSourceLabel(String activityName) {
    return 'Kaynak: $activityName';
  }

  @override
  String get transferPersonnelSelectTarget => 'Hedef Faaliyet Kartını Seçin:';

  @override
  String transferPersonnelNoOtherActivity(String date) {
    return '$date tarihinde başka faaliyet kartı bulunamadı.';
  }

  @override
  String get transferPersonnelCreateNewOption => 'YENİ FAALİYET KARTI OLUŞTUR';

  @override
  String get transferPersonnelNewActivityLabel => 'Yeni faaliyet adı';

  @override
  String get transferPersonnelButton => 'TAŞI';

  @override
  String transferPersonnelSuccess(String name) {
    return '$name başarıyla taşındı.';
  }

  @override
  String get transferPersonnelFailed => 'Taşıma yapılamadı.';

  @override
  String transferPersonnelError(String error) {
    return 'Taşıma hatası: $error';
  }

  @override
  String get transferSquadTitle => 'Tim Taşı';

  @override
  String get transferSquadButton => 'TAŞI';

  @override
  String transferSquadSuccess(String squadName, int count, String skippedNote) {
    return '$squadName: $count personel başarıyla taşındı.$skippedNote';
  }

  @override
  String transferSquadSkippedNote(int count) {
    return ' ($count personel zaten hedef faaliyette olduğu için atlandı)';
  }

  @override
  String get transferSquadAllExisting =>
      'Tüm personel zaten hedef faaliyette mevcut, taşıma yapılmadı.';

  @override
  String transferSquadError(String error) {
    return 'Taşıma hatası: $error';
  }

  @override
  String get excelPickerSelectCardsTitle => 'Çıktıya Eklenecek Kartlar';

  @override
  String get excelPickerNotice =>
      'Ana Heybet kartı dahil edilir. Ek kartları seçin; aynı kişi çıktıda yalnızca bir kez yer alır.';

  @override
  String get excelPickerNoExtraCards => 'Bu güne ait ek kart bulunamadı.';

  @override
  String get excelPickerSameDayCards => 'Aynı Günün Kartları';

  @override
  String get excelPickerPreviousDayCards => 'Önceki Günün Kartları';

  @override
  String excelPickerPreviewButton(int count) {
    return 'Önizleme ($count)';
  }

  @override
  String get excelPickerCombinedPreviewTitle => 'Birleşik Çıktı Önizlemesi';

  @override
  String excelPickerCombinedNotice(int count) {
    return '$count personel • Her kişi bir kez • Toplam baskıda gösterilmez';
  }

  @override
  String get excelPickerSelectExport => 'Çıktı Seç';

  @override
  String get bulkImportHeaderTitle => 'Metinden Toplu Aktarım';

  @override
  String get bulkImportHeaderSubtitle =>
      'WhatsApp / Telegram nöbet listelerini yapıştırıp akıllı ayrıştırın';

  @override
  String get bulkImportMemoryButton => 'Eşleşme Hafızası';

  @override
  String get bulkImportCloseTooltip => 'Kapat';

  @override
  String get bulkImportStepPaste => 'Yapıştır';

  @override
  String get bulkImportStepPreview => 'Önizleme';

  @override
  String get bulkImportStepConfirm => 'Kaydet';

  @override
  String get bulkImportInputPlaceholder => 'Mesaj metnini buraya yapıştırın…';

  @override
  String get bulkImportKeepAuditTextLabel =>
      'Ham metni yerel denetim kaydında sakla';

  @override
  String get bulkImportKeepAuditTextTooltip =>
      'Varsayılan kapalıdır; veri yalnızca bu cihazda tutulur.';

  @override
  String get bulkImportParseButton => 'Metni Ayrıştır ve Önizle';

  @override
  String get bulkImportParsingButton => 'Ayrıştırılıyor...';

  @override
  String get bulkImportStepperUnlockHint =>
      'Tüm kart sorunları çözülünce kaydet adımı açılır';

  @override
  String get bulkImportClearButton => 'Temizle';

  @override
  String get bulkImportPasteSampleButton => 'Örnek Metin';

  @override
  String get bulkImportConfirmTitle => 'Aktarım Özeti ve Kayıt';

  @override
  String get bulkImportConfirmSubtitle =>
      'Ayrıştırılan kayıtlar doğrulanarak veritabanına aktarılacaktır.';

  @override
  String get bulkImportConfirmTotalCards => 'Oluşturulacak Kart:';

  @override
  String get bulkImportConfirmTotalPersonnel => 'Görevlendirilecek Personel:';

  @override
  String get bulkImportConfirmSaveButton => 'TÜMÜNÜ KAYDET';

  @override
  String get bulkImportConfirmReturnButton => 'Önizlemeye Dön';

  @override
  String get bulkImportEmptyTitle => 'Henüz ayrıştırılmış veri yok';

  @override
  String get bulkImportEmptySubtitle =>
      'Sol taraftan metin yapıştırıp \'Metni Ayrıştır\' butonuna basarak başlayabilirsiniz.';

  @override
  String get bulkImportStatTotalCards => 'Kart';

  @override
  String get bulkImportStatTotalPeople => 'Personel';

  @override
  String get bulkImportStatReady => 'Hazır';

  @override
  String get bulkImportStatIssues => 'Sorunlu';

  @override
  String bulkImportFilterAll(int count) {
    return 'Tümü ($count)';
  }

  @override
  String bulkImportFilterProblems(int count) {
    return 'Sorunlar ($count)';
  }

  @override
  String bulkImportFilterReady(int count) {
    return 'Hazır ($count)';
  }

  @override
  String get bulkImportWizardStart => 'Sorun Sihirbazı';

  @override
  String get bulkImportWizardPrev => 'Önceki Sorun';

  @override
  String get bulkImportWizardNext => 'Sonraki Sorun';

  @override
  String get bulkImportConfirmAllSuggestions => 'Tüm Önerileri Onayla';

  @override
  String get bulkImportClearAllCards => 'Tümünü Temizle';

  @override
  String get bulkImportClearAllConfirmTitle => 'Tüm Kartları Temizle';

  @override
  String get bulkImportClearAllConfirmMessage =>
      'Ayrıştırılmış tüm faaliyet kartları silinecektir. Emin misiniz?';

  @override
  String get bulkImportSaveBarSave => 'KAYDET';

  @override
  String get bulkImportSaveBarSaving => 'KAYDEDİLİYOR…';

  @override
  String get bulkImportSaveBarFixIssues => 'Sorunları Düzeltin';

  @override
  String get bulkImportNoCardsToSave => 'Kaydedilecek kart bulunamadı.';

  @override
  String bulkImportUnresolvedPersonnelError(int count) {
    return '$count personel eşleşmedi. Lütfen tüm personelleri seçin veya listeden kaldırın.';
  }

  @override
  String get bulkImportEmptyCardsError =>
      'Personeli bulunmayan boş kartlar var. Lütfen kartları düzenleyin veya silin.';

  @override
  String get bulkImportBlockingIssuesError =>
      'Lütfen önce çözülmemiş kart sorunlarını (tarih, tim veya görev türü) tamamlayın.';

  @override
  String get bulkImportCompletedTitle => 'Aktarım Tamamlandı';

  @override
  String bulkImportSuccessNotification(String activityName, int count) {
    return '$activityName faaliyetine $count personel eklendi.';
  }

  @override
  String bulkImportPersonRemoved(String rank, String name) {
    return '$rank $name kaldırıldı.';
  }

  @override
  String bulkImportBlockRemoved(String activityType) {
    return '$activityType kartı kaldırıldı.';
  }

  @override
  String get bulkImportUndo => 'GERİ AL';

  @override
  String get bulkImportDuplicateTitle => 'Yinelenen Personel';

  @override
  String get bulkImportDuplicateDesc =>
      'Aynı personel aynı gün birden fazla karta atanmış.';

  @override
  String get bulkImportEditBlockTitle => 'Faaliyet kartını düzenle';

  @override
  String get bulkImportBlockDate => 'Tarih';

  @override
  String get bulkImportBlockSquad => 'Bağlı Tim';

  @override
  String get bulkImportBlockActivity => 'Faaliyet / Görev Türü';

  @override
  String get bulkImportBlockTimeRange => 'Saat Aralığı (İsteğe bağlı)';

  @override
  String get bulkImportMemoryTitle => 'Öğrenilen İsim Eşleştirmeleri';

  @override
  String get bulkImportMemoryEmpty =>
      'Henüz kaydedilmiş bir eşleştirme hafızası bulunmuyor.';

  @override
  String get bulkImportMemoryClearAll => 'Tüm Hafızayı Temizle';

  @override
  String get bulkImportMemoryAliasRemoved => 'Eşleştirme silindi.';

  @override
  String get backupRestoreSurfaceTitle => 'Tam yedekleme ve geri yükleme';

  @override
  String get backupRestoreSurfaceSubtitle =>
      'Bulut gerekmez; dosya sizin seçtiğiniz yerde kalır.';

  @override
  String get backupModeExport => 'Yedekle';

  @override
  String get backupModeImport => 'Geri yükle';

  @override
  String get backupInfoWhatIsInsideTitle => 'Yedekte neler var?';

  @override
  String get backupInfoWhatIsInsideDesc =>
      'İsimler, timler, kullanıcılar, telefonlar, görevler, aylık matris, faaliyet arşivi, raporlar, takma adlar, toplu aktarım geçmişi ve TEMGÜNDRAP belgeleri.';

  @override
  String get backupInfoPreserveTitle => 'Uygulama silinse de koruyun';

  @override
  String get backupInfoPreserveDesc =>
      'Açılan kaydet ekranından İndirilenler gibi cihazın yerel bir klasörünü seçin. Uygulamanın kendi klasörüne bırakmayın.';

  @override
  String get backupInfoSecurityTitle => 'Dosyayı güvenli tutun';

  @override
  String get backupInfoSecurityDesc =>
      'Yedek kişisel bilgiler içerir. Yalnızca güvenilir bir yerel klasörde saklayın ve başkalarıyla paylaşmayın.';

  @override
  String get backupSaveToDeviceButton => 'Tam yedeği cihazda sakla';

  @override
  String get backupCopyTextButton => 'Yedek metnini de kopyala';

  @override
  String get backupPickFileButton => 'Yedek dosyası seç';

  @override
  String get backupPasteFromClipboardButton => 'Panodaki eski yedeği kullan';

  @override
  String get backupRestoreExecuteButton => 'Yedeği geri yükle';

  @override
  String get backupPreviewLegacyDate => 'Eski yedek';

  @override
  String get backupPreviewLegacyTitle => 'Eski personel yedeği';

  @override
  String get backupPreviewVerifiedTitle => 'Doğrulanmış tam yedek';

  @override
  String backupPreviewSummary(String date, int personnelCount,
      int activityCount, int assignmentCount, int temgundrapCount) {
    return '$date • $personnelCount personel • $activityCount faaliyet • $assignmentCount görev kaydı • $temgundrapCount TEMGÜNDRAP';
  }

  @override
  String get backupConfirmOverwriteTitle => 'Mevcut veriler değiştirilsin mi?';

  @override
  String get backupConfirmOverwriteMessage =>
      'Tam geri yükleme mevcut personel, görev, matris ve TEMGÜNDRAP kayıtlarının yerine yedekteki verileri koyar. Bu işlem geri alınamaz.';

  @override
  String get backupClipboardEmpty => 'Panoda yedek metni bulunamadı.';

  @override
  String get backupClipboardReadError => 'Panodaki yedek okunamadı.';

  @override
  String get backupPickFilePrompt => 'Önce bir yedek dosyası seçin.';

  @override
  String get backupTextCopied => 'Yedek metni panoya kopyalandı.';

  @override
  String get backupVerifiedReady => 'Yedek doğrulandı ve geri yüklemeye hazır.';

  @override
  String get backupCreateFailed =>
      'Yedek oluşturulamadı. Lütfen tekrar deneyin.';

  @override
  String get backupFileReadError => 'Yedek dosyası okunamadı.';

  @override
  String get backupRestoreFailedDataPreserved =>
      'Yedek geri yüklenemedi; mevcut veriler korunmuştur.';

  @override
  String backupLegacyImportSuccess(int count) {
    return '$count yeni personel eski yedekten aktarıldı.';
  }

  @override
  String backupFullRestoreSuccess(
      int personnelCount, int activityCount, int temgundrapCount) {
    return 'Geri yükleme tamamlandı: $personnelCount personel, $activityCount faaliyet ve $temgundrapCount TEMGÜNDRAP belgesi.';
  }

  @override
  String activityDutyForPersonnel(String name) {
    return '$name için görev';
  }

  @override
  String get bulkImportBannerTitle => 'Metinden Toplu Aktarım';

  @override
  String get bulkImportManageMemoryTooltip =>
      'Sistem Hafızasını (Takma Adları) Yönet';

  @override
  String get bulkImportStepSaveLockedTooltip =>
      'Tüm kart sorunları çözülünce kaydet adımı açılır';

  @override
  String get bulkImportConfirmCannotSave => 'Kaydedilemiyor';

  @override
  String get bulkImportConfirmReadyToSave => 'Kayda Hazır';

  @override
  String get bulkImportConfirmResolveIssues =>
      'Lütfen önizleme adımına dönüp sorunları çözün.';

  @override
  String bulkImportConfirmSummary(
      int cardCount, int personnelCount, int dayCount) {
    return '$cardCount kart, $personnelCount personel, $dayCount gün';
  }

  @override
  String get bulkImportInputRawTitle => 'Ham Metni Yapıştırın:';

  @override
  String get bulkImportInputRawSubtitle =>
      'Tarih, görev türü ve personel listesini içeren mesajı olduğu gibi yapıştırabilirsiniz.';

  @override
  String get bulkImportKeepAuditTextDesc =>
      'Varsayılan kapalıdır; veri yalnızca bu cihazda tutulur.';

  @override
  String get bulkImportInputPlaceholderShort =>
      'Mesaj metnini buraya yapıştırın…';

  @override
  String get bulkImportParseAndCreateCards => 'Metni Ayrıştır ve Önizle';

  @override
  String get bulkImportEmptyNoCardIssues => 'Kartlara bağlı sorun kalmadı';

  @override
  String get bulkImportEmptyAllIssuesResolved => 'Tüm kart sorunları çözüldü';

  @override
  String get bulkImportEmptyCheckNoticePanel =>
      'Kalan kritik ayrıştırma sorunlarını yukarıdaki uyarı panelinden inceleyin.';

  @override
  String get bulkImportEmptyReturnToAllCards =>
      'İsterseniz tüm faaliyet kartlarına geri dönebilirsiniz.';

  @override
  String get bulkImportEmptyShowAllCards => 'TÜM KARTLARI GÖSTER';

  @override
  String bulkImportStatCardCount(int count) {
    return '$count Kart';
  }

  @override
  String bulkImportStatPersonnelCount(int count) {
    return '$count Personel';
  }

  @override
  String bulkImportStatDayCount(int count) {
    return '$count Gün';
  }

  @override
  String get bulkImportSearchHint => 'Personel, tim veya satır ara';

  @override
  String get bulkImportFilterProblemsLabel => 'Sorunlar';

  @override
  String get bulkImportCorrectnessPanelTitle => 'Doğruluk Paneli';

  @override
  String get bulkImportCannotSaveStatus => 'Kaydedilemiyor';

  @override
  String get bulkImportAllChecksPassed => 'Tüm kontroller tamam';

  @override
  String bulkImportActionsRequiredBeforeSave(int count) {
    return 'Kaydetmeden önce $count işlem tamamlanmalı';
  }

  @override
  String bulkImportOptionalReviews(int count) {
    return '$count isteğe bağlı inceleme';
  }

  @override
  String bulkImportCriticalErrors(int count) {
    return '$count kritik hata';
  }

  @override
  String bulkImportReviewsCount(int count) {
    return '$count inceleme';
  }

  @override
  String get bulkImportMetricCard => 'kart';

  @override
  String get bulkImportMetricPersonnel => 'personel';

  @override
  String get bulkImportMetricDay => 'gün';

  @override
  String get bulkImportMetricCritical => 'kritik';

  @override
  String get bulkImportMetricReview => 'inceleme';

  @override
  String bulkImportIgnoredLinesNotice(int count) {
    return '$count başlık, toplam veya not satırı personel kaydı olarak alınmadı.';
  }

  @override
  String get bulkImportNoCardsYet => 'Henüz Kart Oluşturulmadı';

  @override
  String get bulkImportReturnToPastePrompt =>
      'Yapıştır adımına dönüp mesajı yapıştırın.';

  @override
  String get bulkImportStatusCritical => 'Kritik';

  @override
  String get bulkImportStatusReview => 'İnceleme';

  @override
  String get bulkImportFixAction => 'Düzelt';

  @override
  String bulkImportLineNumber(int number) {
    return 'Satır $number';
  }

  @override
  String get bulkImportDuplicateListTitle => 'Bu Liste Daha Önce Aktarıldı';

  @override
  String bulkImportDuplicateListMessage(
      String dates, String recordDate, String user, int activeCount) {
    return '$dates tarihli bu içerik $recordDate tarihinde $user tarafından kaydedilmiş.\n\nVeritabanında bu listeye ait $activeCount personel kaydı aktif duruyor. Eksik olanları tamamlamak veya yeniden aktarmak istiyor musunuz?';
  }

  @override
  String get bulkImportCompleteMissingOrReimport =>
      'EKSİKLERİ TAMAMLA / YENİDEN AKTAR';

  @override
  String bulkImportSummaryActivitiesProcessed(int count) {
    return '$count günlük faaliyet işlendi.';
  }

  @override
  String bulkImportSummaryPersonnelAdded(int count) {
    return '$count yeni personel eklendi.';
  }

  @override
  String bulkImportSummaryAlreadyAssigned(int count) {
    return '$count personel zaten o görevde ekliydi.';
  }

  @override
  String bulkImportSummaryDeduplicated(int count) {
    return '$count tekrar tekilleştirildi.';
  }

  @override
  String bulkImportSummarySkippedConflict(int count) {
    return '$count çakışan kayıt atlandı.';
  }

  @override
  String bulkImportSuccessBanner(
      int blockCount, int activityCount, int personnelCount) {
    return '$blockCount blok → $activityCount günlük faaliyet, $personnelCount personel başarıyla eklendi.';
  }

  @override
  String bulkImportSaveButtonSummary(int blockCount, int dayCount) {
    return '$blockCount blok -> $dayCount günlük faaliyet';
  }

  @override
  String bulkImportSaveActivitiesWithCardCount(int count) {
    return 'Faaliyetleri Kaydet ($count Kart)';
  }

  @override
  String get bulkImportNextReview => 'Sonraki inceleme';

  @override
  String get bulkImportOpenNextProblem => 'Sonraki sorunu aç';

  @override
  String bulkImportRemainingActionsBeforeSave(int count) {
    return 'Kaydetmek için $count işlem kaldı';
  }

  @override
  String bulkImportCriticalAndReviewCount(int criticalCount, int reviewCount) {
    return '$criticalCount kritik hata • $reviewCount inceleme';
  }

  @override
  String get bulkImportPendingReviewItemsTitle =>
      'İnceleme Bekleyen Ögeler Var';

  @override
  String bulkImportReviewItemsSubtitle(int count) {
    return '$count eşleşme/tim kontrolü gerektiriyor';
  }

  @override
  String get bulkImportReadyToSaveSubtitle => 'Kayda hazır';

  @override
  String get bulkImportHighlightedCardsPrompt =>
      'Lütfen aşağıda vurgulanan kartlardaki eksik personelleri eşleştirin, tekrarları düzeltin veya boş kartları silin.';

  @override
  String get bulkImportDuplicateSubtitle =>
      'Aynı personel aynı tarihte birden fazla görevde bulunuyor. Aktarmadan önce önizlemedeki tekrarları düzeltin.';

  @override
  String get bulkImportReturnToPreviewButton => 'ÖNİZLEMEYE DÖN';

  @override
  String get bulkImportDefaultTeamOption => 'Varsayılan / Personel Timi';

  @override
  String get bulkImportCustomOption => 'DİĞER (Elle Yaz...)';

  @override
  String get bulkImportQuickDutySelection => 'Hızlı Görev Seçimi';

  @override
  String get bulkImportSelectDutyHint => 'Görev seç';

  @override
  String get bulkImportSelectDutyType => 'Görev / Faaliyet Türü Seçin';

  @override
  String get bulkImportCustomDutyName => 'Görev / Faaliyet Adı (Elle Düzenle)';

  @override
  String get bulkImportSelectTeam => 'Takım / Tim Seçin';

  @override
  String get bulkImportCustomTeamName => 'Takım / Tim Adı (Elle Düzenle)';

  @override
  String get bulkImportApplyChanges => 'DEĞİŞİKLİKLERİ UYGULA';

  @override
  String get bulkImportDeleteAliasTitle => 'Eşleşmeyi Sil';

  @override
  String bulkImportDeleteAliasConfirm(
      String rawName, String rank, String name) {
    return '\'$rawName\' ➔ \'$rank $name\' öğrenilmiş takma ad eşleşmesi silinsin mi?';
  }

  @override
  String bulkImportAliasDeletedFromMemory(String name) {
    return '\'$name\' hafızadan silindi.';
  }

  @override
  String get bulkImportSystemMemoryTitle => 'Sistem Hafızası';

  @override
  String bulkImportLearnedAliasesCount(int count) {
    return '$count Öğrenilmiş İsim Takma Adı';
  }

  @override
  String get bulkImportSearchAliasHintMobile => 'Yazım veya personel adı ara';

  @override
  String get bulkImportSearchAliasHintDesktop =>
      'Metindeki yazım veya personel adıyla ara...';

  @override
  String get bulkImportNoAliasFoundForSearch =>
      'Aramanıza uygun takma ad bulunamadı.';

  @override
  String get bulkImportNoLearnedAliasesYet =>
      'Henüz öğrenilmiş bir takma ad bulunmuyor.\nToplu aktarımlarda onayladığınız eşleşmeler otomatik hafızaya alınır.';

  @override
  String get bulkImportTextName => 'Metindeki ad';

  @override
  String get bulkImportMatchedPersonnel => 'Eşleştiği personel';

  @override
  String get bulkImportDeleteAliasTooltip => 'Takma adı hafızadan sil';

  @override
  String get bulkImportUnassignedOrOtherPersonnel =>
      'Timsiz / Diğer Personeller';

  @override
  String get bulkImportPersonnelNotSelected => 'Personel seçilmedi';

  @override
  String get bulkImportAutoMatchedFromMemory => 'Hafızadan Otomatik Eşleşti';

  @override
  String get bulkImportFromMemory => 'Hafızadan';

  @override
  String bulkImportInText(String text) {
    return 'Metinde: $text';
  }

  @override
  String get bulkImportRemovePersonnelTooltip => 'Personeli kaldır';

  @override
  String get bulkImportSelectedError => 'SEÇİLİ HATA';

  @override
  String get bulkImportReviewedPersonnel => 'İNCELENEN PERSONEL';

  @override
  String bulkImportDuplicateOnSameDate(String assignments) {
    return 'Aynı tarihte ayrıca: $assignments';
  }

  @override
  String get bulkImportTeamMismatchAccept => 'Tim disi gorev (Kabul et)';

  @override
  String get bulkImportUserConfirmed => 'Kullanıcı onayladı';

  @override
  String get bulkImportTeamMismatchDuty => 'Tim disi gorev';

  @override
  String get bulkImportDeleteAliasAction => 'SİL';

  @override
  String bulkImportCheckMatchWithPercent(int percent) {
    return 'Eşleşmeyi kontrol edin (%$percent)';
  }

  @override
  String get bulkImportCheckMatch => 'Eşleşmeyi kontrol edin';

  @override
  String get bulkImportMatched => 'Eşleşti';

  @override
  String get bulkImportNotMatched => 'Eşleşmedi';

  @override
  String bulkImportError(String error) {
    return 'Hata oluştu: $error';
  }

  @override
  String get bulkImportNoPersonnelToAdd => 'Eklenecek personel bulunamadı.';

  @override
  String get bulkImportClearPreviewTitle => 'Önizlemeyi temizle?';

  @override
  String get bulkImportClearPreviewMessage =>
      'Oluşturulan tüm kartlar ve ayrıştırma uyarıları kaldırılacak.';

  @override
  String get bulkImportAllSuggestionsConfirmed =>
      'Tüm önerilen personel eşleşmeleri onaylandı.';

  @override
  String bulkImportPersonAddedToDbAndMatched(
      String rank, String name, String team) {
    return '$rank $name veritabanına ($team) eklendi ve eşleştirildi.';
  }

  @override
  String get commonNoTeam => 'Timsiz';

  @override
  String get bulkImportSelectDate => 'Tarih seç';

  @override
  String get personnelPageTitle => 'Personel ve Timler';

  @override
  String get personnelBackupRestoreTooltip => 'Yedekle ve geri yükle';

  @override
  String get personnelCommanderDelegationTooltip => 'Komutan yetkileri';

  @override
  String get personnelNewSquadTooltip => 'Yeni tim';

  @override
  String get personnelManagementActionsTooltip => 'Yönetim işlemleri';

  @override
  String get personnelManagementActionsTitle => 'Yönetim İşlemleri';

  @override
  String get personnelManagementActionsSubtitle =>
      'Personel ve uygulama yönetimi';

  @override
  String get personnelCreateSquadOptionTitle => 'Yeni tim';

  @override
  String get personnelCreateSquadOptionSubtitle => 'Yeni bir tim oluştur';

  @override
  String get personnelCommanderOptionTitle => 'Komutan yetkileri';

  @override
  String get personnelCommanderOptionSubtitle =>
      'Tim komutanlarını ve yetkileri yönet';

  @override
  String get personnelBackupOptionTitle => 'Yedekle ve geri yükle';

  @override
  String get personnelBackupOptionSubtitle =>
      'Uygulama verilerini güvenli şekilde yönet';

  @override
  String get personnelAddButton => 'Personel Ekle';

  @override
  String personnelListCount(int count) {
    return 'Personel Listesi ($count Kişi)';
  }

  @override
  String get personnelOfficialOrderSubtitle => 'Resmi Tim & Kıdem Sıralı';

  @override
  String get personnelUnassignedSquad => 'Boşta / Kadro Dışı Personeller';

  @override
  String get personnelUnknownSquad => 'Bilinmeyen Tim';

  @override
  String personnelCountSubtitle(int count) {
    return '$count personel';
  }

  @override
  String personnelUnitAndRegistration(String unit, String date) {
    return 'Birlik: $unit | Kayıt: $date';
  }

  @override
  String get personnelActionsTooltip => 'İşlemler';

  @override
  String get personnelDeactivateTitle => 'Personeli Pasifleştir';

  @override
  String personnelDeactivateConfirm(String rank, String name) {
    return '$rank $name isimli personel pasifleştirilecektir. Geçmiş görev ve raporları korunur. Emin misiniz?';
  }

  @override
  String get personnelDeactivateAction => 'PASİFLEŞTİR';

  @override
  String get personnelActionsMenuTitle => 'Personel İşlemleri';

  @override
  String get personnelEditOptionTitle => 'Düzenle / Tim değiştir';

  @override
  String get personnelEditOptionSubtitle => 'Personel bilgilerini güncelle';

  @override
  String get personnelMakeCommanderOptionTitle => 'Komutan yetkileri';

  @override
  String get personnelMakeCommanderOptionSubtitle =>
      'Tim komutanı yap veya yetki ver';

  @override
  String get personnelDeleteOptionTitle => 'Personeli sil';

  @override
  String get personnelDeleteOptionSubtitle => 'Bu işlem geri alınamaz';

  @override
  String get personnelAddModalTitle => 'Personel Ekle';

  @override
  String get personnelAddSingleOptionTitle => 'Tek Personel Ekle';

  @override
  String get personnelAddSingleOptionSubtitle =>
      'Bilgileri form üzerinden girin';

  @override
  String get personnelAddBulkOptionTitle => 'Metinden Toplu Ekle';

  @override
  String get personnelAddBulkOptionSubtitle => 'Listeyi yapıştırıp önizleyin';

  @override
  String personnelBulkImportSuccess(int added, int updated, int skipped) {
    return '$added personel eklendi, $updated personel güncellendi, $skipped satır atlandı.';
  }

  @override
  String personnelMakeCommanderTitle(String rank, String name) {
    return '⭐ Tim Komutanı Yap: $rank $name';
  }

  @override
  String get personnelMakeCommanderDescription =>
      'Bu personeli bir Time Komutan olarak atayabilir ve giriş yetkisi verebilirsiniz.';

  @override
  String get personnelUsernameLabel => 'Kullanıcı Adı (Giriş için)';

  @override
  String get personnelTargetSquadLabel => 'Komutanı Olacağı Tim';

  @override
  String get personnelFirstLoginPasswordHint =>
      '💡 Personel ilk girişinde kendi parolasını belirleyecektir.';

  @override
  String get personnelMakeCommanderAction => 'KOMUTAN YAP VE YETKİLENDİR';

  @override
  String get personnelUsernameAndSquadWarning =>
      'Lütfen kullanıcı adı ve tim seçiniz.';

  @override
  String personnelCommanderSuccess(String name) {
    return '$name Tim Komutanı olarak yetkilendirildi!';
  }

  @override
  String get personnelCommanderDelegationTitle =>
      'Tim Komutanı Yetki Devri / Atama';

  @override
  String get personnelNoCommandersFound =>
      'Kayıtlı Tim Komutanı hesabı bulunamadı.';

  @override
  String personnelCommanderLabel(String name) {
    return 'Komutan: $name';
  }

  @override
  String get personnelAssignedSquadLabel => 'Atanan Tim';

  @override
  String get personnelUnassignedOrUnauthorized => 'BOŞTA / Yetkisiz';

  @override
  String get personnelAuthorizeNewCommander => 'YENİ KOMUTAN YETKİLENDİR';

  @override
  String get personnelNewCommanderDialogTitle => 'Yeni Komutan Yetkilendirme';

  @override
  String get personnelUsernameExampleLabel => 'Kullanıcı Adı (Örn: ahmet.kaya)';

  @override
  String get personnelNoPasswordNeededHint =>
      '💡 Şifre istenmez. Kullanıcı ilk girişinde kendi parolasını belirler.';

  @override
  String get personnelAuthorizeAction => 'YETKİLENDİR';

  @override
  String get squadCreateTitle => 'Yeni Tim Oluştur';

  @override
  String get squadCreateDescription =>
      'Tim bilgilerini girin. Komutan hesabını şimdi veya daha sonra atayabilirsiniz.';

  @override
  String get squadNameLabel => 'Tim adı';

  @override
  String get squadNameHint => 'Örn. 1-B Timi';

  @override
  String get squadNameRequired => 'Tim adı zorunludur';

  @override
  String get squadCommanderUserLabel => 'Komutan kullanıcı adı';

  @override
  String get squadCommanderPasswordHint =>
      'Komutan ilk girişinde kendi parolasını belirler.';

  @override
  String get squadCreateAction => 'Tim Oluştur';

  @override
  String get personnelCustomRankDropdownOption =>
      'DİĞER / ÖZEL RÜTBE (Elle Gir)';

  @override
  String personnelSquadsLoadError(String error) {
    return 'Timler yüklenemedi: $error';
  }

  @override
  String get bulkPersonnelImportTitle => 'Metinden Personel Ekle';

  @override
  String get bulkPersonnelInputLabel => 'Personel listesini yapıştırın';

  @override
  String get bulkPersonnelTargetSquadLabel => 'Hedef tim';

  @override
  String get bulkPersonnelOutsideSquad => 'Tim dışı';

  @override
  String bulkPersonnelCountFound(int count) {
    return '$count personel bulundu';
  }

  @override
  String bulkPersonnelUnknownRankCount(int count) {
    return '$count satırda rütbe bulunamadı. Kaydetmeden önce seçin.';
  }

  @override
  String bulkPersonnelUnreadableLines(int count) {
    return '$count satır okunamadı ve eklenmeyecek.';
  }

  @override
  String bulkPersonnelDuplicatesSkipped(int count) {
    return '$count mükerrer satır kayıtta atlanacak.';
  }

  @override
  String get bulkPersonnelNeedsIdentityDecision =>
      'Mevcut kişi veya ayrı kişi seçilmeli';

  @override
  String get bulkPersonnelDuplicateWillSkip => 'Mükerrer kayıt • Atlanacak';

  @override
  String get bulkPersonnelRankRequired => 'Rütbe seçilmeli';

  @override
  String get bulkPersonnelRemoveTooltip => 'Listeden çıkar';

  @override
  String get bulkPersonnelIdentityDecisionLabel => 'Personel kimliği';

  @override
  String get bulkPersonnelDecisionAuto => 'Karar seçin / aynı kayıt atlanır';

  @override
  String get bulkPersonnelDecisionNew => 'Ayrı bir kişi olarak ekle';

  @override
  String get bulkPersonnelDecisionSkip => 'Bu satırı atla';

  @override
  String bulkPersonnelDecisionUpdate(
      int id, String rank, String unit, String passiveSuffix) {
    return 'Güncelle: #$id • $rank • $unit$passiveSuffix';
  }

  @override
  String get bulkPersonnelPassiveSuffix => ' • Pasif kalır';

  @override
  String get bulkPersonnelNameLabel => 'Ad Soyad';

  @override
  String get bulkPersonnelRankLabel => 'Rütbe';

  @override
  String get bulkPersonnelUnitLabel => 'Birlik';

  @override
  String get bulkPersonnelSquadLabel => 'Tim';

  @override
  String get bulkPersonnelPreviewAction => 'ÖNİZLE';

  @override
  String get bulkPersonnelSavingAction => 'KAYDEDİLİYOR';

  @override
  String get bulkPersonnelSaveAction => 'KAYDET';

  @override
  String get commonActions => 'İşlemler';

  @override
  String commonErrorWithDetails(String error) {
    return 'Hata: $error';
  }

  @override
  String get squadCommanderOptionalHint => 'İsteğe bağlı';

  @override
  String bulkPersonnelErrorSaveFailed(String error) {
    return 'Personel aktarımı kaydedilemedi: $error';
  }

  @override
  String transferActivitiesNoOtherActivities(String date) {
    return '$date tarihinde başka faaliyet kartı bulunamadı.';
  }

  @override
  String get transferSquadAllAlreadyPresent =>
      'Tüm personel zaten hedef faaliyette mevcut, taşıma yapılmadı.';

  @override
  String get activityArchiveOrderSaveFailed => 'Sıralama kaydedilemedi.';

  @override
  String get activityArchiveOrderResetFailed => 'Sıralama sıfırlanamadı.';

  @override
  String activityArchiveDayActivityCount(String day, int count) {
    return '$day • $count faaliyet';
  }

  @override
  String activityArchiveExportSubtitle(
      String date, int count, String squadText) {
    return '$date • $count Faaliyet$squadText';
  }

  @override
  String get rosterSelectedCardsEmpty => 'Henüz kart eklenmedi.';

  @override
  String get rosterSelectedCardsRemoveTooltip => 'Çıktıdan çıkar';

  @override
  String collapsibleSquadCardWarningCount(int count) {
    return '$count uyarı';
  }

  @override
  String get archiveHeaderControlCenter => 'KONTROL MERKEZİ';

  @override
  String get archiveHeaderSquadArchive => 'TİM ARŞİVİ';

  @override
  String archiveHeaderRecordCount(int count) {
    return '$count Kayıt';
  }

  @override
  String archiveHeaderPendingCount(int count) {
    return '$count Bekliyor';
  }

  @override
  String get archiveHeaderExportPrint => 'Dışa Aktar / Yazdır';

  @override
  String get archiveExportSheetTitle => 'Dışa Aktar ve Yazdır';

  @override
  String get archiveExportSheetTimeRangeLabel => 'Saat Aralığı (İsteğe Bağlı)';

  @override
  String get archiveExportSheetTimeRangeHint =>
      'Örn: 06.00-08.00 veya 20.00-08.00';

  @override
  String get archiveExportSheetTimeRangeNote =>
      'Saat girmek istemiyorsanız boş bırakıp doğrudan aşağıdaki seçeneklerden birine basabilirsiniz.';

  @override
  String get archiveExportExcelTitle => 'Excel Olarak Aktar (.xlsx)';

  @override
  String get archiveExportExcelSubtitle =>
      'Hesap tabloları ve dijital arşiv için';

  @override
  String get archiveExportPdfTitle => 'PDF Belgesi Paylaş';

  @override
  String get archiveExportPdfSubtitle =>
      'Askeri formatta PDF oluşturur ve paylaşır';

  @override
  String get archiveExportPrintTitle => 'Doğrudan Yazdır';

  @override
  String get archiveExportPrintSubtitle =>
      'Bağlı yazıcıdan doğrudan çıktı alır';

  @override
  String get archiveExportTextTitle => 'Metin Listesi Paylaş';

  @override
  String get archiveExportTextSubtitle =>
      'WhatsApp/SMS için hizalı metin çıktısı';

  @override
  String get archivePreviousDayTooltip => 'Önceki gün';

  @override
  String get archiveNextDayTooltip => 'Sonraki gün';

  @override
  String archiveActivityCount(int count) {
    return '$count faaliyet';
  }

  @override
  String get personnelPickerTitle => 'Personel Seç';

  @override
  String get personnelPickerSearchHintSingle => 'İsim, soyisim veya rütbe ara';

  @override
  String get personnelPickerSearchHintMulti => 'İsim, rütbe veya tim ara';

  @override
  String get personnelPickerAll => 'Tümü';

  @override
  String get personnelPickerSuggestedMatch => 'Önerilen Eşleşme';

  @override
  String get personnelPickerSelectedPersonnel => 'Seçilen Personel';

  @override
  String get personnelPickerRecent => 'Son Seçilenler';

  @override
  String get personnelPickerUnassignedTeam => 'Tim Dışı';

  @override
  String get personnelPickerUnknownTeam => 'Bilinmeyen Tim';

  @override
  String personnelPickerTeamMemberCount(String teamName, int count) {
    return '$teamName — $count kişi';
  }

  @override
  String personnelPickerSelectedCount(int count) {
    return '$count kişi seçili';
  }

  @override
  String get personnelPickerNoMorePersonnel =>
      'Eklenebilecek personel kalmadı.';

  @override
  String personnelPickerRegisteredWithReason(String teamName, String reason) {
    return '$teamName • Kayıtlı: $reason';
  }

  @override
  String get personnelPickerNotFoundTitle =>
      'Aramanızla eşleşen personel bulunamadı.';

  @override
  String get personnelPickerNotFoundSubtitle =>
      'Yeni bir kayıt gerekiyorsa Personel Yönetimi ekranını kullanın.';

  @override
  String get activityExistingDialogTitle => 'Aynı faaliyet zaten var';

  @override
  String activityExistingDialogFound(String activityName, int count) {
    return '“$activityName” adlı $count kayıt bulundu.';
  }

  @override
  String get activityExistingDialogToUpdate => 'Güncellenecek faaliyet';

  @override
  String activityExistingDialogFoundDate(
      String date, String activityName, int count) {
    return '$date tarihinde “$activityName” adlı $count kayıt bulundu.';
  }

  @override
  String activityExistingDialogNewPersonnelToAdd(int count) {
    return '$count yeni personel eklenecek';
  }

  @override
  String activityExistingDialogAlreadyRegistered(int count) {
    return '$count personel zaten kayıtlı';
  }

  @override
  String activityExistingDialogDifferentPersonnelCountNote(int count) {
    return '$count personelin görev/not bilgisi farklı';
  }

  @override
  String get activityExistingDialogDifferentDutyNote =>
      'görev/not bilgisi farklı';

  @override
  String get activityExistingDialogUpdateDifferent =>
      'Farklı görev/not bilgilerini güncelle';

  @override
  String get activityExistingDialogKeepIfUnselected =>
      'Seçilmezse mevcut bilgiler korunur.';

  @override
  String get activityExistingDialogCreateNew => 'YENİ FAALİYET OLUŞTUR';

  @override
  String get activityExistingDialogAddToExisting => 'MEVCUDA EKLE';

  @override
  String get activityBatchDutyResetDialogTitle => 'Görevler sıfırlansın mı?';

  @override
  String activityBatchDutyResetDialogDesc(String squadName) {
    return '$squadName timindeki tüm görev seçimleri kaldırılacak.';
  }

  @override
  String get activityBatchDutyAssignTitle => 'Toplu görev ata';

  @override
  String activityBatchDutyAssignSquadDesc(String squadName) {
    return '$squadName timindeki tüm personele uygulanır';
  }

  @override
  String get activityBatchDutyResetActionTitle => 'Görevleri sıfırla';

  @override
  String get activityBatchDutyResetActionSubtitle =>
      'Timdeki tüm görev seçimlerini kaldır';

  @override
  String activityBatchDutyAssignSquadTooltip(String squadName) {
    return '$squadName timine toplu görev ata';
  }

  @override
  String activityPersonnelCountBadge(int count) {
    return '$count personel';
  }

  @override
  String get activitySelectedPersonnelEditHint =>
      'Bir personele farklı görev veya not vermek için adına dokunun.';

  @override
  String get activityPersonnelSelectionEmpty =>
      'Aramaya uygun personel bulunamadı.';

  @override
  String get activityFormSelectActivityPrompt => 'Faaliyet seçin';

  @override
  String get activityFormSelectActivityTitle => 'Faaliyet Seç';

  @override
  String get activityFormActivityNameTitle => 'Faaliyet adı';

  @override
  String get activityFormActivityNameHint => 'Faaliyet adını yazın';

  @override
  String get activityFormActivityNameRequired => 'Faaliyet adı zorunludur';

  @override
  String activityFormSelectedBadge(int count) {
    return 'Seçilenler ($count)';
  }

  @override
  String activityFormEditDutyLabel(String name) {
    return '$name görevini düzenle';
  }

  @override
  String activityFormRemoveSelectionTooltip(String name) {
    return '$name seçimini kaldır';
  }

  @override
  String activityAssignmentPreviewError(String error) {
    return 'Görevlendirme kaydedilemedi: $error';
  }

  @override
  String get activityAssignmentPreviewTitle => 'Görevlendirme Önizlemesi';

  @override
  String get activityAssignmentBackAndEdit => 'Geri dön ve düzelt';

  @override
  String activityAssignmentConflictWarning(int count) {
    return '$count personel mevcut görev, izin veya rapor çakışması nedeniyle kaydedilmeyecek.';
  }

  @override
  String activityAssignmentTeamSummary(
      String teamName, int count, String summary) {
    return '$teamName • $count kişi • $summary';
  }

  @override
  String get activityAssignmentPendingApproval => 'Admin onayı bekleyecek';

  @override
  String get activityFormTitle => 'Faaliyet Çizelgesi';

  @override
  String get activityFormBulkPasteTooltip => 'Toplu metin yapıştır';

  @override
  String activityFormSquadError(String error) {
    return 'Tim verileri alınamadı: $error';
  }

  @override
  String activityFormPersonnelLoadError(String error) {
    return 'Personel yüklenemedi: $error';
  }

  @override
  String get activityFormNoSquadWarning =>
      'Henüz bir time atanmadınız. Lütfen yöneticinizle iletişime geçin.';

  @override
  String get activityFormNoPersonnelWarning =>
      'Görevlendirilecek kayıtlı personel bulunamadı.';

  @override
  String activityFormPreviewAndSave(int count) {
    return 'Önizle ve Kaydet ($count)';
  }

  @override
  String activityFormPreviewAndSend(int count) {
    return 'Önizle ve Onaya Gönder ($count)';
  }

  @override
  String get activityFormDiscardChangesTitle => 'Değişiklikler silinsin mi?';

  @override
  String get activityFormDiscardChangesMessage =>
      'Seçtiğiniz personel ve faaliyet bilgileri kaydedilmedi.';

  @override
  String get activityFormCompletePersonnelSelection =>
      'Personel seçimini tamamlayın';

  @override
  String get activityFormCompleteActivityInfo =>
      'Faaliyet bilgilerini tamamlayın';

  @override
  String get activityFormSelectAtLeastOneDuty =>
      'Lütfen en az bir personel için görev seçiniz.';

  @override
  String activityFormPreviewPrepareError(String error) {
    return 'Önizleme hazırlanamadı: $error';
  }

  @override
  String get activityFormSavedAdminPending =>
      'Faaliyet Kaydedildi! Admin onayına gönderildi.';

  @override
  String get activityFormSavedConflictChecked =>
      'Faaliyet Çizelgesi Kaydedildi & Çakışma Denetimi Yapıldı!';

  @override
  String activityFormMergedSummary(int updated, int skipped) {
    return '$updated güncellendi, $skipped kayıt korundu.';
  }

  @override
  String get activityFormBulkImportTitle => 'Toplu metin içe aktar';

  @override
  String get activityFormBulkImportSubtitle =>
      'Birden fazla faaliyet ve personel kaydını panodaki metinden hızlıca oluşturun.';

  @override
  String get activityFormBulkImportPasteAction => 'Metni yapıştır';

  @override
  String get rosterOutputRecordsChangedError =>
      'Kayıtlar değişti. Önizlemeyi yeniden açın.';

  @override
  String rosterOutputSignedOutput(String date, int count) {
    return '$date • $count personel • İmzalı çıktı';
  }

  @override
  String get rosterOutputSelectedCardsTitle => 'Seçilen Kartlar';

  @override
  String get rosterOutputPreviewTitle => 'Birleşik Çıktı';

  @override
  String get rosterPreviewPeopleLabel => 'kişi';

  @override
  String get rosterPreviewCardsSelectedLabel => 'kart seçili';

  @override
  String get rosterPreviewSelectedCards => 'Seçilen kartlar';

  @override
  String get rosterPreviewPeopleTitle => 'Personel listesi';

  @override
  String get rosterPreviewSignersTitle => 'İmzalar';

  @override
  String get rosterPreviewShowAll => 'Tümünü gör';

  @override
  String get rosterPreviewShowLess => 'Daha az göster';

  @override
  String rosterRuleMonthTitle(String month) {
    return 'Aylık matris · $month';
  }

  @override
  String get rosterRuleDescription =>
      'Seçilen güne kadar 20 X\'i aşanlar hariç';

  @override
  String rosterRulePreviewSummary(int excluded, int included) {
    return '$excluded kişi hariç · $included kişi çıktıda';
  }

  @override
  String rosterRuleIncludedCount(int count) {
    return '$count kişi çıktıda';
  }

  @override
  String rosterRuleIncludedTitle(int count) {
    return 'Çıktıdaki personel ($count)';
  }

  @override
  String rosterRuleExcludedCount(int count) {
    return '$count kişi hariç';
  }

  @override
  String get rosterRuleEmpty => 'Kurala uyan personel kalmadı.';

  @override
  String get rosterRulePreviewAction => 'Kurallı çıktıyı önizle';

  @override
  String get rosterRuleRefreshAction => 'Listeyi yenile';

  @override
  String get rosterRuleExportAction => 'Kurallı Çıktı Al';

  @override
  String get rosterRuleBackToNormal => 'Normal listeye dön';

  @override
  String get rosterRulePeopleTitle => 'Kurallı personel listesi';

  @override
  String rosterRuleExcludedTitle(int count) {
    return 'Çıktıya alınmayanlar ($count)';
  }

  @override
  String get rosterRuleExcludedHint => 'Seçilen güne kadar 20 X\'i aşanlar';

  @override
  String rosterRuleExcludedDayCount(int count) {
    return '$count gün X';
  }

  @override
  String rosterOutputPreviewDeduplicationNote(int count) {
    return '$count personel • Her kişi bir kez • Toplam baskıda gösterilmez';
  }

  @override
  String get rosterOutputPreparing => 'Çıktı hazırlanıyor…';

  @override
  String get rosterOutputGetOutput => 'Çıktı Al';

  @override
  String get rosterOutputGetRankOrderedOutput => 'Rütbe Sırasıyla Çıktı Al';

  @override
  String rosterOutputExportError(String error) {
    return 'Dışa aktarılamadı: $error';
  }

  @override
  String get activityFormSearchHint => 'Personel veya birlik ara...';

  @override
  String get activityFormFilterAll => 'Hepsi';

  @override
  String get activityFormFilterUnassigned => 'Atanmayanlar';

  @override
  String get activityNoteAdded => 'Not eklendi';

  @override
  String activitySquadCountBadge(int count) {
    return '$count tim';
  }

  @override
  String get activityAssignmentWillNotBeSaved => 'Kaydedilmeyecek';

  @override
  String get activityAssignmentWillBeSaved => 'Kaydedilecek';

  @override
  String activityFormContinueButton(int count) {
    return 'Devam ($count)';
  }

  @override
  String get commonExit => 'Çık';

  @override
  String get commonContinueRunning => 'Devam et';

  @override
  String activityFormMergeDetailedSummary(int added, int updated, int skipped) {
    return '$added personel eklendi, $updated güncellendi, $skipped kayıt korundu.';
  }

  @override
  String get authSessionFailed => 'Oturum doğrulanamadı.';

  @override
  String get authTeamPermissionExpired => 'Tim yetkiniz sona erdi.';

  @override
  String get activityDetailUnknownSquadHistory => 'Tim geçmişi bilinmiyor';

  @override
  String get activityDetailAddPersonnelButton => '+ Personel Ekle';

  @override
  String get activityDetailAddSingleOption => 'Personel Seçerek Ekle';

  @override
  String get activityDetailAddSingleOptionSubtitle =>
      'Bir veya birden fazla personel seçin';

  @override
  String get activityDetailAddBulkOption => 'Metinden Toplu Ekle';

  @override
  String get activityDetailAddBulkOptionSubtitle =>
      'Listeyi tam önizleme ve hata kontrolüyle aktar';

  @override
  String get activityDetailAddImageOption => 'Görselden Toplu Ekle';

  @override
  String get activityDetailAddImageOptionSubtitle =>
      'Personel listesini görselden okuyup bu karta ekle';

  @override
  String get activityDetailImagePlatformWarning =>
      'Görselden aktarım Android ve iOS cihazlarda kullanılabilir.';

  @override
  String activityDetailImageReadError(String error) {
    return 'Görsel okunamadı: $error';
  }

  @override
  String get activityDetailPersonnelAdded => 'Personel faaliyete eklendi.';

  @override
  String get activityDetailPersonnelAddedAdminPending =>
      'Personel eklendi, Admin onayına gönderildi.';

  @override
  String get activityDetailExportTooltip => 'Bu Faaliyeti Dışa Aktar';

  @override
  String get activityDetailExportTitle => 'Dışa Aktar';

  @override
  String get activityDetailExportSubtitle =>
      'Faaliyet listesini paylaş veya yazdır';

  @override
  String get activityDetailCombineOutputTitle =>
      'Kartları Birleştir ve Çıktı Al';

  @override
  String get activityDetailCombineOutputSubtitle =>
      'Aynı gün ve önceki gün kartlarını imzalı çıktıda birleştir';

  @override
  String get activityDetailExportExcel => 'Excel’e aktar';

  @override
  String get activityDetailExportExcelSubtitle => 'Hesap tablosu olarak paylaş';

  @override
  String get activityDetailExportPdf => 'PDF / Yazdır';

  @override
  String get activityDetailExportPdfSubtitle =>
      'PDF oluştur veya doğrudan yazdır';

  @override
  String get activityDetailExportText => 'Metin olarak paylaş';

  @override
  String get activityDetailExportTextSubtitle =>
      'Mesajlaşma uygulamaları için hazırla';

  @override
  String get activityDetailNoPersonnelAssigned =>
      'Bu faaliyette görevlendirilmiş personel bulunmuyor.';

  @override
  String get activityDetailNoPrintablePersonnel =>
      'Seçilen timlerde yazdırılabilir personel bulunamadı.';

  @override
  String get activityDetailOutSquad => 'Tim Dışı';

  @override
  String get activityDetailUnknownSquad => 'Bilinmeyen Tim';

  @override
  String get activityDetailDeleteSquadsTitle => 'Timleri Faaliyetten Sil';

  @override
  String activityDetailDeleteSquadsConfirm(String teamNames, int count) {
    return '$teamNames timlerindeki $count personel bu faaliyetten çıkarılacaktır. Emin misiniz?';
  }

  @override
  String get activityDetailDeleteSquadsAction => 'TİMLERİ SİL';

  @override
  String activityDetailPersonnelRemovedCount(int count) {
    return '$count personel faaliyetten çıkarıldı.';
  }

  @override
  String activityDetailDutyPending(String duty) {
    return '$duty • BEKLİYOR';
  }

  @override
  String activityDetailNoteLabel(String note) {
    return 'Not: $note';
  }

  @override
  String get commonApproveTooltip => 'Onayla';

  @override
  String get commonRejectTooltip => 'Reddet';

  @override
  String activityDetailApproveBlocked(String reason) {
    return 'Onaylanamadı: $reason';
  }

  @override
  String get commonActionsTooltip => 'İşlemler';

  @override
  String get activityDetailDutyUpdated => 'Görev güncellendi.';

  @override
  String get activityDetailDutyUpdatePending =>
      'Görev değişikliği kaydedildi, Admin onayına gönderildi.';

  @override
  String get activityDetailRemovePersonnelTitle => 'Personeli Görevden Çıkar';

  @override
  String activityDetailRemovePersonnelConfirm(String name, String activity) {
    return '$name adlı personel $activity faaliyetinden çıkarılacaktır. Emin misiniz?';
  }

  @override
  String get activityDetailRemoveAction => 'ÇIKAR';

  @override
  String activityDetailPersonnelRemoved(String name) {
    return '$name faaliyetten çıkarıldı.';
  }

  @override
  String get activityDetailAssignmentActions => 'Atama İşlemleri';

  @override
  String get activityDetailEditDutySubtitle =>
      'Görev veya izin bilgisini değiştir';

  @override
  String get activityDetailTransferCard => 'Başka karta taşı';

  @override
  String get activityDetailTransferCardSubtitle =>
      'Personeli farklı faaliyete aktar';

  @override
  String get activityDetailRemoveFromActivity => 'Faaliyetten çıkar';

  @override
  String get activityDetailRemoveFromActivitySubtitle =>
      'Personelin bu atamasını kaldır';

  @override
  String activitySelectedSquadCount(int count) {
    return '$count tim seçildi';
  }

  @override
  String get commonPrint => 'Yazdır';

  @override
  String get activityDeleteSelectedSquadsTooltip =>
      'Seçilen timleri faaliyetten sil';

  @override
  String activitySquadCardTitle(String teamName, int count) {
    return '$teamName — $count kişi';
  }

  @override
  String activityTransferSquadTooltip(String teamName) {
    return '$teamName timini başka karta taşı';
  }

  @override
  String activityDutyPickerTitleForPerson(String name) {
    return '$name için görev';
  }

  @override
  String get bulkImportKeepAuditTextTitle =>
      'Ham metni yerel denetim kaydında sakla';

  @override
  String get bulkImportSaveActivitiesButton => 'Faaliyetleri Kaydet';

  @override
  String bulkImportOptionalReviewsCount(int count) {
    return '$count isteğe bağlı inceleme';
  }

  @override
  String get bulkImportConfirmAllAction => 'Tümünü Onayla';

  @override
  String get bulkImportConfirmAction => 'Onayla';

  @override
  String get bulkImportNoCardsHint =>
      'Yapıştır adımına dönüp mesajı yapıştırın.';

  @override
  String get bulkImportProceedToSaveStep => 'Kaydetme Adımına Geç';

  @override
  String bulkImportSaveSummarySub(int blockCount, int dayCount) {
    return '$blockCount blok -> $dayCount günlük faaliyet';
  }

  @override
  String bulkImportSaveWithCardCount(int count) {
    return 'Faaliyetleri Kaydet ($count Kart)';
  }

  @override
  String bulkImportActionsRemainingToSave(int count) {
    return 'Kaydetmek için $count işlem kaldı';
  }

  @override
  String get bulkImportUnresolvedIssuesError =>
      'Lütfen önce çözülmemiş kart sorunlarını (tarih, tim veya görev türü) tamamlayın.';

  @override
  String get bulkImportClearPreviewConfirmDesc =>
      'Oluşturulan tüm kartlar ve ayrıştırma uyarıları kaldırılacak.';

  @override
  String bulkImportPersonnelAddedAndMatched(
      String rank, String name, String timName) {
    return '$rank $name veritabanına ($timName) eklendi ve eşleştirildi.';
  }

  @override
  String bulkImportIssueEmptyBlock(int number) {
    return 'Kart #$number: Personel bulunamadı.';
  }

  @override
  String bulkImportIssueMissingDate(int number) {
    return 'Kart #$number: Bu personel grubu için geçerli bir tarih bulunamadı.';
  }

  @override
  String bulkImportIssueUnknownTeam(int number) {
    return 'Kart #$number: Takım/tim adı belirtilmedi.';
  }

  @override
  String bulkImportIssueUnknownActivity(int number) {
    return 'Kart #$number: Görev türü tanınamadı.';
  }

  @override
  String bulkImportIssueUnmatchedPersonnel(String rank, String name) {
    return '$rank $name için personel seçimi yapılmadı.';
  }

  @override
  String bulkImportMobileSummaryReady(int cardCount, int personnelCount) {
    return '$cardCount kart • $personnelCount personel • Hazır';
  }

  @override
  String bulkImportMobileSummaryErrors(
      int cardCount, int personnelCount, int count) {
    return '$cardCount kart • $personnelCount personel • $count hata';
  }

  @override
  String bulkImportMobileSummaryReviews(
      int cardCount, int personnelCount, int count) {
    return '$cardCount kart • $personnelCount personel • $count inceleme';
  }

  @override
  String get cancelSelectionTooltip => 'Seçimi İptal Et';

  @override
  String bulkImportRegisteredTeamLabel(String team) {
    return 'Kayitli tim: $team';
  }

  @override
  String bulkImportListTeamLabel(String team) {
    return 'Liste timi: $team';
  }

  @override
  String get bulkImportNoTeamSpecified => 'Tim belirtilmedi';

  @override
  String get commonChange => 'Değiştir';

  @override
  String get bulkImportSelectPersonnelButton => 'Personel Seç';

  @override
  String bulkImportAddToTeamAction(String team) {
    return '+ $team Ekle';
  }

  @override
  String bulkImportAliasDeleteConfirm(String alias, String target) {
    return '\'$alias\' ➔ \'$target\' öğrenilmiş takma ad eşleşmesi silinsin mi?';
  }

  @override
  String bulkImportAliasDeletedMessage(String alias) {
    return '\'$alias\' hafızadan silindi.';
  }

  @override
  String bulkImportLearnedAliasCount(int count) {
    return '$count Öğrenilmiş İsim Takma Adı';
  }

  @override
  String get bulkImportSearchAliasShortHint => 'Yazım veya personel adı ara';

  @override
  String get bulkImportSearchAliasHint =>
      'Metindeki yazım veya personel adıyla ara...';

  @override
  String get bulkImportNoMatchingAliasFound =>
      'Aramanıza uygun takma ad bulunamadı.';

  @override
  String get bulkImportNoLearnedAliasesDesc =>
      'Henüz öğrenilmiş bir takma ad bulunmuyor.\nToplu aktarımlarda onayladığınız eşleşmeler otomatik hafızaya alınır.';

  @override
  String get bulkImportMatchedPersonnelLabel => 'Eşleştiği personel';

  @override
  String get bulkImportUnassignedPersonnelTitle => 'Timsiz / Diğer Personeller';

  @override
  String get bulkImportCustomTeamOption => 'DİĞER (Elle Yaz...)';

  @override
  String authPasswordPolicyMinLength(int count) {
    return 'Parola en az $count karakter olmalıdır.';
  }

  @override
  String dashboardImageReadError(String error) {
    return 'Görsel okunamadı: $error';
  }

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get commonUser => 'Kullanıcı';

  @override
  String authUnsupportedRole(String role) {
    return 'Desteklenmeyen kullanıcı rolü: $role';
  }

  @override
  String get commonSessionNotVerified => 'Oturum doğrulanamadı.';

  @override
  String get conflictConflictingRecord => 'Çakışan kayıt';

  @override
  String get conflictAnotherActivityExists =>
      'Bu tarihte başka bir faaliyet kaydı bulunuyor.';

  @override
  String get matrixSelectDate => 'Tarih Seçin';

  @override
  String get matrixEmpty => ', boş';

  @override
  String matrixDayNumber(int day, String status) {
    return '$day. gün$status';
  }

  @override
  String matrixSearchPersonnelResult(String query, int visible, int total) {
    return '“$query” · $visible/$total kişi';
  }

  @override
  String get matrixNoAuthorizedRecordsForExport =>
      'Dışa aktarılacak yetkili kayıt bulunamadı.';

  @override
  String matrixTeamDutyCalendarTitle(String team) {
    return '$team Görev Takvimi';
  }

  @override
  String matrixMonthlyOperationalView(int year, String month) {
    return '$year / $month Ayı Operasyonel Görünüm';
  }

  @override
  String get matrixMonthlyDailyDistribution => 'Aylık Günlük Dağılım';

  @override
  String get matrixClickDayForDetails => 'Detaylar için güne tıklayın';

  @override
  String get matrixDutyDay => 'Görevli Gün';

  @override
  String matrixDutyDayCount(int count) {
    return '$count Gün';
  }

  @override
  String matrixActivePersonnelCount(int count) {
    return '$count Kişi';
  }

  @override
  String get matrixPersonnelDayRatio => 'Personel-gün oranı';

  @override
  String matrixUnknownSquadAssignmentsNotice(int count) {
    return 'Bu ay tim geçmişi bilinmeyen $count eski atama var; tim hesabına katılmadı.';
  }

  @override
  String get matrixNoDutyPersonnelOnDate =>
      'Bu tarihte görevli personel kaydı bulunmuyor.';

  @override
  String get matrixApprovedStatus => 'Onaylı';

  @override
  String matrixContinuingFromPreviousDay(int count) {
    return 'Önceki günden devam eden $count kişi';
  }

  @override
  String temgundrapOutputPrepareError(String error) {
    return 'Çıktı hazırlanamadı: $error';
  }

  @override
  String get temgundrapPreviewTitle => 'TEMGÜNDRAP Önizleme';

  @override
  String get temgundrapSharePdfAction => 'PDF Paylaş';

  @override
  String get temgundrapIssuingUnit => 'Çıkaran birlik';

  @override
  String get temgundrapDescription => 'Açıklama';

  @override
  String get temgundrapSelectCommanderFirst =>
      'Önce operasyon komutanını seçin.';

  @override
  String get temgundrapSelectNumberToUse => 'Kullanılacak numarayı seçin';

  @override
  String get temgundrapNoValidPhoneFound =>
      'Seçilen kişide geçerli cep telefonu bulunamadı.';

  @override
  String get temgundrapPhoneMatchedWithPersonnel =>
      'Telefon personelle eşleştirildi.';

  @override
  String get temgundrapOperationCommander => 'Operasyon Komutanı';

  @override
  String get temgundrapSelectFromPersonnelList => 'Personel listesinden seçin';

  @override
  String get temgundrapPhoneToUse => 'Kullanılacak telefon';

  @override
  String get temgundrapPhoneAutoMatchesNextTime =>
      'Bir kez eşleştirilince sonraki seçimlerde otomatik gelir.';

  @override
  String get temgundrapSelectFromContacts => 'Telefon rehberinden seç';

  @override
  String get temgundrapEnterValidPhone => 'Geçerli bir cep telefonu girin.';

  @override
  String get temgundrapOperationArea => 'Operasyon bölgesi';

  @override
  String get temgundrapOperationAreaRequired => 'Operasyon bölgesi zorunludur.';

  @override
  String get temgundrapEnterCustomOperationArea =>
      'Özel operasyon bölgesini girin.';

  @override
  String get temgundrapTypeOperationArea => 'Operasyon bölgesini yazın';

  @override
  String get temgundrapEditOperationTitle => 'Operasyonu Düzenle';

  @override
  String get temgundrapOperationPurpose => 'Operasyon maksadı';

  @override
  String temgundrapPersonnelListLoadError(String error) {
    return 'Personel listesi yüklenemedi: $error';
  }

  @override
  String get temgundrapUpdateOperationAction => 'OPERASYONU GÜNCELLE';

  @override
  String get temgundrapStartTime => 'Başlama zamanı';

  @override
  String get temgundrapEndTime => 'Bitiş zamanı';

  @override
  String get temgundrapVehicles => 'Araçlar';

  @override
  String get temgundrapVehicleModel => 'Araç modeli';

  @override
  String get temgundrapRegisteredPlates => 'Kayıtlı plakalar:';

  @override
  String get rosterOutputCommanderTeamRevoked => 'Tim yetkiniz sona erdi.';

  @override
  String get statusApproved => 'Onaylı';

  @override
  String get statusPending => 'Bekleyen';

  @override
  String get statusRejected => 'Reddedilen';

  @override
  String get personnelUnitHint => 'Örn: 1\'inci Bl.';

  @override
  String get temgundrapAddOperationTitle => 'Operasyon Ekle';

  @override
  String get temgundrapAddOperationAction => 'OPERASYONU EKLE';

  @override
  String get commonUpdate => 'GÜNCELLE';

  @override
  String get confirmDiscardTitle => 'Değişikliklerden vazgeçilsin mi?';

  @override
  String get confirmDiscardContent => 'Kaydedilmeyen bilgiler kaybolacak.';

  @override
  String get confirmDiscardContinue => 'DÜZENLEMEYE DEVAM ET';

  @override
  String get confirmDiscardExit => 'VAZGEÇ VE ÇIK';

  @override
  String get authSessionUnverified => 'Oturum doğrulanamadı.';

  @override
  String get temgundrapUnitHint => 'Örn: KOVANCILAR J.KOMD.ÖZ.HRK.TB.K.LIĞI';

  @override
  String get temgundrapApproverNameHint => 'Örn: Ad Soyad';

  @override
  String get temgundrapApproverRankHint => 'Örn: J.Ütğm.';

  @override
  String get temgundrapApproverDutyHint => 'Örn: Tb. K. V.';

  @override
  String get backupDialogTitle => 'Tam yedekleme ve geri yükleme';

  @override
  String get backupDialogSubtitle =>
      'Bulut gerekmez; dosya sizin seçtiğiniz yerde kalır.';

  @override
  String get backupTabExport => 'Yedekle';

  @override
  String get backupTabImport => 'Geri yükle';

  @override
  String get backupWhatsIncludedTitle => 'Yedekte neler var?';

  @override
  String get backupWhatsIncludedText =>
      'İsimler, timler, kullanıcılar, telefonlar, görevler, aylık matris, faaliyet arşivi, raporlar, takma adlar, toplu aktarım geçmişi ve TEMGÜNDRAP belgeleri.';

  @override
  String get backupKeepSafeTitle => 'Uygulama silinse de koruyun';

  @override
  String get backupKeepSafeText =>
      'Açılan kaydet ekranından İndirilenler gibi cihazın yerel bir klasörünü seçin. Uygulamanın kendi klasörüne bırakmayın.';

  @override
  String get backupSecurityTitle => 'Dosyayı güvenli tutun';

  @override
  String get backupSecurityText =>
      'Yedek kişisel bilgiler içerir. Yalnızca güvenilir bir yerel klasörde saklayın ve başkalarıyla paylaşmayın.';

  @override
  String get backupLegacyDateText => 'Eski yedek';

  @override
  String get backupLegacyTitle => 'Eski personel yedeği';

  @override
  String get backupVerifiedFullTitle => 'Doğrulanmış tam yedek';

  @override
  String backupPreviewStats(String date, int personnel, int activity,
      int assignment, int temgundrap) {
    return '$date • $personnel personel • $activity faaliyet • $assignment görev kaydı • $temgundrap TEMGÜNDRAP';
  }

  @override
  String backupLegacyRestoreSuccess(int count) {
    return '$count yeni personel eski yedekten aktarıldı.';
  }

  @override
  String get backupConfirmOverwriteContent =>
      'Tam geri yükleme mevcut personel, görev, matris ve TEMGÜNDRAP kayıtlarının yerine yedekteki verileri koyar. Bu işlem geri alınamaz.';

  @override
  String bulkImportCriticalErrorsCount(int count) {
    return '$count kritik hata';
  }

  @override
  String bulkImportLinePrefix(int line) {
    return 'Satır $line: ';
  }

  @override
  String get bulkImportEmptySummaryHint =>
      'Lütfen aşağıda vurgulanan kartlardaki eksik personelleri eşleştirin, tekrarları düzeltin veya boş kartları silin.';

  @override
  String get bulkParseEmptyInput => 'Ayrıştırılacak metin boş.';

  @override
  String get bulkParseMissingDate =>
      'Bu personel grubu için geçerli bir tarih bulunamadı.';

  @override
  String get bulkParseUnknownTeam => 'Takım/tim bilgisi tanınamadı.';

  @override
  String get bulkParseUnknownActivity => 'Görev türü tanınamadı.';

  @override
  String get bulkParseInvalidTime => 'Saat aralığı geçerli değil.';

  @override
  String get bulkParseInvalidDate => 'Tarih geçerli değil.';

  @override
  String get bulkParseInvalidPersonnel => 'Personel satırı çözümlenemedi.';

  @override
  String get bulkParseUnknownRank =>
      'Rütbe tanınamadı; ham personel adı korundu.';

  @override
  String get bulkParseNoBlocks =>
      'Metinde aktarılabilecek personel bloğu bulunamadı.';

  @override
  String get commonFix => 'Düzelt';

  @override
  String assignmentConflictHasRecord(String date) {
    return '$date tarihinde personelin başka bir kaydı bulunuyor.';
  }

  @override
  String assignmentConflictHasDutyOrRecord(String date) {
    return '$date tarihinde personelin başka bir görevi veya kaydı bulunuyor.';
  }

  @override
  String assignmentConflictDateChange(String date) {
    return '$date tarihinde personelin başka bir kaydı bulunuyor. Faaliyet tarihi değiştirilmedi.';
  }

  @override
  String assignmentConflictReport(String date) {
    return '$date tarihinde personelin başka bir görevi, izni veya raporu bulunuyor. Rapor kaydedilmedi.';
  }

  @override
  String get transferPersonnelAlreadyInTarget =>
      'Bu personel zaten hedef faaliyette mevcut.';

  @override
  String bulkImportDuplicateWarningContent(
      String dates, String recordDate, String user, int count) {
    return '$dates tarihli bu içerik $recordDate tarihinde $user tarafından kaydedilmiş.\n\nVeritabanında bu listeye ait $count personel kaydı aktif duruyor. Eksik olanları tamamlamak veya yeniden aktarmak istiyor musunuz?';
  }

  @override
  String get bulkImportDefaultSquad => 'Varsayılan Tim';

  @override
  String bulkImportBlockPersonnelCount(int count) {
    return '$count personel';
  }

  @override
  String get bulkImportFocusedError => 'ODAKLANILAN HATA';

  @override
  String get bulkImportInspectedCard => 'İNCELENEN KART';

  @override
  String get bulkImportEmptyCard => 'Boş Kart';

  @override
  String bulkImportUnmatchedCount(int count) {
    return '$count Eşleşmedi';
  }

  @override
  String bulkImportWarningCount(int count) {
    return '$count Uyarı';
  }

  @override
  String get bulkImportCardActionsTooltip => 'Kart işlemleri';

  @override
  String get bulkImportCardActionsTitle => 'Kart İşlemleri';

  @override
  String get bulkImportCardActionsSubtitle => 'İçe aktarma kartını yönet';

  @override
  String get bulkImportEditCardTitle => 'Kartı düzenle';

  @override
  String get bulkImportEditCardSubtitle =>
      'Faaliyet ve personel bilgilerini güncelle';

  @override
  String get bulkImportDeleteCardTitle => 'Kartı sil';

  @override
  String get bulkImportDeleteCardSubtitle =>
      'Kartı içe aktarma listesinden kaldır';

  @override
  String bulkImportProblemNoPersonnelInCard(String title) {
    return '$title kartında personel bulunamadı.';
  }

  @override
  String bulkImportProblemInvalidDate(int cardNumber) {
    return 'Kart #$cardNumber: Geçerli bir tarih bulunamadı.';
  }

  @override
  String bulkImportProblemMissingTeam(int cardNumber) {
    return 'Kart #$cardNumber: Takım adı belirtilmedi (Personelin kayıtlı timi kullanılacak).';
  }

  @override
  String bulkImportProblemUnknownActivity(int cardNumber) {
    return 'Kart #$cardNumber: Görev türü tanınamadı.';
  }

  @override
  String bulkImportProblemPersonnelNotSelected(
      String prefix, String rank, String name) {
    return '$prefix$rank $name - Personel seçilmedi.';
  }

  @override
  String bulkImportProblemConflictingDuty(
      String prefix, String rank, String name) {
    return '$prefix$rank $name - Çakışan görev ekli.';
  }

  @override
  String get bulkImportProblemCheckTeam => 'Tim kontrolü gerektiriyor.';

  @override
  String get bulkImportProblemCheckMatch => 'Eşleşme kontrolü gerektiriyor.';

  @override
  String bulkImportProblemLinePrefix(int lineNumber) {
    return 'Satır $lineNumber: ';
  }

  @override
  String get temgundrapIssuingUnitRequired => 'Çıkaran birlik zorunludur.';

  @override
  String get temgundrapCommanderRequired => 'Operasyon komutanı seçilmelidir.';

  @override
  String get temgundrapCommanderPhoneRequired => 'Komutan telefonu zorunludur.';

  @override
  String get temgundrapEndTimeMustBeAfterStart =>
      'Bitiş zamanı başlangıçtan sonra olmalıdır.';

  @override
  String get temgundrapPurposeRequired => 'Operasyon maksadı zorunludur.';

  @override
  String get temgundrapVehiclePlateAlreadyExists => 'Bu plaka zaten eklendi.';

  @override
  String get temgundrapPlateHint => 'Örn. 23 ABC 123';

  @override
  String get temgundrapAreaHint => 'Örn: ELAZIĞ ...';

  @override
  String get temgundrapPlateLabel => 'Plaka';

  @override
  String get commonConfirmAndSave => 'Onayla ve Kaydet';

  @override
  String monthlyMatrixOriginalDate(String duty, String date) {
    return '$duty • Asıl tarih: $date';
  }

  @override
  String get monthlyMatrixContinuedFromPreviousDay => 'Önceki günden devam';

  @override
  String get monthlyMatrixActivePersonnelLabel => 'Aktif Personel';

  @override
  String get monthlyMatrixMissingData => 'Veri eksik';

  @override
  String activityDetailPersonnelFallback(int id) {
    return 'Personel #$id';
  }

  @override
  String bulkImportSuccessMessage(
      int blockCount, int requestCount, int personnelCount) {
    return '$blockCount blok → $requestCount günlük faaliyet, $personnelCount personel başarıyla eklendi.';
  }

  @override
  String get bulkImportDuplicateDatePersonnelWarning =>
      'Aynı personel aynı tarihte birden fazla görevde bulunuyor. Aktarmadan önce önizlemedeki tekrarları düzeltin.';

  @override
  String get bulkImportNoPersonnelLeftInCard =>
      'Bu kartta personel kalmadı. Kartı silin veya metni yeniden ayrıştırın.';

  @override
  String get temgundrapSigned => '(İMZALI)';

  @override
  String get temgundrapCommanderLabel => 'Komutan';

  @override
  String get temgundrapForceLabel => 'Kuvvet';

  @override
  String get temgundrapTimeLabel => 'Zaman';

  @override
  String temgundrapExportDocumentTitle(String unitTitle, String date) {
    return '$unitTitle $date TARİHİNDE PLANLANAN OPERASYON TAKİP ÇİZELGESİ';
  }

  @override
  String get temgundrapExportColSequence => 'S.NU';

  @override
  String get temgundrapExportColIssuingUnit => 'ÇIKARAN BİRLİK';

  @override
  String get temgundrapExportColOperationArea => 'OPERASYON BÖLGESİ';

  @override
  String get temgundrapExportColForceHeader => 'OPERASYON KUVVETİ';

  @override
  String get temgundrapExportColForce => 'KUVVETİ';

  @override
  String get temgundrapExportColCommander => 'OPERASYON KOMUTANI';

  @override
  String get temgundrapExportColPresent => 'MEVCUT';

  @override
  String get temgundrapExportColStartTime => 'BAŞLAMA ZAMANI';

  @override
  String get temgundrapExportColEndTime => 'BİTİŞ ZAMANI';

  @override
  String get temgundrapExportColPurpose => 'OPERASYON MAKSADI';

  @override
  String get temgundrapExportColDescription => 'AÇIKLAMA';

  @override
  String get temgundrapExportTotal => 'TOPLAM';

  @override
  String get temgundrapExportShareText =>
      'TEMGÜNDRAP operasyon takip çizelgesi';

  @override
  String get temgundrapExportShareTextExcel =>
      'TEMGÜNDRAP operasyon takip çizelgesi Excel çıktısı';

  @override
  String get bulkImportParsedActivityFallback => 'Ayrıştırılan Faaliyet';

  @override
  String get rosterSignaturesSaveError =>
      'İmza bilgileri kaydedilemedi. Tekrar deneyin.';

  @override
  String get rosterSignaturesLoadError =>
      'İmza bilgileri yüklenemedi. Tekrar deneyin.';

  @override
  String get commonPhoneHint => '5XX XXX XX XX';

  @override
  String get commonTryAgain => 'Tekrar dene';

  @override
  String get commonApply => 'Uygula';

  @override
  String get commonUpdateLabel => 'Güncelle';

  @override
  String get commonSelectAll => 'Tümünü seç';

  @override
  String get commonDeselectAll => 'Seçimi kaldır';

  @override
  String get commonSelectAllTitle => 'Tümünü Seç';

  @override
  String get commonDeselectAllTitle => 'Seçimi Kaldır';

  @override
  String get commonMoveUp => 'Yukarı taşı';

  @override
  String get commonMoveDown => 'Aşağı taşı';

  @override
  String get commonUnknown => 'Bilinmiyor';

  @override
  String get commonNoRecord => 'Kayıt yok';

  @override
  String get commonUnknownTeam => 'Timi bilinmiyor';

  @override
  String get commonOutsideTeam => 'Tim dışı';

  @override
  String get commonSavingEllipsis => 'Kaydediliyor…';

  @override
  String get commonLoadingEllipsis => 'Yükleniyor…';

  @override
  String get commonOther => 'Diğer';

  @override
  String get notificationDismissTooltip => 'Bildirimi kapat';

  @override
  String get startupStorageUnavailableMessage =>
      'Kalıcı ve güvenli tarayıcı depolaması kullanılamıyor. Gizli pencere yerine normal bir tarayıcı penceresi kullanın ve site depolamasına izin verin. Sorun sürerse Android uygulamasını kullanın.';

  @override
  String get startupGenericFailureMessage =>
      'Nizam başlatılamadı. Mevcut kayıtlar silinmedi. Uygulamayı yeniden açın; sorun sürerse destek alın.';

  @override
  String get backupFileTypeLabel => 'Nizam yedek dosyası';

  @override
  String get backupShareSubject => 'Nizam uygulama yedeği';

  @override
  String get backupShareText =>
      'Bu dosyayı cihazın yerel depolamasında güvenli bir klasöre kaydedin.';

  @override
  String get backupConfirmSaveButton => 'Yedeği kaydet';

  @override
  String get backupConfirmPickButton => 'Yedeği seç';

  @override
  String get backupLibraryName => 'Nizam yedekleme';

  @override
  String get dashboardTeamAnalyticsTitle => 'Tim Görev Analizi';

  @override
  String get dashboardTeamAnalyticsSubtitle =>
      'Katılım, görev günleri ve karşılaştırmalar';

  @override
  String get dashboardTemgundrapTitle => 'TEMGÜNDRAP';

  @override
  String get dashboardRepairTaskTeamTitle => 'Görev timi geçmişini onar';

  @override
  String get dashboardRepairTaskTeamSubtitle =>
      'Önizleme ve doğrulanmış tam yedek ile güvenli onarım';

  @override
  String get watchRosterAppBarTitle => 'NÖBET';

  @override
  String get watchRosterSelectMonthTitle => 'Ay seç';

  @override
  String get watchRosterPreviousYearTooltip => 'Önceki yıl';

  @override
  String get watchRosterNextYearTooltip => 'Sonraki yıl';

  @override
  String get watchRosterIntroText =>
      'Nöbet başlangıç tarihine göre onaylı kayıtlar. Personeli görmek için takvimden bir gün seçin.';

  @override
  String get watchRosterLoadFailed => 'Nöbet kayıtları yüklenemedi.';

  @override
  String get watchRosterApprovedDayLegend => 'Onaylı nöbet kaydı bulunan gün';

  @override
  String get watchRosterEmptyMonth =>
      'Bu ay için görüntülenebilir onaylı nöbet kaydı yok.';

  @override
  String get watchRosterDayHasRecord => 'Nöbet kaydı var';

  @override
  String get weekdayShortMon => 'Pzt';

  @override
  String get weekdayShortTue => 'Sal';

  @override
  String get weekdayShortWed => 'Çar';

  @override
  String get weekdayShortThu => 'Per';

  @override
  String get weekdayShortFri => 'Cum';

  @override
  String get weekdayShortSat => 'Cmt';

  @override
  String get weekdayShortSun => 'Paz';

  @override
  String get temgundrapAllSelectedAlreadyAdded =>
      'Seçilen tüm faaliyetler zaten formda ekli.';

  @override
  String get temgundrapPreparingDocument => 'Belge hazırlanıyor...';

  @override
  String temgundrapDateAndOperationCount(String date, int count) {
    return '$date • $count operasyon';
  }

  @override
  String get temgundrapStatusDraft => 'TASLAK';

  @override
  String get temgundrapStatusCompleted => 'TAMAMLANDI';

  @override
  String get temgundrapPurposeShortLabel => 'Maksat';

  @override
  String temgundrapImportPersonnelAssigned(int count) {
    return '$count Personel Görevli';
  }

  @override
  String temgundrapImportPersonnelAssignedAlreadyAdded(int count) {
    return '$count Personel Görevli • (Zaten Eklendi)';
  }

  @override
  String get temgundrapStrengthTitle => 'Mevcut';

  @override
  String temgundrapStrengthTotal(int total) {
    return 'TOPLAM: $total';
  }

  @override
  String personnelCountLabel(int count) {
    return '$count personel';
  }

  @override
  String get personnelEmptyTeam => 'Bu timde personel yok.';

  @override
  String get personnelCloseSearchTooltip => 'Aramayı kapat';

  @override
  String get personnelCreateNewRecordSubtitle => 'Yeni personel kaydı oluştur';

  @override
  String get personnelEditOrderTitle => 'Sıralamayı düzenle';

  @override
  String get personnelSearchFieldHint => 'Personel, rütbe veya tim ara';

  @override
  String get personnelClearSearchTooltip => 'Aramayı temizle';

  @override
  String get personnelOrderSaved => 'Sıralama kaydedildi.';

  @override
  String get personnelOrderSaveFailedRetry =>
      'Kaydedilemedi. Liste veya yetkiniz değişmiş olabilir. İptal edip listeyi yeniden açın.';

  @override
  String get personnelOrderDialogInstruction =>
      'Sürükleyin veya oklarla taşıyın. Kaydet ile uygulayın.';

  @override
  String get personnelOrderEmpty => 'Sıralanacak kayıt yok.';

  @override
  String get personnelOrderUnsavedChanges => 'Değişiklikler kaydedilmedi';

  @override
  String get personnelOrderLoadFailed => 'Liste yüklenemedi. Tekrar deneyin.';

  @override
  String get personnelOrderInlineSaveFailed =>
      'Kaydedilemedi. Liste veya yetkiniz değişmiş olabilir. Taslağınız korunuyor; gerekirse vazgeçip yeniden açın.';

  @override
  String get personnelOrderInlineInstruction =>
      'Timleri ve personelleri sağdaki tutamaçtan sürükleyin.';

  @override
  String get personnelOrderUnassignedGroup => 'Time atanmamış personel';

  @override
  String get personnelOrderUnknownTeamGroup => 'Bilinmeyen tim';

  @override
  String personnelOrderSortTeamSemantics(String name) {
    return '$name timini sırala';
  }

  @override
  String personnelOrderSortPersonSemantics(String name) {
    return '$name sırasını değiştir';
  }

  @override
  String get bulkPersonnelSampleHint =>
      '1. J.Asb.Çvş. Örnek PERSONEL\n2. J.Uzm.Çvş. Ali YILMAZ';

  @override
  String get taskTeamRepairAdminRequired =>
      'Bu işlem için yönetici yetkisi gerekir.';

  @override
  String taskTeamRepairRepairedCount(int count) {
    return '$count kayıt onarıldı.';
  }

  @override
  String get taskTeamRepairRefreshPreview => 'Önizlemeyi yenile';

  @override
  String get taskTeamRepairVerifySavedBackup => 'Kaydedilen yedeği doğrula';

  @override
  String get taskTeamRepairActionFailed =>
      'İşlem tamamlanamadı. Yetkinizi ve verileri kontrol edip önizlemeyi yenileyin.';

  @override
  String get taskTeamRepairReselectToVerify =>
      'Şimdi kaydettiğiniz yedeği yeniden seçip doğrulayın.';

  @override
  String get taskTeamRepairBackupNotSaved =>
      'Yedek kaydedilmedi. Hiçbir kayıt değiştirilmedi.';

  @override
  String get taskTeamRepairBackupVerified =>
      'Yedek doğrulandı. Onarımı Uygula ile başlatabilirsiniz.';

  @override
  String get taskTeamRepairBackupVerifyFailed =>
      'Yedek doğrulanamadı. Kaydettiğiniz dosyayı seçin. Hiçbir kayıt değiştirilmedi.';

  @override
  String get taskTeamRepairPreviewDescription =>
      'Yalnız güvenilir tarihçesi bulunan boş görev timleri doldurulur. Dolu alanlar ve belirsiz kayıtlar korunur. Henüz hiçbir veri değiştirilmedi.';

  @override
  String taskTeamRepairPreviewCounts(int unknownCount, int outsideCount) {
    return 'Belirsiz: $unknownCount (korunur). Tim dışı: $outsideCount.';
  }

  @override
  String get taskTeamRepairNoCandidates => 'Onarılabilecek kayıt yok.';

  @override
  String taskTeamRepairSuggestedHeader(int count) {
    return '$count kayıt için önerilen görev timi:';
  }

  @override
  String taskTeamRepairCandidateTitle(
      int assignmentId, int activityId, int personnelId) {
    return 'Atama #$assignmentId · Faaliyet #$activityId · Personel #$personnelId';
  }

  @override
  String taskTeamRepairCandidateSubtitle(
      String date, String teamName, String teamId) {
    return '$date → $teamName (Tim ID: $teamId)';
  }

  @override
  String get taskTeamRepairNoneId => 'yok';

  @override
  String get taskTeamRepairSecurityNotice =>
      'Tam yedek hassas bilgiler içerir. Güvenli bir konuma kaydedin; ardından aynı dosyayı yeniden seçip doğrulayın. Uygula seçilene kadar onarım yapılmaz.';

  @override
  String get matrixQuickCardHeybet => 'HEYBET';

  @override
  String get matrixQuickCardReadyForce => 'HAZIR KITA';

  @override
  String get matrixQuickCardGuluskur => 'GÜLÜŞKÜR';

  @override
  String get matrixQuickCardWatch => 'NÖBET';

  @override
  String get matrixQuickCardLeaveReport => 'İZİN / RAPOR';

  @override
  String get matrixBatchAddSegment => 'Seri Ekle';

  @override
  String get matrixBatchRemoveSegment => 'Seri Çıkar';

  @override
  String get matrixBatchSelectDutyHint => 'Görev seç';

  @override
  String get matrixBatchDutyLabel => 'Görev';

  @override
  String get matrixBatchSelectCardHint => 'Kart seç';

  @override
  String get matrixBatchFallbackCardLabel => 'Kart (yoksa)';

  @override
  String get matrixBatchTapDaysToAdd =>
      'Eklemek istediğiniz günlere dokunun (günde tek kart varsa ona eklenir).';

  @override
  String get matrixBatchTapDaysToRemove =>
      'Çıkarmak istediğiniz dolu günlere dokunun.';

  @override
  String matrixBatchRemoveCountButton(int count) {
    return 'Çıkar ($count)';
  }

  @override
  String matrixBatchAddCountButton(int count) {
    return 'Ekle ($count)';
  }

  @override
  String get matrixDayEnterCardNameError => 'Faaliyet kartı adı girin.';

  @override
  String get matrixDaySelectCardError => 'Faaliyet kartı seçin.';

  @override
  String get matrixDaySelectDutyOrStatusError => 'Görev veya durum seçin.';

  @override
  String get matrixDayRecordSentForApproval =>
      'Kayıt yönetici onayına gönderildi.';

  @override
  String matrixDayRecordAddedForPerson(String name) {
    return '$name için kayıt eklendi.';
  }

  @override
  String matrixDayConflictWarning(String name, String date) {
    return 'Çakışma: $name için $date tarihinde başka bir kayıt veya rapor var.';
  }

  @override
  String matrixDayAddFailed(String error) {
    return 'Kayıt eklenemedi: $error';
  }

  @override
  String get matrixDayExistingCardSegment => 'Mevcut Kart';

  @override
  String get matrixDayNewCardSegment => 'Yeni Kart';

  @override
  String get matrixDaySelectActivityCardHint => 'Faaliyet kartı seçin';

  @override
  String get matrixDayDailyActivityCardLabel => 'Günün Faaliyet Kartı';

  @override
  String get matrixDayActivityCardNameLabel => 'Faaliyet Kartı Adı';

  @override
  String get matrixDaySelectDutyStatusHint => 'Görev / durum seçin';

  @override
  String get matrixDayDutyStatusLabel => 'Görev / Durum';

  @override
  String get matrixDayOptionalNoteLabel => 'Açıklama (opsiyonel)';

  @override
  String matrixDayMovedToDate(String date) {
    return '$date tarihine taşındı.';
  }

  @override
  String get matrixDayTargetConflict =>
      'Çakışma: hedef günde başka bir kayıt var.';

  @override
  String matrixDayMoveFailed(String error) {
    return 'Taşınamadı: $error';
  }

  @override
  String matrixDayCopiedDaysPart(int count) {
    return '$count güne kopyalandı';
  }

  @override
  String matrixDayConflictDaysPart(int count) {
    return '$count gün çakışma';
  }

  @override
  String matrixDayFailedDaysPart(int count) {
    return '$count gün hata';
  }

  @override
  String matrixDayCopyFailedSummary(String summary) {
    return 'Kopyalanamadı ($summary)';
  }

  @override
  String get matrixDayCopyMultiSegment => 'Kopyala (Çoklu)';

  @override
  String get matrixDayMoveSingleSegment => 'Taşı (Tek Gün)';

  @override
  String get matrixDayMoveToSelectedButton => 'Seçili Güne Taşı';

  @override
  String matrixDayCopyToSelectedCountButton(int count) {
    return 'Seçili $count Güne Kopyala';
  }

  @override
  String get matrixDropSelectDutyFirst => 'Önce görev veya durum seçin.';

  @override
  String matrixDropSentForApproval(String date) {
    return '$date kaydı yönetici onayına gönderildi.';
  }

  @override
  String matrixDropAddedToDate(String date) {
    return '$date tarihine eklendi.';
  }

  @override
  String matrixDropConflictPersonTarget(String name) {
    return 'Çakışma: $name için hedef günde başka bir kayıt var.';
  }

  @override
  String matrixDropActionFailed(String error) {
    return 'İşlem başarısız: $error';
  }

  @override
  String matrixDropSourceInfo(String activityName, String duty) {
    return 'Kaynak: $activityName ($duty)';
  }

  @override
  String get matrixDropCopySegment => 'Kopyala';

  @override
  String get matrixDropMoveSegment => 'Taşı';

  @override
  String get matrixDropSelectDutyHint => 'Görev seçin';

  @override
  String get matrixDropMoveHereButton => 'Buraya Taşı';

  @override
  String get matrixDropCopyHereButton => 'Buraya Kopyala';

  @override
  String get matrixDropTargetDayCardsHeader => 'Hedef Günün Görev Kartları';

  @override
  String get matrixDropNoCardsOnDay => 'Bu günde henüz faaliyet kartı yok.';

  @override
  String get matrixDropCreateNewCardButton => 'Yeni Görev Kartı Oluştur';

  @override
  String matrixManageEditDutyTitle(String activityName) {
    return 'Görevi Düzenle • $activityName';
  }

  @override
  String get matrixManageNoteLabel => 'Açıklama';

  @override
  String get matrixManageAssignmentUpdated => 'Atama güncellendi.';

  @override
  String matrixManageConflictOnDate(String date) {
    return 'Çakışma: bu personelin $date tarihinde başka bir kaydı var.';
  }

  @override
  String matrixManageUpdateFailed(String error) {
    return 'Güncellenemedi: $error';
  }

  @override
  String matrixManageRemoveContinuationWarning(
      String name, String activityName, String sourceDate) {
    return '$name, \"$activityName\" kartından çıkarılacak.\n\nUyarı: Bu kayıt $sourceDate tarihli görevden devrediyor; çıkarırsanız her iki gündeki kayıt da silinir.';
  }

  @override
  String matrixManageRemoveConfirm(
      String name, String activityName, String sourceDate) {
    return '$name, \"$activityName\" ($sourceDate) kartından çıkarılsın mı?';
  }

  @override
  String get matrixManageRemovePersonTitle => 'Personeli Çıkar';

  @override
  String get matrixManageRemoveAction => 'Çıkar';

  @override
  String get matrixManageCleanEmptyCardTitle => 'Boş Kartı Temizle';

  @override
  String matrixManageCleanEmptyCardConfirm(String activityName) {
    return '\"$activityName\" kartında başka personel kalmadı. Boş faaliyet kartını da silmek ister misiniz?';
  }

  @override
  String get matrixManageKeepCard => 'Kalsın';

  @override
  String get matrixManageDeleteCard => 'Kartı Sil';

  @override
  String matrixManagePersonRemoved(String name) {
    return '$name karttan çıkarıldı.';
  }

  @override
  String matrixManageRemoveFailed(String error) {
    return 'Çıkarılamadı: $error';
  }

  @override
  String get matrixManageNoRecordsOnDate =>
      'Bu tarihte kayıtlı görev veya izin yok.';

  @override
  String matrixManageNotePrefix(String note) {
    return 'Not: $note';
  }

  @override
  String get matrixManageCopyMoveTooltip => 'Başka güne kopyala / taşı';

  @override
  String get matrixManageEditDutyTooltip => 'Görevi düzenle';

  @override
  String get matrixManageRemovePersonTooltip => 'Personeli çıkar';

  @override
  String get matrixManageAddRecordToday => 'Bu Güne Kayıt Ekle';

  @override
  String get matrixManageAddAnotherRecordToday => 'Bu Güne Başka Kayıt Ekle';

  @override
  String get matrixCalendarRemoveRecordTitle => 'Kaydı Çıkar';

  @override
  String matrixCalendarRemoveDayConfirm(
      String name, int day, int month, int count) {
    return '$name • $day.$month tarihindeki $count kayıt çıkarılsın mı?';
  }

  @override
  String matrixCalendarRecordsRemoved(int count) {
    return '$count kayıt çıkarıldı.';
  }

  @override
  String get matrixCalendarRemoveSingleFailed => 'Kayıt çıkarılamadı.';

  @override
  String get matrixCalendarBatchRemoveTitle => 'Toplu Çıkar';

  @override
  String matrixCalendarBatchRemoveConfirm(String name, int count) {
    return '$name için seçili $count gündeki kayıtlar çıkarılsın mı?';
  }

  @override
  String matrixCalendarRecordsRemovedPartial(int removed, int failed) {
    return '$removed kayıt çıkarıldı, $failed kayıt çıkarılamadı.';
  }

  @override
  String matrixCalendarRecordsRemoveFailedCount(int failed) {
    return '$failed kayıt çıkarılamadı.';
  }

  @override
  String matrixCalendarAddedDaysPart(int count) {
    return '$count güne eklendi';
  }

  @override
  String matrixCalendarAddFailedSummary(String summary) {
    return 'Kayıt eklenemedi ($summary)';
  }

  @override
  String get matrixCalendarBatchOpenChip => 'Seri Açık';

  @override
  String get matrixCalendarBatchToggleChip => 'Seri Ekle/Çıkar';

  @override
  String get matrixCalendarDropToRemove => 'Çıkarmak için buraya bırak';

  @override
  String matrixGroupCountLabel(int count) {
    return '$count grup';
  }

  @override
  String get matrixFreeOrEmptyDay => 'Boş / Serbest';

  @override
  String matrixDutyStatusGroupCount(int count) {
    return '$count görev / durum';
  }

  @override
  String get matrixExcelSheetName => 'Aylık Faaliyet Matrisi';

  @override
  String get matrixExcelColSequence => 'S.No';

  @override
  String get matrixExcelColRank => 'Rütbesi';

  @override
  String get matrixExcelColFullName => 'Adı Soyadı';

  @override
  String get matrixExcelColTotalX => 'Toplam X';

  @override
  String get matrixExcelShareText =>
      'Nizam - Aylık Faaliyet Matrisi Excel Çıktısı';

  @override
  String get matrixMedicalReportCardName => 'Tıbbi Rapor';

  @override
  String analyticsXCountValue(String count) {
    return '$count X';
  }

  @override
  String analyticsHeroTotalXLabel(String avg) {
    return 'Toplam Çarpı · Ort. $avg X';
  }

  @override
  String analyticsHeroTotalTasksValue(String count) {
    return '$count Görev';
  }

  @override
  String analyticsHeroActiveTeamsOnly(int count) {
    return '$count Aktif Tim';
  }

  @override
  String analyticsHeroTeamsAndTopDuty(int count, String duty) {
    return '$count Tim · En yoğun: $duty';
  }

  @override
  String analyticsEffectivePercentValue(int pct) {
    return '%$pct Fiili';
  }

  @override
  String analyticsHeroEffectiveSublabel(int recorded, int total) {
    return 'Müsait güne oran · $recorded/$total aktif gün';
  }

  @override
  String get analyticsHeroCompactTotalX => 'Toplam Çarpı';

  @override
  String get analyticsHeroCompactCompletedTasks => 'Yapılan Görev';

  @override
  String get analyticsHeroCompactEffectiveRate => 'Fiili Oran';

  @override
  String analyticsInsightsBanner(int count, String insights) {
    return '$count Tespit: $insights';
  }

  @override
  String get analyticsUnitBalanceScoreTitle => 'BİRLİK DENGE SKORU';

  @override
  String analyticsScoreOutOf100(int score) {
    return '$score / 100';
  }

  @override
  String analyticsPeopleFormattedCount(String count) {
    return '$count kişi';
  }

  @override
  String analyticsPeopleOutOfHeadcount(String unique, String headcount) {
    return '$unique / $headcount kişi';
  }

  @override
  String get analyticsKpiTotalXTitle => 'Toplam Çarpı (X)';

  @override
  String analyticsAvgXPerPerson(String avg) {
    return 'Ort. $avg X / kişi';
  }

  @override
  String analyticsTasksFormattedCount(String count) {
    return '$count görev';
  }

  @override
  String analyticsTopDutyLabel(String duty) {
    return 'En yoğun: $duty';
  }

  @override
  String get analyticsActiveTeamTitle => 'Aktif Tim';

  @override
  String analyticsTeamsFormattedCount(String count) {
    return '$count tim';
  }

  @override
  String get analyticsActivityDayTitle => 'Faaliyet Günü';

  @override
  String get analyticsActiveDaysInSelectedRange => 'Seçili aralıkta aktif gün';

  @override
  String get analyticsMetricTeamParticipationTitle => 'Tim Katılımı';

  @override
  String get analyticsMetricTeamParticipationTooltip =>
      'En az bir tim personelinin görevlendirildiği faaliyet; tam tim demek değildir';

  @override
  String get analyticsMetricDutyDayTitle => 'Görev Günü';

  @override
  String get analyticsMetricDutyDayTooltip =>
      'Görevlendirme bulunan benzersiz takvim günü';

  @override
  String get analyticsMetricUniquePersonnelTitle => 'Benzersiz Personel';

  @override
  String get analyticsMetricUniquePersonnelTooltip => 'Görev alan kişi sayısı';

  @override
  String get analyticsMetricPersonTaskTitle => 'Kişi–Görev';

  @override
  String get analyticsMetricPersonTaskTooltip => 'Kişi-faaliyet tekil ataması';

  @override
  String get analyticsMetricPersonDayTitle => 'Personel–Gün';

  @override
  String get analyticsMetricPersonDayTooltip => 'Adam-gün toplam yükü';

  @override
  String get analyticsDutyComparisonTitle => 'Görev Karşılaştırması';

  @override
  String get analyticsParticipationShareLabel => 'Katılım Payı';

  @override
  String get analyticsNoDutyDataToShow => 'Gösterilecek görev verisi yok.';

  @override
  String analyticsDutyParticipationSemantics(
      String duty, int count, String pct) {
    return '$duty: $count katılım (%$pct)';
  }

  @override
  String analyticsTeamParticipationsCount(int count) {
    return '$count tim katılımı';
  }

  @override
  String get analyticsMonthlyTrendTitle => 'Aylık Trend';

  @override
  String get analyticsLegendTeamParticipation => 'Tim katılımı';

  @override
  String get analyticsLegendDay => 'Gün';

  @override
  String get analyticsNoMonthlyTrendToShow => 'Gösterilecek aylık trend yok.';

  @override
  String analyticsMonthRowSemantics(
      String month, int participations, int days) {
    return '$month: $participations katılım, $days gün';
  }

  @override
  String analyticsParticipationsAbbrev(int count) {
    return '$count k.';
  }

  @override
  String analyticsDaysAbbrev(int count) {
    return '$count g.';
  }

  @override
  String get analyticsNoDutyDetailsFound =>
      'Açılımı yapılacak görev detayı bulunamadı.';

  @override
  String get analyticsDutyDetailBreakdownTitle =>
      'Tim ve Personel Görev Detay Açılımı';

  @override
  String analyticsTeamFallbackName(int id) {
    return 'Tim #$id';
  }

  @override
  String analyticsTeamCardSubtitle(
      int participations, int days, int people, int tasks) {
    return '$participations Katılım · $days Gün · $people Kişi · $tasks Personel–Görev';
  }

  @override
  String analyticsDutyTileSubtitle(int participations, int days, int people) {
    return '$participations Katılım · $days Gün · $people Kişi';
  }

  @override
  String analyticsActivitiesCountLabel(int count) {
    return '$count Faaliyet';
  }

  @override
  String analyticsActivitySubtitleSameDay(int count, String status) {
    return '$count Personel · Durum: $status';
  }

  @override
  String analyticsActivitySubtitleWithSourceDate(
      int count, String status, String sourceDate) {
    return '$count Personel · Durum: $status · Başlangıç: $sourceDate';
  }

  @override
  String get analyticsUnknownHistoricalAssignmentsTitle =>
      'Timi Bilinmeyen Geçmiş Atamalar';

  @override
  String get analyticsUnknownHistoricalAssignmentsSubtitle =>
      'Timi eşleşmeyen kayıtlar tim toplamlarına dahil edilmemiştir.';

  @override
  String get monthlyAnalyticsShareText => 'Aylık görev analizi';

  @override
  String get monthlyAnalyticsExcelExportFailed =>
      'Excel dışa aktarılamadı. Tekrar deneyin.';

  @override
  String get monthlyAnalyticsTitle => 'Aylık Görev Özeti';

  @override
  String monthlyAnalyticsSelectedPeriod(String start, String end, String days) {
    return 'Seçili dönem: $start — $end ($days gün)';
  }

  @override
  String monthlyAnalyticsScopeLine(String team, String duty, String status) {
    return '$team · $duty · Durum: $status';
  }

  @override
  String get monthlyAnalyticsPreparingExcel => 'Excel hazırlanıyor…';

  @override
  String get monthlyAnalyticsExportExcel => 'Excel dışa aktar';

  @override
  String get monthlyAnalyticsNoDutyInPeriod =>
      'Seçilen dönemde görev kaydı bulunamadı.';

  @override
  String get monthlyAnalyticsDataScopeQualityTitle => 'Veri kapsamı ve kalite';

  @override
  String monthlyAnalyticsDataScopeQualitySubtitle(
      String unknown, String unclassified) {
    return '$unknown timi bilinmeyen · $unclassified sınıflandırılmamış';
  }

  @override
  String monthlyAnalyticsQualityReferenceNote(String asOf) {
    return 'Referans: $asOf. Gelecek tarihler planlanandır; geçmiş kayıtlar tamamlanmayı kanıtlamaz. Kayıt yok, görev yapılmadığı anlamına gelmez.';
  }

  @override
  String monthlyAnalyticsQualityTeamCoverageNote(
      String known, String unknown, String unclassified) {
    return 'Tim bilgisi bilinen: $known; bilinmeyen: $unknown; sınıflandırılmamış: $unclassified. Tim kapsamı, tim bilgisi bilinen görevlendirmelerin payıdır.';
  }

  @override
  String get monthlyAnalyticsQualityCountingNote =>
      'Sayılar faaliyet başlangıç tarihindeki kişi-görev kayıtlarıdır. İki güne yayılan görev ikinci kez sayılmaz. Görev alanına karışmış personel satırları yalnız doğrulanabiliyorsa faaliyet başlığındaki görevle gösterilir. Kaynak kayıtlar değiştirilmez; belirsiz etiketler korunur.';

  @override
  String monthlyAnalyticsQualityDuplicatesNote(
      String duplicates, String activities) {
    return 'Kaynakta yinelenen atama: $duplicates; olası yinelenen faaliyet: $activities.';
  }

  @override
  String get analyticsStatusApprovedLong => 'Onaylanan';

  @override
  String get analyticsStatusPending => 'Bekleyen';

  @override
  String get analyticsStatusRejected => 'Reddedilen';

  @override
  String get analyticsStatusApprovedShort => 'Onaylı';

  @override
  String get monthlyDailyAssignmentsTitle => 'Günlük görevlendirmeler';

  @override
  String get monthlyDailySelectDay => 'Gün seç';

  @override
  String get monthlyDailyRecorded => 'Kayıtlı';

  @override
  String get monthlyDailyPlanned => 'Planlanan';

  @override
  String get monthlyDailyDashNoRecord => '— Kayıt yok';

  @override
  String monthlyDailyPeakAssignments(String max) {
    return 'En yüksek: $max atama';
  }

  @override
  String get monthlyDailyTouchHint =>
      'Günlük personel ataması · Ayrıntı için güne dokunun.';

  @override
  String monthlyDailyBarSemantics(String date, String count, String state) {
    return '$date: $count atama · $state';
  }

  @override
  String get monthlyDailyPickerHelpText => 'Ayrıntısı görüntülenecek gün';

  @override
  String get monthlyDetailUniquePersonnelTitle => 'Görev alan farklı kişi';

  @override
  String get monthlyDetailTotalAssignmentsTitle => 'Toplam görevlendirme';

  @override
  String get monthlyDetailPersonUnit => 'kişi';

  @override
  String get monthlyDetailAssignmentUnit => 'atama';

  @override
  String get monthlyDetailUniquePersonnelCompact => 'Farklı kişi';

  @override
  String get monthlyDetailAssignmentCountCompact => 'Atama sayısı';

  @override
  String get monthlyDetailDutiesHeader => 'Görevler';

  @override
  String monthlyDetailDutySemantics(String duty, String count) {
    return '$duty: $count atama';
  }

  @override
  String monthlyDetailAssignmentsPill(String count) {
    return '$count atama';
  }

  @override
  String get monthlyDetailTeamsHeader => 'Timler';

  @override
  String get monthlyDetailNoTeamRecords => 'Tim bilgisi bulunan kayıt yok.';

  @override
  String monthlyDetailTeamSemantics(String team, String people, String total) {
    return '$team: $people farklı kişi · $total görevlendirme';
  }

  @override
  String monthlyDetailUniquePeoplePill(String count) {
    return '$count farklı kişi';
  }

  @override
  String get monthlyDetailSinglePersonCaveat =>
      'Bir kişinin atanması tam tim görevi anlamına gelmez.';

  @override
  String monthlyDetailTeamsAssignedNote(String count) {
    return '$count timden personel görevlendirildi.';
  }

  @override
  String monthlyDetailTeamsTabWithCount(int count) {
    return 'Timler ($count)';
  }

  @override
  String get monthlyDetailEmptyDayCaveat =>
      'Bu gün için görev kaydı bulunamadı. Görev yapılmadığı sonucu çıkarılamaz.';

  @override
  String get monthlyDetailPlannedDayCaveat =>
      'İleri tarihli görevlendirmeler planlanandır.';

  @override
  String get monthlyDetailRecordedDayCaveat =>
      'Kayıt bulunması görevin tamamlandığını göstermez.';

  @override
  String monthlyDetailUnknownTeamCount(String count) {
    return 'Tim bilgisi bulunmayan: $count atama';
  }

  @override
  String get monthlyDetailHeaderOverline => 'Günlük ayrıntı';

  @override
  String get monthlyPeriodPreviousMonthTooltip => 'Önceki ay';

  @override
  String get monthlyPeriodPickerHelpText => 'Görüntülenecek ayı seçin';

  @override
  String get monthlyPeriodSelectedRangeLabel => 'Seçili dönem';

  @override
  String get monthlyPeriodNextMonthTooltip => 'Sonraki ay';

  @override
  String get monthlySummaryHeadcountTitle => 'Personel mevcudu (güncel)';

  @override
  String get monthlySummaryTotalXLowerTitle => 'Toplam çarpı (X)';

  @override
  String monthlySummaryCoverageLine(
      String recorded, String total, String coverage) {
    return 'Kayıt bulunan gün: $recorded / $total · Tim bilgisi kapsaması: %$coverage';
  }

  @override
  String get monthlySummaryHeadcountUnknownNote =>
      'Güncel personel mevcudu bilinmiyor; görev kayıtlarından türetilmez.';

  @override
  String monthlySummaryHeadcountKnownNote(String asOfPart) {
    return 'Güncel mevcut$asOfPart: yetkili aktif, demo olmayan personel. Ay, görev ve durum filtresinden bağımsızdır.';
  }

  @override
  String get monthlyReportDutyDistributionTitle => 'Görev dağılımı';

  @override
  String get monthlyReportDutyDistributionSubtitle =>
      'Yüzdeler, seçili dönemdeki tüm görevlendirmelerin payıdır.';

  @override
  String get monthlyReportTeamDutyMatrixTitle => 'Tim × görev matrisi';

  @override
  String get monthlyReportTeamDutyMatrixSubtitle =>
      'Her hücre farklı kişi / atama sayısıdır. Satır toplamındaki kişiler görevler arasında tekilleştirilir. Yana kaydırın.';

  @override
  String get monthlyReportNoAuthorizedTeams => 'Yetkili tim kaydı bulunamadı.';

  @override
  String get monthlyReportColTeam => 'Tim';

  @override
  String get monthlyReportColTotal => 'Toplam';

  @override
  String monthlyReportDutyRowLabel(String duty, String count, String pct) {
    return '$duty · $count atama · %$pct';
  }

  @override
  String monthlyReportMatrixCellValue(String people, String assignments) {
    return '$people kişi / $assignments atama';
  }

  @override
  String get personnelCalendarNotFound => 'Personel kaydı bulunamadı.';

  @override
  String get personnelCalendarOpenFullMatrix => 'Tam Aylık Matrisi Aç';

  @override
  String personnelXOpenTeamCalendarFailed(String error) {
    return 'Tim takvimi açılamadı: $error';
  }

  @override
  String get personnelXTrackingTitle => 'Personel Çarpı (X) Takibi';

  @override
  String get personnelXMatrixButton => 'Matris';

  @override
  String get personnelXNoRecordsInPeriod =>
      'Seçilen dönemde çarpı (X) kaydı bulunamadı.';

  @override
  String get personnelXTeamMonthlyCalendarTooltip => 'Tim aylık takvimi';

  @override
  String personnelXStreakShort(int days) {
    return '${days}g seri';
  }

  @override
  String personnelXLeaveShort(int days) {
    return '${days}g iz/rap';
  }

  @override
  String personnelXBreakdownDayItem(String duty, int days) {
    return '$duty: ${days}g';
  }

  @override
  String personnelXRibbonLeaveBadge(int days) {
    return 'İZ $days';
  }

  @override
  String get personnelXLeaveReportLegend => 'İZ/RAP';

  @override
  String personnelXDutyColorsTitle(int count) {
    return 'Görev Renkleri ($count)';
  }

  @override
  String get personnelXLegendCollapse => 'Daralt';

  @override
  String get analyticsDatePickerHelp => 'Görev tarihi';

  @override
  String get analyticsRangePickerHelp => 'Rapor dönemi · en fazla 366 gün';

  @override
  String get analyticsMax366DaysError => 'En fazla 366 gün seçin.';

  @override
  String get analyticsPreviousDayTooltip => 'Önceki gün';

  @override
  String get analyticsNextDayTooltip => 'Sonraki gün';

  @override
  String get analyticsTodayButton => 'Bugün';

  @override
  String get analyticsSelectPeriodButton => 'Dönem seç';

  @override
  String get analyticsHideFilters => 'Filtreleri gizle';

  @override
  String get analyticsShowFilters => 'Tim, görev ve onay filtreleri';

  @override
  String get analyticsAllTeamsLabel => 'Tüm timler';

  @override
  String get analyticsSelectedTeamFallback => 'Seçili tim';

  @override
  String get analyticsAllDutiesLabel => 'Tüm görevler';

  @override
  String analyticsActiveFilterSummary(String team, String duty, String status) {
    return 'Aktif filtre: $team · $duty · $status';
  }

  @override
  String get analyticsAllAuthorizedTeams => 'Tüm yetkili timler';

  @override
  String get analyticsSelectedTeamUnavailable => 'Seçili tim kullanılamıyor';

  @override
  String get analyticsDutyFieldLabel => 'Görev';

  @override
  String get analyticsApprovalStatusFieldLabel => 'Onay durumu';

  @override
  String get analyticsRecordChecksTitle => 'Kayıt kontrolleri';

  @override
  String analyticsRecordChecksDetail(int duplicates, int activities) {
    return '$duplicates tekrarlanan atama tekilleştirildi. $activities olası mükerrer faaliyet ayrı tutuldu.';
  }

  @override
  String analyticsUnknownTeamsCountTitle(int count) {
    return '$count atamanın tim bilgisi eksik';
  }

  @override
  String get analyticsUnknownTeamsSubtitle => 'Nedenini ve kayıtları görüntüle';

  @override
  String get analyticsUnknownTeamsDetailTitle => 'Timi belirlenemeyen atamalar';

  @override
  String get analyticsUnknownTeamsDetailExplanation =>
      'Görev tarihindeki tim bilgisi kayıtlı değil. Güncel tim bilgisi geçmişe uygulanmaz.';

  @override
  String get analyticsPdfShareText => 'Görev, Tim ve Çarpı (X) Analiz Raporu';

  @override
  String get analyticsPdfExportFailed =>
      'PDF raporu oluşturulamadı. Tekrar deneyin.';

  @override
  String get analyticsWatchRosterTooltip => 'Nöbet çizelgesi';

  @override
  String get analyticsPdfSummaryTooltip => 'PDF özet raporu';

  @override
  String get analyticsSettingsTooltip => 'Analiz ayarları';

  @override
  String get analyticsLoadFailed => 'Analiz yüklenemedi.';

  @override
  String get analyticsAdvancedChartsTitle => 'Grafikler ve aylık eğilimler';

  @override
  String get analyticsTeamActivityDetailsTitle =>
      'Tim bazında faaliyet ayrıntıları';

  @override
  String get analyticsTabTeams => 'Timler';

  @override
  String get analyticsTabMonthlyBreakdown => 'Aylık Döküm';

  @override
  String get analyticsTabRecordDetails => 'Kayıt Ayrıntısı';

  @override
  String get analyticsFiltersLoadFailed => 'Filtreler yüklenemedi.';

  @override
  String get analyticsMethodologyTitle => 'Analiz Metodolojisi';

  @override
  String get analyticsToggleTheme => 'Temayı değiştir';

  @override
  String get analyticsRefresh => 'Yenile';

  @override
  String get analyticsMethodologyDialogTitle =>
      'Görev kayıtları nasıl sayılır?';

  @override
  String get analyticsMethodologyDialogBody =>
      'Her tim seçilen tarihte bir kez listelenir. Kişi sayıları tekil personeldir. Her faaliyet ve görev ayrı bir görev kaydıdır; matriste birden fazla güne işaretlenmesi yeni kayıt oluşturmaz. Önceki günden devam eden görevin başlangıç tarihi detayda korunur. Bir kişinin katılımı tüm timin görevlendirildiği anlamına gelmez. Bu ekran kayıtları değiştirmez.';

  @override
  String get teamReportDailyTitle => 'Günlük Tim Görevleri';

  @override
  String get teamReportPeriodTitle => 'Tim Görev Raporu';

  @override
  String teamReportHeaderStats(int teams, int people) {
    return 'Personel görevlendirilen timler: $teams · $people farklı kişi';
  }

  @override
  String get teamReportEmptyPeriod =>
      'Seçilen dönemde görevlendirme kaydı yok.';

  @override
  String teamReportInactiveTeamsTitle(int count) {
    return 'Kaydı olmayan timler ($count)';
  }

  @override
  String get teamReportZeroRecords => '0 kayıt';

  @override
  String teamReportAvgXPart(String avg) {
    return ' · Ort. $avg X';
  }

  @override
  String get teamReportDetailsTooltip => 'Tim detayları';

  @override
  String teamReportCardSubtitle(int tasks, int people, String avgPart) {
    return '$tasks görev · $people kişi$avgPart';
  }

  @override
  String get teamLoadRangeTitle => 'TİM YÜK ARALIĞI · MİN — ORT — MAX';

  @override
  String teamLoadRangeUnitAvg(String avg) {
    return 'Birlik Ort: $avg X';
  }

  @override
  String teamLoadRangeRowStats(int min, int max, String avg) {
    return '$min–$max X  (Ort. $avg)';
  }

  @override
  String get teamMonthlyEmptyFiltered =>
      'Seçilen filtrelerde aylık tim görev kaydı bulunamadı.';

  @override
  String get teamMonthlyBalanceTitle => 'Timler Arası Görev Denge Analizi';

  @override
  String get teamMonthlyBalanceDescription =>
      'Tim bazında görev alan farklı kişiler ve görevlendirmeler gösterilir. Bir kişinin atanması tam tim görevi anlamına gelmez. Kişi-görev sayısı personel mevcudu değildir.';

  @override
  String get teamMonthlyDistributionTableTitle =>
      'Aylık Tim Görev Dağılım Tablosu';

  @override
  String get teamMonthlyStatPersonTask => 'kişi-görev';

  @override
  String get teamMonthlyStatDutyDay => 'görev günü';

  @override
  String get teamMonthlyStatUniquePerson => 'farklı kişi';

  @override
  String teamMonthlyDutyRowSubtitle(int tasks, int people, int days) {
    return '$tasks kişi-görev · $people farklı kişi · $days gün';
  }

  @override
  String teamMonthlyMonthSubtitle(int tasks, int days) {
    return '$tasks kişi-görev · $days gün';
  }

  @override
  String teamMonthlyMonthDutySubtitle(int tasks, int people, int days) {
    return '$tasks kişi-görev · $people kişi · $days gün';
  }

  @override
  String get teamMonthlyPersonnelInDutyTitle => 'Görevdeki Personel';

  @override
  String teamMonthlyPersonnelInDutyStats(int tasks, int people) {
    return '$tasks kişi-görev · $people farklı kişi';
  }

  @override
  String get teamMonthlyNoNewAssignmentsInPeriod =>
      'Bu dönemde başlayan yeni görevlendirme yok.';

  @override
  String teamReportDetailsHeaderStats(int records, int people) {
    return '$records görev kaydı · $people farklı kişi';
  }

  @override
  String teamReportDetailsDateAndPeople(String date, int people) {
    return '$date · $people kişi';
  }

  @override
  String get analyticsExcelSheetSummary => 'Özet';

  @override
  String get analyticsExcelSheetDaily => 'Günlük';

  @override
  String get analyticsExcelSheetDuties => 'Görevler';

  @override
  String get analyticsExcelSheetTeamMatrix => 'Tim Matrisi';

  @override
  String get analyticsExcelSheetQuality => 'Kalite';

  @override
  String get analyticsExcelSheetPersonnelX => 'Personel X';

  @override
  String get analyticsExcelSummaryColMetric => 'Aylık görev özeti';

  @override
  String get analyticsExcelSummaryColValue => 'Değer';

  @override
  String get analyticsExcelStartInclusive => 'Başlangıç (dahil)';

  @override
  String get analyticsExcelEndInclusive => 'Bitiş (dahil)';

  @override
  String get analyticsExcelReferenceDate => 'Referans tarihi';

  @override
  String get analyticsExcelTeamScope => 'Tim kapsamı';

  @override
  String get analyticsExcelDutyScope => 'Görev kapsamı';

  @override
  String get analyticsExcelStatusScope => 'Durum kapsamı';

  @override
  String get analyticsExcelTotalAssignmentsNotPeople =>
      'Toplam görevlendirme (kişi sayısı değil)';

  @override
  String get analyticsExcelRecordedDays => 'Kayıt bulunan gün';

  @override
  String get analyticsExcelSelectedDays => 'Seçili gün';

  @override
  String get analyticsExcelKnownTeamAssignments => 'Timi bilinen görevlendirme';

  @override
  String get analyticsExcelUnknownTeamAssignments =>
      'Timi bilinmeyen görevlendirme';

  @override
  String get analyticsExcelTeamCoveragePct => 'Tim bilgisi kapsamı (%)';

  @override
  String get analyticsExcelUnrecordedDays => 'Kayıt bulunmayan gün';

  @override
  String get analyticsExcelPlannedAssignments => 'Planlanan görevlendirme';

  @override
  String get analyticsExcelHeadcountDate => 'Mevcut bilgisi tarihi';

  @override
  String get analyticsExcelColDate => 'Tarih';

  @override
  String get analyticsExcelColAssignment => 'Görevlendirme';

  @override
  String get analyticsExcelColDateNature => 'Tarih niteliği';

  @override
  String get analyticsExcelColRecordedAssignment => 'Kayıtlı atama';

  @override
  String get analyticsExcelColPlannedAssignment => 'Planlanan atama';

  @override
  String get analyticsExcelPastOrToday => 'Geçmiş / bugün';

  @override
  String get analyticsExcelColSharePct => 'Pay (%)';

  @override
  String analyticsExcelDutyUniquePeopleCol(String duty) {
    return '$duty · farklı kişi';
  }

  @override
  String analyticsExcelDutyAssignmentCol(String duty) {
    return '$duty · görevlendirme';
  }

  @override
  String get analyticsExcelTotalUniquePeople => 'Toplam farklı kişi';

  @override
  String get analyticsExcelQualityColCheck => 'Kontrol / tanım';

  @override
  String get analyticsExcelQualityColExplanation => 'Değer / açıklama';

  @override
  String get analyticsExcelUnclassifiedDuty => 'Sınıflandırılmamış görev';

  @override
  String get analyticsExcelQualityCountingUnit => 'Sayım birimi';

  @override
  String get analyticsExcelQualityCountingUnitDesc =>
      'Faaliyet / personel / tarihsel tim / normalize görev başına tek görevlendirme.';

  @override
  String get analyticsExcelQualityDateDesc =>
      'Kaynak faaliyet tarihi sayılır; iki günlük kapsama ayrıca eklenmez.';

  @override
  String get analyticsExcelQualityTeamMatrix => 'Tim matrisi';

  @override
  String get analyticsExcelQualityTeamMatrixDesc =>
      'Yalnız bilinen tarihsel timler. Bilinmeyen timler genel toplamda yer alır.';

  @override
  String get analyticsExcelQualityPlannedDesc =>
      'Referans tarihinden sonraki kaynak tarihler planlanandır.';

  @override
  String get analyticsExcelQualityCompletion => 'Tamamlanma';

  @override
  String get analyticsExcelQualityCompletionDesc =>
      'Geçmiş tarih tamamlanmış görev kanıtı değildir.';

  @override
  String get analyticsExcelQualityEmptyDay => 'Boş gün';

  @override
  String get analyticsExcelQualityEmptyDayDesc =>
      'Kayıt yok anlamına gelir; görev yapılmadığını kanıtlamaz.';

  @override
  String get analyticsExcelQualityDutyNames => 'Görev adları';

  @override
  String get analyticsExcelQualityDutyNamesDesc =>
      'Yalnız açık HAZIRKITA alias eşlemesi uygulanır; diğer etiketleri gözden geçirin.';

  @override
  String get analyticsExcelQualityScope => 'Kapsam';

  @override
  String get analyticsExcelQualityScopeDesc =>
      'Seçili başlangıç ve bitiş dahil edilir; kısmi dönem tam ay sayılmaz.';

  @override
  String get analyticsExcelQualityTeamCoverage => 'Tim bilgisi kapsamı';

  @override
  String get analyticsExcelQualityTeamCoverageDesc =>
      'Timi bilinen görevlendirme / tüm görevlendirmeler; veri yoksa 0.';

  @override
  String get analyticsExcelQualityHeadcountDesc =>
      'Yetkili, aktif, demo olmayan personelin güncel mevcudu; tarih/görev/durum filtrelerinden bağımsızdır. Geçmiş ay mevcudu değildir.';

  @override
  String get analyticsExcelQualityUniquePeopleDesc =>
      'Seçili dönemdeki farklı personel sayısıdır. Aynı kişi birden çok görevlendirmede yer alabilir.';

  @override
  String get analyticsExcelQualityMatrixPeople => 'Tim matrisi kişi sayıları';

  @override
  String get analyticsExcelQualityMatrixPeopleDesc =>
      'Görev başına farklı kişi sayıları toplanmaz. Bir görevli bütün timin görev aldığı anlamına gelmez.';

  @override
  String get analyticsExcelColNetXDays => 'Net X Günü';

  @override
  String get analyticsExcelColDutyBreakdown => 'Görev Kırılımı';

  @override
  String analyticsExcelChartDrawingName(int index) {
    return 'Görevlendirme $index';
  }

  @override
  String get analyticsPdfAllTeams => 'Tüm Timler';

  @override
  String get analyticsPdfAllDuties => 'Tüm Görevler';

  @override
  String get analyticsPdfDocTitle =>
      'Aylık Görev, Tim ve Çarpı (X) Brifing Raporu';

  @override
  String get analyticsPdfHeaderTitle =>
      'AYLIK GÖREV, TİM VE ÇARPI (X) BRİFİNG RAPORU';

  @override
  String analyticsPdfFooterGenerated(String dateTime) {
    return 'NİZAM · Oluşturma: $dateTime';
  }

  @override
  String analyticsPdfFooterPage(int page, int total) {
    return 'Sayfa $page / $total';
  }

  @override
  String analyticsPdfEndOfMonthInsights(String insights) {
    return 'Ay Sonu Tespitleri: $insights';
  }

  @override
  String get analyticsPdfSection1Title => '1. Tim Yük ve Denge Analizi';

  @override
  String get analyticsPdfNoTeamRecords => 'Tim kaydı yok.';

  @override
  String get analyticsPdfColMinAvgMax => 'Min–Ort–Max';

  @override
  String get analyticsPdfColEffectivePct => 'Fiili %';

  @override
  String get analyticsPdfSection2Title => '2. Görev Türü Dağılımı';

  @override
  String get analyticsPdfNoDutyRecords => 'Görev kaydı yok.';

  @override
  String get analyticsPdfColDutyType => 'Görev Türü';

  @override
  String get analyticsPdfColPerson => 'Kişi';

  @override
  String get analyticsPdfSection3Title =>
      '3. Personel Net Çarpı (X) ve Görev Kırılımı';

  @override
  String get analyticsPdfNoPersonnelXRecords =>
      'Seçilen dönemde personel çarpı kaydı bulunamadı.';

  @override
  String get analyticsPdfColNetX => 'Net X';

  @override
  String get analyticsPdfColDutyDayBreakdown => 'Görev Türü Gün Kırılımı';

  @override
  String get analyticsPdfKpiTotalX => 'TOPLAM ÇARPI';

  @override
  String get analyticsPdfKpiCompletedTasks => 'YAPILAN GÖREV';

  @override
  String get analyticsPdfKpiActiveTeamPerson => 'AKTİF TİM / KİŞİ';

  @override
  String get analyticsPdfKpiEffectiveRate => 'FİİLİ ORAN';

  @override
  String get analyticsPdfKpiAvailableDayRatio => 'Müsait güne oran';

  @override
  String get analyticsPdfKpiBalanceScore => 'DENGE SKORU';

  @override
  String analyticsDaysShortValue(int days) {
    return '${days}g';
  }

  @override
  String get analyticsInvalidCalendarDate => 'Geçersiz takvim tarihi';

  @override
  String get analyticsRangeMustBe1To366Days => 'Aralık 1–366 gün olmalı';

  @override
  String get analyticsBalanceBalanced => 'Dengeli';

  @override
  String get analyticsBalanceModerate => 'Orta Denge';

  @override
  String get analyticsBalanceUnbalanced => 'Dengesiz';

  @override
  String analyticsInsightTeamAboveAvg(String teamName, int diffPct) {
    return '$teamName ortalamadan +%$diffPct yüklü';
  }

  @override
  String analyticsInsightConsecutiveX(int days, String shortName) {
    return '$days gün kesintisiz X ($shortName)';
  }

  @override
  String analyticsInsightHighLeaveTeam(
      String teamName, int leaveDays, int effPct) {
    return '$teamName $leaveDays gün İZ/RAP (%$effPct fiili)';
  }

  @override
  String get activityArchiveExportDayTitle => 'Günün çıktısını al';

  @override
  String get activityArchiveExportSelectedButton => 'Seçilenlerin çıktısını al';

  @override
  String get activityDetailLoading => 'Yükleniyor…';

  @override
  String get activityDetailNotFound => 'Faaliyet artık mevcut değil.';

  @override
  String get activityTemplateHeybet => 'Heybet';

  @override
  String get activityTemplateHazirKita => 'Hazır Kıta';

  @override
  String get activityTemplateGuluskur => 'Gülüşkür';

  @override
  String get activityTemplateNobet => 'Nöbet';

  @override
  String get activityTemplateDevriye => 'Devriye';

  @override
  String get activityTemplateGorev => 'Görev';

  @override
  String get activitySelectSquadsAction => 'Tim seç';

  @override
  String get activityCopyEmptyNotice => 'Kartta kopyalanacak personel yok.';

  @override
  String get activityCopyToAnotherDayTitle => 'Başka Güne Kopyala';

  @override
  String get activityCopyToAnotherDaySubtitle =>
      'Aynı personelleri ve görevleri seçilen güne ekle';

  @override
  String get activityCopySelectDifferentDay =>
      'Kopyalamak için başka bir gün seçin.';

  @override
  String activityCopyResultSummary(int added, int already, int skipped) {
    return '$added personel kopyalandı. $already personel zaten kayıtlı. $skipped personel çakışma nedeniyle eklenmedi.';
  }

  @override
  String get activityCopyStaleCardError =>
      'Kart değişti; güncel kartı açıp tekrar deneyin.';

  @override
  String get activityCopyFailedError => 'Kart kopyalanamadı. Tekrar deneyin.';

  @override
  String get activityDateChangeTaskTeamChangedError =>
      'Görev timi bilgisi değişti. İşlemi yeniden deneyin.';

  @override
  String get activityDateChangeRecordChangedError =>
      'Kayıt değişti. İşlemi yeniden deneyin.';

  @override
  String activityExportSelectedTeamsSubtitle(
      String date, String activity, String teams, int count) {
    return '$date · $activity · $teams · $count onaylı görev personeli';
  }

  @override
  String activityExportCardSubtitle(String date, String activity, int count) {
    return '$date · $activity · $count onaylı görev personeli';
  }

  @override
  String get activityReassignExistingOptionTitle =>
      'Mevcut personele görev ata';

  @override
  String get activityReassignExistingOptionSubtitle =>
      'Eklenmiş personeli seçerek görevini değiştir';

  @override
  String activityTeamPersonnelCountSummary(int teams, int personnel) {
    return '$teams tim · $personnel personel';
  }

  @override
  String get activityDetailExportAction => 'Faaliyetin çıktısını al';

  @override
  String get activityDetailCreateTemgundrapDraft =>
      'TEMGÜNDRAP taslağı oluştur';

  @override
  String activityCardPendingBadge(int count) {
    return '$count bekleyen';
  }

  @override
  String activityCardRejectedBadge(int count) {
    return '$count reddedilen';
  }

  @override
  String get archiveActionSelect => 'Faaliyet seç';

  @override
  String get archiveActionCombine => 'Kartları birleştir';

  @override
  String get archiveActionReorder => 'Sırala';

  @override
  String get archiveExportTakeOutputTitle => 'Çıktı Al';

  @override
  String get archiveExportSinglePngDesc => 'Tek PNG';

  @override
  String get archiveExportChooseLayoutShareDesc =>
      'Belge düzenini seç ve paylaş';

  @override
  String get archiveExportChooseLayoutPrintDesc =>
      'Belge düzenini seç ve yazdır';

  @override
  String get archiveExportForMessagingDesc => 'Mesajlaşma uygulamaları için';

  @override
  String get archiveExportTemgundrapDraftDesc =>
      'Ayrı rapor akışında düzenlenebilir taslak oluştur';

  @override
  String get archiveExportTimeTapToOpen => 'Eklemek için açın';

  @override
  String collapsibleSquadPersonCount(int count) {
    return '$count kişi';
  }

  @override
  String get collapsibleSquadHidePersonnel => 'Personeli gizle';

  @override
  String get collapsibleSquadShowPersonnel => 'Personeli göster';

  @override
  String get rosterFormatSeparateTemgundrapError =>
      'Rapor için ayrı TEMGÜNDRAP işlemini kullanın.';

  @override
  String get rosterPreviewSeparateTemgundrapError =>
      'TEMGÜNDRAP ayrı rapor akışından açılmalıdır.';

  @override
  String get rosterPreviewAppBarTitle => 'Çıktı Hazırlığı';

  @override
  String get rosterRuleBadgeLabel => '21+ X';

  @override
  String get teamSelectionCloseTooltip => 'Seçimi kapat';

  @override
  String teamSelectionSelectedTeams(int count) {
    return '$count tim seçildi';
  }

  @override
  String get teamSelectionSelectAll => 'Tümünü seç';

  @override
  String get teamSelectionDeselectAll => 'Seçimi kaldır';

  @override
  String teamSelectionPersonCount(int count) {
    return '$count personel';
  }

  @override
  String get teamSelectionReassignDuty => 'Görev Değiştir';

  @override
  String get teamSelectionMoreActionsTooltip => 'Diğer işlemler';

  @override
  String get teamSelectionRemoveFromActivity => 'Faaliyetten çıkar';

  @override
  String get rosterOutputUniquePeopleLabel => 'benzersiz kişi';

  @override
  String rosterOutputCardCount(int count) {
    return '$count kart';
  }

  @override
  String get rosterOutputTodayLabel => 'Bugün';

  @override
  String get rosterOutputPreviousDayLabel => 'Önceki gün';

  @override
  String get rosterOutputCountUpdatesHint =>
      'Kart seçtikçe kişi sayısı güncellenir';

  @override
  String get rosterOutputNoCommonPeople => '✓ Ortak kişi yok';

  @override
  String rosterOutputCommonPeopleOnce(int count) {
    return '✓ $count ortak kişi çıktıda bir kez yer alır';
  }

  @override
  String get rosterOutputCalculatingCounts => 'Kişi sayıları hesaplanıyor…';

  @override
  String get rosterOutputCountsFailed => 'Kişi sayıları alınamadı';

  @override
  String rosterOutputSelectedCardCount(int count) {
    return '$count kart seçili';
  }

  @override
  String get rosterOutputAddedToOutput => 'Çıktıya eklendi';

  @override
  String get rosterOutputTapToAdd => 'Eklemek için dokun';

  @override
  String get rosterOutputSelectedDateHeader => 'SEÇİLEN TARİH';

  @override
  String get rosterOutputSelectCardsTitle => 'Kartları seç';

  @override
  String get rosterOutputCloseSorting => 'Sıralamayı kapat';

  @override
  String get rosterOutputSortShort => 'Sırala ↗';

  @override
  String get rosterOutputSortSelected => 'Seçilenleri sırala ↗';

  @override
  String get rosterOutputPreviousDayCards => 'Önceki günün kartları';

  @override
  String get rosterOutputTodayCards => 'Bugünün kartları';

  @override
  String rosterOutputSelectedCount(int count) {
    return '$count seçili';
  }

  @override
  String get rosterOutputTwoDaysFooter =>
      'İki günün kartları ayrı kalır. Ortak kişiler çıktıda bir kez yer alır.';

  @override
  String rosterOutputPreviewWithPeople(int count) {
    return '$count kişiyle önizle';
  }

  @override
  String bulkImportProblemCountPill(int problems, int total) {
    return '$problems sorun / $total p.';
  }

  @override
  String get bulkImportDateUnspecified => 'Tarih belirtilmedi';

  @override
  String get bulkImportConfirmCardsPreviewDesc =>
      'Bu kartlar henüz kaydedilmemiş önizlemedir. Onayınızla tarih ve göreve göre kart oluşturulur. Aynı tarih ve görevde kart varsa mevcut kart tamamlanır.';

  @override
  String bulkImportConfirmTargetCardDesc(String activity, String date) {
    return 'Bu kartlar henüz kaydedilmemiş önizlemedir. Mevcut karta eklenecek: $activity • $date. Yeni kart oluşturulmaz. Kaynak tarihleri aşağıdadır; farklıysa kaydetmeden önce onayınız istenir.';
  }

  @override
  String get bulkImportMetricCardLabel => 'kart';

  @override
  String get bulkImportMetricAssignmentLabel => 'personel kaydı';

  @override
  String get bulkImportMetricDayLabel => 'gün';

  @override
  String get bulkImportRecordsToAddTitle => 'Eklenecek kayıtlar';

  @override
  String get bulkImportTeamUnspecified => 'Takım belirtilmedi';

  @override
  String get bulkImportConfirmAndSaveButton => 'Onayla ve Kaydet';

  @override
  String get bulkImportHeaderImageSource => 'Görselden okunan liste';

  @override
  String get bulkImportHeaderMessagingSource => 'WhatsApp / Telegram';

  @override
  String get bulkImportAdvancedOptions => 'Gelişmiş seçenekler';

  @override
  String get bulkImportOutcomeAdded => 'Personele görev eklendi';

  @override
  String get bulkImportOutcomeAlreadyAssigned => 'Bu kartta zaten kayıtlı';

  @override
  String get bulkImportOutcomeConflict => 'Aynı gün görev kaydı var';

  @override
  String bulkImportOutcomeExistingRecord(String description) {
    return 'Mevcut kayıt: $description';
  }

  @override
  String bulkImportOverviewCounts(int personnel, int cards, int days) {
    return '$personnel personel  •  $cards kart  •  $days gün';
  }

  @override
  String bulkImportOverviewReviewSuffix(int count) {
    return '  •  $count inceleme';
  }

  @override
  String bulkImportCardFallbackTitle(int number) {
    return 'Kart #$number';
  }

  @override
  String get bulkImportResultNoneAdded => 'Yeni personel eklenmedi';

  @override
  String get bulkImportResultPartial => 'Kısmen tamamlandı';

  @override
  String get bulkImportResultCompleted => 'Tamamlandı';

  @override
  String get bulkImportResultTitle => 'Aktarım sonucu';

  @override
  String get bulkImportResultAddedMetric => 'Eklendi';

  @override
  String get bulkImportResultSkippedMetric => 'Atlandı';

  @override
  String bulkImportResultActivityDateCount(int count) {
    return '$count faaliyet / tarih';
  }

  @override
  String get bulkImportResultExistingPreserved => 'Mevcut kayıtlar korunuyor.';

  @override
  String bulkImportResultSkippedTab(int count) {
    return 'Atlananlar ($count)';
  }

  @override
  String bulkImportResultAddedTab(int count) {
    return 'Eklenenler ($count)';
  }

  @override
  String get bulkImportResultSkippedExplanation =>
      'Zaten kayıtlı veya aynı gün görev kaydı bulunan personeller eklenmedi.';

  @override
  String get bulkImportResultAddedExplanation =>
      'Görev kaydı başarıyla eklenen personeller.';

  @override
  String get bulkImportResultEmptyGroup => 'Bu grupta personel yok.';

  @override
  String get bulkImportSessionChangedError => 'Oturum değişti.';

  @override
  String get bulkImportSessionRequiredError => 'Oturum gerekli.';

  @override
  String get bulkImportSessionAuthorityChangedError =>
      'Oturum yetkisi değişti.';

  @override
  String get bulkImportNewPersonnelAdminRequiredError =>
      'Yeni personel için yönetici gerekli.';

  @override
  String bulkImportSuggestedTeamNotice(String team) {
    return 'Önerilen tim: $team. Görev tarihindeki tim henüz doğrulanmadı.';
  }

  @override
  String get bulkImportConfirmTeamForDuty => 'Bu timi görev için doğrula';

  @override
  String get bulkImportTimeRangeSampleHint => '08:00 - 19:30';

  @override
  String importDatePastWarning(String date) {
    return 'Geçmiş tarih: $date';
  }

  @override
  String importDateFutureWarning(String date) {
    return 'Bugünden 3 günden fazla ileride: $date';
  }

  @override
  String get importDateConfirmTitle => 'Kayıt tarihini onayla';

  @override
  String get importDateFixTitle => 'Tarihi düzeltin';

  @override
  String importDateInvalidMessage(String dates) {
    return 'Geçersiz tarih: $dates. Kayıttan önce önizlemede tarihi düzeltin.';
  }

  @override
  String importDateSourceDatesLabel(String dates) {
    return 'Kaynak tarihleri: $dates';
  }

  @override
  String importDateTargetCardMessage(String date) {
    return 'Hedef kartın tarihi: $date. Yeni kart oluşturulmayacak; personeller bu karta ve bu tarihe eklenecek. Kaynak tarihlerini korumak için iptal edip genel toplu aktarımı kullanın.';
  }

  @override
  String get importDateWriteConfirmationNotice =>
      'Onay verirseniz kayıt belirtilen güne yazılacak. Henüz hiçbir kayıt yapılmadı.';

  @override
  String get importDateApproveAndContinue => 'Onayla ve devam et';

  @override
  String bulkImportAddToTeamSuffix(String team) {
    return '$team Timine';
  }

  @override
  String stagedTaskTeamConfirmTitle(String date) {
    return 'Görev tarihindeki timi doğrula: $date';
  }

  @override
  String get stagedTaskTeamNewPersonnel => 'Yeni personel';

  @override
  String get commonOutOfSquad => 'Tim dışı';

  @override
  String bulkImportHoursNote(String times) {
    return 'Saat: $times';
  }

  @override
  String bulkImportAddedToTeamDraftNotice(
      String rank, String name, String team) {
    return '$rank $name — $team taslağına eklendi. Kaydet ile kalıcı olur.';
  }

  @override
  String get reassignAdminRequiredError =>
      'Görev değiştirmek için yönetici yetkisi gerekli.';

  @override
  String get reassignDutyUnchangedInfo =>
      'Seçilen personelin görevi zaten aynı.';

  @override
  String reassignDutyUpdatedSuccess(int count) {
    return '$count personelin görevi güncellendi.';
  }

  @override
  String get reassignDutyFailedError =>
      'Görevler değiştirilemedi. Güncel listeyi açıp tekrar deneyin.';

  @override
  String reassignSelectedRatio(int selected, int total) {
    return '$selected / $total personel seçildi';
  }

  @override
  String reassignNewDutyButton(String duty) {
    return 'Yeni görev: $duty';
  }

  @override
  String reassignUpdateCountButton(int count) {
    return '$count kişinin görevini güncelle';
  }

  @override
  String get taskTeamConfirmTitle => 'Görev tarihindeki timi doğrula';

  @override
  String taskTeamConfirmDescription(String date) {
    return '$date tarihindeki görev timi doğrulanamadı veya yeniden doğrulama gerekiyor. Bu seçim yalnızca görev kaydına uygulanır; personelin bağlı olduğu tim değişmez.';
  }

  @override
  String get taskTeamCommonChoiceLabel => 'Tümüne uygulanacak görev timi';

  @override
  String get taskTeamApplyToAllButton => 'Bu timi tümüne uygula';

  @override
  String get taskTeamSelectHint => 'Görev timini seçin';

  @override
  String get taskTeamConfirmChoicesButton => 'Seçimleri doğrula';

  @override
  String get combinedHeybetInvalidDatesError =>
      'Kartlar seçilen güne veya önceki güne ait olmalı.';

  @override
  String get combinedHeybetCardChangedError =>
      'Seçilen kart değişti veya silindi. Önizlemeyi yeniden açın.';

  @override
  String get combinedHeybetOnlyHeybetError =>
      'Birleşik çıktı yalnızca Heybet için oluşturulur.';

  @override
  String get combinedHeybetAnchorChangedError =>
      'Ana faaliyet değişti veya silindi. Listeyi yeniden açın.';

  @override
  String get rosterExportSheetName => 'İsim Listesi';

  @override
  String get rosterExportMasterSheetName => 'Tüm Faaliyetler';

  @override
  String get rosterHeaderSerialNo => 'S. NU';

  @override
  String get rosterHeaderUnit => 'BİRLİĞİ';

  @override
  String get rosterHeaderRank => 'RÜTBE';

  @override
  String get rosterHeaderFullName => 'ADI SOYADI';

  @override
  String get rosterHeaderOther => 'DİĞER';

  @override
  String get rosterSummarySectionTitle => 'GÖREV VE MEVCUT ÖZETİ';

  @override
  String get rosterGroupAllOtherPersonnel => 'Diğer Tüm Personel';

  @override
  String rosterOtherDutiesCount(int count) {
    return 'Diğer Görevler: $count Personel';
  }

  @override
  String rosterRankCountOfficer(int count) {
    return 'Subay: $count';
  }

  @override
  String rosterRankCountNco(int count) {
    return 'Astsubay: $count';
  }

  @override
  String rosterRankCountSpecialistGendarmerie(int count) {
    return 'Uzman Jandarma: $count';
  }

  @override
  String rosterRankCountSpecialistSergeant(int count) {
    return 'Uzman Erbaş: $count';
  }

  @override
  String rosterRankCountEnlisted(int count) {
    return 'Er / Erbaş: $count';
  }

  @override
  String rosterTotalStrengthPersonnel(int count) {
    return 'TOPLAM MEVCUT: $count Personel';
  }

  @override
  String rosterTotalStrengthCount(int count) {
    return 'TOPLAM MEVCUT: $count';
  }

  @override
  String rosterBoxTotalCount(int count) {
    return 'Toplam $count';
  }

  @override
  String rosterSpecialDutyRankSummary(String label, int total, int officer,
      int nco, int specGend, int specSgt, int other) {
    return '$label: $total Personel (Subay: $officer • Astsubay: $nco • Uzman Jandarma: $specGend • Uzman Erbaş: $specSgt • Diğer: $other)';
  }

  @override
  String rosterExcelShareText(String activity) {
    return '$activity - Resmi İsim Listesi Excel Dökümanı';
  }

  @override
  String rosterMasterExcelShareText(String title) {
    return '$title - Günlük Tüm Faaliyetler Birleşik Excel Dökümanı';
  }

  @override
  String rosterPdfShareText(String activity) {
    return '$activity - Resmi İsim Listesi PDF Dökümanı';
  }

  @override
  String get pdfStylePickerTitle => 'PDF Şablon Görünüm Stili Seçiniz';

  @override
  String get pdfStylePickerSubtitle =>
      'Çıktı almak istediğiniz resmi PDF düzenini seçin:';

  @override
  String get pdfStyle1Title => 'Stil 1: Dikey Blok Mimarisi (VIP Format)';

  @override
  String get pdfStyle1Subtitle =>
      'Birlik ve özel görev alanlarını kesintisiz blok görünümünde gösterir.';

  @override
  String get pdfStyle2Title => 'Stil 2: Akıllı Sayfa Kırılımı Formatı';

  @override
  String get pdfStyle2Subtitle =>
      'Klasik 5 sütunlu tablo. Her satır tam çizgili ve sayfa geçişlerine dayanıklıdır.';

  @override
  String get pdfStyle3Title => 'Stil 3: Askeri Şerit Başlık Formatı';

  @override
  String get pdfStyle3Subtitle =>
      'Her Birlik/Tim grubunun ilk satırını gri bantla vurgular.';

  @override
  String pdfRosterPageFooter(int number, int total, String date) {
    return 'Sayfa $number / $total • Tarih: $date';
  }

  @override
  String get pdfRosterRowOverflowError =>
      'Kadro tablosundaki bir satır A4 sayfasına sığmıyor.';

  @override
  String get pdfRosterPreparedBy => 'Düzenleyen: Nizam';

  @override
  String get rosterImageTypeLabel => 'Liste görseli';

  @override
  String get rosterImageConfirmButton => 'Görseli seç';

  @override
  String get rosterImageAndroidPickerSource => 'Android görsel seçici';

  @override
  String get rosterImageUnsupportedError =>
      'Görselden aktarım yalnızca Android ve iOS cihazlarda kullanılabilir.';

  @override
  String get rosterImageNoNamesError =>
      'Görselde eşleştirilecek personel adı bulunamadı.';

  @override
  String get rosterImageEmptyFileError =>
      'Seçilen görsel dosyası boş okunuyor.';

  @override
  String get rosterMatrixMissingPersonnelIdError => 'Personel kimliği eksik.';

  @override
  String get passwordPolicyMinLengthError =>
      'Parola en az 12 karakter olmalıdır.';

  @override
  String get passwordHasherEmptyError => 'Parola boş olamaz.';

  @override
  String get backupLosslessVerificationError =>
      'Yedek geri yüklenirken veri değişeceği için onarım yapılamaz.';

  @override
  String get backupUnsupportedFormatError =>
      'Bu yedek biçimi veya sürümü desteklenmiyor.';

  @override
  String get backupChecksumMismatchError =>
      'Yedek dosyasının bütünlük kontrolü başarısız. Dosya bozulmuş olabilir.';

  @override
  String get backupActivityAssignmentRefLabel => 'Faaliyet-atama bağlantısı';

  @override
  String get backupPersonnelAssignmentRefLabel => 'Personel-atama bağlantısı';

  @override
  String get backupInvalidDateError => 'Yedek tarihi geçersiz.';

  @override
  String backupPreferenceClearError(String key) {
    return '$key tercihi temizlenemedi.';
  }

  @override
  String backupPreferenceInvalidError(String key) {
    return '$key tercihi geçersiz.';
  }

  @override
  String backupPreferenceSaveError(String key) {
    return '$key tercihi kaydedilemedi.';
  }

  @override
  String get backupMaxSizeExceededError =>
      'Yedek dosyası izin verilen boyutu aşıyor.';

  @override
  String get backupInvalidJsonError => 'Yedek dosyası geçerli JSON içermiyor.';

  @override
  String backupInvalidFieldError(String field) {
    return '$field alanı geçersiz.';
  }

  @override
  String backupTableRecordsInvalidError(String key) {
    return '$key kayıtları geçersiz veya çok büyük.';
  }

  @override
  String backupTableRecordItemInvalidError(String key) {
    return '$key kayıtlarından biri geçersiz.';
  }

  @override
  String get backupInvalidRosterSignersError =>
      'Görev imzacı ayarları geçersiz.';

  @override
  String get backupInvalidApproverDefaultsError =>
      'Onaylayan varsayılanları geçersiz.';

  @override
  String get backupInvalidCardOrderError =>
      'Faaliyet kart sıralaması geçersiz.';

  @override
  String get backupInvalidTemgundrapError => 'TEMGÜNDRAP verisi geçersiz.';

  @override
  String backupDuplicateIdError(String table) {
    return '$table tablosunda yinelenen kimlik var.';
  }

  @override
  String backupMissingReferenceError(String label) {
    return '$label yedekte eksik bir kayda işaret ediyor.';
  }

  @override
  String get repairAuditInvalidError => 'Onarım denetim kaydı geçersiz.';

  @override
  String get repairGuardBrokenReferencesError =>
      'Kayıpsız yedek oluşturulamıyor; bozuk başvurular korunuyor.';

  @override
  String get repairGuardUnsupportedTableError =>
      'Yedekte desteklenmeyen tablo var; onarım yapılamaz.';

  @override
  String get repairServiceAdminRequiredError =>
      'Bu işlem için güncel yönetici yetkisi gerekiyor.';

  @override
  String get repairServiceBackupMismatchError =>
      'Kaydedilip yeniden açılan yedek önizleme ile eşleşmiyor.';

  @override
  String get repairServiceDataChangedError =>
      'Veriler değişti; yeni önizleme ve yedek gerekiyor.';

  @override
  String get repairServiceCandidatesChangedError => 'Onarım adayları değişti.';

  @override
  String get repairServiceSettingsChangedError =>
      'Ayarlar değişti; yeni önizleme ve yedek gerekiyor.';

  @override
  String get repairServiceAssignmentChangedError => 'Atama değişti.';

  @override
  String get personnelBackupInvalidObjectError =>
      'Yedek verisi beklenen JSON nesnesi formatında değil.';

  @override
  String get personnelBackupUnsupportedVersionError =>
      'Yedek sürümü desteklenmiyor.';

  @override
  String get personnelBackupTooManyRecordsError =>
      'Yedek çok fazla kayıt içeriyor.';

  @override
  String get personnelBackupInvalidHistoryPersonIdError =>
      'Tim geçmişindeki personel kimliği geçersiz.';

  @override
  String get personnelBackupInvalidSortOrderError =>
      'sortOrder negatif olmayan tam sayı olmalıdır.';

  @override
  String get personnelBackupEmptyCodeBlockError => 'Yedek kod bloğu boş.';

  @override
  String get personnelBackupInvalidJsonTextError =>
      'Yedek metni geçerli JSON biçiminde değil. Metnin tamamını kopyalayın.';

  @override
  String personnelBackupFieldMustBeListError(String field) {
    return '$field alanı bir liste olmalıdır.';
  }

  @override
  String personnelBackupFieldInvalidRecordError(String field) {
    return '$field alanında geçersiz kayıt var.';
  }

  @override
  String get personnelBackupInvalidHistoryRecordError =>
      'Tim geçmişinde geçersiz kayıt var.';

  @override
  String get personnelOrderSquadListChangedError =>
      'Tim listesi değişti. Yeniden açın.';

  @override
  String get personnelOrderSquadNotFoundError => 'Tim bulunamadı.';

  @override
  String get personnelOrderAdminRequiredError =>
      'Sıralamayı yalnızca yönetici değiştirebilir.';

  @override
  String get personnelOrderListChangedError =>
      'Liste değişti. Listeyi yeniden açıp sıralamayı tekrar kaydedin.';

  @override
  String get personnelUpdateTargetNotFoundError =>
      'Güncellenecek personel bulunamadı.';

  @override
  String get personnelDuplicateSameNameError =>
      'Aynı adlı personel var. Mevcut kişiyi güncelleyin veya ayrı kişi oluşturmayı seçin.';

  @override
  String get personnelCommanderAccountNotFoundError =>
      'Tim komutanı hesabı bulunamadı.';

  @override
  String get personnelActiveRealRequiredError =>
      'Aktif gerçek personel seçilmeli.';

  @override
  String get personnelSeedDebugOnlyError =>
      'Test verisi yalnızca geliştirme sürümünde oluşturulur.';

  @override
  String get personnelClearDemoDebugOnlyError =>
      'Test verisi temizliği yalnızca geliştirme sürümünde yapılır.';

  @override
  String get activityRepoAdminOnlyError =>
      'Bu işlem yalnızca yöneticiler tarafından yapılabilir.';

  @override
  String get activityRepoPersonnelNotFoundError =>
      'Atama listesindeki personelden biri bulunamadı.';

  @override
  String get activityRepoActivePersonnelRequiredError =>
      'Atama için aktif gerçek personel seçilmeli.';

  @override
  String get activityRepoCommanderOwnSquadOnlyError =>
      'Tim komutanı yalnızca kendi timindeki personele atama yapabilir.';

  @override
  String get activityRepoDateChangedRefreshError =>
      'Faaliyet tarihi değişti; kaydı yenileyin.';

  @override
  String get activityRepoDateChangedReconfirmTeamError =>
      'Faaliyet tarihi değişti; görev timini yeniden doğrulayın.';

  @override
  String activityRepoOtherRecordOnDate(int id, String date) {
    return 'Personel #$id: $date tarihinde başka bir kayıt bulunuyor.';
  }

  @override
  String get activityRepoAssignmentListChangedError =>
      'Atama listesi değişti; kaydı yenileyin.';

  @override
  String get activityRepoSelectTaskTeamForDateChangeError =>
      'Tarih değişikliği için görev timi seçilmeli.';

  @override
  String activityRepoAutomaticDailyTitle(String date) {
    return 'Günlük Faaliyet ($date)';
  }

  @override
  String get activityRepoReportLabel => 'Rapor';

  @override
  String get activityRepoSessionAuthorityInvalidError =>
      'Oturum yetkisi artık geçerli değil.';

  @override
  String get activityRepoCommanderAuthorityInvalidError =>
      'Tim komutanı yetkisi artık geçerli değil.';

  @override
  String get activityRepoChangedReopenOutputError =>
      'Faaliyet değişti. Çıktı seçimini yeniden açın.';

  @override
  String get activityRepoSelectedAssignmentsChangedError =>
      'Seçilen atamalar değişti. Çıktı seçimini yeniden açın.';

  @override
  String get activityRepoSelectedPersonnelMissingError =>
      'Seçilen personel artık bulunamıyor.';

  @override
  String get activityRepoNameEmptyError => 'Faaliyet adı boş olamaz.';

  @override
  String get activityRepoDateMergeUnsupportedError =>
      'Aynı tarihte birden fazla faaliyet desteklenir. Tarih bazlı birleştirme veri kaybına yol açar.';

  @override
  String get activityRepoBulkImportAdminOnlyError =>
      'Toplu faaliyet içe aktarma yalnızca yöneticilere açıktır.';

  @override
  String activityRepoBatchConflictDescription(
      String name, String date, String activity) {
    return '$name: $date tarihinde mevcut kaydı nedeniyle $activity faaliyetine eklenmedi.';
  }

  @override
  String activityRepoTaskTeamRequiredMessage(String date, int id) {
    return '$date tarihinde Personel #$id için görev timi doğrulanamadı. Görev timini veya Tim dışı seçeneğini belirtin.';
  }

  @override
  String get activityRepoInvalidDutyDateError => 'Görev tarihi geçersiz.';

  @override
  String get activityRepoTeamAndOutSquadConflictError =>
      'Görev timi ve Tim dışı birlikte seçilemez.';

  @override
  String get activityRepoTaskTeamNotFoundError => 'Görev timi bulunamadı.';

  @override
  String get activityRepoTaskTeamOutOfAuthorityError =>
      'Görev tarihindeki tim yetki kapsamınız dışında. Yöneticiye başvurun.';

  @override
  String activityRepoSourceNotFoundError(int id) {
    return 'Kaynak faaliyet bulunamadı: $id';
  }

  @override
  String activityRepoTargetNotFoundError(int id) {
    return 'Hedef faaliyet bulunamadı: $id';
  }

  @override
  String activityRepoAssignmentNotFoundError(int id) {
    return 'Atama bulunamadı: $id';
  }

  @override
  String activityRepoSourceAssignmentNotFoundError(int id) {
    return 'Kaynak atama bulunamadı: $id';
  }

  @override
  String get activityRepoSourceAssignmentPersonMismatchError =>
      'Kaynak atama personeli eşleşmiyor.';

  @override
  String get activityRepoCannotBeEmptyError => 'Boş olamaz.';

  @override
  String get activityRepoDutyEmptyError => 'Görev boş olamaz.';

  @override
  String get teamActivityCardTeamRequiredError =>
      'Tim kimliği ve adı zorunludur';

  @override
  String bulkParseDeclaredTotalMismatch(
      String team, String activity, int expected, int actual) {
    return '$team $activity: bildirilen $expected kişi, ayrıştırılan $actual kişi. Kaynak listeyi tamamlayıp yeniden ayrıştırın.';
  }

  @override
  String bulkParseDeclaredTotalRawLine(int count) {
    return 'Toplam $count';
  }

  @override
  String get bulkImportDefaultCreator => 'Admin (Toplu Aktarım)';

  @override
  String get monthlyMatrixTabGrid => 'Matris';

  @override
  String get monthlyMatrixTabXTracking => 'Çarpı (X) Takibi';

  @override
  String get militaryRosterPlainTextHeader =>
      'S.NU | BİRLİĞİ          | RÜTBE        | ADI SOYADI            | DİĞER';

  @override
  String get temgundrapDescriptionTemplatesTitle => 'Matbu açıklamalar';

  @override
  String get temgundrapDescriptionTemplatesOpenSaveFailed =>
      'Matbu açıklamalar açılamadı veya kaydedilemedi.';

  @override
  String get temgundrapDescriptionTemplatesEmpty =>
      'Henüz matbu açıklama eklenmedi.';

  @override
  String get temgundrapDescriptionTemplatesRemoveTooltip =>
      'Taslak listeden kaldır';

  @override
  String get temgundrapDescriptionTemplatesCancel => 'Vazgeç';

  @override
  String get temgundrapDescriptionTemplatesAdd => 'Ekle';

  @override
  String get temgundrapDescriptionTemplatesSave => 'Kaydet';

  @override
  String get temgundrapDescriptionTemplatesAddTitle => 'Matbu açıklama ekle';

  @override
  String get temgundrapDescriptionTemplatesEditTitle =>
      'Matbu açıklamayı düzenle';

  @override
  String get temgundrapDescriptionTemplatesActivityTypeLabel => 'Faaliyet türü';

  @override
  String get temgundrapDescriptionTemplatesPickTypeTooltip =>
      'Kayıtlı türlerden seç';

  @override
  String get temgundrapDescriptionTemplatesTypeRequired =>
      'Faaliyet türü zorunlu.';

  @override
  String get temgundrapDescriptionTemplatesTextLabel => 'Matbu açıklama';

  @override
  String get temgundrapDescriptionTemplatesTextRequired => 'Açıklama zorunlu.';

  @override
  String get temgundrapDescriptionTemplatesApply => 'Uygula';

  @override
  String temgundrapDescriptionPickerTitle(String activityName) {
    return 'Matbu açıklama: $activityName';
  }

  @override
  String get temgundrapDescriptionUseCardTitle => 'Kart başlığını kullan';

  @override
  String get temgundrapDescriptionCancelImport => 'Aktarımı iptal et';

  @override
  String get monthlyBatchOutputTitle => 'Ay Sonu Toplu Çıktı';

  @override
  String get monthlyBatchOutputButtonLabel => 'Ay Sonu Toplu';

  @override
  String get monthlyBatchPrevMonthTooltip => 'Önceki ay';

  @override
  String get monthlyBatchNextMonthTooltip => 'Sonraki ay';

  @override
  String get monthlyBatchCarryoverRulesTooltip => 'Devreden görev kuralları';

  @override
  String get monthlyBatchCarryoverRulesTitle => 'Devreden Görev Kuralları';

  @override
  String get monthlyBatchCarryoverRulesDesc =>
      'Bir önceki günden otomatik devredecek görev/kart anahtarları. Yıl içinde değişen görevleri buradan ekleyip çıkarabilirsiniz.';

  @override
  String get monthlyBatchCarryoverAddHint => 'Yeni görev adı (örn: KULE NÖB.)';

  @override
  String get monthlyBatchCarryoverReset => 'Varsayılana Sıfırla';

  @override
  String get monthlyBatchFormatMultiSheetExcel => 'Tek Excel (01, 02...)';

  @override
  String get monthlyBatchFormatPdf => 'PDF (Gün Gün)';

  @override
  String get monthlyBatchFormatExcel => 'Excel (Gün Gün)';

  @override
  String get monthlyBatchSaveSingleExcelAction => 'Excel Kaydet';

  @override
  String get monthlyBatchShareSingleExcelAction => 'Excel Paylaş';

  @override
  String monthlyBatchSingleFileSavedSuccess(String path) {
    return 'Excel dosyası kaydedildi: $path';
  }

  @override
  String get monthlyBatchApplyXRuleLabel => '20 Gün X Sınırı Uygula';

  @override
  String get monthlyBatchApplyXRuleSub =>
      'Her gün kendi tarihine kadar olan X sayısına göre filtrelenir.';

  @override
  String get monthlyBatchRankOrderLabel => 'Rütbe Sırasına Göre';

  @override
  String monthlyBatchSummaryDays(int ready, int total) {
    return '$ready / $total gün hazır';
  }

  @override
  String monthlyBatchDayRowStats(int today, int carryover, int people) {
    return 'Bugün: $today · Devreden: $carryover · $people kişi';
  }

  @override
  String get monthlyBatchDayNoCards => 'Bu gün için kart yok';

  @override
  String get monthlyBatchDayCustomizedBadge => 'Elle düzenlendi';

  @override
  String monthlyBatchEditDayTitle(String date) {
    return '$date Kart Seçimi';
  }

  @override
  String get monthlyBatchEditTodaySection => 'Bugünün Kartları';

  @override
  String get monthlyBatchEditPreviousSection => 'Önceki Günden Devredenler';

  @override
  String get monthlyBatchEditNoCardsInSection => 'Kart bulunamadı.';

  @override
  String get monthlyBatchSaveFolderAction => 'Klasöre Kaydet';

  @override
  String get monthlyBatchShareZipAction => 'ZIP Paylaş';

  @override
  String monthlyBatchProgressText(int completed, int total, String date) {
    return '$completed / $total gün hazırlanıyor ($date)';
  }

  @override
  String get monthlyBatchNoExportableDays =>
      'Dışa aktarılacak onaylı görev kaydı bulunamadı.';

  @override
  String monthlyBatchFolderSavedSuccess(int count, String path) {
    return '$count gün ayrı dosya olarak kaydedildi: $path';
  }

  @override
  String monthlyBatchZipShareText(String month, int count) {
    return '$month Ay Sonu Birleşik Listeler ($count gün)';
  }

  @override
  String get monthlyBatchPickFolderButton => 'Bu Klasöre Kaydet';

  @override
  String get dailyBatchButtonLabel => 'Günlük Toplu';

  @override
  String get dailyBatchTitle => 'Günlük Toplu Çıktı';

  @override
  String get dailyBatchSubtitle =>
      'Seçili gün için tanımlı grupları tek seferde ayrı çıktı olarak oluşturur.';

  @override
  String get dailyBatchManageGroups => 'Grupları Düzenle';

  @override
  String get dailyBatchAddGroup => 'Yeni Grup Ekle';

  @override
  String get dailyBatchEditGroup => 'Grubu Düzenle';

  @override
  String get dailyBatchDeleteGroup => 'Grubu Sil';

  @override
  String get dailyBatchResetGroups => 'Varsayılana Sıfırla';

  @override
  String get dailyBatchGroupNameLabel => 'Çıktı Grup Adı';

  @override
  String get dailyBatchGroupNameHint => 'Örn: Heybet veya Nöbet & Diğerleri';

  @override
  String get dailyBatchTodayKeywordsLabel =>
      'Dahil Edilecek Görev Kelimeleri (virgülle)';

  @override
  String get dailyBatchTodayKeywordsHint =>
      'Örn: NÖBET, HAZIR KITA, GÜLÜŞKÜR, HEYBET AKŞAM';

  @override
  String get dailyBatchExcludeKeywordsLabel =>
      'Hariç Tutulacak Kelimeler (virgülle)';

  @override
  String get dailyBatchExcludeKeywordsHint => 'Örn: AKŞAM, GECE';

  @override
  String get dailyBatchIncludeCarryoverLabel =>
      'Önceki günden devredenleri otomatik ekle';

  @override
  String dailyBatchGroupStats(int today, int carryover, int people) {
    return 'Bugün: $today · Devreden: $carryover · $people kişi';
  }

  @override
  String get dailyBatchGroupEmpty => 'Bu gün eşleşen kart yok';

  @override
  String get dailyBatchApplyToSelectionTooltip => 'Bu grubu seçime uygula';

  @override
  String get dailyBatchEditCardsTooltip => 'Bu gün için kartları düzenle';

  @override
  String get dailyBatchFormatMultiSheet => 'Tek Excel (Sekmeli)';

  @override
  String get dailyBatchFormatPdf => 'Ayrı PDF';

  @override
  String get dailyBatchFormatExcel => 'Ayrı Excel';

  @override
  String get dailyBatchNoExportableGroups =>
      'Dışa aktarılacak aktif grup veya onaylı kart bulunamadı.';

  @override
  String get dailyBatchShareFilesAction => 'Dosyaları Paylaş';

  @override
  String dailyBatchMultiSheetShareText(String date, int count) {
    return '$date Günlük Toplu Çıktı ($count grup)';
  }

  @override
  String dailyBatchFolderSavedSuccess(int count, String path) {
    return '$count grup ayrı dosya olarak kaydedildi: $path';
  }

  @override
  String dailyBatchGroupAppliedMessage(String groupName) {
    return '$groupName kartları seçime uygulandı.';
  }

  @override
  String get dailyBatchPickRangeTooltip => 'Tarih aralığı seç';

  @override
  String get dailyBatchQuickSelectedDay => 'Seçili Gün';

  @override
  String get dailyBatchQuickThisWeek => 'Bu Hafta';

  @override
  String get dailyBatchQuickThisMonth => 'Bu Ay';

  @override
  String dailyBatchRangeGroupStats(int days, int cards) {
    return '$days gün · $cards kart';
  }

  @override
  String get dailyBatchRangeEmpty => 'Bu tarih aralığında eşleşen kart yok';

  @override
  String dailyBatchRangeShareText(String range, int count) {
    return '$range Faaliyet Çıktıları ($count dosya)';
  }

  @override
  String dailyBatchFilesSavedSuccess(int count, String path) {
    return '$count dosya kaydedildi: $path';
  }

  @override
  String get dailyBatchModeSingleDay => 'Tek Gün';

  @override
  String get dailyBatchModeMonth => 'Ay';

  @override
  String get dailyBatchModeRange => 'Aralık';

  @override
  String dailyBatchActiveGroupsSummary(int active, int total) {
    return '$active / $total grup aktif';
  }

  @override
  String get dailyBatchAddGroupShort => 'Grup Ekle';

  @override
  String dailyBatchGroupDaysCount(int active, int total) {
    return '$active/$total';
  }

  @override
  String dailyBatchDayCardsPeopleStats(int cards, int people) {
    return 'Kart: $cards · $people kişi';
  }

  @override
  String get archiveSelectAll => 'Tümünü Seç';

  @override
  String get archiveClearSelection => 'Temizle';

  @override
  String archiveBatchReadyGroups(int count) {
    return '$count grup hazır';
  }

  @override
  String get archiveBatchGroupsButton => 'Gruplar';

  @override
  String archiveBatchActiveShort(int active, int total) {
    return '$active/$total aktif';
  }

  @override
  String get archiveBatchSelectCardsAction => 'Kartları Seç';

  @override
  String get archiveBatchApplyArchiveAction => 'Arşivde Seç';

  @override
  String get archiveBatchResetShort => 'Sıfırla';

  @override
  String get archiveBatchManageSubtitle => 'Otomatik eşleştirme kuralları';

  @override
  String get archiveBatchEditorSubtitle => 'Eşleştirme ve devreden ayarları';

  @override
  String get archiveBatchCarryoverIncludedBadge => 'Devreden dahil';

  @override
  String get archiveBatchCarryoverHelper =>
      'Devreden nöbet kartları otomatik eklenir';

  @override
  String archiveCardPickerSelectedSummary(int cards, int people) {
    return '$cards kart seçili · $people kişi';
  }

  @override
  String get archiveExportFormatsHeader => 'FORMAT SEÇİN';

  @override
  String get archiveExportOtherHeader => 'DİĞER AKTARIMLAR';

  @override
  String get archiveReorderDoneButton => 'Bitti';

  @override
  String archiveExportSelectedCount(int count) {
    return 'Çıktı Al ($count)';
  }

  @override
  String get monthlyBatchRulesAction => 'Kurallar';

  @override
  String get monthlyBatchFormatSingleExcelShort => 'Tek Excel';

  @override
  String get monthlyBatchFormatSeparatePdfShort => 'Ayrı PDF';

  @override
  String get monthlyBatchFormatSeparateExcelShort => 'Ayrı Excel';

  @override
  String monthlyBatchDailyPlanHeader(int count) {
    return 'GÜNLÜK PLAN ($count GÜN)';
  }

  @override
  String monthlyBatchTotalPeoplePill(String count) {
    return '$count toplam kişi';
  }

  @override
  String monthlyBatchTodayCountPill(int count) {
    return 'Bugün: $count';
  }

  @override
  String monthlyBatchCarryoverCountPill(int count) {
    return 'Devreden: $count';
  }

  @override
  String monthlyBatchPeopleCountPill(int count) {
    return '$count kişi';
  }

  @override
  String monthlyBatchActiveRulesHeader(int count) {
    return 'AKTİF KURALLAR ($count)';
  }

  @override
  String get monthlyBatchCarryoverInfoHint =>
      'Kurallar büyük/küçük harf duyarsız eşleşir. Kaydedildiğinde ay planı yeniden hesaplanır.';

  @override
  String get monthlyBatchCarryoverSubtitle =>
      'Önceki günden otomatik devredecek görev adları';

  @override
  String get analyticsExportMenuTooltip => 'Dışa aktar (PDF / Excel)';

  @override
  String get analyticsExportPdfMenuItem => '16:9 Brifing PDF Özeti';

  @override
  String get analyticsExportExcelMenuItem => 'Detaylı Excel Raporu (.xlsx)';

  @override
  String get analyticsScaleAll => 'Tüm Görevler';

  @override
  String get analyticsScaleTeamOnly => 'Tim Görevleri';

  @override
  String get analyticsScaleIndividualOnly => 'Ferdi Görevler';

  @override
  String get analyticsResetToThisMonth => 'Bu Ay';

  @override
  String get analyticsClearFiltersAction => 'Filtreyi Temizle';

  @override
  String get analyticsKpiUnitAvgTitle => 'Birlik Kişi Başı Ort.';

  @override
  String analyticsKpiUnitAvgSub(String totalX, String sefer) {
    return 'Toplam $totalX X · $sefer sefer';
  }

  @override
  String get analyticsKpiEffectiveLoadTitle => 'Müsait Güne Yük';

  @override
  String analyticsKpiBalanceSub(int score, String label) {
    return 'Denge: $score/100 ($label)';
  }

  @override
  String get analyticsKpiTeamSpreadTitle => 'Timler Arası Makas';

  @override
  String analyticsKpiTeamSpreadValue(String minAvg, String maxAvg) {
    return '$minAvg – $maxAvg X';
  }

  @override
  String analyticsKpiTeamSpreadSub(int teamCount) {
    return '$teamCount yetkili tim';
  }

  @override
  String get analyticsKpiRosterTitle => 'Dönem Kadrosu';

  @override
  String analyticsKpiRosterValue(String active, String roster) {
    return '$active / $roster kişi';
  }

  @override
  String analyticsKpiRosterSub(int zeroCount, int leaveDays) {
    return '$zeroCount kişi 0 X · $leaveDays İZ/RAP günü';
  }

  @override
  String analyticsInsightZeroDutyPersonnel(int count) {
    return '$count aktif personelde henüz görev (0 X) yok';
  }

  @override
  String get analyticsV3TabTeamComparison => 'Tim Kıyaslama';

  @override
  String get analyticsV3TabCrossMatrix => 'Tim × Görev Matrisi';

  @override
  String get analyticsV3TabPersonnelWorkload => 'Personel Yük';

  @override
  String analyticsTeamCardAvgBadge(String avg) {
    return 'Ort. $avg X';
  }

  @override
  String analyticsTeamCardRosterLine(
      int roster, int active, int zero, int leaves) {
    return 'Kadro: $roster · Görev alan: $active · 0 X: $zero · İZ/RAP: $leaves gün';
  }

  @override
  String analyticsTeamCardScaleSplit(
      String teamX, int teamOcc, String indivX, int indivOcc) {
    return 'Tim Görevi: $teamX X ($teamOcc sefer) · Ferdi: $indivX X ($indivOcc sefer)';
  }

  @override
  String analyticsTeamCardRangeCaption(int minX, int maxX, String unitAvg) {
    return 'Min $minX X — Mak. $maxX X (Birlik ort. $unitAvg X)';
  }

  @override
  String get analyticsTeamCardNoDutyYet =>
      'Bu dönemde seçili kapsamda görev kaydı yok.';

  @override
  String get analyticsTeamComparisonEmpty =>
      'Seçili kapsamda görüntülenecek yetkili tim bulunamadı.';

  @override
  String get analyticsMatrixHeaderHint =>
      'Hücrelerde toplam Adam-Gün (X) ve sefer sayısı yer alır. Detay için hücreye dokunun.';

  @override
  String get analyticsMatrixEmptyDuties =>
      'Seçili dönem ve filtrede görev kaydı bulunmuyor.';

  @override
  String analyticsMatrixCellSub(int sefer, int people) {
    return '$sefer sefer · $people kişi';
  }

  @override
  String analyticsMatrixRowTotalSub(int sefer, String avg) {
    return '$sefer sefer · Ort. $avg X';
  }

  @override
  String analyticsCellSheetStats(String xDays, int sefer, int people) {
    return '$xDays X · $sefer sefer · $people farklı personel';
  }

  @override
  String get analyticsScaleBadgeTeam => 'Tim Görevi';

  @override
  String get analyticsScaleBadgeIndividual => 'Ferdi Görev';

  @override
  String analyticsOccurrenceMeta(String date, int people, int xDays) {
    return '$date · $people kişi · $xDays X';
  }

  @override
  String get analyticsPersonFilterHigh => 'En Çok Yük';

  @override
  String get analyticsPersonFilterLow => 'En Az / 0 X';

  @override
  String get analyticsPersonFilterStreak => 'Ardışık (4+ Gün)';

  @override
  String get analyticsPersonFilterByTeam => 'Tim Gruplu';

  @override
  String get analyticsPersonStreakFilterEmpty =>
      '4 veya daha fazla ardışık görev günü olan personel bulunmuyor.';

  @override
  String get analyticsPersonSearchHint => 'Personel veya tim ara…';

  @override
  String get analyticsV3MethodologyBody =>
      '• Ana Birim — Adam-Gün (X): Bir personelin görevli olduğu her takvim günü 1 X sayılır (24 saatlik ertesi güne sarkan görevler kapsadığı her gün için 1 X üretir). Aylık Matris\'teki Çarpı (X) sayısıyla birebir aynıdır.\n• Dönem Kadrosu & 0 X Dahiliyeti: Dönem sonu itibarıyla aktif kadrodaki tüm personel (hiç görev almamış 0 X personel dahil) tim ortalaması, Min–Mak aralığı ve denge skoru paydasına dahildir.\n• Müsait Gün: Dönem gün sayısından personelin izin, istirahat, sevk ve sağlık raporu günleri düşülerek hesaplanır.\n• Tim Görevi vs Ferdi Görev: Aynı faaliyete bir timden en az 3 personel (veya tim mevcudunun en az %40\'ı ve min. 2 kişi) katıldığında \'Tim Görevi\', tekil/ikili görevlendirmeler \'Ferdi Görev\' sayılır.';

  @override
  String analyticsTeamSheetRosterHeader(int count) {
    return 'TİM KADROSU VE GÖREV YÜKÜ ($count)';
  }

  @override
  String analyticsTeamSheetOccurrencesHeader(int count) {
    return 'GÖREV SEFERLERİ ($count)';
  }

  @override
  String get analyticsTeamSheetTapHint =>
      'Personelin aylık takvimini açmak için satıra dokunun';

  @override
  String get dashboardBackupCurrent => 'Yedek';

  @override
  String get dashboardBackupNeeded => 'Yedek Al';

  @override
  String get dashboardRoleAdminShort => 'Yönetici';

  @override
  String get dashboardRoleCommanderShort => 'Tim Komutanı';

  @override
  String dashboardTabToday(String day) {
    return 'Bugün · $day';
  }

  @override
  String dashboardTabTomorrow(String day) {
    return 'Yarın · $day';
  }

  @override
  String dashboardMissingCardsBadge(int count) {
    return '$count Eksik';
  }

  @override
  String get dashboardExportReadyAction => 'Çıktı Al →';

  @override
  String get dashboardAddCardShort => '+ Gir';

  @override
  String dashboardTomorrowCardSheetTitle(String title, String date) {
    return '$title · Yarın ($date)';
  }

  @override
  String get dashboardTomorrowCardSheetSubtitle =>
      'Bu faaliyet kartını yarına nasıl eklemek istersiniz?';

  @override
  String get dashboardCopyFromTodayAction => 'Bugünkü Karttan Yarına Kopyala';

  @override
  String get dashboardCopyFromTodaySubtitle =>
      'İzin/rapor çakışmaları süzülerek yarına aktarılır';

  @override
  String get dashboardCreateNewForTomorrowAction =>
      'Yarın İçin Sıfırdan Oluştur';

  @override
  String get dashboardCreateNewForTomorrowSubtitle =>
      'Tarih ve faaliyet adı hazır seçili açılır';

  @override
  String dashboardLeaveAndTotalSummary(int leave, int total) {
    return '$leave İzin/Rapor · $total Mevcut';
  }

  @override
  String dashboardUnassignedBadge(int count) {
    return '$count Atanmamış →';
  }

  @override
  String get dashboardAllAssignedBadge => 'Tümü Atandı ✓';

  @override
  String get dashboardNoCardsYet => 'Henüz faaliyet kartı girilmedi';

  @override
  String dashboardUnassignedSheetTitle(int count) {
    return 'Atanmamış Personel ($count)';
  }

  @override
  String dashboardUnassignedSheetSubtitle(String date) {
    return '$date tarihinde görev, nöbet veya izin/rapor kaydı bulunmayan personel';
  }

  @override
  String get dashboardAssignDutyForDateAction => 'Bu Tarihe Görev Gir';

  @override
  String get dashboardUnassignedTeamFallback => 'Tim Dışı';

  @override
  String get dashboardClipboardDetected =>
      'Panoda görev listesi algılandı · Eşleştir';

  @override
  String get dashboardClipboardDismissTooltip => 'Kapat';

  @override
  String get dashboardQuickTextTitle => 'Metinden';

  @override
  String get dashboardQuickTextSubtitle => 'WhatsApp';

  @override
  String get dashboardQuickOcrTitle => 'Görselden';

  @override
  String get dashboardQuickOcrSubtitle => 'OCR Tara';

  @override
  String get dashboardMatrixChipGrid => 'Matris';

  @override
  String get dashboardMatrixChip20X => '20-X';

  @override
  String get dashboardWatchRosterChip => 'Nöbet Çizelgesi →';

  @override
  String get dashboardOutputCenterTitle => 'Çıktı Merkezi';

  @override
  String get dashboardOutputCenterSubtitle => 'A4 PDF · XLS · PNG';

  @override
  String dashboardPersonnelCountSubtitle(int people, int squads) {
    return '$people Kişi · $squads Tim';
  }

  @override
  String get dashboardTemgundrapDraftBadge => 'Taslak';

  @override
  String get dashboardTemgundrapArchivedBadge => 'Arşiv';

  @override
  String dashboardTemgundrapOpsSubtitle(int count) {
    return 'Bugün $count faaliyet';
  }

  @override
  String dashboardBalanceBadge(int score) {
    return '$score/100';
  }

  @override
  String dashboardBalanceSubtitle(String label) {
    return 'Denge: $label';
  }

  @override
  String dashboardCardsCountBadge(int count) {
    return '$count Kart';
  }

  @override
  String dashboardFillRateBadge(int rate) {
    return '%$rate';
  }

  @override
  String get dashboardDefaultCardNobet => 'Nöbet';

  @override
  String get dashboardDefaultCardHeybet => 'Heybet';

  @override
  String get dashboardDefaultCardHazirKita => 'Hazır Kıta';

  @override
  String get dashboardDefaultCardMeti => 'METİ';

  @override
  String get analyticsUi1TabTeamBalance => 'Tim Dengesi';

  @override
  String get analyticsUi1TabDutyMatrix => 'Görev × Tim';

  @override
  String get analyticsUi1TabPersonnel20X => 'Personel & 20-X';

  @override
  String get analyticsScaleShortAll => 'Tümü';

  @override
  String get analyticsScaleShortTeam => 'Tim';

  @override
  String get analyticsScaleShortIndividual => 'Ferdi';

  @override
  String get analyticsCommandRecEyebrow => 'SIRADAKİ TİM GÖREVİ ÖNERİSİ';

  @override
  String get analyticsCommandOverviewEyebrow => 'DÖNEM GÖREV ÖZETİ';

  @override
  String analyticsCommandRecHeadline(String teamName, String avg) {
    return '$teamName · Ort. $avg X';
  }

  @override
  String analyticsCommandRecSubRest(int restDays, int avail, int roster) {
    return '$restDays gündür istirahatte · $avail/$roster müsait';
  }

  @override
  String analyticsCommandRecSubActiveToday(int avail, int roster) {
    return 'Son gün görevde · $avail/$roster müsait';
  }

  @override
  String analyticsCommandRecSubNoDuty(int avail, int roster) {
    return 'Dönemde henüz görev yok · $avail/$roster müsait';
  }

  @override
  String analyticsCommandOverviewHeadline(String avg, int score) {
    return 'Birim Ort. $avg X · %$score Denge';
  }

  @override
  String analyticsCommandOverviewSub(
      String totalX, String sefer, String active, String roster) {
    return 'Toplam $totalX X · $sefer sefer · $active/$roster aktif';
  }

  @override
  String analyticsCommandWarningsPill(int count) {
    return '$count Uyarı ▸';
  }

  @override
  String get analyticsCommandMetricUnitAvg => 'Birim Ort.';

  @override
  String get analyticsCommandMetricBalance => 'Denge';

  @override
  String analyticsCommandMetricBalanceVal(int score, String label) {
    return '%$score $label';
  }

  @override
  String get analyticsCommandMetricRoster => 'Aktif Kadro';

  @override
  String analyticsCommandWarningsSheetTitle(int count) {
    return 'Tespit ve Yük Uyarıları ($count)';
  }

  @override
  String get analyticsCommandWarningsInspectAction =>
      'Personel & 20-X Sekmesinde İncele';

  @override
  String get analyticsLegendTeamDeploy => 'Tim Seferi';

  @override
  String get analyticsLegendIndividualWatch => 'Ferdi Nöbet';

  @override
  String analyticsLegendUnitBenchmark(String avg) {
    return 'Çizgi: Ort. $avg X';
  }

  @override
  String analyticsTeamCardAvailAndRest(int avail, int roster, int restDays) {
    return '$avail/$roster müsait · ${restDays}g istirahat';
  }

  @override
  String analyticsTeamCardAvailAndDuty(int avail, int roster, String duty) {
    return '$avail/$roster müsait · $duty';
  }

  @override
  String analyticsTeamCardAvailOnly(int avail, int roster) {
    return '$avail/$roster müsait';
  }

  @override
  String analyticsTeamNear20XBadge(int count) {
    return '$count×20X';
  }

  @override
  String analyticsTeamDualFooter(String teamX, int teamOcc, String indivX) {
    return 'Tim Seferi: $teamX X ($teamOcc sefer) · Nöbet: $indivX X';
  }

  @override
  String get analyticsTeamRosterAction => 'Kadro ▸';

  @override
  String analyticsOutsideTeamCardTitle(int count) {
    return 'Tim Dışı (Karargâh / Ferdi) · $count kişi';
  }

  @override
  String analyticsOutsideTeamCardValue(String totalX, String avg) {
    return '$totalX X (Ort. $avg)';
  }

  @override
  String get analyticsOutsideTeamSheetTitle => 'Tim Dışı Görev Kayıtları';

  @override
  String analyticsTeamSheetDutiesHeader(int count) {
    return 'GÖREV DAĞILIMI ($count)';
  }

  @override
  String get analyticsTeamSheetDutyTapHint =>
      'Sefer ve gün detayı için görev kutusuna dokunun';

  @override
  String get analyticsNear20XAlertChip => '20-X!';

  @override
  String get analyticsMatrixOutsideTeamRow => 'Tim Dışı';

  @override
  String get analyticsMatrixWatchRosterCardTitle =>
      'Nöbet Çizelgesi (MEBS · GARAJ · TTZA · NÖB.SB)';

  @override
  String get analyticsMatrixWatchRosterCardAction => 'Çizelge ▸';

  @override
  String analyticsPersonFilterNear20X(int count) {
    return '20-X Yakın ($count)';
  }

  @override
  String get analyticsPersonNear20XEmpty =>
      '18 X ve üzeri (20-X sınırına yakın) personel bulunmuyor.';

  @override
  String analyticsPersonCeilingValue(String xDays) {
    return '$xDays/20';
  }

  @override
  String analyticsPersonScaleSplitShort(int teamX, int indivX) {
    return 'T:$teamX · N:$indivX';
  }

  @override
  String get temgundrapLoadLastDay => 'Son günü getir';

  @override
  String get temgundrapLoadLastDayEmpty => 'Önceki kayıtlı çizelge bulunamadı.';

  @override
  String get temgundrapLoadLastDayConfirmTitle =>
      'Son günün operasyonları yüklensin mi?';

  @override
  String temgundrapLoadLastDayConfirmBody(
      String sourceDate, int count, String targetDate) {
    return 'Mevcut operasyonlar temizlenip $sourceDate tarihli $count operasyon $targetDate tarihine kaydırılarak yüklenecek.';
  }

  @override
  String temgundrapLoadLastDaySuccess(int count, String date) {
    return '$count operasyon $date tarihine kaydırılarak yüklendi.';
  }

  @override
  String get temgundrapPickFromArchive => 'Geçmişten seç';

  @override
  String get temgundrapArchivePickerTitle => 'Geçmiş Çizelgeden Seç';

  @override
  String get temgundrapArchivePickerEmpty =>
      'Aktarılabilecek geçmiş çizelge bulunamadı.';

  @override
  String get temgundrapArchiveImportAllDay => 'Tüm Günü Aktar';

  @override
  String temgundrapArchiveAddSelected(int count) {
    return 'Seçilileri Ekle ($count)';
  }

  @override
  String get temgundrapArchiveMonthAll => 'Tüm Aylar';

  @override
  String temgundrapArchiveOperationsCount(int count) {
    return '$count operasyon';
  }

  @override
  String temgundrapArchiveAddedSuccess(int count) {
    return '$count operasyon seçili tarihe kaydırılarak eklendi.';
  }

  @override
  String get temgundrapDuplicateOperationTooltip => 'Operasyonu çoğalt';

  @override
  String get temgundrapConflictTitle => 'Saat Çakışması Tespit Edildi';

  @override
  String temgundrapConflictCommanderLine(
      String name, int index, String window) {
    return 'Komutan çakışması: $name ($index. operasyon, $window)';
  }

  @override
  String temgundrapConflictVehicleLine(String plate, int index, String window) {
    return 'Araç çakışması: $plate ($index. operasyon, $window)';
  }

  @override
  String get temgundrapConflictSaveAnyway => 'Yine de kaydet';

  @override
  String temgundrapConflictBannerCount(int count) {
    return '$count operasyonda komutan/araç saat çakışması var.';
  }

  @override
  String temgundrapConflictBadgeLabel(int count) {
    return '$count çakışma';
  }

  @override
  String get temgundrapPlusOneDay => '+1 Gün';

  @override
  String get temgundrapCompactTimeHint => '0700 veya 07:30';

  @override
  String get temgundrapCompactTimeLabel => 'Hızlı saat';

  @override
  String get temgundrapCompactTimeInvalid =>
      'Saat formatı geçersiz (örn: 0700 veya 07:30).';

  @override
  String get temgundrapPresetSectionTitle => 'Görev Kalıpları';

  @override
  String get temgundrapPresetSelectHint => 'Hazır veya kayıtlı kalıp seçin';

  @override
  String temgundrapPresetSavedTag(String name) {
    return '[Kayıtlı] $name';
  }

  @override
  String get temgundrapPresetSaveAction => 'Kalıp kaydet';

  @override
  String get temgundrapPresetDeleteAction => 'Kalıbı sil';

  @override
  String get temgundrapPresetNamePromptTitle => 'Görev Kalıbı Kaydet';

  @override
  String get temgundrapPresetNamePromptLabel => 'Kalıp adı';

  @override
  String temgundrapPresetSavedSuccess(String name) {
    return '“$name” kalıbı kaydedildi.';
  }

  @override
  String temgundrapPresetDeletedSuccess(String name) {
    return '“$name” kalıbı silindi.';
  }

  @override
  String get temgundrapPresetBuiltInProtected =>
      'Dahili hazır kalıplar silinemez.';

  @override
  String get temgundrapPresetMissingFields =>
      'Kalıp kaydetmek için bölge veya açıklama girin.';

  @override
  String get temgundrapUseDescriptionTemplate => 'Açıklama şablonu';

  @override
  String get temgundrapNoDescriptionTemplates =>
      'Henüz kayıtlı açıklama şablonu yok.';

  @override
  String get temgundrapCatalogManagerTitle => 'Katalog Yönetimi';

  @override
  String get temgundrapCatalogVehiclesTab => 'Araç / Plaka';

  @override
  String get temgundrapCatalogAreasTab => 'Bölgeler';

  @override
  String get temgundrapCatalogPurposesTab => 'Maksatlar';

  @override
  String get temgundrapCatalogAddAreaLabel => 'Yeni operasyon bölgesi';

  @override
  String get temgundrapCatalogAddPurposeLabel => 'Yeni operasyon maksadı';

  @override
  String get temgundrapCatalogModelLabel => 'Araç türü / modeli';

  @override
  String get temgundrapCatalogSaved => 'Katalog güncellendi.';

  @override
  String get temgundrapLoadAllConfirm => 'Aktar';

  @override
  String get personnelBulkPhoneOptionTitle => 'Toplu telefon ata';

  @override
  String get personnelBulkPhoneOptionSubtitle =>
      'Metin, Excel/CSV veya rehberden numaraları eşleştir';

  @override
  String get personnelBulkPhoneDialogTitle => 'Toplu Telefon Numarası Ata';

  @override
  String get personnelBulkPhoneTextHint =>
      'Örnek satırlar:\nAhmet Yılmaz\t0532 111 22 33\nJ.Asb.Üçvş. Mehmet Kaya - 0555 444 33 22\n05331234567 ; Ali Demir';

  @override
  String get personnelBulkPhoneInputLabel => 'Ad Soyad ve telefon listesi';

  @override
  String get personnelBulkPhonePreviewAction => 'Eşleştir ve Önizle';

  @override
  String get personnelBulkPhonePickFileAction => 'Excel / CSV Seç';

  @override
  String get personnelBulkPhoneContactsAction => 'Rehberden Eşleştir';

  @override
  String get personnelBulkPhoneOverwriteLabel =>
      'Mevcut numaraların üzerine yaz';

  @override
  String get personnelBulkPhoneOnlyUnmatchedToggle =>
      'Eşleşmeyen ve geçersizleri gizle';

  @override
  String personnelBulkPhoneSummary(
      int ready, int conflict, int same, int unmatched) {
    return '$ready hazır • $conflict farklı • $same aynı • $unmatched eşleşmedi';
  }

  @override
  String get personnelBulkPhoneStatusMatched => 'Eşleşti';

  @override
  String get personnelBulkPhoneStatusSame => 'Aynı';

  @override
  String get personnelBulkPhoneStatusConflict => 'Farklı no var';

  @override
  String get personnelBulkPhoneStatusAmbiguous => 'Birden fazla aday';

  @override
  String get personnelBulkPhoneStatusUnmatched => 'Eşleşmedi';

  @override
  String get personnelBulkPhoneStatusInvalid => 'Geçersiz numara';

  @override
  String personnelBulkPhoneCurrentNumber(String phone) {
    return 'Mevcut: $phone';
  }

  @override
  String get personnelBulkPhoneSelectTarget => 'Personel seç';

  @override
  String personnelBulkPhoneApplyButton(int count) {
    return 'Kaydet ($count)';
  }

  @override
  String get personnelBulkPhoneBackToInput => 'Girişe Dön';

  @override
  String get personnelBulkPhoneNoValidEntries =>
      'Ayrıştırılabilir ad-telefon satırı bulunamadı.';

  @override
  String get personnelBulkPhoneNoMatchesInContacts =>
      'Rehberde mevcut personelle eşleşen numara bulunamadı.';

  @override
  String get personnelBulkPhoneContactsDenied =>
      'Rehber erişim izni verilmedi.';

  @override
  String personnelBulkPhoneFileError(String error) {
    return 'Dosya okunamadı: $error';
  }

  @override
  String personnelBulkPhoneAppliedSuccess(int updated, int skipped) {
    return '$updated personelin telefonu güncellendi ($skipped atlandı).';
  }

  @override
  String get temgundrapTimelineTitle => '24 Saatlik Operasyon Çizelgesi';

  @override
  String get temgundrapSummaryOperations => 'Operasyon';

  @override
  String get temgundrapSummaryForce => 'Kuvvet';

  @override
  String get temgundrapSummaryVehicles => 'Araç';

  @override
  String get temgundrapSummaryConflicts => 'Çakışma';

  @override
  String get temgundrapLivePreviewTitle => 'Canlı EK-A Özeti';

  @override
  String get temgundrapQuickTimeLabel => 'Hızlı saat';

  @override
  String get temgundrapApproverExpandHint => 'Düzenlemek için dokun';

  @override
  String temgundrapDocumentStatsLine(int ops, int force, int vehicles) {
    return '$ops op • $force personel • $vehicles araç';
  }

  @override
  String temgundrapConflictChipShort(int count) {
    return '$count çakışma';
  }

  @override
  String temgundrapForceSummaryChip(int total) {
    return '($total) PERSONEL';
  }

  @override
  String get temgundrapHeaderSummaryLabel => 'Birlik Başlığı ve Tarih';

  @override
  String get temgundrapOvernightShortTag => '+1g';

  @override
  String get backupSequencesInvalidError => 'Geçersiz yedek sıra numaraları.';

  @override
  String get backupSequenceHighWaterInvalidError =>
      'Geçersiz yedek sıra üst sınırı.';

  @override
  String get backupSequenceBelowRowIdError =>
      'Yedek sıra numarası mevcut kayıt kimliğinden küçük olamaz.';

  @override
  String get matrixMoveRequiresPermissionAndAssignmentError =>
      'Taşıma işlemi için kaldırma yetkisi ve mevcut bir görevlendirme gereklidir.';

  @override
  String get matrixExcelEncodeError => 'Matris Excel dosyası oluşturulamadı.';

  @override
  String get watchExcelEncodeError => 'Nöbet Excel dosyası oluşturulamadı.';

  @override
  String get watchExcelArchiveEncodeError =>
      'Nöbet Excel arşivi yeniden oluşturulamadı.';

  @override
  String get watchPngEncodeError => 'PNG görseli oluşturulamadı.';

  @override
  String rosterShortRankCountOfficer(int count) {
    return 'SB. $count';
  }

  @override
  String rosterShortRankCountNco(int count) {
    return 'ASB. $count';
  }

  @override
  String rosterShortRankCountSpecialistGendarmerie(int count) {
    return 'UZM.J. $count';
  }

  @override
  String rosterShortRankCountSpecialistSergeant(int count) {
    return 'J.UZM.ÇVŞ. $count';
  }

  @override
  String rosterShortRankCountEnlisted(int count) {
    return 'ER/SÖZ.ER $count';
  }
}
