import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('tr')];

  /// No description provided for @watchOfficer.
  ///
  /// In tr, this message translates to:
  /// **'NÖB. SB.'**
  String get watchOfficer;

  /// No description provided for @watchMebs.
  ///
  /// In tr, this message translates to:
  /// **'MEBS NÖB.'**
  String get watchMebs;

  /// No description provided for @watchGarage.
  ///
  /// In tr, this message translates to:
  /// **'GARAJ NÖB.'**
  String get watchGarage;

  /// No description provided for @watchTtza.
  ///
  /// In tr, this message translates to:
  /// **'TTZA NÖB.'**
  String get watchTtza;

  /// No description provided for @watchExportAction.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktar'**
  String get watchExportAction;

  /// No description provided for @watchExportExcel.
  ///
  /// In tr, this message translates to:
  /// **'Excel'**
  String get watchExportExcel;

  /// No description provided for @watchExportPdf.
  ///
  /// In tr, this message translates to:
  /// **'PDF'**
  String get watchExportPdf;

  /// No description provided for @watchExportPng.
  ///
  /// In tr, this message translates to:
  /// **'Uzun görsel (PNG)'**
  String get watchExportPng;

  /// No description provided for @watchExportCalendar.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Çizelge'**
  String get watchExportCalendar;

  /// No description provided for @watchExportDetails.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet Detayı'**
  String get watchExportDetails;

  /// No description provided for @watchExportTitle.
  ///
  /// In tr, this message translates to:
  /// **'{month} Nöbet Çizelgesi'**
  String watchExportTitle(String month);

  /// No description provided for @watchExportLegend.
  ///
  /// In tr, this message translates to:
  /// **'* Onaylı nöbet kaydı bulunan gün'**
  String get watchExportLegend;

  /// No description provided for @watchExportDuty.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet türü'**
  String get watchExportDuty;

  /// No description provided for @watchExportPerson.
  ///
  /// In tr, this message translates to:
  /// **'Personel'**
  String get watchExportPerson;

  /// No description provided for @watchExportTeam.
  ///
  /// In tr, this message translates to:
  /// **'Tim'**
  String get watchExportTeam;

  /// No description provided for @watchExportUnknownTeam.
  ///
  /// In tr, this message translates to:
  /// **'Timi bilinmiyor'**
  String get watchExportUnknownTeam;

  /// No description provided for @watchExportFailed.
  ///
  /// In tr, this message translates to:
  /// **'Çizelge dışa aktarılamadı. Tekrar deneyin.'**
  String get watchExportFailed;

  /// No description provided for @guardImportReviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eski nöbet kayıtları'**
  String get guardImportReviewTitle;

  /// No description provided for @guardImportReviewCounts.
  ///
  /// In tr, this message translates to:
  /// **'{move} atama Nöbet kartına taşınacak. İnceleme gereken {skip} kayıt bu aktarımda atlanacak.'**
  String guardImportReviewCounts(int move, int skip);

  /// No description provided for @guardImportReviewRow.
  ///
  /// In tr, this message translates to:
  /// **'{name} · {date} · {duty}'**
  String guardImportReviewRow(String name, String date, String duty);

  /// No description provided for @guardImportMove.
  ///
  /// In tr, this message translates to:
  /// **'Taşınacak'**
  String get guardImportMove;

  /// No description provided for @guardImportSkip.
  ///
  /// In tr, this message translates to:
  /// **'İnceleme gerekiyor'**
  String get guardImportSkip;

  /// No description provided for @guardImportChanged.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet kayıtları önizlemeden sonra değişti. Kaydetmeden önce listeyi yeniden kontrol edin.'**
  String get guardImportChanged;

  /// No description provided for @bulkImportHeybetEveningCard.
  ///
  /// In tr, this message translates to:
  /// **'Heybet Akşam'**
  String get bulkImportHeybetEveningCard;

  /// No description provided for @bulkImportCardCountLabel.
  ///
  /// In tr, this message translates to:
  /// **'{count} kart'**
  String bulkImportCardCountLabel(int count);

  /// No description provided for @bulkImportRecordDutySummary.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel • {duty}'**
  String bulkImportRecordDutySummary(int count, String duty);

  /// No description provided for @bulkImportDutyUnspecified.
  ///
  /// In tr, this message translates to:
  /// **'Görev belirtilmedi'**
  String get bulkImportDutyUnspecified;

  /// No description provided for @bulkImportImageRosterCard.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet'**
  String get bulkImportImageRosterCard;

  /// No description provided for @bulkImportImageCardExplanation.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet görevleri aynı tarihin Nöbet kartında toplanır; Heybet Akşam kendi kartına, diğer görevler ise kendi faaliyet kartlarına eklenir.'**
  String get bulkImportImageCardExplanation;

  /// No description provided for @rosterImageAction.
  ///
  /// In tr, this message translates to:
  /// **'Uzun görsel olarak kaydet'**
  String get rosterImageAction;

  /// No description provided for @rosterImageSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Excel görünümünde listenin tamamı, tek PNG'**
  String get rosterImageSubtitle;

  /// No description provided for @rosterImageSaving.
  ///
  /// In tr, this message translates to:
  /// **'Uzun görsel hazırlanıyor…'**
  String get rosterImageSaving;

  /// No description provided for @rosterImageSaved.
  ///
  /// In tr, this message translates to:
  /// **'Görsel kaydedildi.'**
  String get rosterImageSaved;

  /// No description provided for @rosterImageTooLarge.
  ///
  /// In tr, this message translates to:
  /// **'Liste okunaklı tek görsel için çok uzun. Daha az kart seçerek tekrar deneyin.'**
  String get rosterImageTooLarge;

  /// Uygulama adı
  ///
  /// In tr, this message translates to:
  /// **'Nizam'**
  String get appTitle;

  /// No description provided for @commonSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get commonCancel;

  /// No description provided for @commonDismiss.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get commonDismiss;

  /// No description provided for @commonReset.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get commonReset;

  /// No description provided for @commonClose.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get commonClose;

  /// No description provided for @commonBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get commonBack;

  /// No description provided for @commonDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get commonEdit;

  /// No description provided for @commonAdd.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get commonAdd;

  /// No description provided for @commonSelect.
  ///
  /// In tr, this message translates to:
  /// **'Seç'**
  String get commonSelect;

  /// No description provided for @commonSearch.
  ///
  /// In tr, this message translates to:
  /// **'Ara...'**
  String get commonSearch;

  /// No description provided for @commonFilter.
  ///
  /// In tr, this message translates to:
  /// **'Filtrele'**
  String get commonFilter;

  /// No description provided for @commonClear.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get commonClear;

  /// No description provided for @commonSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Başarılı'**
  String get commonSuccess;

  /// No description provided for @commonError.
  ///
  /// In tr, this message translates to:
  /// **'Hata'**
  String get commonError;

  /// No description provided for @commonWarning.
  ///
  /// In tr, this message translates to:
  /// **'Uyarı'**
  String get commonWarning;

  /// No description provided for @commonInfo.
  ///
  /// In tr, this message translates to:
  /// **'Bilgi'**
  String get commonInfo;

  /// No description provided for @commonConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get commonConfirm;

  /// No description provided for @commonYes.
  ///
  /// In tr, this message translates to:
  /// **'Evet'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In tr, this message translates to:
  /// **'Hayır'**
  String get commonNo;

  /// No description provided for @commonOk.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get commonOk;

  /// No description provided for @commonAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get commonAll;

  /// No description provided for @commonRequired.
  ///
  /// In tr, this message translates to:
  /// **'Zorunlu alan'**
  String get commonRequired;

  /// No description provided for @commonLoading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor...'**
  String get commonLoading;

  /// No description provided for @commonNoData.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt bulunamadı'**
  String get commonNoData;

  /// No description provided for @commonActivity.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet'**
  String get commonActivity;

  /// No description provided for @commonApprove.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get commonApprove;

  /// No description provided for @commonReject.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get commonReject;

  /// No description provided for @commonUnauthorized.
  ///
  /// In tr, this message translates to:
  /// **'Bu sayfaya erişim yetkiniz bulunmuyor.'**
  String get commonUnauthorized;

  /// No description provided for @activitySelectDutyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev veya İzin Seçin'**
  String get activitySelectDutyTitle;

  /// No description provided for @activityCommonDuty.
  ///
  /// In tr, this message translates to:
  /// **'Ortak Görev'**
  String get activityCommonDuty;

  /// No description provided for @activityPersonalDuty.
  ///
  /// In tr, this message translates to:
  /// **'Kişisel Görev'**
  String get activityPersonalDuty;

  /// No description provided for @activitySelectPersonalDuty.
  ///
  /// In tr, this message translates to:
  /// **'Özel Görev Seç'**
  String get activitySelectPersonalDuty;

  /// No description provided for @activityDutyChangeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev / Durum Değiştir'**
  String get activityDutyChangeTitle;

  /// No description provided for @activityDutyChangeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen personel için geçerli görev veya izin durumunu güncelleyin.'**
  String get activityDutyChangeSubtitle;

  /// No description provided for @activityUpdateSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Görev başarıyla güncellendi'**
  String get activityUpdateSuccess;

  /// No description provided for @activityScheduleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Çizelgesi'**
  String get activityScheduleTitle;

  /// No description provided for @activityAddPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Personel Ekle'**
  String get activityAddPersonnel;

  /// No description provided for @activityArchive.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Arşivi'**
  String get activityArchive;

  /// No description provided for @activityDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih'**
  String get activityDate;

  /// No description provided for @activityPersonnelCount.
  ///
  /// In tr, this message translates to:
  /// **'Personel Sayısı'**
  String get activityPersonnelCount;

  /// No description provided for @activityDuty.
  ///
  /// In tr, this message translates to:
  /// **'Görev'**
  String get activityDuty;

  /// No description provided for @activityShift.
  ///
  /// In tr, this message translates to:
  /// **'Vardiya'**
  String get activityShift;

  /// No description provided for @activityNotes.
  ///
  /// In tr, this message translates to:
  /// **'Notlar'**
  String get activityNotes;

  /// No description provided for @activitySelectDutyHint.
  ///
  /// In tr, this message translates to:
  /// **'Bir görev türü seçiniz'**
  String get activitySelectDutyHint;

  /// No description provided for @activitySearchDutyHint.
  ///
  /// In tr, this message translates to:
  /// **'Görev ara...'**
  String get activitySearchDutyHint;

  /// No description provided for @activityLeaveType.
  ///
  /// In tr, this message translates to:
  /// **'İzin Türü'**
  String get activityLeaveType;

  /// No description provided for @activityDutyChange.
  ///
  /// In tr, this message translates to:
  /// **'Görev Değişikliği'**
  String get activityDutyChange;

  /// No description provided for @activityDutyOrLeaveType.
  ///
  /// In tr, this message translates to:
  /// **'Görev / İzin Türü'**
  String get activityDutyOrLeaveType;

  /// No description provided for @activityDutyNoteOptional.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama / Not (İsteğe Bağlı)'**
  String get activityDutyNoteOptional;

  /// No description provided for @activityDutyNoteHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: Gece nöbeti, özel devriye vb.'**
  String get activityDutyNoteHint;

  /// No description provided for @activityAssignCommonDuty.
  ///
  /// In tr, this message translates to:
  /// **'Ortak Görev'**
  String get activityAssignCommonDuty;

  /// No description provided for @activityAssignDutyToSelected.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen personele görev ata'**
  String get activityAssignDutyToSelected;

  /// No description provided for @activitySelectCommonDuty.
  ///
  /// In tr, this message translates to:
  /// **'Ortak görev seç'**
  String get activitySelectCommonDuty;

  /// No description provided for @activityUseCommonDuty.
  ///
  /// In tr, this message translates to:
  /// **'Ortak görevi kullan'**
  String get activityUseCommonDuty;

  /// No description provided for @activitySquadDutyAssignTitle.
  ///
  /// In tr, this message translates to:
  /// **'{squadName} timine görev ata'**
  String activitySquadDutyAssignTitle(String squadName);

  /// No description provided for @activityPersonnelDutyTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name} için görev'**
  String activityPersonnelDutyTitle(String name);

  /// No description provided for @activityPersonnelNoteTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name} için not'**
  String activityPersonnelNoteTitle(String name);

  /// No description provided for @activitySelectDifferentDuty.
  ///
  /// In tr, this message translates to:
  /// **'Farklı görev seç'**
  String get activitySelectDifferentDuty;

  /// No description provided for @activityDutyNotSelected.
  ///
  /// In tr, this message translates to:
  /// **'Görev seçilmedi'**
  String get activityDutyNotSelected;

  /// No description provided for @activityAddOrEditNote.
  ///
  /// In tr, this message translates to:
  /// **'Not ekle veya düzenle'**
  String get activityAddOrEditNote;

  /// No description provided for @activityNoNote.
  ///
  /// In tr, this message translates to:
  /// **'Not yok'**
  String get activityNoNote;

  /// No description provided for @activityOptionalNoteHint.
  ///
  /// In tr, this message translates to:
  /// **'İsteğe bağlı not'**
  String get activityOptionalNoteHint;

  /// No description provided for @activityPreviewHint.
  ///
  /// In tr, this message translates to:
  /// **'Bilgileri kontrol ettikten sonra görevlendirme önizlemesine geçebilirsiniz.'**
  String get activityPreviewHint;

  /// No description provided for @activitySelectedPersonnelCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel seçildi'**
  String activitySelectedPersonnelCount(int count);

  /// No description provided for @activityChange.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get activityChange;

  /// No description provided for @activityCommonDutyHelper.
  ///
  /// In tr, this message translates to:
  /// **'Tüm seçilen personele uygular'**
  String get activityCommonDutyHelper;

  /// No description provided for @activityPersonalDutyLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kişiye özel görev'**
  String get activityPersonalDutyLabel;

  /// No description provided for @activityOutsideSquad.
  ///
  /// In tr, this message translates to:
  /// **'Tim Dışı'**
  String get activityOutsideSquad;

  /// No description provided for @activityAdminAddNotice.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen personel bu faaliyete eklenecek.'**
  String get activityAdminAddNotice;

  /// No description provided for @activityUserAddNotice.
  ///
  /// In tr, this message translates to:
  /// **'Personel eklendikten sonra admin onayına gönderilecek.'**
  String get activityUserAddNotice;

  /// No description provided for @activityCloseNote.
  ///
  /// In tr, this message translates to:
  /// **'Notu kapat'**
  String get activityCloseNote;

  /// No description provided for @activityAddNote.
  ///
  /// In tr, this message translates to:
  /// **'Not ekle'**
  String get activityAddNote;

  /// No description provided for @activityEditNote.
  ///
  /// In tr, this message translates to:
  /// **'Notu düzenle'**
  String get activityEditNote;

  /// No description provided for @activityGeneralDutyNoteHint.
  ///
  /// In tr, this message translates to:
  /// **'Görevle ilgili not'**
  String get activityGeneralDutyNoteHint;

  /// No description provided for @personnelManagementTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel Yönetimi'**
  String get personnelManagementTitle;

  /// No description provided for @personnelListTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel Listesi'**
  String get personnelListTitle;

  /// No description provided for @personnelAddTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Personel Ekle'**
  String get personnelAddTitle;

  /// No description provided for @personnelEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personeli Düzenle'**
  String get personnelEditTitle;

  /// No description provided for @personnelName.
  ///
  /// In tr, this message translates to:
  /// **'Ad'**
  String get personnelName;

  /// No description provided for @personnelSurname.
  ///
  /// In tr, this message translates to:
  /// **'Soyad'**
  String get personnelSurname;

  /// No description provided for @personnelFullName.
  ///
  /// In tr, this message translates to:
  /// **'Ad Soyad'**
  String get personnelFullName;

  /// No description provided for @personnelRank.
  ///
  /// In tr, this message translates to:
  /// **'Rütbe'**
  String get personnelRank;

  /// No description provided for @personnelBranch.
  ///
  /// In tr, this message translates to:
  /// **'Sınıf / Kuvvet'**
  String get personnelBranch;

  /// No description provided for @personnelPhone.
  ///
  /// In tr, this message translates to:
  /// **'Telefon'**
  String get personnelPhone;

  /// No description provided for @personnelRole.
  ///
  /// In tr, this message translates to:
  /// **'Rol'**
  String get personnelRole;

  /// No description provided for @personnelStatus.
  ///
  /// In tr, this message translates to:
  /// **'Durum'**
  String get personnelStatus;

  /// No description provided for @personnelActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get personnelActive;

  /// No description provided for @personnelInactive.
  ///
  /// In tr, this message translates to:
  /// **'Pasif'**
  String get personnelInactive;

  /// No description provided for @personnelWarningEnterName.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen ad soyad giriniz.'**
  String get personnelWarningEnterName;

  /// No description provided for @personnelWarningSelectRank.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen rütbe seçiniz.'**
  String get personnelWarningSelectRank;

  /// No description provided for @personnelErrorSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Personel kaydedilemedi: {error}'**
  String personnelErrorSaveFailed(String error);

  /// No description provided for @personnelEditNamed.
  ///
  /// In tr, this message translates to:
  /// **'{name} - Düzenle'**
  String personnelEditNamed(String name);

  /// No description provided for @personnelSelectRankHint.
  ///
  /// In tr, this message translates to:
  /// **'Rütbe Seçiniz'**
  String get personnelSelectRankHint;

  /// No description provided for @personnelCustomRankLabel.
  ///
  /// In tr, this message translates to:
  /// **'Özel Rütbe Metni'**
  String get personnelCustomRankLabel;

  /// No description provided for @personnelCustomRankHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: J.Uz.Çvş. (Kıd.Kd.Çvş)'**
  String get personnelCustomRankHint;

  /// No description provided for @personnelSquadLabel.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı Olduğu Tim'**
  String get personnelSquadLabel;

  /// No description provided for @personnelIndependentSquad.
  ///
  /// In tr, this message translates to:
  /// **'Bağımsız / Tim Dışı'**
  String get personnelIndependentSquad;

  /// No description provided for @personnelUnitLabel.
  ///
  /// In tr, this message translates to:
  /// **'Birlik / Bölük'**
  String get personnelUnitLabel;

  /// No description provided for @personnelSelectUnitTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Birlik seç'**
  String get personnelSelectUnitTooltip;

  /// No description provided for @personnelSelectUnitTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlik seç'**
  String get personnelSelectUnitTitle;

  /// No description provided for @personnelFrequentlyUsedUnits.
  ///
  /// In tr, this message translates to:
  /// **'Sık kullanılan birlikler'**
  String get personnelFrequentlyUsedUnits;

  /// No description provided for @personnelSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Personel ad, rütbe veya birlik ara...'**
  String get personnelSearchHint;

  /// No description provided for @personnelSquadFilter.
  ///
  /// In tr, this message translates to:
  /// **'Tim Filtresi'**
  String get personnelSquadFilter;

  /// No description provided for @personnelNewSquad.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Tim'**
  String get personnelNewSquad;

  /// No description provided for @personnelAllPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Personel'**
  String get personnelAllPersonnel;

  /// No description provided for @personnelUnassignedOrOffRoster.
  ///
  /// In tr, this message translates to:
  /// **'Boşta / Kadro Dışı'**
  String get personnelUnassignedOrOffRoster;

  /// No description provided for @personnelAuthorizedSquad.
  ///
  /// In tr, this message translates to:
  /// **'Yetkili Olduğunuz Tim: {squadName}'**
  String personnelAuthorizedSquad(String squadName);

  /// No description provided for @personnelAllUnit.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Birlik'**
  String get personnelAllUnit;

  /// No description provided for @personnelNoSubscription.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik Yok'**
  String get personnelNoSubscription;

  /// No description provided for @personnelNoCriteriaMatches.
  ///
  /// In tr, this message translates to:
  /// **'Kriterlere uygun personel bulunamadı.'**
  String get personnelNoCriteriaMatches;

  /// No description provided for @commonSaving.
  ///
  /// In tr, this message translates to:
  /// **'Kaydediliyor…'**
  String get commonSaving;

  /// No description provided for @commonRetry.
  ///
  /// In tr, this message translates to:
  /// **'TEKRAR DENE'**
  String get commonRetry;

  /// No description provided for @authLoginTitle.
  ///
  /// In tr, this message translates to:
  /// **'Giriş Yap'**
  String get authLoginTitle;

  /// No description provided for @authUsername.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı Adı'**
  String get authUsername;

  /// No description provided for @authPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get authPassword;

  /// No description provided for @authLoginButton.
  ///
  /// In tr, this message translates to:
  /// **'GİRİŞ YAP'**
  String get authLoginButton;

  /// No description provided for @authLogoutButton.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış Yap'**
  String get authLogoutButton;

  /// No description provided for @authSessionExpired.
  ///
  /// In tr, this message translates to:
  /// **'Oturum süresi doldu'**
  String get authSessionExpired;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz kullanıcı adı veya parola!'**
  String get authInvalidCredentials;

  /// No description provided for @authMissionManagement.
  ///
  /// In tr, this message translates to:
  /// **'Görev Yönetimi'**
  String get authMissionManagement;

  /// No description provided for @authFirstLoginTitle.
  ///
  /// In tr, this message translates to:
  /// **'İlk Giriş: Parola Belirleyin'**
  String get authFirstLoginTitle;

  /// No description provided for @authFirstLoginSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Sayın {username}, hesabınız için yeni bir parola belirleyiniz.'**
  String authFirstLoginSubtitle(String username);

  /// No description provided for @authNewPassword.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Parola'**
  String get authNewPassword;

  /// No description provided for @authNewPasswordRepeat.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Parola (Tekrar)'**
  String get authNewPasswordRepeat;

  /// No description provided for @authPasswordsDoNotMatch.
  ///
  /// In tr, this message translates to:
  /// **'Parolalar eşleşmiyor!'**
  String get authPasswordsDoNotMatch;

  /// No description provided for @authSavePasswordAndLogin.
  ///
  /// In tr, this message translates to:
  /// **'PAROLAYI KAYDET VE GİRİŞ YAP'**
  String get authSavePasswordAndLogin;

  /// No description provided for @dashboardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ana Sayfa'**
  String get dashboardTitle;

  /// No description provided for @dashboardQuickActions.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı İşlemler'**
  String get dashboardQuickActions;

  /// No description provided for @dashboardStatistics.
  ///
  /// In tr, this message translates to:
  /// **'İstatistikler'**
  String get dashboardStatistics;

  /// No description provided for @dashboardRecentActivities.
  ///
  /// In tr, this message translates to:
  /// **'Son Faaliyetler'**
  String get dashboardRecentActivities;

  /// No description provided for @dashboardActivitySchedule.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Çizelgesi'**
  String get dashboardActivitySchedule;

  /// No description provided for @dashboardDailyDutyEntry.
  ///
  /// In tr, this message translates to:
  /// **'Günlük görev gir'**
  String get dashboardDailyDutyEntry;

  /// No description provided for @dashboardMonthlyMatrix.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Matris'**
  String get dashboardMonthlyMatrix;

  /// No description provided for @dashboardExcelDistribution.
  ///
  /// In tr, this message translates to:
  /// **'Excel / Dağıtım'**
  String get dashboardExcelDistribution;

  /// No description provided for @dashboardTemgundrapSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Çizelge oluştur ve yönet'**
  String get dashboardTemgundrapSubtitle;

  /// No description provided for @dashboardPersonnelAndSquad.
  ///
  /// In tr, this message translates to:
  /// **'Personel & Tim'**
  String get dashboardPersonnelAndSquad;

  /// No description provided for @dashboardRegisterAndAuth.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ve Yetki'**
  String get dashboardRegisterAndAuth;

  /// No description provided for @dashboardRosterStatus.
  ///
  /// In tr, this message translates to:
  /// **'Kadro Durumu'**
  String get dashboardRosterStatus;

  /// No description provided for @dashboardBulkImportText.
  ///
  /// In tr, this message translates to:
  /// **'Metinden Toplu Aktar'**
  String get dashboardBulkImportText;

  /// No description provided for @dashboardWhatsAppListUpload.
  ///
  /// In tr, this message translates to:
  /// **'WhatsApp / Liste Yükle'**
  String get dashboardWhatsAppListUpload;

  /// No description provided for @dashboardBulkImportImage.
  ///
  /// In tr, this message translates to:
  /// **'Görselden Toplu Aktar'**
  String get dashboardBulkImportImage;

  /// No description provided for @dashboardOcrNameMatch.
  ///
  /// In tr, this message translates to:
  /// **'OCR ile isim eşleştir'**
  String get dashboardOcrNameMatch;

  /// No description provided for @dashboardOcrPlatformWarning.
  ///
  /// In tr, this message translates to:
  /// **'Görselden aktarım Android ve iOS cihazlarda kullanılabilir.'**
  String get dashboardOcrPlatformWarning;

  /// No description provided for @dashboardThemeMilitaryLight.
  ///
  /// In tr, this message translates to:
  /// **'Askeri Haki (Açık)'**
  String get dashboardThemeMilitaryLight;

  /// No description provided for @dashboardThemeMilitaryDark.
  ///
  /// In tr, this message translates to:
  /// **'Taktik Gece (Koyu)'**
  String get dashboardThemeMilitaryDark;

  /// No description provided for @dashboardThemeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem Teması'**
  String get dashboardThemeSystem;

  /// No description provided for @dashboardSettingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama Ayarları'**
  String get dashboardSettingsTitle;

  /// No description provided for @dashboardThemeMode.
  ///
  /// In tr, this message translates to:
  /// **'Tema Modu'**
  String get dashboardThemeMode;

  /// No description provided for @dashboardPendingAssignments.
  ///
  /// In tr, this message translates to:
  /// **'Onay Bekleyen Görevler'**
  String get dashboardPendingAssignments;

  /// No description provided for @dashboardPendingAssignmentsDesc.
  ///
  /// In tr, this message translates to:
  /// **'{count} personelin görev değişikliği onay bekliyor'**
  String dashboardPendingAssignmentsDesc(int count);

  /// No description provided for @dashboardOperations.
  ///
  /// In tr, this message translates to:
  /// **'İşlemler'**
  String get dashboardOperations;

  /// No description provided for @dashboardPendingConflictsNotice.
  ///
  /// In tr, this message translates to:
  /// **'{count} Görevlendirmede Çakışma / Rapor Var!'**
  String dashboardPendingConflictsNotice(int count);

  /// No description provided for @dashboardPendingTapToReview.
  ///
  /// In tr, this message translates to:
  /// **'Onaylamak veya reddetmek için dokunun.'**
  String get dashboardPendingTapToReview;

  /// No description provided for @dashboardSearchAndReview.
  ///
  /// In tr, this message translates to:
  /// **'Arama ve İnceleme'**
  String get dashboardSearchAndReview;

  /// No description provided for @settingsChangePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi Değiştir'**
  String get settingsChangePassword;

  /// No description provided for @settingsNewPassword.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Şifreniz'**
  String get settingsNewPassword;

  /// No description provided for @settingsPasswordUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Şifreniz başarıyla güncellendi!'**
  String get settingsPasswordUpdated;

  /// No description provided for @settingsUserAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap: {username}'**
  String settingsUserAccount(String username);

  /// No description provided for @settingsRoleAdmin.
  ///
  /// In tr, this message translates to:
  /// **'Rol: Birlik Yöneticisi (Admin)'**
  String get settingsRoleAdmin;

  /// No description provided for @settingsRoleCommander.
  ///
  /// In tr, this message translates to:
  /// **'Rol: Tim Komutanı'**
  String get settingsRoleCommander;

  /// No description provided for @settingsAppTheme.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama Teması'**
  String get settingsAppTheme;

  /// No description provided for @settingsThemeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get settingsThemeSystem;

  /// No description provided for @settingsFullBackup.
  ///
  /// In tr, this message translates to:
  /// **'Tam Yedekleme'**
  String get settingsFullBackup;

  /// No description provided for @settingsFullBackupSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Tüm uygulama verilerini cihazda sakla veya geri yükle'**
  String get settingsFullBackupSubtitle;

  /// No description provided for @settingsUpdate.
  ///
  /// In tr, this message translates to:
  /// **'GÜNCELLE'**
  String get settingsUpdate;

  /// No description provided for @matrixTitle.
  ///
  /// In tr, this message translates to:
  /// **'Matris ve Çizelge'**
  String get matrixTitle;

  /// No description provided for @reportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Raporlar'**
  String get reportTitle;

  /// No description provided for @rosterOutputTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı Hazırla'**
  String get rosterOutputTitle;

  /// No description provided for @rosterSelectCardsHint.
  ///
  /// In tr, this message translates to:
  /// **'Yazdırılacak kartları seçin. Önceki gün kartları listenin sonunda yer alır. Aynı kişi bir kez yazılır.'**
  String get rosterSelectCardsHint;

  /// No description provided for @rosterReload.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden yükle'**
  String get rosterReload;

  /// No description provided for @rosterIncludedItemsCount.
  ///
  /// In tr, this message translates to:
  /// **'Çıktıya Eklenecekler ({count})'**
  String rosterIncludedItemsCount(int count);

  /// No description provided for @rosterReorderHint.
  ///
  /// In tr, this message translates to:
  /// **'Sırayı tutamaçtan sürükleyerek değiştirebilirsiniz.'**
  String get rosterReorderHint;

  /// No description provided for @rosterSameDayOutputOrder.
  ///
  /// In tr, this message translates to:
  /// **'Aynı Gün — Çıktı Sırası'**
  String get rosterSameDayOutputOrder;

  /// No description provided for @rosterPreviousDayOutputOrder.
  ///
  /// In tr, this message translates to:
  /// **'Önceki Gün — Çıktı Sırası'**
  String get rosterPreviousDayOutputOrder;

  /// No description provided for @rosterSameDayCards.
  ///
  /// In tr, this message translates to:
  /// **'Aynı Günün Kartları'**
  String get rosterSameDayCards;

  /// No description provided for @rosterPreviousDayCards.
  ///
  /// In tr, this message translates to:
  /// **'Önceki Günün Kartları'**
  String get rosterPreviousDayCards;

  /// No description provided for @rosterNoCardsForDay.
  ///
  /// In tr, this message translates to:
  /// **'Bu güne ait kart bulunamadı.'**
  String get rosterNoCardsForDay;

  /// No description provided for @rosterAllCardsAdded.
  ///
  /// In tr, this message translates to:
  /// **'Bu güne ait tüm kartlar çıktıya eklendi.'**
  String get rosterAllCardsAdded;

  /// No description provided for @rosterPreparing.
  ///
  /// In tr, this message translates to:
  /// **'Hazırlanıyor…'**
  String get rosterPreparing;

  /// No description provided for @rosterPreviewWithCount.
  ///
  /// In tr, this message translates to:
  /// **'Önizle ({count})'**
  String rosterPreviewWithCount(int count);

  /// No description provided for @rosterNoApprovedPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen kartlarda dışa aktarılacak onaylı personel bulunamadı.'**
  String get rosterNoApprovedPersonnel;

  /// No description provided for @activityArchiveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Arşivi'**
  String get activityArchiveTitle;

  /// No description provided for @activityArchiveTeamTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim Faaliyet Arşivi'**
  String get activityArchiveTeamTitle;

  /// No description provided for @activityArchiveSelectedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} faaliyet seçildi'**
  String activityArchiveSelectedCount(int count);

  /// No description provided for @activityArchiveCloseSelection.
  ///
  /// In tr, this message translates to:
  /// **'Seçimi Kapat'**
  String get activityArchiveCloseSelection;

  /// No description provided for @activityArchiveExportSelectedTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Seçilenleri Dışa Aktar'**
  String get activityArchiveExportSelectedTooltip;

  /// No description provided for @activityArchiveSelectButton.
  ///
  /// In tr, this message translates to:
  /// **'Seç'**
  String get activityArchiveSelectButton;

  /// No description provided for @activityArchiveMenuTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Arşiv işlemleri'**
  String get activityArchiveMenuTooltip;

  /// No description provided for @activityArchiveMenuHeader.
  ///
  /// In tr, this message translates to:
  /// **'Arşiv İşlemleri'**
  String get activityArchiveMenuHeader;

  /// No description provided for @activityArchiveMenuSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm ve arşiv araçları'**
  String get activityArchiveMenuSubtitle;

  /// No description provided for @activityArchivePrepareOutputTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı Hazırla'**
  String get activityArchivePrepareOutputTitle;

  /// No description provided for @activityArchivePrepareOutputSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kartları seç, sırala ve imzalı çıktı al'**
  String get activityArchivePrepareOutputSubtitle;

  /// No description provided for @activityArchiveExportPrintTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dışa Aktar / Yazdır'**
  String get activityArchiveExportPrintTitle;

  /// No description provided for @activityArchiveExportPrintSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Görüntülenen günü paylaş veya yazdır'**
  String get activityArchiveExportPrintSubtitle;

  /// No description provided for @activityArchiveSelectOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet seç'**
  String get activityArchiveSelectOptionTitle;

  /// No description provided for @activityArchiveSelectOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Birden fazla kayıt üzerinde çalış'**
  String get activityArchiveSelectOptionSubtitle;

  /// No description provided for @activityArchiveFinishReorder.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamayı bitir'**
  String get activityArchiveFinishReorder;

  /// No description provided for @activityArchiveMoveCards.
  ///
  /// In tr, this message translates to:
  /// **'Kartları taşı'**
  String get activityArchiveMoveCards;

  /// No description provided for @activityArchiveExitReorderSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Sürükleme modundan çık'**
  String get activityArchiveExitReorderSubtitle;

  /// No description provided for @activityArchiveMoveCardsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kartları sürükleyerek yeniden sırala'**
  String get activityArchiveMoveCardsSubtitle;

  /// No description provided for @activityArchiveResetOrder.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamayı sıfırla'**
  String get activityArchiveResetOrder;

  /// No description provided for @activityArchiveResetOrderSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan sıralamaya dön'**
  String get activityArchiveResetOrderSubtitle;

  /// No description provided for @activityArchiveReturnToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugüne dön'**
  String get activityArchiveReturnToday;

  /// No description provided for @activityArchiveReturnTodaySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Güncel faaliyetleri göster'**
  String get activityArchiveReturnTodaySubtitle;

  /// No description provided for @activityArchiveAuditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çakışmaları denetle'**
  String get activityArchiveAuditTitle;

  /// No description provided for @activityArchiveAuditSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel görevlendirmelerini kontrol et'**
  String get activityArchiveAuditSubtitle;

  /// No description provided for @activityArchiveFilterByDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarihe göre süz'**
  String get activityArchiveFilterByDate;

  /// No description provided for @activityArchiveFilterByDateSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Belirli bir günün arşivini aç'**
  String get activityArchiveFilterByDateSubtitle;

  /// No description provided for @activityArchiveNoRecordsFound.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihine ait faaliyet kaydı bulunamadı.'**
  String activityArchiveNoRecordsFound(String date);

  /// No description provided for @activityArchiveReorderHint.
  ///
  /// In tr, this message translates to:
  /// **'Kartları tutamaçtan sürükleyerek taşıyın. Sıralama bu güne kaydedilir.'**
  String get activityArchiveReorderHint;

  /// No description provided for @activityArchiveConflictAuditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş Kayıt Çakışma Denetimi'**
  String get activityArchiveConflictAuditTitle;

  /// No description provided for @activityArchiveConflictAuditNone.
  ///
  /// In tr, this message translates to:
  /// **'Çakışan geçmiş kayıt bulunamadı.'**
  String get activityArchiveConflictAuditNone;

  /// No description provided for @activityArchiveConflictAuditReadOnly.
  ///
  /// In tr, this message translates to:
  /// **'Bu liste salt okunurdur; hiçbir kayıt silinmedi.'**
  String get activityArchiveConflictAuditReadOnly;

  /// No description provided for @activityArchiveSaveOrderFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama kaydedilemedi.'**
  String get activityArchiveSaveOrderFailed;

  /// No description provided for @activityArchiveResetOrderFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama sıfırlanamadı.'**
  String get activityArchiveResetOrderFailed;

  /// No description provided for @activityArchiveOrderResetSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Kart sıralaması varsayılana döndürüldü.'**
  String get activityArchiveOrderResetSuccess;

  /// No description provided for @activityArchiveNoActivitiesToExport.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarılacak faaliyet bulunamadı.'**
  String get activityArchiveNoActivitiesToExport;

  /// No description provided for @activityArchiveAllActivitiesDefaultName.
  ///
  /// In tr, this message translates to:
  /// **'GÜNLÜK TÜM FAALİYETLER'**
  String get activityArchiveAllActivitiesDefaultName;

  /// No description provided for @activityArchiveExportFailed.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarılamadı: {error}'**
  String activityArchiveExportFailed(String error);

  /// No description provided for @matrixSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Personel veya rütbe ara'**
  String get matrixSearchHint;

  /// No description provided for @matrixClearSearchTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Aramayı temizle'**
  String get matrixClearSearchTooltip;

  /// No description provided for @matrixPreviousMonth.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ay'**
  String get matrixPreviousMonth;

  /// No description provided for @matrixNextMonth.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ay'**
  String get matrixNextMonth;

  /// No description provided for @matrixCloseSearchTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Aramayı kapat'**
  String get matrixCloseSearchTooltip;

  /// No description provided for @matrixSearchPersonnelTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Personel ara'**
  String get matrixSearchPersonnelTooltip;

  /// No description provided for @matrixExportExcel.
  ///
  /// In tr, this message translates to:
  /// **'Excel\'e Aktar'**
  String get matrixExportExcel;

  /// No description provided for @matrixTeamDutyCalendar.
  ///
  /// In tr, this message translates to:
  /// **'Tim Görev Takvimi'**
  String get matrixTeamDutyCalendar;

  /// No description provided for @matrixMonthlyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Matris'**
  String get matrixMonthlyTitle;

  /// No description provided for @matrixMonthlySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel görev ve durum çizelgesi'**
  String get matrixMonthlySubtitle;

  /// No description provided for @matrixNoMatchingPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Aramanızla eşleşen personel bulunamadı'**
  String get matrixNoMatchingPersonnel;

  /// No description provided for @matrixNoPersonnelToShow.
  ///
  /// In tr, this message translates to:
  /// **'Gösterilecek kayıtlı personel bulunmuyor.'**
  String get matrixNoPersonnelToShow;

  /// No description provided for @matrixExportFailed.
  ///
  /// In tr, this message translates to:
  /// **'Çizelge dışa aktarılamadı: {error}'**
  String matrixExportFailed(String error);

  /// No description provided for @matrixUnassignedTeam.
  ///
  /// In tr, this message translates to:
  /// **'Timsiz Personel'**
  String get matrixUnassignedTeam;

  /// No description provided for @matrixUnknownTeam.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmeyen Tim'**
  String get matrixUnknownTeam;

  /// No description provided for @matrixPersonnelCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} Personel'**
  String matrixPersonnelCount(int count);

  /// No description provided for @matrixOrderNumberShort.
  ///
  /// In tr, this message translates to:
  /// **'S.N.'**
  String get matrixOrderNumberShort;

  /// No description provided for @matrixTotalShort.
  ///
  /// In tr, this message translates to:
  /// **'Top.'**
  String get matrixTotalShort;

  /// No description provided for @matrixDaysCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün'**
  String matrixDaysCount(int count);

  /// No description provided for @matrixMonthlyScheduleDays.
  ///
  /// In tr, this message translates to:
  /// **'Aylık çizelge · {count} gün'**
  String matrixMonthlyScheduleDays(int count);

  /// No description provided for @temgundrapTitle.
  ///
  /// In tr, this message translates to:
  /// **'TEMGÜNDRAP Çizelgeleri'**
  String get temgundrapTitle;

  /// No description provided for @temgundrapDailyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük TEMGÜNDRAP'**
  String get temgundrapDailyTitle;

  /// No description provided for @temgundrapArchiveTitle.
  ///
  /// In tr, this message translates to:
  /// **'TEMGÜNDRAP Arşivi'**
  String get temgundrapArchiveTitle;

  /// No description provided for @temgundrapFailedToLoad.
  ///
  /// In tr, this message translates to:
  /// **'Çizelgeler yüklenemedi: {error}'**
  String temgundrapFailedToLoad(String error);

  /// No description provided for @temgundrapArchivedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Çizelge arşive taşındı.'**
  String get temgundrapArchivedSuccess;

  /// No description provided for @temgundrapUnarchivedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Çizelge yeniden taslağa alındı.'**
  String get temgundrapUnarchivedSuccess;

  /// No description provided for @temgundrapUpdateFailed.
  ///
  /// In tr, this message translates to:
  /// **'Çizelge güncellenemedi: {error}'**
  String temgundrapUpdateFailed(String error);

  /// No description provided for @temgundrapDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çizelgeyi sil'**
  String get temgundrapDeleteTitle;

  /// No description provided for @temgundrapDeleteContent.
  ///
  /// In tr, this message translates to:
  /// **'Bu TEMGÜNDRAP çizelgesi kalıcı olarak silinecek.'**
  String get temgundrapDeleteContent;

  /// No description provided for @temgundrapDeleteFailed.
  ///
  /// In tr, this message translates to:
  /// **'Çizelge silinemedi: {error}'**
  String temgundrapDeleteFailed(String error);

  /// No description provided for @temgundrapPickDateTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç'**
  String get temgundrapPickDateTooltip;

  /// No description provided for @temgundrapNewDocument.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Çizelge'**
  String get temgundrapNewDocument;

  /// No description provided for @temgundrapEditDocument.
  ///
  /// In tr, this message translates to:
  /// **'Çizelgeyi Düzenle'**
  String get temgundrapEditDocument;

  /// No description provided for @temgundrapFailedToLoadDocs.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlar yüklenemedi'**
  String get temgundrapFailedToLoadDocs;

  /// No description provided for @temgundrapActionsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çizelge İşlemleri'**
  String get temgundrapActionsTitle;

  /// No description provided for @temgundrapEditSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Çizelge bilgilerini güncelle'**
  String get temgundrapEditSubtitle;

  /// No description provided for @temgundrapArchiveOption.
  ///
  /// In tr, this message translates to:
  /// **'Arşivle'**
  String get temgundrapArchiveOption;

  /// No description provided for @temgundrapArchiveSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Çizelgeyi tamamla ve arşive taşı'**
  String get temgundrapArchiveSubtitle;

  /// No description provided for @temgundrapRestoreOption.
  ///
  /// In tr, this message translates to:
  /// **'Taslağa al'**
  String get temgundrapRestoreOption;

  /// No description provided for @temgundrapRestoreSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Çizelgeyi yeniden düzenlemeye aç'**
  String get temgundrapRestoreSubtitle;

  /// No description provided for @temgundrapDeleteSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu çizelgeyi kalıcı olarak kaldır'**
  String get temgundrapDeleteSubtitle;

  /// No description provided for @temgundrapDailyWithCount.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Çizelge ({count})'**
  String temgundrapDailyWithCount(int count);

  /// No description provided for @temgundrapArchiveWithCount.
  ///
  /// In tr, this message translates to:
  /// **'Arşiv ({count})'**
  String temgundrapArchiveWithCount(int count);

  /// No description provided for @temgundrapPreviousDay.
  ///
  /// In tr, this message translates to:
  /// **'Önceki gün'**
  String get temgundrapPreviousDay;

  /// No description provided for @temgundrapNextDay.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki gün'**
  String get temgundrapNextDay;

  /// No description provided for @temgundrapBackToToday.
  ///
  /// In tr, this message translates to:
  /// **'BUGÜNE DÖN'**
  String get temgundrapBackToToday;

  /// No description provided for @temgundrapOperationsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} operasyon'**
  String temgundrapOperationsCount(int count);

  /// No description provided for @temgundrapBadgeDraft.
  ///
  /// In tr, this message translates to:
  /// **'TASLAK'**
  String get temgundrapBadgeDraft;

  /// No description provided for @temgundrapBadgeArchived.
  ///
  /// In tr, this message translates to:
  /// **'ARŞİVDE'**
  String get temgundrapBadgeArchived;

  /// No description provided for @temgundrapNoDailyDraftTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu güne ait taslak çizelge yok'**
  String get temgundrapNoDailyDraftTitle;

  /// No description provided for @temgundrapNoArchivedDocTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu tarihte arşivlenmiş çizelge yok'**
  String get temgundrapNoArchivedDocTitle;

  /// No description provided for @temgundrapNoDailyDraftMessage.
  ///
  /// In tr, this message translates to:
  /// **'{date} için yeni bir TEMGÜNDRAP çizelgesi oluşturun.'**
  String temgundrapNoDailyDraftMessage(String date);

  /// No description provided for @temgundrapNoArchivedDocMessage.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir tarih seçebilir veya tamamlanan bir taslağı arşivleyebilirsiniz.'**
  String get temgundrapNoArchivedDocMessage;

  /// No description provided for @temgundrapNewDocButton.
  ///
  /// In tr, this message translates to:
  /// **'YENİ ÇİZELGE'**
  String get temgundrapNewDocButton;

  /// No description provided for @temgundrapPickDateButton.
  ///
  /// In tr, this message translates to:
  /// **'TARİH SEÇ'**
  String get temgundrapPickDateButton;

  /// No description provided for @temgundrapApproverDefaultsLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Onay bilgileri yüklenemedi: {error}'**
  String temgundrapApproverDefaultsLoadFailed(String error);

  /// No description provided for @temgundrapAtLeastOneOperationRequired.
  ///
  /// In tr, this message translates to:
  /// **'En az bir operasyon ekleyin.'**
  String get temgundrapAtLeastOneOperationRequired;

  /// No description provided for @temgundrapSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Çizelge kaydedilemedi: {error}'**
  String temgundrapSaveFailed(String error);

  /// No description provided for @temgundrapUnitTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlik başlığı'**
  String get temgundrapUnitTitle;

  /// No description provided for @temgundrapDocumentDate.
  ///
  /// In tr, this message translates to:
  /// **'Çizelge tarihi'**
  String get temgundrapDocumentDate;

  /// No description provided for @temgundrapOperations.
  ///
  /// In tr, this message translates to:
  /// **'Operasyonlar'**
  String get temgundrapOperations;

  /// No description provided for @temgundrapAddOperation.
  ///
  /// In tr, this message translates to:
  /// **'Operasyon Ekle'**
  String get temgundrapAddOperation;

  /// No description provided for @temgundrapNoOperationsAddedYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz operasyon eklenmedi.'**
  String get temgundrapNoOperationsAddedYet;

  /// No description provided for @temgundrapEditOperationTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Operasyonu düzenle'**
  String get temgundrapEditOperationTooltip;

  /// No description provided for @temgundrapDeleteOperationTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Operasyonu sil'**
  String get temgundrapDeleteOperationTooltip;

  /// No description provided for @temgundrapApprovalInfo.
  ///
  /// In tr, this message translates to:
  /// **'Onay Bilgileri'**
  String get temgundrapApprovalInfo;

  /// No description provided for @temgundrapApproverName.
  ///
  /// In tr, this message translates to:
  /// **'Onaylayan ad soyad'**
  String get temgundrapApproverName;

  /// No description provided for @temgundrapApproverDuty.
  ///
  /// In tr, this message translates to:
  /// **'Görevi'**
  String get temgundrapApproverDuty;

  /// No description provided for @temgundrapSaveAsDraft.
  ///
  /// In tr, this message translates to:
  /// **'Taslak olarak kaydet'**
  String get temgundrapSaveAsDraft;

  /// No description provided for @temgundrapSaveDocumentButton.
  ///
  /// In tr, this message translates to:
  /// **'ÇİZELGEYİ KAYDET'**
  String get temgundrapSaveDocumentButton;

  /// No description provided for @temgundrapRequiredField.
  ///
  /// In tr, this message translates to:
  /// **'Bu alan zorunludur.'**
  String get temgundrapRequiredField;

  /// No description provided for @temgundrapImportFromActivities.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyetlerden İçe Aktar'**
  String get temgundrapImportFromActivities;

  /// No description provided for @temgundrapImportDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyetlerden İçe Aktar'**
  String get temgundrapImportDialogTitle;

  /// No description provided for @temgundrapImportDialogSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Günün faaliyetlerini TEMGÜNDRAP operasyonlarına dönüştürün'**
  String get temgundrapImportDialogSubtitle;

  /// No description provided for @temgundrapImportDialogNoActivities.
  ///
  /// In tr, this message translates to:
  /// **'Bu tarihte kayıtlı faaliyet bulunamadı.'**
  String get temgundrapImportDialogNoActivities;

  /// No description provided for @temgundrapImportDialogSubmit.
  ///
  /// In tr, this message translates to:
  /// **'FORMA AKTAR ({count})'**
  String temgundrapImportDialogSubmit(int count);

  /// No description provided for @temgundrapImportSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} faaliyet forma aktarıldı.'**
  String temgundrapImportSuccess(int count);

  /// No description provided for @activityArchiveExportToTemgundrap.
  ///
  /// In tr, this message translates to:
  /// **'TEMGÜNDRAP Olarak Aç'**
  String get activityArchiveExportToTemgundrap;

  /// No description provided for @activityArchiveExportToTemgundrapSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen faaliyetlerle TEMGÜNDRAP taslağı oluştur'**
  String get activityArchiveExportToTemgundrapSubtitle;

  /// No description provided for @pendingApprovalsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen Görev Onayları'**
  String get pendingApprovalsTitle;

  /// No description provided for @pendingApprovalsEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen Onay Yok'**
  String get pendingApprovalsEmptyTitle;

  /// No description provided for @pendingApprovalsEmptyDesc.
  ///
  /// In tr, this message translates to:
  /// **'Onay bekleyen veya çakışan görev kaydı bulunmuyor.'**
  String get pendingApprovalsEmptyDesc;

  /// No description provided for @pendingApprovalsAssignmentConflict.
  ///
  /// In tr, this message translates to:
  /// **'Görevlendirme #{id} (ÇAKIŞMA VAR)'**
  String pendingApprovalsAssignmentConflict(int id);

  /// No description provided for @pendingApprovalsPersonnelLabel.
  ///
  /// In tr, this message translates to:
  /// **'Personel'**
  String get pendingApprovalsPersonnelLabel;

  /// No description provided for @pendingApprovalsRequestedDutyLabel.
  ///
  /// In tr, this message translates to:
  /// **'Talep Edilen Görev'**
  String get pendingApprovalsRequestedDutyLabel;

  /// No description provided for @pendingApprovalsDescriptionLabel.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama: {description}'**
  String pendingApprovalsDescriptionLabel(String description);

  /// No description provided for @pendingApprovalsApprove.
  ///
  /// In tr, this message translates to:
  /// **'ONAYLA'**
  String get pendingApprovalsApprove;

  /// No description provided for @pendingApprovalsReject.
  ///
  /// In tr, this message translates to:
  /// **'REDDET'**
  String get pendingApprovalsReject;

  /// No description provided for @pendingApprovalsApprovalFailed.
  ///
  /// In tr, this message translates to:
  /// **'Onaylanamadı: {reason}'**
  String pendingApprovalsApprovalFailed(String reason);

  /// No description provided for @activityDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyeti Sil'**
  String get activityDeleteTitle;

  /// No description provided for @activityDeleteConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{name} ({date}) faaliyet kaydı silinecektir. Emin misiniz?'**
  String activityDeleteConfirm(String name, String date);

  /// No description provided for @activityRenameTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Adını Değiştir'**
  String get activityRenameTitle;

  /// No description provided for @activityRenameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet adı'**
  String get activityRenameLabel;

  /// No description provided for @activityRenameHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Gece nöbeti'**
  String get activityRenameHint;

  /// No description provided for @activityActionsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet İşlemleri'**
  String get activityActionsTitle;

  /// No description provided for @activityActionsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu faaliyet için kullanılabilir işlemler'**
  String get activityActionsSubtitle;

  /// No description provided for @activityApproveAllTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü onayla'**
  String get activityApproveAllTitle;

  /// No description provided for @activityApproveAllSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen tüm atamaları onayla'**
  String get activityApproveAllSubtitle;

  /// No description provided for @activityRenameOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet adını değiştir'**
  String get activityRenameOptionTitle;

  /// No description provided for @activityRenameOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kart başlığını yeniden adlandır'**
  String get activityRenameOptionSubtitle;

  /// No description provided for @activityChangeDateOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tarihi değiştir'**
  String get activityChangeDateOptionTitle;

  /// No description provided for @activityChangeDateOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyeti başka bir güne taşı'**
  String get activityChangeDateOptionSubtitle;

  /// No description provided for @activityDeleteOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyeti sil'**
  String get activityDeleteOptionTitle;

  /// No description provided for @activityDeleteOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem geri alınamaz'**
  String get activityDeleteOptionSubtitle;

  /// No description provided for @activityApproveAllSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} atama onaylandı.'**
  String activityApproveAllSuccess(int count);

  /// No description provided for @activityApproveAllWithConflicts.
  ///
  /// In tr, this message translates to:
  /// **'{approvedCount} onaylandı, {blockedCount} çakışma nedeniyle beklemede kaldı: {reasons}'**
  String activityApproveAllWithConflicts(
      int approvedCount, int blockedCount, String reasons);

  /// No description provided for @activityCreatedBy.
  ///
  /// In tr, this message translates to:
  /// **'Yazan: {user}'**
  String activityCreatedBy(String user);

  /// No description provided for @activityStatusApproved.
  ///
  /// In tr, this message translates to:
  /// **'ONAYLANDI'**
  String get activityStatusApproved;

  /// No description provided for @activityStatusPendingAdmin.
  ///
  /// In tr, this message translates to:
  /// **'ADMIN ONAYI BEKLİYOR'**
  String get activityStatusPendingAdmin;

  /// No description provided for @activityStatusConflictOrRejected.
  ///
  /// In tr, this message translates to:
  /// **'ÇAKIŞMA / RED'**
  String get activityStatusConflictOrRejected;

  /// No description provided for @activityChangeDateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Tarihini Değiştir'**
  String get activityChangeDateTitle;

  /// No description provided for @activityChangeDateAlreadyOnDate.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet zaten seçilen tarihte.'**
  String get activityChangeDateAlreadyOnDate;

  /// No description provided for @activityChangeDatePrepareFailed.
  ///
  /// In tr, this message translates to:
  /// **'Tarih değişikliği hazırlanamadı.'**
  String get activityChangeDatePrepareFailed;

  /// No description provided for @activityChangeDatePersonnelCountNotice.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel yeni tarihe taşınacak.'**
  String activityChangeDatePersonnelCountNotice(int count);

  /// No description provided for @activityChangeDatePendingNotice.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel rapor/görev çakışması nedeniyle yeniden onaya alınacak.'**
  String activityChangeDatePendingNotice(int count);

  /// No description provided for @activityChangeDateSubmit.
  ///
  /// In tr, this message translates to:
  /// **'TARİHİ DEĞİŞTİR'**
  String get activityChangeDateSubmit;

  /// No description provided for @activityChangeDateMovedNotice.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel {date} tarihine taşındı.'**
  String activityChangeDateMovedNotice(int count, String date);

  /// No description provided for @activityChangeDatePendingCountNotice.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel yeniden onay bekliyor.'**
  String activityChangeDatePendingCountNotice(int count);

  /// No description provided for @activityChangeDateFailed.
  ///
  /// In tr, this message translates to:
  /// **'Tarih değiştirilemedi. Hedef tarih yeniden kontrol edilmelidir.'**
  String get activityChangeDateFailed;

  /// No description provided for @activityRenameSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet adı güncellendi.'**
  String get activityRenameSuccess;

  /// No description provided for @activityRenameFailed.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet adı değiştirilemedi: {error}'**
  String activityRenameFailed(String error);

  /// No description provided for @settingsUserNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı bulunamadı.'**
  String get settingsUserNotFound;

  /// No description provided for @settingsPasswordUpdateFailed.
  ///
  /// In tr, this message translates to:
  /// **'Şifre güncellenemedi: {error}'**
  String settingsPasswordUpdateFailed(String error);

  /// No description provided for @settingsAddTestPersonnelTitle.
  ///
  /// In tr, this message translates to:
  /// **'10\'ar Test Personeli Ekle'**
  String get settingsAddTestPersonnelTitle;

  /// No description provided for @settingsAddTestPersonnelSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Her time 10 adet sahte personel oluşturur'**
  String get settingsAddTestPersonnelSubtitle;

  /// No description provided for @settingsTestPersonnelAddedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} adet test personeli başarıyla eklendi!'**
  String settingsTestPersonnelAddedSuccess(int count);

  /// No description provided for @settingsClearTestPersonnelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Test Personellerini Temizle'**
  String get settingsClearTestPersonnelTitle;

  /// No description provided for @settingsClearTestPersonnelSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca işaretlenmiş test personellerini temizler'**
  String get settingsClearTestPersonnelSubtitle;

  /// No description provided for @settingsDeletePersonnelConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personelleri Sil'**
  String get settingsDeletePersonnelConfirmTitle;

  /// No description provided for @settingsDeleteTestPersonnelConfirmMessage.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca test olarak işaretlenmiş personel kayıtları silinecektir. Emin misiniz?'**
  String get settingsDeleteTestPersonnelConfirmMessage;

  /// No description provided for @settingsTestPersonnelCleared.
  ///
  /// In tr, this message translates to:
  /// **'İşaretlenmiş test personelleri temizlendi!'**
  String get settingsTestPersonnelCleared;

  /// No description provided for @activityArchiveSelectedActivitiesCount.
  ///
  /// In tr, this message translates to:
  /// **'{dateTitle} • {count} Seçili Faaliyet'**
  String activityArchiveSelectedActivitiesCount(String dateTitle, int count);

  /// No description provided for @activityArchiveFallbackPersonnelName.
  ///
  /// In tr, this message translates to:
  /// **'Personel #{id}'**
  String activityArchiveFallbackPersonnelName(int id);

  /// No description provided for @activityArchiveUnknownTeamHistory.
  ///
  /// In tr, this message translates to:
  /// **'Tim geçmişi bilinmiyor'**
  String get activityArchiveUnknownTeamHistory;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedekleme ve Geri Yükleme'**
  String get backupRestoreTitle;

  /// No description provided for @backupExportTab.
  ///
  /// In tr, this message translates to:
  /// **'Dışa Aktar'**
  String get backupExportTab;

  /// No description provided for @backupImportTab.
  ///
  /// In tr, this message translates to:
  /// **'İçe Aktar'**
  String get backupImportTab;

  /// No description provided for @backupExportSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Tam uygulama yedeği dışa aktarıldı.'**
  String get backupExportSuccess;

  /// No description provided for @backupSaveCancelled.
  ///
  /// In tr, this message translates to:
  /// **'Kaydetme işlemi iptal edildi.'**
  String get backupSaveCancelled;

  /// No description provided for @backupExportFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dışa aktarılamadı: {error}'**
  String backupExportFailed(String error);

  /// No description provided for @backupImportSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Yedek başarıyla geri yüklendi.'**
  String get backupImportSuccess;

  /// No description provided for @backupImportFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yedek geri yüklenemedi: {error}'**
  String backupImportFailed(String error);

  /// No description provided for @backupFilePickerError.
  ///
  /// In tr, this message translates to:
  /// **'Dosya seçilemedi: {error}'**
  String backupFilePickerError(String error);

  /// No description provided for @backupInvalidJson.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir JSON yedek verisi giriniz.'**
  String get backupInvalidJson;

  /// No description provided for @backupVerifyButton.
  ///
  /// In tr, this message translates to:
  /// **'Yedeği Doğrula'**
  String get backupVerifyButton;

  /// No description provided for @backupRestoreConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedeği Geri Yükle'**
  String get backupRestoreConfirmTitle;

  /// No description provided for @backupRestoreConfirmMessage.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut tüm veriler yedekteki verilerle değiştirilecektir. Bu işlem geri alınamaz. Devam etmek istiyor musunuz?'**
  String get backupRestoreConfirmMessage;

  /// No description provided for @backupRestoreButton.
  ///
  /// In tr, this message translates to:
  /// **'GERİ YÜKLE'**
  String get backupRestoreButton;

  /// No description provided for @backupExportSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamanın tam yedeğini cihazınıza kaydedin veya paylaşın.'**
  String get backupExportSubtitle;

  /// No description provided for @backupImportSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Daha önce alınmış bir yedeği yükleyerek verilerinizi geri yükleyin.'**
  String get backupImportSubtitle;

  /// No description provided for @backupStatsPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Personel Sayısı'**
  String get backupStatsPersonnel;

  /// No description provided for @backupStatsActivities.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Sayısı'**
  String get backupStatsActivities;

  /// No description provided for @backupStatsAssignments.
  ///
  /// In tr, this message translates to:
  /// **'Atama Sayısı'**
  String get backupStatsAssignments;

  /// No description provided for @backupStatsTemgundrap.
  ///
  /// In tr, this message translates to:
  /// **'TEMGÜNDRAP Kayıtları'**
  String get backupStatsTemgundrap;

  /// No description provided for @backupExportDate.
  ///
  /// In tr, this message translates to:
  /// **'Yedek Tarihi'**
  String get backupExportDate;

  /// No description provided for @backupCopyJson.
  ///
  /// In tr, this message translates to:
  /// **'JSON Kopyala'**
  String get backupCopyJson;

  /// No description provided for @backupJsonCopied.
  ///
  /// In tr, this message translates to:
  /// **'Yedek verisi panoya kopyalandı.'**
  String get backupJsonCopied;

  /// No description provided for @backupDownloadFile.
  ///
  /// In tr, this message translates to:
  /// **'Dosya Olarak Kaydet'**
  String get backupDownloadFile;

  /// No description provided for @addPersonnelDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel Ekle'**
  String get addPersonnelDialogTitle;

  /// No description provided for @addPersonnelResultTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ekleme sonucu'**
  String get addPersonnelResultTitle;

  /// No description provided for @addPersonnelResultContent.
  ///
  /// In tr, this message translates to:
  /// **'{added} personel eklendi.\n{already} personel zaten kayıtlı.\n{conflict} personel çakışma nedeniyle eklenemedi.'**
  String addPersonnelResultContent(int added, int already, int conflict);

  /// No description provided for @addPersonnelFailed.
  ///
  /// In tr, this message translates to:
  /// **'Personel eklenemedi: {error}'**
  String addPersonnelFailed(String error);

  /// No description provided for @addPersonnelSelectedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel seçildi'**
  String addPersonnelSelectedCount(int count);

  /// No description provided for @addPersonnelLoadError.
  ///
  /// In tr, this message translates to:
  /// **'Personel bilgileri yüklenemedi. Ekranı kapatıp yeniden deneyin.'**
  String get addPersonnelLoadError;

  /// No description provided for @addPersonnelNoAvailable.
  ///
  /// In tr, this message translates to:
  /// **'Eklenebilecek personel bulunamadı.'**
  String get addPersonnelNoAvailable;

  /// No description provided for @addPersonnelAlreadyRegistered.
  ///
  /// In tr, this message translates to:
  /// **'Bu faaliyette zaten kayıtlı'**
  String get addPersonnelAlreadyRegistered;

  /// No description provided for @addPersonnelStepPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Personel'**
  String get addPersonnelStepPersonnel;

  /// No description provided for @addPersonnelStepDuty.
  ///
  /// In tr, this message translates to:
  /// **'Görev'**
  String get addPersonnelStepDuty;

  /// No description provided for @addPersonnelAddToActivity.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyete Ekle'**
  String get addPersonnelAddToActivity;

  /// No description provided for @addPersonnelContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get addPersonnelContinue;

  /// No description provided for @conflictPersonnelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bazı personeller eklenmedi'**
  String get conflictPersonnelTitle;

  /// No description provided for @conflictPersonnelMessage.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt tamamlandı. Aynı gün için başka kaydı bulunan {count} personel atlandı.'**
  String conflictPersonnelMessage(int count);

  /// No description provided for @conflictPersonnelUnderstood.
  ///
  /// In tr, this message translates to:
  /// **'ANLADIM'**
  String get conflictPersonnelUnderstood;

  /// No description provided for @conflictPersonnelFallback.
  ///
  /// In tr, this message translates to:
  /// **'Çakışan kayıt'**
  String get conflictPersonnelFallback;

  /// No description provided for @conflictPersonnelDetail.
  ///
  /// In tr, this message translates to:
  /// **'Bu tarihte başka bir faaliyet kaydı bulunuyor.'**
  String get conflictPersonnelDetail;

  /// No description provided for @transferPersonnelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel Taşı'**
  String get transferPersonnelTitle;

  /// No description provided for @transferPersonnelSourceLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak: {activityName}'**
  String transferPersonnelSourceLabel(String activityName);

  /// No description provided for @transferPersonnelSelectTarget.
  ///
  /// In tr, this message translates to:
  /// **'Hedef Faaliyet Kartını Seçin:'**
  String get transferPersonnelSelectTarget;

  /// No description provided for @transferPersonnelNoOtherActivity.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinde başka faaliyet kartı bulunamadı.'**
  String transferPersonnelNoOtherActivity(String date);

  /// No description provided for @transferPersonnelCreateNewOption.
  ///
  /// In tr, this message translates to:
  /// **'YENİ FAALİYET KARTI OLUŞTUR'**
  String get transferPersonnelCreateNewOption;

  /// No description provided for @transferPersonnelNewActivityLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yeni faaliyet adı'**
  String get transferPersonnelNewActivityLabel;

  /// No description provided for @transferPersonnelButton.
  ///
  /// In tr, this message translates to:
  /// **'TAŞI'**
  String get transferPersonnelButton;

  /// No description provided for @transferPersonnelSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{name} başarıyla taşındı.'**
  String transferPersonnelSuccess(String name);

  /// No description provided for @transferPersonnelFailed.
  ///
  /// In tr, this message translates to:
  /// **'Taşıma yapılamadı.'**
  String get transferPersonnelFailed;

  /// No description provided for @transferPersonnelError.
  ///
  /// In tr, this message translates to:
  /// **'Taşıma hatası: {error}'**
  String transferPersonnelError(String error);

  /// No description provided for @transferSquadTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim Taşı'**
  String get transferSquadTitle;

  /// No description provided for @transferSquadButton.
  ///
  /// In tr, this message translates to:
  /// **'TAŞI'**
  String get transferSquadButton;

  /// No description provided for @transferSquadSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{squadName}: {count} personel başarıyla taşındı.{skippedNote}'**
  String transferSquadSuccess(String squadName, int count, String skippedNote);

  /// No description provided for @transferSquadSkippedNote.
  ///
  /// In tr, this message translates to:
  /// **' ({count} personel zaten hedef faaliyette olduğu için atlandı)'**
  String transferSquadSkippedNote(int count);

  /// No description provided for @transferSquadAllExisting.
  ///
  /// In tr, this message translates to:
  /// **'Tüm personel zaten hedef faaliyette mevcut, taşıma yapılmadı.'**
  String get transferSquadAllExisting;

  /// No description provided for @transferSquadError.
  ///
  /// In tr, this message translates to:
  /// **'Taşıma hatası: {error}'**
  String transferSquadError(String error);

  /// No description provided for @excelPickerSelectCardsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıktıya Eklenecek Kartlar'**
  String get excelPickerSelectCardsTitle;

  /// No description provided for @excelPickerNotice.
  ///
  /// In tr, this message translates to:
  /// **'Ana Heybet kartı dahil edilir. Ek kartları seçin; aynı kişi çıktıda yalnızca bir kez yer alır.'**
  String get excelPickerNotice;

  /// No description provided for @excelPickerNoExtraCards.
  ///
  /// In tr, this message translates to:
  /// **'Bu güne ait ek kart bulunamadı.'**
  String get excelPickerNoExtraCards;

  /// No description provided for @excelPickerSameDayCards.
  ///
  /// In tr, this message translates to:
  /// **'Aynı Günün Kartları'**
  String get excelPickerSameDayCards;

  /// No description provided for @excelPickerPreviousDayCards.
  ///
  /// In tr, this message translates to:
  /// **'Önceki Günün Kartları'**
  String get excelPickerPreviousDayCards;

  /// No description provided for @excelPickerPreviewButton.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme ({count})'**
  String excelPickerPreviewButton(int count);

  /// No description provided for @excelPickerCombinedPreviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birleşik Çıktı Önizlemesi'**
  String get excelPickerCombinedPreviewTitle;

  /// No description provided for @excelPickerCombinedNotice.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel • Her kişi bir kez • Toplam baskıda gösterilmez'**
  String excelPickerCombinedNotice(int count);

  /// No description provided for @excelPickerSelectExport.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı Seç'**
  String get excelPickerSelectExport;

  /// No description provided for @bulkImportHeaderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Metinden Toplu Aktarım'**
  String get bulkImportHeaderTitle;

  /// No description provided for @bulkImportHeaderSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'WhatsApp / Telegram nöbet listelerini yapıştırıp akıllı ayrıştırın'**
  String get bulkImportHeaderSubtitle;

  /// No description provided for @bulkImportMemoryButton.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşme Hafızası'**
  String get bulkImportMemoryButton;

  /// No description provided for @bulkImportCloseTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get bulkImportCloseTooltip;

  /// No description provided for @bulkImportStepPaste.
  ///
  /// In tr, this message translates to:
  /// **'Yapıştır'**
  String get bulkImportStepPaste;

  /// No description provided for @bulkImportStepPreview.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme'**
  String get bulkImportStepPreview;

  /// No description provided for @bulkImportStepConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get bulkImportStepConfirm;

  /// No description provided for @bulkImportInputPlaceholder.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj metnini buraya yapıştırın…'**
  String get bulkImportInputPlaceholder;

  /// No description provided for @bulkImportKeepAuditTextLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ham metni yerel denetim kaydında sakla'**
  String get bulkImportKeepAuditTextLabel;

  /// No description provided for @bulkImportKeepAuditTextTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan kapalıdır; veri yalnızca bu cihazda tutulur.'**
  String get bulkImportKeepAuditTextTooltip;

  /// No description provided for @bulkImportParseButton.
  ///
  /// In tr, this message translates to:
  /// **'Metni Ayrıştır ve Önizle'**
  String get bulkImportParseButton;

  /// No description provided for @bulkImportParsingButton.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıştırılıyor...'**
  String get bulkImportParsingButton;

  /// No description provided for @bulkImportStepperUnlockHint.
  ///
  /// In tr, this message translates to:
  /// **'Tüm kart sorunları çözülünce kaydet adımı açılır'**
  String get bulkImportStepperUnlockHint;

  /// No description provided for @bulkImportClearButton.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get bulkImportClearButton;

  /// No description provided for @bulkImportPasteSampleButton.
  ///
  /// In tr, this message translates to:
  /// **'Örnek Metin'**
  String get bulkImportPasteSampleButton;

  /// No description provided for @bulkImportConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aktarım Özeti ve Kayıt'**
  String get bulkImportConfirmTitle;

  /// No description provided for @bulkImportConfirmSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıştırılan kayıtlar doğrulanarak veritabanına aktarılacaktır.'**
  String get bulkImportConfirmSubtitle;

  /// No description provided for @bulkImportConfirmTotalCards.
  ///
  /// In tr, this message translates to:
  /// **'Oluşturulacak Kart:'**
  String get bulkImportConfirmTotalCards;

  /// No description provided for @bulkImportConfirmTotalPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Görevlendirilecek Personel:'**
  String get bulkImportConfirmTotalPersonnel;

  /// No description provided for @bulkImportConfirmSaveButton.
  ///
  /// In tr, this message translates to:
  /// **'TÜMÜNÜ KAYDET'**
  String get bulkImportConfirmSaveButton;

  /// No description provided for @bulkImportConfirmReturnButton.
  ///
  /// In tr, this message translates to:
  /// **'Önizlemeye Dön'**
  String get bulkImportConfirmReturnButton;

  /// No description provided for @bulkImportEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ayrıştırılmış veri yok'**
  String get bulkImportEmptyTitle;

  /// No description provided for @bulkImportEmptySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Sol taraftan metin yapıştırıp \'Metni Ayrıştır\' butonuna basarak başlayabilirsiniz.'**
  String get bulkImportEmptySubtitle;

  /// No description provided for @bulkImportStatTotalCards.
  ///
  /// In tr, this message translates to:
  /// **'Kart'**
  String get bulkImportStatTotalCards;

  /// No description provided for @bulkImportStatTotalPeople.
  ///
  /// In tr, this message translates to:
  /// **'Personel'**
  String get bulkImportStatTotalPeople;

  /// No description provided for @bulkImportStatReady.
  ///
  /// In tr, this message translates to:
  /// **'Hazır'**
  String get bulkImportStatReady;

  /// No description provided for @bulkImportStatIssues.
  ///
  /// In tr, this message translates to:
  /// **'Sorunlu'**
  String get bulkImportStatIssues;

  /// No description provided for @bulkImportFilterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü ({count})'**
  String bulkImportFilterAll(int count);

  /// No description provided for @bulkImportFilterProblems.
  ///
  /// In tr, this message translates to:
  /// **'Sorunlar ({count})'**
  String bulkImportFilterProblems(int count);

  /// No description provided for @bulkImportFilterReady.
  ///
  /// In tr, this message translates to:
  /// **'Hazır ({count})'**
  String bulkImportFilterReady(int count);

  /// No description provided for @bulkImportWizardStart.
  ///
  /// In tr, this message translates to:
  /// **'Sorun Sihirbazı'**
  String get bulkImportWizardStart;

  /// No description provided for @bulkImportWizardPrev.
  ///
  /// In tr, this message translates to:
  /// **'Önceki Sorun'**
  String get bulkImportWizardPrev;

  /// No description provided for @bulkImportWizardNext.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki Sorun'**
  String get bulkImportWizardNext;

  /// No description provided for @bulkImportConfirmAllSuggestions.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Önerileri Onayla'**
  String get bulkImportConfirmAllSuggestions;

  /// No description provided for @bulkImportClearAllCards.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü Temizle'**
  String get bulkImportClearAllCards;

  /// No description provided for @bulkImportClearAllConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Kartları Temizle'**
  String get bulkImportClearAllConfirmTitle;

  /// No description provided for @bulkImportClearAllConfirmMessage.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıştırılmış tüm faaliyet kartları silinecektir. Emin misiniz?'**
  String get bulkImportClearAllConfirmMessage;

  /// No description provided for @bulkImportSaveBarSave.
  ///
  /// In tr, this message translates to:
  /// **'KAYDET'**
  String get bulkImportSaveBarSave;

  /// No description provided for @bulkImportSaveBarSaving.
  ///
  /// In tr, this message translates to:
  /// **'KAYDEDİLİYOR…'**
  String get bulkImportSaveBarSaving;

  /// No description provided for @bulkImportSaveBarFixIssues.
  ///
  /// In tr, this message translates to:
  /// **'Sorunları Düzeltin'**
  String get bulkImportSaveBarFixIssues;

  /// No description provided for @bulkImportNoCardsToSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilecek kart bulunamadı.'**
  String get bulkImportNoCardsToSave;

  /// No description provided for @bulkImportUnresolvedPersonnelError.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel eşleşmedi. Lütfen tüm personelleri seçin veya listeden kaldırın.'**
  String bulkImportUnresolvedPersonnelError(int count);

  /// No description provided for @bulkImportEmptyCardsError.
  ///
  /// In tr, this message translates to:
  /// **'Personeli bulunmayan boş kartlar var. Lütfen kartları düzenleyin veya silin.'**
  String get bulkImportEmptyCardsError;

  /// No description provided for @bulkImportBlockingIssuesError.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen önce çözülmemiş kart sorunlarını (tarih, tim veya görev türü) tamamlayın.'**
  String get bulkImportBlockingIssuesError;

  /// No description provided for @bulkImportCompletedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aktarım Tamamlandı'**
  String get bulkImportCompletedTitle;

  /// No description provided for @bulkImportSuccessNotification.
  ///
  /// In tr, this message translates to:
  /// **'{activityName} faaliyetine {count} personel eklendi.'**
  String bulkImportSuccessNotification(String activityName, int count);

  /// No description provided for @bulkImportPersonRemoved.
  ///
  /// In tr, this message translates to:
  /// **'{rank} {name} kaldırıldı.'**
  String bulkImportPersonRemoved(String rank, String name);

  /// No description provided for @bulkImportBlockRemoved.
  ///
  /// In tr, this message translates to:
  /// **'{activityType} kartı kaldırıldı.'**
  String bulkImportBlockRemoved(String activityType);

  /// No description provided for @bulkImportUndo.
  ///
  /// In tr, this message translates to:
  /// **'GERİ AL'**
  String get bulkImportUndo;

  /// No description provided for @bulkImportDuplicateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yinelenen Personel'**
  String get bulkImportDuplicateTitle;

  /// No description provided for @bulkImportDuplicateDesc.
  ///
  /// In tr, this message translates to:
  /// **'Aynı personel aynı gün birden fazla karta atanmış.'**
  String get bulkImportDuplicateDesc;

  /// No description provided for @bulkImportEditBlockTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet kartını düzenle'**
  String get bulkImportEditBlockTitle;

  /// No description provided for @bulkImportBlockDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih'**
  String get bulkImportBlockDate;

  /// No description provided for @bulkImportBlockSquad.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı Tim'**
  String get bulkImportBlockSquad;

  /// No description provided for @bulkImportBlockActivity.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet / Görev Türü'**
  String get bulkImportBlockActivity;

  /// No description provided for @bulkImportBlockTimeRange.
  ///
  /// In tr, this message translates to:
  /// **'Saat Aralığı (İsteğe bağlı)'**
  String get bulkImportBlockTimeRange;

  /// No description provided for @bulkImportMemoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenilen İsim Eşleştirmeleri'**
  String get bulkImportMemoryTitle;

  /// No description provided for @bulkImportMemoryEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kaydedilmiş bir eşleştirme hafızası bulunmuyor.'**
  String get bulkImportMemoryEmpty;

  /// No description provided for @bulkImportMemoryClearAll.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Hafızayı Temizle'**
  String get bulkImportMemoryClearAll;

  /// No description provided for @bulkImportMemoryAliasRemoved.
  ///
  /// In tr, this message translates to:
  /// **'Eşleştirme silindi.'**
  String get bulkImportMemoryAliasRemoved;

  /// No description provided for @backupRestoreSurfaceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tam yedekleme ve geri yükleme'**
  String get backupRestoreSurfaceTitle;

  /// No description provided for @backupRestoreSurfaceSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bulut gerekmez; dosya sizin seçtiğiniz yerde kalır.'**
  String get backupRestoreSurfaceSubtitle;

  /// No description provided for @backupModeExport.
  ///
  /// In tr, this message translates to:
  /// **'Yedekle'**
  String get backupModeExport;

  /// No description provided for @backupModeImport.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükle'**
  String get backupModeImport;

  /// No description provided for @backupInfoWhatIsInsideTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedekte neler var?'**
  String get backupInfoWhatIsInsideTitle;

  /// No description provided for @backupInfoWhatIsInsideDesc.
  ///
  /// In tr, this message translates to:
  /// **'İsimler, timler, kullanıcılar, telefonlar, görevler, aylık matris, faaliyet arşivi, raporlar, takma adlar, toplu aktarım geçmişi ve TEMGÜNDRAP belgeleri.'**
  String get backupInfoWhatIsInsideDesc;

  /// No description provided for @backupInfoPreserveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama silinse de koruyun'**
  String get backupInfoPreserveTitle;

  /// No description provided for @backupInfoPreserveDesc.
  ///
  /// In tr, this message translates to:
  /// **'Açılan kaydet ekranından İndirilenler gibi cihazın yerel bir klasörünü seçin. Uygulamanın kendi klasörüne bırakmayın.'**
  String get backupInfoPreserveDesc;

  /// No description provided for @backupInfoSecurityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dosyayı güvenli tutun'**
  String get backupInfoSecurityTitle;

  /// No description provided for @backupInfoSecurityDesc.
  ///
  /// In tr, this message translates to:
  /// **'Yedek kişisel bilgiler içerir. Yalnızca güvenilir bir yerel klasörde saklayın ve başkalarıyla paylaşmayın.'**
  String get backupInfoSecurityDesc;

  /// No description provided for @backupSaveToDeviceButton.
  ///
  /// In tr, this message translates to:
  /// **'Tam yedeği cihazda sakla'**
  String get backupSaveToDeviceButton;

  /// No description provided for @backupCopyTextButton.
  ///
  /// In tr, this message translates to:
  /// **'Yedek metnini de kopyala'**
  String get backupCopyTextButton;

  /// No description provided for @backupPickFileButton.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dosyası seç'**
  String get backupPickFileButton;

  /// No description provided for @backupPasteFromClipboardButton.
  ///
  /// In tr, this message translates to:
  /// **'Panodaki eski yedeği kullan'**
  String get backupPasteFromClipboardButton;

  /// No description provided for @backupRestoreExecuteButton.
  ///
  /// In tr, this message translates to:
  /// **'Yedeği geri yükle'**
  String get backupRestoreExecuteButton;

  /// No description provided for @backupPreviewLegacyDate.
  ///
  /// In tr, this message translates to:
  /// **'Eski yedek'**
  String get backupPreviewLegacyDate;

  /// No description provided for @backupPreviewLegacyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eski personel yedeği'**
  String get backupPreviewLegacyTitle;

  /// No description provided for @backupPreviewVerifiedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulanmış tam yedek'**
  String get backupPreviewVerifiedTitle;

  /// No description provided for @backupPreviewSummary.
  ///
  /// In tr, this message translates to:
  /// **'{date} • {personnelCount} personel • {activityCount} faaliyet • {assignmentCount} görev kaydı • {temgundrapCount} TEMGÜNDRAP'**
  String backupPreviewSummary(String date, int personnelCount,
      int activityCount, int assignmentCount, int temgundrapCount);

  /// No description provided for @backupConfirmOverwriteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut veriler değiştirilsin mi?'**
  String get backupConfirmOverwriteTitle;

  /// No description provided for @backupConfirmOverwriteMessage.
  ///
  /// In tr, this message translates to:
  /// **'Tam geri yükleme mevcut personel, görev, matris ve TEMGÜNDRAP kayıtlarının yerine yedekteki verileri koyar. Bu işlem geri alınamaz.'**
  String get backupConfirmOverwriteMessage;

  /// No description provided for @backupClipboardEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Panoda yedek metni bulunamadı.'**
  String get backupClipboardEmpty;

  /// No description provided for @backupClipboardReadError.
  ///
  /// In tr, this message translates to:
  /// **'Panodaki yedek okunamadı.'**
  String get backupClipboardReadError;

  /// No description provided for @backupPickFilePrompt.
  ///
  /// In tr, this message translates to:
  /// **'Önce bir yedek dosyası seçin.'**
  String get backupPickFilePrompt;

  /// No description provided for @backupTextCopied.
  ///
  /// In tr, this message translates to:
  /// **'Yedek metni panoya kopyalandı.'**
  String get backupTextCopied;

  /// No description provided for @backupVerifiedReady.
  ///
  /// In tr, this message translates to:
  /// **'Yedek doğrulandı ve geri yüklemeye hazır.'**
  String get backupVerifiedReady;

  /// No description provided for @backupCreateFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yedek oluşturulamadı. Lütfen tekrar deneyin.'**
  String get backupCreateFailed;

  /// No description provided for @backupFileReadError.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dosyası okunamadı.'**
  String get backupFileReadError;

  /// No description provided for @backupRestoreFailedDataPreserved.
  ///
  /// In tr, this message translates to:
  /// **'Yedek geri yüklenemedi; mevcut veriler korunmuştur.'**
  String get backupRestoreFailedDataPreserved;

  /// No description provided for @backupLegacyImportSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} yeni personel eski yedekten aktarıldı.'**
  String backupLegacyImportSuccess(int count);

  /// No description provided for @backupFullRestoreSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükleme tamamlandı: {personnelCount} personel, {activityCount} faaliyet ve {temgundrapCount} TEMGÜNDRAP belgesi.'**
  String backupFullRestoreSuccess(
      int personnelCount, int activityCount, int temgundrapCount);

  /// No description provided for @activityDutyForPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'{name} için görev'**
  String activityDutyForPersonnel(String name);

  /// No description provided for @bulkImportBannerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Metinden Toplu Aktarım'**
  String get bulkImportBannerTitle;

  /// No description provided for @bulkImportManageMemoryTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Sistem Hafızasını (Takma Adları) Yönet'**
  String get bulkImportManageMemoryTooltip;

  /// No description provided for @bulkImportStepSaveLockedTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Tüm kart sorunları çözülünce kaydet adımı açılır'**
  String get bulkImportStepSaveLockedTooltip;

  /// No description provided for @bulkImportConfirmCannotSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilemiyor'**
  String get bulkImportConfirmCannotSave;

  /// No description provided for @bulkImportConfirmReadyToSave.
  ///
  /// In tr, this message translates to:
  /// **'Kayda Hazır'**
  String get bulkImportConfirmReadyToSave;

  /// No description provided for @bulkImportConfirmResolveIssues.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen önizleme adımına dönüp sorunları çözün.'**
  String get bulkImportConfirmResolveIssues;

  /// No description provided for @bulkImportConfirmSummary.
  ///
  /// In tr, this message translates to:
  /// **'{cardCount} kart, {personnelCount} personel, {dayCount} gün'**
  String bulkImportConfirmSummary(
      int cardCount, int personnelCount, int dayCount);

  /// No description provided for @bulkImportInputRawTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ham Metni Yapıştırın:'**
  String get bulkImportInputRawTitle;

  /// No description provided for @bulkImportInputRawSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Tarih, görev türü ve personel listesini içeren mesajı olduğu gibi yapıştırabilirsiniz.'**
  String get bulkImportInputRawSubtitle;

  /// No description provided for @bulkImportKeepAuditTextDesc.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan kapalıdır; veri yalnızca bu cihazda tutulur.'**
  String get bulkImportKeepAuditTextDesc;

  /// No description provided for @bulkImportInputPlaceholderShort.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj metnini buraya yapıştırın…'**
  String get bulkImportInputPlaceholderShort;

  /// No description provided for @bulkImportParseAndCreateCards.
  ///
  /// In tr, this message translates to:
  /// **'Metni Ayrıştır ve Önizle'**
  String get bulkImportParseAndCreateCards;

  /// No description provided for @bulkImportEmptyNoCardIssues.
  ///
  /// In tr, this message translates to:
  /// **'Kartlara bağlı sorun kalmadı'**
  String get bulkImportEmptyNoCardIssues;

  /// No description provided for @bulkImportEmptyAllIssuesResolved.
  ///
  /// In tr, this message translates to:
  /// **'Tüm kart sorunları çözüldü'**
  String get bulkImportEmptyAllIssuesResolved;

  /// No description provided for @bulkImportEmptyCheckNoticePanel.
  ///
  /// In tr, this message translates to:
  /// **'Kalan kritik ayrıştırma sorunlarını yukarıdaki uyarı panelinden inceleyin.'**
  String get bulkImportEmptyCheckNoticePanel;

  /// No description provided for @bulkImportEmptyReturnToAllCards.
  ///
  /// In tr, this message translates to:
  /// **'İsterseniz tüm faaliyet kartlarına geri dönebilirsiniz.'**
  String get bulkImportEmptyReturnToAllCards;

  /// No description provided for @bulkImportEmptyShowAllCards.
  ///
  /// In tr, this message translates to:
  /// **'TÜM KARTLARI GÖSTER'**
  String get bulkImportEmptyShowAllCards;

  /// No description provided for @bulkImportStatCardCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} Kart'**
  String bulkImportStatCardCount(int count);

  /// No description provided for @bulkImportStatPersonnelCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} Personel'**
  String bulkImportStatPersonnelCount(int count);

  /// No description provided for @bulkImportStatDayCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} Gün'**
  String bulkImportStatDayCount(int count);

  /// No description provided for @bulkImportSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Personel, tim veya satır ara'**
  String get bulkImportSearchHint;

  /// No description provided for @bulkImportFilterProblemsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Sorunlar'**
  String get bulkImportFilterProblemsLabel;

  /// No description provided for @bulkImportCorrectnessPanelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Doğruluk Paneli'**
  String get bulkImportCorrectnessPanelTitle;

  /// No description provided for @bulkImportCannotSaveStatus.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilemiyor'**
  String get bulkImportCannotSaveStatus;

  /// No description provided for @bulkImportAllChecksPassed.
  ///
  /// In tr, this message translates to:
  /// **'Tüm kontroller tamam'**
  String get bulkImportAllChecksPassed;

  /// No description provided for @bulkImportActionsRequiredBeforeSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydetmeden önce {count} işlem tamamlanmalı'**
  String bulkImportActionsRequiredBeforeSave(int count);

  /// No description provided for @bulkImportOptionalReviews.
  ///
  /// In tr, this message translates to:
  /// **'{count} isteğe bağlı inceleme'**
  String bulkImportOptionalReviews(int count);

  /// No description provided for @bulkImportCriticalErrors.
  ///
  /// In tr, this message translates to:
  /// **'{count} kritik hata'**
  String bulkImportCriticalErrors(int count);

  /// No description provided for @bulkImportReviewsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} inceleme'**
  String bulkImportReviewsCount(int count);

  /// No description provided for @bulkImportMetricCard.
  ///
  /// In tr, this message translates to:
  /// **'kart'**
  String get bulkImportMetricCard;

  /// No description provided for @bulkImportMetricPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'personel'**
  String get bulkImportMetricPersonnel;

  /// No description provided for @bulkImportMetricDay.
  ///
  /// In tr, this message translates to:
  /// **'gün'**
  String get bulkImportMetricDay;

  /// No description provided for @bulkImportMetricCritical.
  ///
  /// In tr, this message translates to:
  /// **'kritik'**
  String get bulkImportMetricCritical;

  /// No description provided for @bulkImportMetricReview.
  ///
  /// In tr, this message translates to:
  /// **'inceleme'**
  String get bulkImportMetricReview;

  /// No description provided for @bulkImportIgnoredLinesNotice.
  ///
  /// In tr, this message translates to:
  /// **'{count} başlık, toplam veya not satırı personel kaydı olarak alınmadı.'**
  String bulkImportIgnoredLinesNotice(int count);

  /// No description provided for @bulkImportNoCardsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz Kart Oluşturulmadı'**
  String get bulkImportNoCardsYet;

  /// No description provided for @bulkImportReturnToPastePrompt.
  ///
  /// In tr, this message translates to:
  /// **'Yapıştır adımına dönüp mesajı yapıştırın.'**
  String get bulkImportReturnToPastePrompt;

  /// No description provided for @bulkImportStatusCritical.
  ///
  /// In tr, this message translates to:
  /// **'Kritik'**
  String get bulkImportStatusCritical;

  /// No description provided for @bulkImportStatusReview.
  ///
  /// In tr, this message translates to:
  /// **'İnceleme'**
  String get bulkImportStatusReview;

  /// No description provided for @bulkImportFixAction.
  ///
  /// In tr, this message translates to:
  /// **'Düzelt'**
  String get bulkImportFixAction;

  /// No description provided for @bulkImportLineNumber.
  ///
  /// In tr, this message translates to:
  /// **'Satır {number}'**
  String bulkImportLineNumber(int number);

  /// No description provided for @bulkImportDuplicateListTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu Liste Daha Önce Aktarıldı'**
  String get bulkImportDuplicateListTitle;

  /// No description provided for @bulkImportDuplicateListMessage.
  ///
  /// In tr, this message translates to:
  /// **'{dates} tarihli bu içerik {recordDate} tarihinde {user} tarafından kaydedilmiş.\n\nVeritabanında bu listeye ait {activeCount} personel kaydı aktif duruyor. Eksik olanları tamamlamak veya yeniden aktarmak istiyor musunuz?'**
  String bulkImportDuplicateListMessage(
      String dates, String recordDate, String user, int activeCount);

  /// No description provided for @bulkImportCompleteMissingOrReimport.
  ///
  /// In tr, this message translates to:
  /// **'EKSİKLERİ TAMAMLA / YENİDEN AKTAR'**
  String get bulkImportCompleteMissingOrReimport;

  /// No description provided for @bulkImportSummaryActivitiesProcessed.
  ///
  /// In tr, this message translates to:
  /// **'{count} günlük faaliyet işlendi.'**
  String bulkImportSummaryActivitiesProcessed(int count);

  /// No description provided for @bulkImportSummaryPersonnelAdded.
  ///
  /// In tr, this message translates to:
  /// **'{count} yeni personel eklendi.'**
  String bulkImportSummaryPersonnelAdded(int count);

  /// No description provided for @bulkImportSummaryAlreadyAssigned.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel zaten o görevde ekliydi.'**
  String bulkImportSummaryAlreadyAssigned(int count);

  /// No description provided for @bulkImportSummaryDeduplicated.
  ///
  /// In tr, this message translates to:
  /// **'{count} tekrar tekilleştirildi.'**
  String bulkImportSummaryDeduplicated(int count);

  /// No description provided for @bulkImportSummarySkippedConflict.
  ///
  /// In tr, this message translates to:
  /// **'{count} çakışan kayıt atlandı.'**
  String bulkImportSummarySkippedConflict(int count);

  /// No description provided for @bulkImportSuccessBanner.
  ///
  /// In tr, this message translates to:
  /// **'{blockCount} blok → {activityCount} günlük faaliyet, {personnelCount} personel başarıyla eklendi.'**
  String bulkImportSuccessBanner(
      int blockCount, int activityCount, int personnelCount);

  /// No description provided for @bulkImportSaveButtonSummary.
  ///
  /// In tr, this message translates to:
  /// **'{blockCount} blok -> {dayCount} günlük faaliyet'**
  String bulkImportSaveButtonSummary(int blockCount, int dayCount);

  /// No description provided for @bulkImportSaveActivitiesWithCardCount.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyetleri Kaydet ({count} Kart)'**
  String bulkImportSaveActivitiesWithCardCount(int count);

  /// No description provided for @bulkImportNextReview.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki inceleme'**
  String get bulkImportNextReview;

  /// No description provided for @bulkImportOpenNextProblem.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki sorunu aç'**
  String get bulkImportOpenNextProblem;

  /// No description provided for @bulkImportRemainingActionsBeforeSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydetmek için {count} işlem kaldı'**
  String bulkImportRemainingActionsBeforeSave(int count);

  /// No description provided for @bulkImportCriticalAndReviewCount.
  ///
  /// In tr, this message translates to:
  /// **'{criticalCount} kritik hata • {reviewCount} inceleme'**
  String bulkImportCriticalAndReviewCount(int criticalCount, int reviewCount);

  /// No description provided for @bulkImportPendingReviewItemsTitle.
  ///
  /// In tr, this message translates to:
  /// **'İnceleme Bekleyen Ögeler Var'**
  String get bulkImportPendingReviewItemsTitle;

  /// No description provided for @bulkImportReviewItemsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{count} eşleşme/tim kontrolü gerektiriyor'**
  String bulkImportReviewItemsSubtitle(int count);

  /// No description provided for @bulkImportReadyToSaveSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kayda hazır'**
  String get bulkImportReadyToSaveSubtitle;

  /// No description provided for @bulkImportHighlightedCardsPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen aşağıda vurgulanan kartlardaki eksik personelleri eşleştirin, tekrarları düzeltin veya boş kartları silin.'**
  String get bulkImportHighlightedCardsPrompt;

  /// No description provided for @bulkImportDuplicateSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Aynı personel aynı tarihte birden fazla görevde bulunuyor. Aktarmadan önce önizlemedeki tekrarları düzeltin.'**
  String get bulkImportDuplicateSubtitle;

  /// No description provided for @bulkImportReturnToPreviewButton.
  ///
  /// In tr, this message translates to:
  /// **'ÖNİZLEMEYE DÖN'**
  String get bulkImportReturnToPreviewButton;

  /// No description provided for @bulkImportDefaultTeamOption.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan / Personel Timi'**
  String get bulkImportDefaultTeamOption;

  /// No description provided for @bulkImportCustomOption.
  ///
  /// In tr, this message translates to:
  /// **'DİĞER (Elle Yaz...)'**
  String get bulkImportCustomOption;

  /// No description provided for @bulkImportQuickDutySelection.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı Görev Seçimi'**
  String get bulkImportQuickDutySelection;

  /// No description provided for @bulkImportSelectDutyHint.
  ///
  /// In tr, this message translates to:
  /// **'Görev seç'**
  String get bulkImportSelectDutyHint;

  /// No description provided for @bulkImportSelectDutyType.
  ///
  /// In tr, this message translates to:
  /// **'Görev / Faaliyet Türü Seçin'**
  String get bulkImportSelectDutyType;

  /// No description provided for @bulkImportCustomDutyName.
  ///
  /// In tr, this message translates to:
  /// **'Görev / Faaliyet Adı (Elle Düzenle)'**
  String get bulkImportCustomDutyName;

  /// No description provided for @bulkImportSelectTeam.
  ///
  /// In tr, this message translates to:
  /// **'Takım / Tim Seçin'**
  String get bulkImportSelectTeam;

  /// No description provided for @bulkImportCustomTeamName.
  ///
  /// In tr, this message translates to:
  /// **'Takım / Tim Adı (Elle Düzenle)'**
  String get bulkImportCustomTeamName;

  /// No description provided for @bulkImportApplyChanges.
  ///
  /// In tr, this message translates to:
  /// **'DEĞİŞİKLİKLERİ UYGULA'**
  String get bulkImportApplyChanges;

  /// No description provided for @bulkImportDeleteAliasTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşmeyi Sil'**
  String get bulkImportDeleteAliasTitle;

  /// No description provided for @bulkImportDeleteAliasConfirm.
  ///
  /// In tr, this message translates to:
  /// **'\'{rawName}\' ➔ \'{rank} {name}\' öğrenilmiş takma ad eşleşmesi silinsin mi?'**
  String bulkImportDeleteAliasConfirm(String rawName, String rank, String name);

  /// No description provided for @bulkImportAliasDeletedFromMemory.
  ///
  /// In tr, this message translates to:
  /// **'\'{name}\' hafızadan silindi.'**
  String bulkImportAliasDeletedFromMemory(String name);

  /// No description provided for @bulkImportSystemMemoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sistem Hafızası'**
  String get bulkImportSystemMemoryTitle;

  /// No description provided for @bulkImportLearnedAliasesCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} Öğrenilmiş İsim Takma Adı'**
  String bulkImportLearnedAliasesCount(int count);

  /// No description provided for @bulkImportSearchAliasHintMobile.
  ///
  /// In tr, this message translates to:
  /// **'Yazım veya personel adı ara'**
  String get bulkImportSearchAliasHintMobile;

  /// No description provided for @bulkImportSearchAliasHintDesktop.
  ///
  /// In tr, this message translates to:
  /// **'Metindeki yazım veya personel adıyla ara...'**
  String get bulkImportSearchAliasHintDesktop;

  /// No description provided for @bulkImportNoAliasFoundForSearch.
  ///
  /// In tr, this message translates to:
  /// **'Aramanıza uygun takma ad bulunamadı.'**
  String get bulkImportNoAliasFoundForSearch;

  /// No description provided for @bulkImportNoLearnedAliasesYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz öğrenilmiş bir takma ad bulunmuyor.\nToplu aktarımlarda onayladığınız eşleşmeler otomatik hafızaya alınır.'**
  String get bulkImportNoLearnedAliasesYet;

  /// No description provided for @bulkImportTextName.
  ///
  /// In tr, this message translates to:
  /// **'Metindeki ad'**
  String get bulkImportTextName;

  /// No description provided for @bulkImportMatchedPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Eşleştiği personel'**
  String get bulkImportMatchedPersonnel;

  /// No description provided for @bulkImportDeleteAliasTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Takma adı hafızadan sil'**
  String get bulkImportDeleteAliasTooltip;

  /// No description provided for @bulkImportUnassignedOrOtherPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Timsiz / Diğer Personeller'**
  String get bulkImportUnassignedOrOtherPersonnel;

  /// No description provided for @bulkImportPersonnelNotSelected.
  ///
  /// In tr, this message translates to:
  /// **'Personel seçilmedi'**
  String get bulkImportPersonnelNotSelected;

  /// No description provided for @bulkImportAutoMatchedFromMemory.
  ///
  /// In tr, this message translates to:
  /// **'Hafızadan Otomatik Eşleşti'**
  String get bulkImportAutoMatchedFromMemory;

  /// No description provided for @bulkImportFromMemory.
  ///
  /// In tr, this message translates to:
  /// **'Hafızadan'**
  String get bulkImportFromMemory;

  /// No description provided for @bulkImportInText.
  ///
  /// In tr, this message translates to:
  /// **'Metinde: {text}'**
  String bulkImportInText(String text);

  /// No description provided for @bulkImportRemovePersonnelTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Personeli kaldır'**
  String get bulkImportRemovePersonnelTooltip;

  /// No description provided for @bulkImportSelectedError.
  ///
  /// In tr, this message translates to:
  /// **'SEÇİLİ HATA'**
  String get bulkImportSelectedError;

  /// No description provided for @bulkImportReviewedPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'İNCELENEN PERSONEL'**
  String get bulkImportReviewedPersonnel;

  /// No description provided for @bulkImportDuplicateOnSameDate.
  ///
  /// In tr, this message translates to:
  /// **'Aynı tarihte ayrıca: {assignments}'**
  String bulkImportDuplicateOnSameDate(String assignments);

  /// No description provided for @bulkImportTeamMismatchAccept.
  ///
  /// In tr, this message translates to:
  /// **'Tim disi gorev (Kabul et)'**
  String get bulkImportTeamMismatchAccept;

  /// No description provided for @bulkImportUserConfirmed.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı onayladı'**
  String get bulkImportUserConfirmed;

  /// No description provided for @bulkImportTeamMismatchDuty.
  ///
  /// In tr, this message translates to:
  /// **'Tim disi gorev'**
  String get bulkImportTeamMismatchDuty;

  /// No description provided for @bulkImportDeleteAliasAction.
  ///
  /// In tr, this message translates to:
  /// **'SİL'**
  String get bulkImportDeleteAliasAction;

  /// No description provided for @bulkImportCheckMatchWithPercent.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşmeyi kontrol edin (%{percent})'**
  String bulkImportCheckMatchWithPercent(int percent);

  /// No description provided for @bulkImportCheckMatch.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşmeyi kontrol edin'**
  String get bulkImportCheckMatch;

  /// No description provided for @bulkImportMatched.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşti'**
  String get bulkImportMatched;

  /// No description provided for @bulkImportNotMatched.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşmedi'**
  String get bulkImportNotMatched;

  /// No description provided for @bulkImportError.
  ///
  /// In tr, this message translates to:
  /// **'Hata oluştu: {error}'**
  String bulkImportError(String error);

  /// No description provided for @bulkImportNoPersonnelToAdd.
  ///
  /// In tr, this message translates to:
  /// **'Eklenecek personel bulunamadı.'**
  String get bulkImportNoPersonnelToAdd;

  /// No description provided for @bulkImportClearPreviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Önizlemeyi temizle?'**
  String get bulkImportClearPreviewTitle;

  /// No description provided for @bulkImportClearPreviewMessage.
  ///
  /// In tr, this message translates to:
  /// **'Oluşturulan tüm kartlar ve ayrıştırma uyarıları kaldırılacak.'**
  String get bulkImportClearPreviewMessage;

  /// No description provided for @bulkImportAllSuggestionsConfirmed.
  ///
  /// In tr, this message translates to:
  /// **'Tüm önerilen personel eşleşmeleri onaylandı.'**
  String get bulkImportAllSuggestionsConfirmed;

  /// No description provided for @bulkImportPersonAddedToDbAndMatched.
  ///
  /// In tr, this message translates to:
  /// **'{rank} {name} veritabanına ({team}) eklendi ve eşleştirildi.'**
  String bulkImportPersonAddedToDbAndMatched(
      String rank, String name, String team);

  /// No description provided for @commonNoTeam.
  ///
  /// In tr, this message translates to:
  /// **'Timsiz'**
  String get commonNoTeam;

  /// No description provided for @bulkImportSelectDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç'**
  String get bulkImportSelectDate;

  /// No description provided for @personnelPageTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel ve Timler'**
  String get personnelPageTitle;

  /// No description provided for @personnelBackupRestoreTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Yedekle ve geri yükle'**
  String get personnelBackupRestoreTooltip;

  /// No description provided for @personnelCommanderDelegationTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Komutan yetkileri'**
  String get personnelCommanderDelegationTooltip;

  /// No description provided for @personnelNewSquadTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Yeni tim'**
  String get personnelNewSquadTooltip;

  /// No description provided for @personnelManagementActionsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Yönetim işlemleri'**
  String get personnelManagementActionsTooltip;

  /// No description provided for @personnelManagementActionsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yönetim İşlemleri'**
  String get personnelManagementActionsTitle;

  /// No description provided for @personnelManagementActionsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel ve uygulama yönetimi'**
  String get personnelManagementActionsSubtitle;

  /// No description provided for @personnelCreateSquadOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni tim'**
  String get personnelCreateSquadOptionTitle;

  /// No description provided for @personnelCreateSquadOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir tim oluştur'**
  String get personnelCreateSquadOptionSubtitle;

  /// No description provided for @personnelCommanderOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Komutan yetkileri'**
  String get personnelCommanderOptionTitle;

  /// No description provided for @personnelCommanderOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim komutanlarını ve yetkileri yönet'**
  String get personnelCommanderOptionSubtitle;

  /// No description provided for @personnelBackupOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedekle ve geri yükle'**
  String get personnelBackupOptionTitle;

  /// No description provided for @personnelBackupOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama verilerini güvenli şekilde yönet'**
  String get personnelBackupOptionSubtitle;

  /// No description provided for @personnelAddButton.
  ///
  /// In tr, this message translates to:
  /// **'Personel Ekle'**
  String get personnelAddButton;

  /// No description provided for @personnelListCount.
  ///
  /// In tr, this message translates to:
  /// **'Personel Listesi ({count} Kişi)'**
  String personnelListCount(int count);

  /// No description provided for @personnelOfficialOrderSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Resmi Tim & Kıdem Sıralı'**
  String get personnelOfficialOrderSubtitle;

  /// No description provided for @personnelUnassignedSquad.
  ///
  /// In tr, this message translates to:
  /// **'Boşta / Kadro Dışı Personeller'**
  String get personnelUnassignedSquad;

  /// No description provided for @personnelUnknownSquad.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmeyen Tim'**
  String get personnelUnknownSquad;

  /// No description provided for @personnelCountSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel'**
  String personnelCountSubtitle(int count);

  /// No description provided for @personnelUnitAndRegistration.
  ///
  /// In tr, this message translates to:
  /// **'Birlik: {unit} | Kayıt: {date}'**
  String personnelUnitAndRegistration(String unit, String date);

  /// No description provided for @personnelActionsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'İşlemler'**
  String get personnelActionsTooltip;

  /// No description provided for @personnelDeactivateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personeli Pasifleştir'**
  String get personnelDeactivateTitle;

  /// No description provided for @personnelDeactivateConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{rank} {name} isimli personel pasifleştirilecektir. Geçmiş görev ve raporları korunur. Emin misiniz?'**
  String personnelDeactivateConfirm(String rank, String name);

  /// No description provided for @personnelDeactivateAction.
  ///
  /// In tr, this message translates to:
  /// **'PASİFLEŞTİR'**
  String get personnelDeactivateAction;

  /// No description provided for @personnelActionsMenuTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel İşlemleri'**
  String get personnelActionsMenuTitle;

  /// No description provided for @personnelEditOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle / Tim değiştir'**
  String get personnelEditOptionTitle;

  /// No description provided for @personnelEditOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel bilgilerini güncelle'**
  String get personnelEditOptionSubtitle;

  /// No description provided for @personnelMakeCommanderOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Komutan yetkileri'**
  String get personnelMakeCommanderOptionTitle;

  /// No description provided for @personnelMakeCommanderOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim komutanı yap veya yetki ver'**
  String get personnelMakeCommanderOptionSubtitle;

  /// No description provided for @personnelDeleteOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personeli sil'**
  String get personnelDeleteOptionTitle;

  /// No description provided for @personnelDeleteOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem geri alınamaz'**
  String get personnelDeleteOptionSubtitle;

  /// No description provided for @personnelAddModalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel Ekle'**
  String get personnelAddModalTitle;

  /// No description provided for @personnelAddSingleOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tek Personel Ekle'**
  String get personnelAddSingleOptionTitle;

  /// No description provided for @personnelAddSingleOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bilgileri form üzerinden girin'**
  String get personnelAddSingleOptionSubtitle;

  /// No description provided for @personnelAddBulkOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Metinden Toplu Ekle'**
  String get personnelAddBulkOptionTitle;

  /// No description provided for @personnelAddBulkOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Listeyi yapıştırıp önizleyin'**
  String get personnelAddBulkOptionSubtitle;

  /// No description provided for @personnelBulkImportSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{added} personel eklendi, {updated} personel güncellendi, {skipped} satır atlandı.'**
  String personnelBulkImportSuccess(int added, int updated, int skipped);

  /// No description provided for @personnelMakeCommanderTitle.
  ///
  /// In tr, this message translates to:
  /// **'⭐ Tim Komutanı Yap: {rank} {name}'**
  String personnelMakeCommanderTitle(String rank, String name);

  /// No description provided for @personnelMakeCommanderDescription.
  ///
  /// In tr, this message translates to:
  /// **'Bu personeli bir Time Komutan olarak atayabilir ve giriş yetkisi verebilirsiniz.'**
  String get personnelMakeCommanderDescription;

  /// No description provided for @personnelUsernameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı Adı (Giriş için)'**
  String get personnelUsernameLabel;

  /// No description provided for @personnelTargetSquadLabel.
  ///
  /// In tr, this message translates to:
  /// **'Komutanı Olacağı Tim'**
  String get personnelTargetSquadLabel;

  /// No description provided for @personnelFirstLoginPasswordHint.
  ///
  /// In tr, this message translates to:
  /// **'💡 Personel ilk girişinde kendi parolasını belirleyecektir.'**
  String get personnelFirstLoginPasswordHint;

  /// No description provided for @personnelMakeCommanderAction.
  ///
  /// In tr, this message translates to:
  /// **'KOMUTAN YAP VE YETKİLENDİR'**
  String get personnelMakeCommanderAction;

  /// No description provided for @personnelUsernameAndSquadWarning.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen kullanıcı adı ve tim seçiniz.'**
  String get personnelUsernameAndSquadWarning;

  /// No description provided for @personnelCommanderSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{name} Tim Komutanı olarak yetkilendirildi!'**
  String personnelCommanderSuccess(String name);

  /// No description provided for @personnelCommanderDelegationTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim Komutanı Yetki Devri / Atama'**
  String get personnelCommanderDelegationTitle;

  /// No description provided for @personnelNoCommandersFound.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı Tim Komutanı hesabı bulunamadı.'**
  String get personnelNoCommandersFound;

  /// No description provided for @personnelCommanderLabel.
  ///
  /// In tr, this message translates to:
  /// **'Komutan: {name}'**
  String personnelCommanderLabel(String name);

  /// No description provided for @personnelAssignedSquadLabel.
  ///
  /// In tr, this message translates to:
  /// **'Atanan Tim'**
  String get personnelAssignedSquadLabel;

  /// No description provided for @personnelUnassignedOrUnauthorized.
  ///
  /// In tr, this message translates to:
  /// **'BOŞTA / Yetkisiz'**
  String get personnelUnassignedOrUnauthorized;

  /// No description provided for @personnelAuthorizeNewCommander.
  ///
  /// In tr, this message translates to:
  /// **'YENİ KOMUTAN YETKİLENDİR'**
  String get personnelAuthorizeNewCommander;

  /// No description provided for @personnelNewCommanderDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Komutan Yetkilendirme'**
  String get personnelNewCommanderDialogTitle;

  /// No description provided for @personnelUsernameExampleLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı Adı (Örn: ahmet.kaya)'**
  String get personnelUsernameExampleLabel;

  /// No description provided for @personnelNoPasswordNeededHint.
  ///
  /// In tr, this message translates to:
  /// **'💡 Şifre istenmez. Kullanıcı ilk girişinde kendi parolasını belirler.'**
  String get personnelNoPasswordNeededHint;

  /// No description provided for @personnelAuthorizeAction.
  ///
  /// In tr, this message translates to:
  /// **'YETKİLENDİR'**
  String get personnelAuthorizeAction;

  /// No description provided for @squadCreateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Tim Oluştur'**
  String get squadCreateTitle;

  /// No description provided for @squadCreateDescription.
  ///
  /// In tr, this message translates to:
  /// **'Tim bilgilerini girin. Komutan hesabını şimdi veya daha sonra atayabilirsiniz.'**
  String get squadCreateDescription;

  /// No description provided for @squadNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tim adı'**
  String get squadNameLabel;

  /// No description provided for @squadNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. 1-B Timi'**
  String get squadNameHint;

  /// No description provided for @squadNameRequired.
  ///
  /// In tr, this message translates to:
  /// **'Tim adı zorunludur'**
  String get squadNameRequired;

  /// No description provided for @squadCommanderUserLabel.
  ///
  /// In tr, this message translates to:
  /// **'Komutan kullanıcı adı'**
  String get squadCommanderUserLabel;

  /// No description provided for @squadCommanderPasswordHint.
  ///
  /// In tr, this message translates to:
  /// **'Komutan ilk girişinde kendi parolasını belirler.'**
  String get squadCommanderPasswordHint;

  /// No description provided for @squadCreateAction.
  ///
  /// In tr, this message translates to:
  /// **'Tim Oluştur'**
  String get squadCreateAction;

  /// No description provided for @personnelCustomRankDropdownOption.
  ///
  /// In tr, this message translates to:
  /// **'DİĞER / ÖZEL RÜTBE (Elle Gir)'**
  String get personnelCustomRankDropdownOption;

  /// No description provided for @personnelSquadsLoadError.
  ///
  /// In tr, this message translates to:
  /// **'Timler yüklenemedi: {error}'**
  String personnelSquadsLoadError(String error);

  /// No description provided for @bulkPersonnelImportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Metinden Personel Ekle'**
  String get bulkPersonnelImportTitle;

  /// No description provided for @bulkPersonnelInputLabel.
  ///
  /// In tr, this message translates to:
  /// **'Personel listesini yapıştırın'**
  String get bulkPersonnelInputLabel;

  /// No description provided for @bulkPersonnelTargetSquadLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hedef tim'**
  String get bulkPersonnelTargetSquadLabel;

  /// No description provided for @bulkPersonnelOutsideSquad.
  ///
  /// In tr, this message translates to:
  /// **'Tim dışı'**
  String get bulkPersonnelOutsideSquad;

  /// No description provided for @bulkPersonnelCountFound.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel bulundu'**
  String bulkPersonnelCountFound(int count);

  /// No description provided for @bulkPersonnelUnknownRankCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} satırda rütbe bulunamadı. Kaydetmeden önce seçin.'**
  String bulkPersonnelUnknownRankCount(int count);

  /// No description provided for @bulkPersonnelUnreadableLines.
  ///
  /// In tr, this message translates to:
  /// **'{count} satır okunamadı ve eklenmeyecek.'**
  String bulkPersonnelUnreadableLines(int count);

  /// No description provided for @bulkPersonnelDuplicatesSkipped.
  ///
  /// In tr, this message translates to:
  /// **'{count} mükerrer satır kayıtta atlanacak.'**
  String bulkPersonnelDuplicatesSkipped(int count);

  /// No description provided for @bulkPersonnelNeedsIdentityDecision.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut kişi veya ayrı kişi seçilmeli'**
  String get bulkPersonnelNeedsIdentityDecision;

  /// No description provided for @bulkPersonnelDuplicateWillSkip.
  ///
  /// In tr, this message translates to:
  /// **'Mükerrer kayıt • Atlanacak'**
  String get bulkPersonnelDuplicateWillSkip;

  /// No description provided for @bulkPersonnelRankRequired.
  ///
  /// In tr, this message translates to:
  /// **'Rütbe seçilmeli'**
  String get bulkPersonnelRankRequired;

  /// No description provided for @bulkPersonnelRemoveTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Listeden çıkar'**
  String get bulkPersonnelRemoveTooltip;

  /// No description provided for @bulkPersonnelIdentityDecisionLabel.
  ///
  /// In tr, this message translates to:
  /// **'Personel kimliği'**
  String get bulkPersonnelIdentityDecisionLabel;

  /// No description provided for @bulkPersonnelDecisionAuto.
  ///
  /// In tr, this message translates to:
  /// **'Karar seçin / aynı kayıt atlanır'**
  String get bulkPersonnelDecisionAuto;

  /// No description provided for @bulkPersonnelDecisionNew.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı bir kişi olarak ekle'**
  String get bulkPersonnelDecisionNew;

  /// No description provided for @bulkPersonnelDecisionSkip.
  ///
  /// In tr, this message translates to:
  /// **'Bu satırı atla'**
  String get bulkPersonnelDecisionSkip;

  /// No description provided for @bulkPersonnelDecisionUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Güncelle: #{id} • {rank} • {unit}{passiveSuffix}'**
  String bulkPersonnelDecisionUpdate(
      int id, String rank, String unit, String passiveSuffix);

  /// No description provided for @bulkPersonnelPassiveSuffix.
  ///
  /// In tr, this message translates to:
  /// **' • Pasif kalır'**
  String get bulkPersonnelPassiveSuffix;

  /// No description provided for @bulkPersonnelNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ad Soyad'**
  String get bulkPersonnelNameLabel;

  /// No description provided for @bulkPersonnelRankLabel.
  ///
  /// In tr, this message translates to:
  /// **'Rütbe'**
  String get bulkPersonnelRankLabel;

  /// No description provided for @bulkPersonnelUnitLabel.
  ///
  /// In tr, this message translates to:
  /// **'Birlik'**
  String get bulkPersonnelUnitLabel;

  /// No description provided for @bulkPersonnelSquadLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tim'**
  String get bulkPersonnelSquadLabel;

  /// No description provided for @bulkPersonnelPreviewAction.
  ///
  /// In tr, this message translates to:
  /// **'ÖNİZLE'**
  String get bulkPersonnelPreviewAction;

  /// No description provided for @bulkPersonnelSavingAction.
  ///
  /// In tr, this message translates to:
  /// **'KAYDEDİLİYOR'**
  String get bulkPersonnelSavingAction;

  /// No description provided for @bulkPersonnelSaveAction.
  ///
  /// In tr, this message translates to:
  /// **'KAYDET'**
  String get bulkPersonnelSaveAction;

  /// No description provided for @commonActions.
  ///
  /// In tr, this message translates to:
  /// **'İşlemler'**
  String get commonActions;

  /// No description provided for @commonErrorWithDetails.
  ///
  /// In tr, this message translates to:
  /// **'Hata: {error}'**
  String commonErrorWithDetails(String error);

  /// No description provided for @squadCommanderOptionalHint.
  ///
  /// In tr, this message translates to:
  /// **'İsteğe bağlı'**
  String get squadCommanderOptionalHint;

  /// No description provided for @bulkPersonnelErrorSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Personel aktarımı kaydedilemedi: {error}'**
  String bulkPersonnelErrorSaveFailed(String error);

  /// No description provided for @transferActivitiesNoOtherActivities.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinde başka faaliyet kartı bulunamadı.'**
  String transferActivitiesNoOtherActivities(String date);

  /// No description provided for @transferSquadAllAlreadyPresent.
  ///
  /// In tr, this message translates to:
  /// **'Tüm personel zaten hedef faaliyette mevcut, taşıma yapılmadı.'**
  String get transferSquadAllAlreadyPresent;

  /// No description provided for @activityArchiveOrderSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama kaydedilemedi.'**
  String get activityArchiveOrderSaveFailed;

  /// No description provided for @activityArchiveOrderResetFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama sıfırlanamadı.'**
  String get activityArchiveOrderResetFailed;

  /// No description provided for @activityArchiveDayActivityCount.
  ///
  /// In tr, this message translates to:
  /// **'{day} • {count} faaliyet'**
  String activityArchiveDayActivityCount(String day, int count);

  /// No description provided for @activityArchiveExportSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{date} • {count} Faaliyet{squadText}'**
  String activityArchiveExportSubtitle(
      String date, int count, String squadText);

  /// No description provided for @rosterSelectedCardsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kart eklenmedi.'**
  String get rosterSelectedCardsEmpty;

  /// No description provided for @rosterSelectedCardsRemoveTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Çıktıdan çıkar'**
  String get rosterSelectedCardsRemoveTooltip;

  /// No description provided for @collapsibleSquadCardWarningCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} uyarı'**
  String collapsibleSquadCardWarningCount(int count);

  /// No description provided for @archiveHeaderControlCenter.
  ///
  /// In tr, this message translates to:
  /// **'KONTROL MERKEZİ'**
  String get archiveHeaderControlCenter;

  /// No description provided for @archiveHeaderSquadArchive.
  ///
  /// In tr, this message translates to:
  /// **'TİM ARŞİVİ'**
  String get archiveHeaderSquadArchive;

  /// No description provided for @archiveHeaderRecordCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} Kayıt'**
  String archiveHeaderRecordCount(int count);

  /// No description provided for @archiveHeaderPendingCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} Bekliyor'**
  String archiveHeaderPendingCount(int count);

  /// No description provided for @archiveHeaderExportPrint.
  ///
  /// In tr, this message translates to:
  /// **'Dışa Aktar / Yazdır'**
  String get archiveHeaderExportPrint;

  /// No description provided for @archiveExportSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dışa Aktar ve Yazdır'**
  String get archiveExportSheetTitle;

  /// No description provided for @archiveExportSheetTimeRangeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Saat Aralığı (İsteğe Bağlı)'**
  String get archiveExportSheetTimeRangeLabel;

  /// No description provided for @archiveExportSheetTimeRangeHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: 06.00-08.00 veya 20.00-08.00'**
  String get archiveExportSheetTimeRangeHint;

  /// No description provided for @archiveExportSheetTimeRangeNote.
  ///
  /// In tr, this message translates to:
  /// **'Saat girmek istemiyorsanız boş bırakıp doğrudan aşağıdaki seçeneklerden birine basabilirsiniz.'**
  String get archiveExportSheetTimeRangeNote;

  /// No description provided for @archiveExportExcelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Excel Olarak Aktar (.xlsx)'**
  String get archiveExportExcelTitle;

  /// No description provided for @archiveExportExcelSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesap tabloları ve dijital arşiv için'**
  String get archiveExportExcelSubtitle;

  /// No description provided for @archiveExportPdfTitle.
  ///
  /// In tr, this message translates to:
  /// **'PDF Belgesi Paylaş'**
  String get archiveExportPdfTitle;

  /// No description provided for @archiveExportPdfSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Askeri formatta PDF oluşturur ve paylaşır'**
  String get archiveExportPdfSubtitle;

  /// No description provided for @archiveExportPrintTitle.
  ///
  /// In tr, this message translates to:
  /// **'Doğrudan Yazdır'**
  String get archiveExportPrintTitle;

  /// No description provided for @archiveExportPrintSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı yazıcıdan doğrudan çıktı alır'**
  String get archiveExportPrintSubtitle;

  /// No description provided for @archiveExportTextTitle.
  ///
  /// In tr, this message translates to:
  /// **'Metin Listesi Paylaş'**
  String get archiveExportTextTitle;

  /// No description provided for @archiveExportTextSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'WhatsApp/SMS için hizalı metin çıktısı'**
  String get archiveExportTextSubtitle;

  /// No description provided for @archivePreviousDayTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Önceki gün'**
  String get archivePreviousDayTooltip;

  /// No description provided for @archiveNextDayTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki gün'**
  String get archiveNextDayTooltip;

  /// No description provided for @archiveActivityCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} faaliyet'**
  String archiveActivityCount(int count);

  /// No description provided for @personnelPickerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel Seç'**
  String get personnelPickerTitle;

  /// No description provided for @personnelPickerSearchHintSingle.
  ///
  /// In tr, this message translates to:
  /// **'İsim, soyisim veya rütbe ara'**
  String get personnelPickerSearchHintSingle;

  /// No description provided for @personnelPickerSearchHintMulti.
  ///
  /// In tr, this message translates to:
  /// **'İsim, rütbe veya tim ara'**
  String get personnelPickerSearchHintMulti;

  /// No description provided for @personnelPickerAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get personnelPickerAll;

  /// No description provided for @personnelPickerSuggestedMatch.
  ///
  /// In tr, this message translates to:
  /// **'Önerilen Eşleşme'**
  String get personnelPickerSuggestedMatch;

  /// No description provided for @personnelPickerSelectedPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen Personel'**
  String get personnelPickerSelectedPersonnel;

  /// No description provided for @personnelPickerRecent.
  ///
  /// In tr, this message translates to:
  /// **'Son Seçilenler'**
  String get personnelPickerRecent;

  /// No description provided for @personnelPickerUnassignedTeam.
  ///
  /// In tr, this message translates to:
  /// **'Tim Dışı'**
  String get personnelPickerUnassignedTeam;

  /// No description provided for @personnelPickerUnknownTeam.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmeyen Tim'**
  String get personnelPickerUnknownTeam;

  /// No description provided for @personnelPickerTeamMemberCount.
  ///
  /// In tr, this message translates to:
  /// **'{teamName} — {count} kişi'**
  String personnelPickerTeamMemberCount(String teamName, int count);

  /// No description provided for @personnelPickerSelectedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kişi seçili'**
  String personnelPickerSelectedCount(int count);

  /// No description provided for @personnelPickerNoMorePersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Eklenebilecek personel kalmadı.'**
  String get personnelPickerNoMorePersonnel;

  /// No description provided for @personnelPickerRegisteredWithReason.
  ///
  /// In tr, this message translates to:
  /// **'{teamName} • Kayıtlı: {reason}'**
  String personnelPickerRegisteredWithReason(String teamName, String reason);

  /// No description provided for @personnelPickerNotFoundTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aramanızla eşleşen personel bulunamadı.'**
  String get personnelPickerNotFoundTitle;

  /// No description provided for @personnelPickerNotFoundSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir kayıt gerekiyorsa Personel Yönetimi ekranını kullanın.'**
  String get personnelPickerNotFoundSubtitle;

  /// No description provided for @activityExistingDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aynı faaliyet zaten var'**
  String get activityExistingDialogTitle;

  /// No description provided for @activityExistingDialogFound.
  ///
  /// In tr, this message translates to:
  /// **'“{activityName}” adlı {count} kayıt bulundu.'**
  String activityExistingDialogFound(String activityName, int count);

  /// No description provided for @activityExistingDialogToUpdate.
  ///
  /// In tr, this message translates to:
  /// **'Güncellenecek faaliyet'**
  String get activityExistingDialogToUpdate;

  /// No description provided for @activityExistingDialogFoundDate.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinde “{activityName}” adlı {count} kayıt bulundu.'**
  String activityExistingDialogFoundDate(
      String date, String activityName, int count);

  /// No description provided for @activityExistingDialogNewPersonnelToAdd.
  ///
  /// In tr, this message translates to:
  /// **'{count} yeni personel eklenecek'**
  String activityExistingDialogNewPersonnelToAdd(int count);

  /// No description provided for @activityExistingDialogAlreadyRegistered.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel zaten kayıtlı'**
  String activityExistingDialogAlreadyRegistered(int count);

  /// No description provided for @activityExistingDialogDifferentPersonnelCountNote.
  ///
  /// In tr, this message translates to:
  /// **'{count} personelin görev/not bilgisi farklı'**
  String activityExistingDialogDifferentPersonnelCountNote(int count);

  /// No description provided for @activityExistingDialogDifferentDutyNote.
  ///
  /// In tr, this message translates to:
  /// **'görev/not bilgisi farklı'**
  String get activityExistingDialogDifferentDutyNote;

  /// No description provided for @activityExistingDialogUpdateDifferent.
  ///
  /// In tr, this message translates to:
  /// **'Farklı görev/not bilgilerini güncelle'**
  String get activityExistingDialogUpdateDifferent;

  /// No description provided for @activityExistingDialogKeepIfUnselected.
  ///
  /// In tr, this message translates to:
  /// **'Seçilmezse mevcut bilgiler korunur.'**
  String get activityExistingDialogKeepIfUnselected;

  /// No description provided for @activityExistingDialogCreateNew.
  ///
  /// In tr, this message translates to:
  /// **'YENİ FAALİYET OLUŞTUR'**
  String get activityExistingDialogCreateNew;

  /// No description provided for @activityExistingDialogAddToExisting.
  ///
  /// In tr, this message translates to:
  /// **'MEVCUDA EKLE'**
  String get activityExistingDialogAddToExisting;

  /// No description provided for @activityBatchDutyResetDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görevler sıfırlansın mı?'**
  String get activityBatchDutyResetDialogTitle;

  /// No description provided for @activityBatchDutyResetDialogDesc.
  ///
  /// In tr, this message translates to:
  /// **'{squadName} timindeki tüm görev seçimleri kaldırılacak.'**
  String activityBatchDutyResetDialogDesc(String squadName);

  /// No description provided for @activityBatchDutyAssignTitle.
  ///
  /// In tr, this message translates to:
  /// **'Toplu görev ata'**
  String get activityBatchDutyAssignTitle;

  /// No description provided for @activityBatchDutyAssignSquadDesc.
  ///
  /// In tr, this message translates to:
  /// **'{squadName} timindeki tüm personele uygulanır'**
  String activityBatchDutyAssignSquadDesc(String squadName);

  /// No description provided for @activityBatchDutyResetActionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görevleri sıfırla'**
  String get activityBatchDutyResetActionTitle;

  /// No description provided for @activityBatchDutyResetActionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Timdeki tüm görev seçimlerini kaldır'**
  String get activityBatchDutyResetActionSubtitle;

  /// No description provided for @activityBatchDutyAssignSquadTooltip.
  ///
  /// In tr, this message translates to:
  /// **'{squadName} timine toplu görev ata'**
  String activityBatchDutyAssignSquadTooltip(String squadName);

  /// No description provided for @activityPersonnelCountBadge.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel'**
  String activityPersonnelCountBadge(int count);

  /// No description provided for @activitySelectedPersonnelEditHint.
  ///
  /// In tr, this message translates to:
  /// **'Bir personele farklı görev veya not vermek için adına dokunun.'**
  String get activitySelectedPersonnelEditHint;

  /// No description provided for @activityPersonnelSelectionEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Aramaya uygun personel bulunamadı.'**
  String get activityPersonnelSelectionEmpty;

  /// No description provided for @activityFormSelectActivityPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet seçin'**
  String get activityFormSelectActivityPrompt;

  /// No description provided for @activityFormSelectActivityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Seç'**
  String get activityFormSelectActivityTitle;

  /// No description provided for @activityFormActivityNameTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet adı'**
  String get activityFormActivityNameTitle;

  /// No description provided for @activityFormActivityNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet adını yazın'**
  String get activityFormActivityNameHint;

  /// No description provided for @activityFormActivityNameRequired.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet adı zorunludur'**
  String get activityFormActivityNameRequired;

  /// No description provided for @activityFormSelectedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Seçilenler ({count})'**
  String activityFormSelectedBadge(int count);

  /// No description provided for @activityFormEditDutyLabel.
  ///
  /// In tr, this message translates to:
  /// **'{name} görevini düzenle'**
  String activityFormEditDutyLabel(String name);

  /// No description provided for @activityFormRemoveSelectionTooltip.
  ///
  /// In tr, this message translates to:
  /// **'{name} seçimini kaldır'**
  String activityFormRemoveSelectionTooltip(String name);

  /// No description provided for @activityAssignmentPreviewError.
  ///
  /// In tr, this message translates to:
  /// **'Görevlendirme kaydedilemedi: {error}'**
  String activityAssignmentPreviewError(String error);

  /// No description provided for @activityAssignmentPreviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görevlendirme Önizlemesi'**
  String get activityAssignmentPreviewTitle;

  /// No description provided for @activityAssignmentBackAndEdit.
  ///
  /// In tr, this message translates to:
  /// **'Geri dön ve düzelt'**
  String get activityAssignmentBackAndEdit;

  /// No description provided for @activityAssignmentConflictWarning.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel mevcut görev, izin veya rapor çakışması nedeniyle kaydedilmeyecek.'**
  String activityAssignmentConflictWarning(int count);

  /// No description provided for @activityAssignmentTeamSummary.
  ///
  /// In tr, this message translates to:
  /// **'{teamName} • {count} kişi • {summary}'**
  String activityAssignmentTeamSummary(
      String teamName, int count, String summary);

  /// No description provided for @activityAssignmentPendingApproval.
  ///
  /// In tr, this message translates to:
  /// **'Admin onayı bekleyecek'**
  String get activityAssignmentPendingApproval;

  /// No description provided for @activityFormTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Çizelgesi'**
  String get activityFormTitle;

  /// No description provided for @activityFormBulkPasteTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Toplu metin yapıştır'**
  String get activityFormBulkPasteTooltip;

  /// No description provided for @activityFormSquadError.
  ///
  /// In tr, this message translates to:
  /// **'Tim verileri alınamadı: {error}'**
  String activityFormSquadError(String error);

  /// No description provided for @activityFormPersonnelLoadError.
  ///
  /// In tr, this message translates to:
  /// **'Personel yüklenemedi: {error}'**
  String activityFormPersonnelLoadError(String error);

  /// No description provided for @activityFormNoSquadWarning.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir time atanmadınız. Lütfen yöneticinizle iletişime geçin.'**
  String get activityFormNoSquadWarning;

  /// No description provided for @activityFormNoPersonnelWarning.
  ///
  /// In tr, this message translates to:
  /// **'Görevlendirilecek kayıtlı personel bulunamadı.'**
  String get activityFormNoPersonnelWarning;

  /// No description provided for @activityFormPreviewAndSave.
  ///
  /// In tr, this message translates to:
  /// **'Önizle ve Kaydet ({count})'**
  String activityFormPreviewAndSave(int count);

  /// No description provided for @activityFormPreviewAndSend.
  ///
  /// In tr, this message translates to:
  /// **'Önizle ve Onaya Gönder ({count})'**
  String activityFormPreviewAndSend(int count);

  /// No description provided for @activityFormDiscardChangesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikler silinsin mi?'**
  String get activityFormDiscardChangesTitle;

  /// No description provided for @activityFormDiscardChangesMessage.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiğiniz personel ve faaliyet bilgileri kaydedilmedi.'**
  String get activityFormDiscardChangesMessage;

  /// No description provided for @activityFormCompletePersonnelSelection.
  ///
  /// In tr, this message translates to:
  /// **'Personel seçimini tamamlayın'**
  String get activityFormCompletePersonnelSelection;

  /// No description provided for @activityFormCompleteActivityInfo.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet bilgilerini tamamlayın'**
  String get activityFormCompleteActivityInfo;

  /// No description provided for @activityFormSelectAtLeastOneDuty.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen en az bir personel için görev seçiniz.'**
  String get activityFormSelectAtLeastOneDuty;

  /// No description provided for @activityFormPreviewPrepareError.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme hazırlanamadı: {error}'**
  String activityFormPreviewPrepareError(String error);

  /// No description provided for @activityFormSavedAdminPending.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Kaydedildi! Admin onayına gönderildi.'**
  String get activityFormSavedAdminPending;

  /// No description provided for @activityFormSavedConflictChecked.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Çizelgesi Kaydedildi & Çakışma Denetimi Yapıldı!'**
  String get activityFormSavedConflictChecked;

  /// No description provided for @activityFormMergedSummary.
  ///
  /// In tr, this message translates to:
  /// **'{updated} güncellendi, {skipped} kayıt korundu.'**
  String activityFormMergedSummary(int updated, int skipped);

  /// No description provided for @activityFormBulkImportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Toplu metin içe aktar'**
  String get activityFormBulkImportTitle;

  /// No description provided for @activityFormBulkImportSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Birden fazla faaliyet ve personel kaydını panodaki metinden hızlıca oluşturun.'**
  String get activityFormBulkImportSubtitle;

  /// No description provided for @activityFormBulkImportPasteAction.
  ///
  /// In tr, this message translates to:
  /// **'Metni yapıştır'**
  String get activityFormBulkImportPasteAction;

  /// No description provided for @rosterOutputRecordsChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlar değişti. Önizlemeyi yeniden açın.'**
  String get rosterOutputRecordsChangedError;

  /// No description provided for @rosterOutputSignedOutput.
  ///
  /// In tr, this message translates to:
  /// **'{date} • {count} personel • İmzalı çıktı'**
  String rosterOutputSignedOutput(String date, int count);

  /// No description provided for @rosterOutputSelectedCardsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen Kartlar'**
  String get rosterOutputSelectedCardsTitle;

  /// No description provided for @rosterOutputPreviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birleşik Çıktı'**
  String get rosterOutputPreviewTitle;

  /// No description provided for @rosterPreviewPeopleLabel.
  ///
  /// In tr, this message translates to:
  /// **'kişi'**
  String get rosterPreviewPeopleLabel;

  /// No description provided for @rosterPreviewCardsSelectedLabel.
  ///
  /// In tr, this message translates to:
  /// **'kart seçili'**
  String get rosterPreviewCardsSelectedLabel;

  /// No description provided for @rosterPreviewSelectedCards.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen kartlar'**
  String get rosterPreviewSelectedCards;

  /// No description provided for @rosterPreviewPeopleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel listesi'**
  String get rosterPreviewPeopleTitle;

  /// No description provided for @rosterPreviewSignersTitle.
  ///
  /// In tr, this message translates to:
  /// **'İmzalar'**
  String get rosterPreviewSignersTitle;

  /// No description provided for @rosterPreviewShowAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü gör'**
  String get rosterPreviewShowAll;

  /// No description provided for @rosterPreviewShowLess.
  ///
  /// In tr, this message translates to:
  /// **'Daha az göster'**
  String get rosterPreviewShowLess;

  /// No description provided for @rosterRuleMonthTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aylık matris · {month}'**
  String rosterRuleMonthTitle(String month);

  /// No description provided for @rosterRuleDescription.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen güne kadar 20 X\'i aşanlar hariç'**
  String get rosterRuleDescription;

  /// No description provided for @rosterRulePreviewSummary.
  ///
  /// In tr, this message translates to:
  /// **'{excluded} kişi hariç · {included} kişi çıktıda'**
  String rosterRulePreviewSummary(int excluded, int included);

  /// No description provided for @rosterRuleIncludedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kişi çıktıda'**
  String rosterRuleIncludedCount(int count);

  /// No description provided for @rosterRuleIncludedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıktıdaki personel ({count})'**
  String rosterRuleIncludedTitle(int count);

  /// No description provided for @rosterRuleExcludedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kişi hariç'**
  String rosterRuleExcludedCount(int count);

  /// No description provided for @rosterRuleEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Kurala uyan personel kalmadı.'**
  String get rosterRuleEmpty;

  /// No description provided for @rosterRulePreviewAction.
  ///
  /// In tr, this message translates to:
  /// **'Kurallı çıktıyı önizle'**
  String get rosterRulePreviewAction;

  /// No description provided for @rosterRuleRefreshAction.
  ///
  /// In tr, this message translates to:
  /// **'Listeyi yenile'**
  String get rosterRuleRefreshAction;

  /// No description provided for @rosterRuleExportAction.
  ///
  /// In tr, this message translates to:
  /// **'Kurallı Çıktı Al'**
  String get rosterRuleExportAction;

  /// No description provided for @rosterRuleBackToNormal.
  ///
  /// In tr, this message translates to:
  /// **'Normal listeye dön'**
  String get rosterRuleBackToNormal;

  /// No description provided for @rosterRulePeopleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kurallı personel listesi'**
  String get rosterRulePeopleTitle;

  /// No description provided for @rosterRuleExcludedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıktıya alınmayanlar ({count})'**
  String rosterRuleExcludedTitle(int count);

  /// No description provided for @rosterRuleExcludedHint.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen güne kadar 20 X\'i aşanlar'**
  String get rosterRuleExcludedHint;

  /// No description provided for @rosterRuleExcludedDayCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün X'**
  String rosterRuleExcludedDayCount(int count);

  /// No description provided for @rosterOutputPreviewDeduplicationNote.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel • Her kişi bir kez • Toplam baskıda gösterilmez'**
  String rosterOutputPreviewDeduplicationNote(int count);

  /// No description provided for @rosterOutputPreparing.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı hazırlanıyor…'**
  String get rosterOutputPreparing;

  /// No description provided for @rosterOutputGetOutput.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı Al'**
  String get rosterOutputGetOutput;

  /// No description provided for @rosterOutputGetRankOrderedOutput.
  ///
  /// In tr, this message translates to:
  /// **'Rütbe Sırasıyla Çıktı Al'**
  String get rosterOutputGetRankOrderedOutput;

  /// No description provided for @rosterOutputExportError.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarılamadı: {error}'**
  String rosterOutputExportError(String error);

  /// No description provided for @activityFormSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Personel veya birlik ara...'**
  String get activityFormSearchHint;

  /// No description provided for @activityFormFilterAll.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi'**
  String get activityFormFilterAll;

  /// No description provided for @activityFormFilterUnassigned.
  ///
  /// In tr, this message translates to:
  /// **'Atanmayanlar'**
  String get activityFormFilterUnassigned;

  /// No description provided for @activityNoteAdded.
  ///
  /// In tr, this message translates to:
  /// **'Not eklendi'**
  String get activityNoteAdded;

  /// No description provided for @activitySquadCountBadge.
  ///
  /// In tr, this message translates to:
  /// **'{count} tim'**
  String activitySquadCountBadge(int count);

  /// No description provided for @activityAssignmentWillNotBeSaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilmeyecek'**
  String get activityAssignmentWillNotBeSaved;

  /// No description provided for @activityAssignmentWillBeSaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilecek'**
  String get activityAssignmentWillBeSaved;

  /// No description provided for @activityFormContinueButton.
  ///
  /// In tr, this message translates to:
  /// **'Devam ({count})'**
  String activityFormContinueButton(int count);

  /// No description provided for @commonExit.
  ///
  /// In tr, this message translates to:
  /// **'Çık'**
  String get commonExit;

  /// No description provided for @commonContinueRunning.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get commonContinueRunning;

  /// No description provided for @activityFormMergeDetailedSummary.
  ///
  /// In tr, this message translates to:
  /// **'{added} personel eklendi, {updated} güncellendi, {skipped} kayıt korundu.'**
  String activityFormMergeDetailedSummary(int added, int updated, int skipped);

  /// No description provided for @authSessionFailed.
  ///
  /// In tr, this message translates to:
  /// **'Oturum doğrulanamadı.'**
  String get authSessionFailed;

  /// No description provided for @authTeamPermissionExpired.
  ///
  /// In tr, this message translates to:
  /// **'Tim yetkiniz sona erdi.'**
  String get authTeamPermissionExpired;

  /// No description provided for @activityDetailUnknownSquadHistory.
  ///
  /// In tr, this message translates to:
  /// **'Tim geçmişi bilinmiyor'**
  String get activityDetailUnknownSquadHistory;

  /// No description provided for @activityDetailAddPersonnelButton.
  ///
  /// In tr, this message translates to:
  /// **'+ Personel Ekle'**
  String get activityDetailAddPersonnelButton;

  /// No description provided for @activityDetailAddSingleOption.
  ///
  /// In tr, this message translates to:
  /// **'Personel Seçerek Ekle'**
  String get activityDetailAddSingleOption;

  /// No description provided for @activityDetailAddSingleOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir veya birden fazla personel seçin'**
  String get activityDetailAddSingleOptionSubtitle;

  /// No description provided for @activityDetailAddBulkOption.
  ///
  /// In tr, this message translates to:
  /// **'Metinden Toplu Ekle'**
  String get activityDetailAddBulkOption;

  /// No description provided for @activityDetailAddBulkOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Listeyi tam önizleme ve hata kontrolüyle aktar'**
  String get activityDetailAddBulkOptionSubtitle;

  /// No description provided for @activityDetailAddImageOption.
  ///
  /// In tr, this message translates to:
  /// **'Görselden Toplu Ekle'**
  String get activityDetailAddImageOption;

  /// No description provided for @activityDetailAddImageOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel listesini görselden okuyup bu karta ekle'**
  String get activityDetailAddImageOptionSubtitle;

  /// No description provided for @activityDetailImagePlatformWarning.
  ///
  /// In tr, this message translates to:
  /// **'Görselden aktarım Android ve iOS cihazlarda kullanılabilir.'**
  String get activityDetailImagePlatformWarning;

  /// No description provided for @activityDetailImageReadError.
  ///
  /// In tr, this message translates to:
  /// **'Görsel okunamadı: {error}'**
  String activityDetailImageReadError(String error);

  /// No description provided for @activityDetailPersonnelAdded.
  ///
  /// In tr, this message translates to:
  /// **'Personel faaliyete eklendi.'**
  String get activityDetailPersonnelAdded;

  /// No description provided for @activityDetailPersonnelAddedAdminPending.
  ///
  /// In tr, this message translates to:
  /// **'Personel eklendi, Admin onayına gönderildi.'**
  String get activityDetailPersonnelAddedAdminPending;

  /// No description provided for @activityDetailExportTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Bu Faaliyeti Dışa Aktar'**
  String get activityDetailExportTooltip;

  /// No description provided for @activityDetailExportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dışa Aktar'**
  String get activityDetailExportTitle;

  /// No description provided for @activityDetailExportSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet listesini paylaş veya yazdır'**
  String get activityDetailExportSubtitle;

  /// No description provided for @activityDetailCombineOutputTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kartları Birleştir ve Çıktı Al'**
  String get activityDetailCombineOutputTitle;

  /// No description provided for @activityDetailCombineOutputSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Aynı gün ve önceki gün kartlarını imzalı çıktıda birleştir'**
  String get activityDetailCombineOutputSubtitle;

  /// No description provided for @activityDetailExportExcel.
  ///
  /// In tr, this message translates to:
  /// **'Excel’e aktar'**
  String get activityDetailExportExcel;

  /// No description provided for @activityDetailExportExcelSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesap tablosu olarak paylaş'**
  String get activityDetailExportExcelSubtitle;

  /// No description provided for @activityDetailExportPdf.
  ///
  /// In tr, this message translates to:
  /// **'PDF / Yazdır'**
  String get activityDetailExportPdf;

  /// No description provided for @activityDetailExportPdfSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'PDF oluştur veya doğrudan yazdır'**
  String get activityDetailExportPdfSubtitle;

  /// No description provided for @activityDetailExportText.
  ///
  /// In tr, this message translates to:
  /// **'Metin olarak paylaş'**
  String get activityDetailExportText;

  /// No description provided for @activityDetailExportTextSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlaşma uygulamaları için hazırla'**
  String get activityDetailExportTextSubtitle;

  /// No description provided for @activityDetailNoPersonnelAssigned.
  ///
  /// In tr, this message translates to:
  /// **'Bu faaliyette görevlendirilmiş personel bulunmuyor.'**
  String get activityDetailNoPersonnelAssigned;

  /// No description provided for @activityDetailNoPrintablePersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen timlerde yazdırılabilir personel bulunamadı.'**
  String get activityDetailNoPrintablePersonnel;

  /// No description provided for @activityDetailOutSquad.
  ///
  /// In tr, this message translates to:
  /// **'Tim Dışı'**
  String get activityDetailOutSquad;

  /// No description provided for @activityDetailUnknownSquad.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmeyen Tim'**
  String get activityDetailUnknownSquad;

  /// No description provided for @activityDetailDeleteSquadsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Timleri Faaliyetten Sil'**
  String get activityDetailDeleteSquadsTitle;

  /// No description provided for @activityDetailDeleteSquadsConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{teamNames} timlerindeki {count} personel bu faaliyetten çıkarılacaktır. Emin misiniz?'**
  String activityDetailDeleteSquadsConfirm(String teamNames, int count);

  /// No description provided for @activityDetailDeleteSquadsAction.
  ///
  /// In tr, this message translates to:
  /// **'TİMLERİ SİL'**
  String get activityDetailDeleteSquadsAction;

  /// No description provided for @activityDetailPersonnelRemovedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel faaliyetten çıkarıldı.'**
  String activityDetailPersonnelRemovedCount(int count);

  /// No description provided for @activityDetailDutyPending.
  ///
  /// In tr, this message translates to:
  /// **'{duty} • BEKLİYOR'**
  String activityDetailDutyPending(String duty);

  /// No description provided for @activityDetailNoteLabel.
  ///
  /// In tr, this message translates to:
  /// **'Not: {note}'**
  String activityDetailNoteLabel(String note);

  /// No description provided for @commonApproveTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get commonApproveTooltip;

  /// No description provided for @commonRejectTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get commonRejectTooltip;

  /// No description provided for @activityDetailApproveBlocked.
  ///
  /// In tr, this message translates to:
  /// **'Onaylanamadı: {reason}'**
  String activityDetailApproveBlocked(String reason);

  /// No description provided for @commonActionsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'İşlemler'**
  String get commonActionsTooltip;

  /// No description provided for @activityDetailDutyUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Görev güncellendi.'**
  String get activityDetailDutyUpdated;

  /// No description provided for @activityDetailDutyUpdatePending.
  ///
  /// In tr, this message translates to:
  /// **'Görev değişikliği kaydedildi, Admin onayına gönderildi.'**
  String get activityDetailDutyUpdatePending;

  /// No description provided for @activityDetailRemovePersonnelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personeli Görevden Çıkar'**
  String get activityDetailRemovePersonnelTitle;

  /// No description provided for @activityDetailRemovePersonnelConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{name} adlı personel {activity} faaliyetinden çıkarılacaktır. Emin misiniz?'**
  String activityDetailRemovePersonnelConfirm(String name, String activity);

  /// No description provided for @activityDetailRemoveAction.
  ///
  /// In tr, this message translates to:
  /// **'ÇIKAR'**
  String get activityDetailRemoveAction;

  /// No description provided for @activityDetailPersonnelRemoved.
  ///
  /// In tr, this message translates to:
  /// **'{name} faaliyetten çıkarıldı.'**
  String activityDetailPersonnelRemoved(String name);

  /// No description provided for @activityDetailAssignmentActions.
  ///
  /// In tr, this message translates to:
  /// **'Atama İşlemleri'**
  String get activityDetailAssignmentActions;

  /// No description provided for @activityDetailEditDutySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev veya izin bilgisini değiştir'**
  String get activityDetailEditDutySubtitle;

  /// No description provided for @activityDetailTransferCard.
  ///
  /// In tr, this message translates to:
  /// **'Başka karta taşı'**
  String get activityDetailTransferCard;

  /// No description provided for @activityDetailTransferCardSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Personeli farklı faaliyete aktar'**
  String get activityDetailTransferCardSubtitle;

  /// No description provided for @activityDetailRemoveFromActivity.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyetten çıkar'**
  String get activityDetailRemoveFromActivity;

  /// No description provided for @activityDetailRemoveFromActivitySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Personelin bu atamasını kaldır'**
  String get activityDetailRemoveFromActivitySubtitle;

  /// No description provided for @activitySelectedSquadCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} tim seçildi'**
  String activitySelectedSquadCount(int count);

  /// No description provided for @commonPrint.
  ///
  /// In tr, this message translates to:
  /// **'Yazdır'**
  String get commonPrint;

  /// No description provided for @activityDeleteSelectedSquadsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen timleri faaliyetten sil'**
  String get activityDeleteSelectedSquadsTooltip;

  /// No description provided for @activitySquadCardTitle.
  ///
  /// In tr, this message translates to:
  /// **'{teamName} — {count} kişi'**
  String activitySquadCardTitle(String teamName, int count);

  /// No description provided for @activityTransferSquadTooltip.
  ///
  /// In tr, this message translates to:
  /// **'{teamName} timini başka karta taşı'**
  String activityTransferSquadTooltip(String teamName);

  /// No description provided for @activityDutyPickerTitleForPerson.
  ///
  /// In tr, this message translates to:
  /// **'{name} için görev'**
  String activityDutyPickerTitleForPerson(String name);

  /// No description provided for @bulkImportKeepAuditTextTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ham metni yerel denetim kaydında sakla'**
  String get bulkImportKeepAuditTextTitle;

  /// No description provided for @bulkImportSaveActivitiesButton.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyetleri Kaydet'**
  String get bulkImportSaveActivitiesButton;

  /// No description provided for @bulkImportOptionalReviewsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} isteğe bağlı inceleme'**
  String bulkImportOptionalReviewsCount(int count);

  /// No description provided for @bulkImportConfirmAllAction.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü Onayla'**
  String get bulkImportConfirmAllAction;

  /// No description provided for @bulkImportConfirmAction.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get bulkImportConfirmAction;

  /// No description provided for @bulkImportNoCardsHint.
  ///
  /// In tr, this message translates to:
  /// **'Yapıştır adımına dönüp mesajı yapıştırın.'**
  String get bulkImportNoCardsHint;

  /// No description provided for @bulkImportProceedToSaveStep.
  ///
  /// In tr, this message translates to:
  /// **'Kaydetme Adımına Geç'**
  String get bulkImportProceedToSaveStep;

  /// No description provided for @bulkImportSaveSummarySub.
  ///
  /// In tr, this message translates to:
  /// **'{blockCount} blok -> {dayCount} günlük faaliyet'**
  String bulkImportSaveSummarySub(int blockCount, int dayCount);

  /// No description provided for @bulkImportSaveWithCardCount.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyetleri Kaydet ({count} Kart)'**
  String bulkImportSaveWithCardCount(int count);

  /// No description provided for @bulkImportActionsRemainingToSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydetmek için {count} işlem kaldı'**
  String bulkImportActionsRemainingToSave(int count);

  /// No description provided for @bulkImportUnresolvedIssuesError.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen önce çözülmemiş kart sorunlarını (tarih, tim veya görev türü) tamamlayın.'**
  String get bulkImportUnresolvedIssuesError;

  /// No description provided for @bulkImportClearPreviewConfirmDesc.
  ///
  /// In tr, this message translates to:
  /// **'Oluşturulan tüm kartlar ve ayrıştırma uyarıları kaldırılacak.'**
  String get bulkImportClearPreviewConfirmDesc;

  /// No description provided for @bulkImportPersonnelAddedAndMatched.
  ///
  /// In tr, this message translates to:
  /// **'{rank} {name} veritabanına ({timName}) eklendi ve eşleştirildi.'**
  String bulkImportPersonnelAddedAndMatched(
      String rank, String name, String timName);

  /// No description provided for @bulkImportIssueEmptyBlock.
  ///
  /// In tr, this message translates to:
  /// **'Kart #{number}: Personel bulunamadı.'**
  String bulkImportIssueEmptyBlock(int number);

  /// No description provided for @bulkImportIssueMissingDate.
  ///
  /// In tr, this message translates to:
  /// **'Kart #{number}: Bu personel grubu için geçerli bir tarih bulunamadı.'**
  String bulkImportIssueMissingDate(int number);

  /// No description provided for @bulkImportIssueUnknownTeam.
  ///
  /// In tr, this message translates to:
  /// **'Kart #{number}: Takım/tim adı belirtilmedi.'**
  String bulkImportIssueUnknownTeam(int number);

  /// No description provided for @bulkImportIssueUnknownActivity.
  ///
  /// In tr, this message translates to:
  /// **'Kart #{number}: Görev türü tanınamadı.'**
  String bulkImportIssueUnknownActivity(int number);

  /// No description provided for @bulkImportIssueUnmatchedPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'{rank} {name} için personel seçimi yapılmadı.'**
  String bulkImportIssueUnmatchedPersonnel(String rank, String name);

  /// No description provided for @bulkImportMobileSummaryReady.
  ///
  /// In tr, this message translates to:
  /// **'{cardCount} kart • {personnelCount} personel • Hazır'**
  String bulkImportMobileSummaryReady(int cardCount, int personnelCount);

  /// No description provided for @bulkImportMobileSummaryErrors.
  ///
  /// In tr, this message translates to:
  /// **'{cardCount} kart • {personnelCount} personel • {count} hata'**
  String bulkImportMobileSummaryErrors(
      int cardCount, int personnelCount, int count);

  /// No description provided for @bulkImportMobileSummaryReviews.
  ///
  /// In tr, this message translates to:
  /// **'{cardCount} kart • {personnelCount} personel • {count} inceleme'**
  String bulkImportMobileSummaryReviews(
      int cardCount, int personnelCount, int count);

  /// No description provided for @cancelSelectionTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Seçimi İptal Et'**
  String get cancelSelectionTooltip;

  /// No description provided for @bulkImportRegisteredTeamLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kayitli tim: {team}'**
  String bulkImportRegisteredTeamLabel(String team);

  /// No description provided for @bulkImportListTeamLabel.
  ///
  /// In tr, this message translates to:
  /// **'Liste timi: {team}'**
  String bulkImportListTeamLabel(String team);

  /// No description provided for @bulkImportNoTeamSpecified.
  ///
  /// In tr, this message translates to:
  /// **'Tim belirtilmedi'**
  String get bulkImportNoTeamSpecified;

  /// No description provided for @commonChange.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get commonChange;

  /// No description provided for @bulkImportSelectPersonnelButton.
  ///
  /// In tr, this message translates to:
  /// **'Personel Seç'**
  String get bulkImportSelectPersonnelButton;

  /// No description provided for @bulkImportAddToTeamAction.
  ///
  /// In tr, this message translates to:
  /// **'+ {team} Ekle'**
  String bulkImportAddToTeamAction(String team);

  /// No description provided for @bulkImportAliasDeleteConfirm.
  ///
  /// In tr, this message translates to:
  /// **'\'{alias}\' ➔ \'{target}\' öğrenilmiş takma ad eşleşmesi silinsin mi?'**
  String bulkImportAliasDeleteConfirm(String alias, String target);

  /// No description provided for @bulkImportAliasDeletedMessage.
  ///
  /// In tr, this message translates to:
  /// **'\'{alias}\' hafızadan silindi.'**
  String bulkImportAliasDeletedMessage(String alias);

  /// No description provided for @bulkImportLearnedAliasCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} Öğrenilmiş İsim Takma Adı'**
  String bulkImportLearnedAliasCount(int count);

  /// No description provided for @bulkImportSearchAliasShortHint.
  ///
  /// In tr, this message translates to:
  /// **'Yazım veya personel adı ara'**
  String get bulkImportSearchAliasShortHint;

  /// No description provided for @bulkImportSearchAliasHint.
  ///
  /// In tr, this message translates to:
  /// **'Metindeki yazım veya personel adıyla ara...'**
  String get bulkImportSearchAliasHint;

  /// No description provided for @bulkImportNoMatchingAliasFound.
  ///
  /// In tr, this message translates to:
  /// **'Aramanıza uygun takma ad bulunamadı.'**
  String get bulkImportNoMatchingAliasFound;

  /// No description provided for @bulkImportNoLearnedAliasesDesc.
  ///
  /// In tr, this message translates to:
  /// **'Henüz öğrenilmiş bir takma ad bulunmuyor.\nToplu aktarımlarda onayladığınız eşleşmeler otomatik hafızaya alınır.'**
  String get bulkImportNoLearnedAliasesDesc;

  /// No description provided for @bulkImportMatchedPersonnelLabel.
  ///
  /// In tr, this message translates to:
  /// **'Eşleştiği personel'**
  String get bulkImportMatchedPersonnelLabel;

  /// No description provided for @bulkImportUnassignedPersonnelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Timsiz / Diğer Personeller'**
  String get bulkImportUnassignedPersonnelTitle;

  /// No description provided for @bulkImportCustomTeamOption.
  ///
  /// In tr, this message translates to:
  /// **'DİĞER (Elle Yaz...)'**
  String get bulkImportCustomTeamOption;

  /// No description provided for @authPasswordPolicyMinLength.
  ///
  /// In tr, this message translates to:
  /// **'Parola en az {count} karakter olmalıdır.'**
  String authPasswordPolicyMinLength(int count);

  /// No description provided for @dashboardImageReadError.
  ///
  /// In tr, this message translates to:
  /// **'Görsel okunamadı: {error}'**
  String dashboardImageReadError(String error);

  /// No description provided for @settingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// No description provided for @commonUser.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı'**
  String get commonUser;

  /// No description provided for @authUnsupportedRole.
  ///
  /// In tr, this message translates to:
  /// **'Desteklenmeyen kullanıcı rolü: {role}'**
  String authUnsupportedRole(String role);

  /// No description provided for @commonSessionNotVerified.
  ///
  /// In tr, this message translates to:
  /// **'Oturum doğrulanamadı.'**
  String get commonSessionNotVerified;

  /// No description provided for @conflictConflictingRecord.
  ///
  /// In tr, this message translates to:
  /// **'Çakışan kayıt'**
  String get conflictConflictingRecord;

  /// No description provided for @conflictAnotherActivityExists.
  ///
  /// In tr, this message translates to:
  /// **'Bu tarihte başka bir faaliyet kaydı bulunuyor.'**
  String get conflictAnotherActivityExists;

  /// No description provided for @matrixSelectDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih Seçin'**
  String get matrixSelectDate;

  /// No description provided for @matrixEmpty.
  ///
  /// In tr, this message translates to:
  /// **', boş'**
  String get matrixEmpty;

  /// No description provided for @matrixDayNumber.
  ///
  /// In tr, this message translates to:
  /// **'{day}. gün{status}'**
  String matrixDayNumber(int day, String status);

  /// No description provided for @matrixSearchPersonnelResult.
  ///
  /// In tr, this message translates to:
  /// **'“{query}” · {visible}/{total} kişi'**
  String matrixSearchPersonnelResult(String query, int visible, int total);

  /// No description provided for @matrixNoAuthorizedRecordsForExport.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarılacak yetkili kayıt bulunamadı.'**
  String get matrixNoAuthorizedRecordsForExport;

  /// No description provided for @matrixTeamDutyCalendarTitle.
  ///
  /// In tr, this message translates to:
  /// **'{team} Görev Takvimi'**
  String matrixTeamDutyCalendarTitle(String team);

  /// No description provided for @matrixMonthlyOperationalView.
  ///
  /// In tr, this message translates to:
  /// **'{year} / {month} Ayı Operasyonel Görünüm'**
  String matrixMonthlyOperationalView(int year, String month);

  /// No description provided for @matrixMonthlyDailyDistribution.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Günlük Dağılım'**
  String get matrixMonthlyDailyDistribution;

  /// No description provided for @matrixClickDayForDetails.
  ///
  /// In tr, this message translates to:
  /// **'Detaylar için güne tıklayın'**
  String get matrixClickDayForDetails;

  /// No description provided for @matrixDutyDay.
  ///
  /// In tr, this message translates to:
  /// **'Görevli Gün'**
  String get matrixDutyDay;

  /// No description provided for @matrixDutyDayCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} Gün'**
  String matrixDutyDayCount(int count);

  /// No description provided for @matrixActivePersonnelCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} Kişi'**
  String matrixActivePersonnelCount(int count);

  /// No description provided for @matrixPersonnelDayRatio.
  ///
  /// In tr, this message translates to:
  /// **'Personel-gün oranı'**
  String get matrixPersonnelDayRatio;

  /// No description provided for @matrixUnknownSquadAssignmentsNotice.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay tim geçmişi bilinmeyen {count} eski atama var; tim hesabına katılmadı.'**
  String matrixUnknownSquadAssignmentsNotice(int count);

  /// No description provided for @matrixNoDutyPersonnelOnDate.
  ///
  /// In tr, this message translates to:
  /// **'Bu tarihte görevli personel kaydı bulunmuyor.'**
  String get matrixNoDutyPersonnelOnDate;

  /// No description provided for @matrixApprovedStatus.
  ///
  /// In tr, this message translates to:
  /// **'Onaylı'**
  String get matrixApprovedStatus;

  /// No description provided for @matrixContinuingFromPreviousDay.
  ///
  /// In tr, this message translates to:
  /// **'Önceki günden devam eden {count} kişi'**
  String matrixContinuingFromPreviousDay(int count);

  /// No description provided for @temgundrapOutputPrepareError.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı hazırlanamadı: {error}'**
  String temgundrapOutputPrepareError(String error);

  /// No description provided for @temgundrapPreviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'TEMGÜNDRAP Önizleme'**
  String get temgundrapPreviewTitle;

  /// No description provided for @temgundrapSharePdfAction.
  ///
  /// In tr, this message translates to:
  /// **'PDF Paylaş'**
  String get temgundrapSharePdfAction;

  /// No description provided for @temgundrapIssuingUnit.
  ///
  /// In tr, this message translates to:
  /// **'Çıkaran birlik'**
  String get temgundrapIssuingUnit;

  /// No description provided for @temgundrapDescription.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get temgundrapDescription;

  /// No description provided for @temgundrapSelectCommanderFirst.
  ///
  /// In tr, this message translates to:
  /// **'Önce operasyon komutanını seçin.'**
  String get temgundrapSelectCommanderFirst;

  /// No description provided for @temgundrapSelectNumberToUse.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılacak numarayı seçin'**
  String get temgundrapSelectNumberToUse;

  /// No description provided for @temgundrapNoValidPhoneFound.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen kişide geçerli cep telefonu bulunamadı.'**
  String get temgundrapNoValidPhoneFound;

  /// No description provided for @temgundrapPhoneMatchedWithPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Telefon personelle eşleştirildi.'**
  String get temgundrapPhoneMatchedWithPersonnel;

  /// No description provided for @temgundrapOperationCommander.
  ///
  /// In tr, this message translates to:
  /// **'Operasyon Komutanı'**
  String get temgundrapOperationCommander;

  /// No description provided for @temgundrapSelectFromPersonnelList.
  ///
  /// In tr, this message translates to:
  /// **'Personel listesinden seçin'**
  String get temgundrapSelectFromPersonnelList;

  /// No description provided for @temgundrapPhoneToUse.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılacak telefon'**
  String get temgundrapPhoneToUse;

  /// No description provided for @temgundrapPhoneAutoMatchesNextTime.
  ///
  /// In tr, this message translates to:
  /// **'Bir kez eşleştirilince sonraki seçimlerde otomatik gelir.'**
  String get temgundrapPhoneAutoMatchesNextTime;

  /// No description provided for @temgundrapSelectFromContacts.
  ///
  /// In tr, this message translates to:
  /// **'Telefon rehberinden seç'**
  String get temgundrapSelectFromContacts;

  /// No description provided for @temgundrapEnterValidPhone.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir cep telefonu girin.'**
  String get temgundrapEnterValidPhone;

  /// No description provided for @temgundrapOperationArea.
  ///
  /// In tr, this message translates to:
  /// **'Operasyon bölgesi'**
  String get temgundrapOperationArea;

  /// No description provided for @temgundrapOperationAreaRequired.
  ///
  /// In tr, this message translates to:
  /// **'Operasyon bölgesi zorunludur.'**
  String get temgundrapOperationAreaRequired;

  /// No description provided for @temgundrapEnterCustomOperationArea.
  ///
  /// In tr, this message translates to:
  /// **'Özel operasyon bölgesini girin.'**
  String get temgundrapEnterCustomOperationArea;

  /// No description provided for @temgundrapTypeOperationArea.
  ///
  /// In tr, this message translates to:
  /// **'Operasyon bölgesini yazın'**
  String get temgundrapTypeOperationArea;

  /// No description provided for @temgundrapEditOperationTitle.
  ///
  /// In tr, this message translates to:
  /// **'Operasyonu Düzenle'**
  String get temgundrapEditOperationTitle;

  /// No description provided for @temgundrapOperationPurpose.
  ///
  /// In tr, this message translates to:
  /// **'Operasyon maksadı'**
  String get temgundrapOperationPurpose;

  /// No description provided for @temgundrapPersonnelListLoadError.
  ///
  /// In tr, this message translates to:
  /// **'Personel listesi yüklenemedi: {error}'**
  String temgundrapPersonnelListLoadError(String error);

  /// No description provided for @temgundrapUpdateOperationAction.
  ///
  /// In tr, this message translates to:
  /// **'OPERASYONU GÜNCELLE'**
  String get temgundrapUpdateOperationAction;

  /// No description provided for @temgundrapStartTime.
  ///
  /// In tr, this message translates to:
  /// **'Başlama zamanı'**
  String get temgundrapStartTime;

  /// No description provided for @temgundrapEndTime.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş zamanı'**
  String get temgundrapEndTime;

  /// No description provided for @temgundrapVehicles.
  ///
  /// In tr, this message translates to:
  /// **'Araçlar'**
  String get temgundrapVehicles;

  /// No description provided for @temgundrapVehicleModel.
  ///
  /// In tr, this message translates to:
  /// **'Araç modeli'**
  String get temgundrapVehicleModel;

  /// No description provided for @temgundrapRegisteredPlates.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı plakalar:'**
  String get temgundrapRegisteredPlates;

  /// No description provided for @rosterOutputCommanderTeamRevoked.
  ///
  /// In tr, this message translates to:
  /// **'Tim yetkiniz sona erdi.'**
  String get rosterOutputCommanderTeamRevoked;

  /// No description provided for @statusApproved.
  ///
  /// In tr, this message translates to:
  /// **'Onaylı'**
  String get statusApproved;

  /// No description provided for @statusPending.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen'**
  String get statusPending;

  /// No description provided for @statusRejected.
  ///
  /// In tr, this message translates to:
  /// **'Reddedilen'**
  String get statusRejected;

  /// No description provided for @personnelUnitHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: 1\'inci Bl.'**
  String get personnelUnitHint;

  /// No description provided for @temgundrapAddOperationTitle.
  ///
  /// In tr, this message translates to:
  /// **'Operasyon Ekle'**
  String get temgundrapAddOperationTitle;

  /// No description provided for @temgundrapAddOperationAction.
  ///
  /// In tr, this message translates to:
  /// **'OPERASYONU EKLE'**
  String get temgundrapAddOperationAction;

  /// No description provided for @commonUpdate.
  ///
  /// In tr, this message translates to:
  /// **'GÜNCELLE'**
  String get commonUpdate;

  /// No description provided for @confirmDiscardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Değişikliklerden vazgeçilsin mi?'**
  String get confirmDiscardTitle;

  /// No description provided for @confirmDiscardContent.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilmeyen bilgiler kaybolacak.'**
  String get confirmDiscardContent;

  /// No description provided for @confirmDiscardContinue.
  ///
  /// In tr, this message translates to:
  /// **'DÜZENLEMEYE DEVAM ET'**
  String get confirmDiscardContinue;

  /// No description provided for @confirmDiscardExit.
  ///
  /// In tr, this message translates to:
  /// **'VAZGEÇ VE ÇIK'**
  String get confirmDiscardExit;

  /// No description provided for @authSessionUnverified.
  ///
  /// In tr, this message translates to:
  /// **'Oturum doğrulanamadı.'**
  String get authSessionUnverified;

  /// No description provided for @temgundrapUnitHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: KOVANCILAR J.KOMD.ÖZ.HRK.TB.K.LIĞI'**
  String get temgundrapUnitHint;

  /// No description provided for @temgundrapApproverNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: Ad Soyad'**
  String get temgundrapApproverNameHint;

  /// No description provided for @temgundrapApproverRankHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: J.Ütğm.'**
  String get temgundrapApproverRankHint;

  /// No description provided for @temgundrapApproverDutyHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: Tb. K. V.'**
  String get temgundrapApproverDutyHint;

  /// No description provided for @backupDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tam yedekleme ve geri yükleme'**
  String get backupDialogTitle;

  /// No description provided for @backupDialogSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bulut gerekmez; dosya sizin seçtiğiniz yerde kalır.'**
  String get backupDialogSubtitle;

  /// No description provided for @backupTabExport.
  ///
  /// In tr, this message translates to:
  /// **'Yedekle'**
  String get backupTabExport;

  /// No description provided for @backupTabImport.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükle'**
  String get backupTabImport;

  /// No description provided for @backupWhatsIncludedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedekte neler var?'**
  String get backupWhatsIncludedTitle;

  /// No description provided for @backupWhatsIncludedText.
  ///
  /// In tr, this message translates to:
  /// **'İsimler, timler, kullanıcılar, telefonlar, görevler, aylık matris, faaliyet arşivi, raporlar, takma adlar, toplu aktarım geçmişi ve TEMGÜNDRAP belgeleri.'**
  String get backupWhatsIncludedText;

  /// No description provided for @backupKeepSafeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama silinse de koruyun'**
  String get backupKeepSafeTitle;

  /// No description provided for @backupKeepSafeText.
  ///
  /// In tr, this message translates to:
  /// **'Açılan kaydet ekranından İndirilenler gibi cihazın yerel bir klasörünü seçin. Uygulamanın kendi klasörüne bırakmayın.'**
  String get backupKeepSafeText;

  /// No description provided for @backupSecurityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dosyayı güvenli tutun'**
  String get backupSecurityTitle;

  /// No description provided for @backupSecurityText.
  ///
  /// In tr, this message translates to:
  /// **'Yedek kişisel bilgiler içerir. Yalnızca güvenilir bir yerel klasörde saklayın ve başkalarıyla paylaşmayın.'**
  String get backupSecurityText;

  /// No description provided for @backupLegacyDateText.
  ///
  /// In tr, this message translates to:
  /// **'Eski yedek'**
  String get backupLegacyDateText;

  /// No description provided for @backupLegacyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eski personel yedeği'**
  String get backupLegacyTitle;

  /// No description provided for @backupVerifiedFullTitle.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulanmış tam yedek'**
  String get backupVerifiedFullTitle;

  /// No description provided for @backupPreviewStats.
  ///
  /// In tr, this message translates to:
  /// **'{date} • {personnel} personel • {activity} faaliyet • {assignment} görev kaydı • {temgundrap} TEMGÜNDRAP'**
  String backupPreviewStats(
      String date, int personnel, int activity, int assignment, int temgundrap);

  /// No description provided for @backupLegacyRestoreSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} yeni personel eski yedekten aktarıldı.'**
  String backupLegacyRestoreSuccess(int count);

  /// No description provided for @backupConfirmOverwriteContent.
  ///
  /// In tr, this message translates to:
  /// **'Tam geri yükleme mevcut personel, görev, matris ve TEMGÜNDRAP kayıtlarının yerine yedekteki verileri koyar. Bu işlem geri alınamaz.'**
  String get backupConfirmOverwriteContent;

  /// No description provided for @bulkImportCriticalErrorsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kritik hata'**
  String bulkImportCriticalErrorsCount(int count);

  /// No description provided for @bulkImportLinePrefix.
  ///
  /// In tr, this message translates to:
  /// **'Satır {line}: '**
  String bulkImportLinePrefix(int line);

  /// No description provided for @bulkImportEmptySummaryHint.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen aşağıda vurgulanan kartlardaki eksik personelleri eşleştirin, tekrarları düzeltin veya boş kartları silin.'**
  String get bulkImportEmptySummaryHint;

  /// No description provided for @bulkParseEmptyInput.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıştırılacak metin boş.'**
  String get bulkParseEmptyInput;

  /// No description provided for @bulkParseMissingDate.
  ///
  /// In tr, this message translates to:
  /// **'Bu personel grubu için geçerli bir tarih bulunamadı.'**
  String get bulkParseMissingDate;

  /// No description provided for @bulkParseUnknownTeam.
  ///
  /// In tr, this message translates to:
  /// **'Takım/tim bilgisi tanınamadı.'**
  String get bulkParseUnknownTeam;

  /// No description provided for @bulkParseUnknownActivity.
  ///
  /// In tr, this message translates to:
  /// **'Görev türü tanınamadı.'**
  String get bulkParseUnknownActivity;

  /// No description provided for @bulkParseInvalidTime.
  ///
  /// In tr, this message translates to:
  /// **'Saat aralığı geçerli değil.'**
  String get bulkParseInvalidTime;

  /// No description provided for @bulkParseInvalidDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih geçerli değil.'**
  String get bulkParseInvalidDate;

  /// No description provided for @bulkParseInvalidPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Personel satırı çözümlenemedi.'**
  String get bulkParseInvalidPersonnel;

  /// No description provided for @bulkParseUnknownRank.
  ///
  /// In tr, this message translates to:
  /// **'Rütbe tanınamadı; ham personel adı korundu.'**
  String get bulkParseUnknownRank;

  /// No description provided for @bulkParseNoBlocks.
  ///
  /// In tr, this message translates to:
  /// **'Metinde aktarılabilecek personel bloğu bulunamadı.'**
  String get bulkParseNoBlocks;

  /// No description provided for @commonFix.
  ///
  /// In tr, this message translates to:
  /// **'Düzelt'**
  String get commonFix;

  /// No description provided for @assignmentConflictHasRecord.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinde personelin başka bir kaydı bulunuyor.'**
  String assignmentConflictHasRecord(String date);

  /// No description provided for @assignmentConflictHasDutyOrRecord.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinde personelin başka bir görevi veya kaydı bulunuyor.'**
  String assignmentConflictHasDutyOrRecord(String date);

  /// No description provided for @assignmentConflictDateChange.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinde personelin başka bir kaydı bulunuyor. Faaliyet tarihi değiştirilmedi.'**
  String assignmentConflictDateChange(String date);

  /// No description provided for @assignmentConflictReport.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinde personelin başka bir görevi, izni veya raporu bulunuyor. Rapor kaydedilmedi.'**
  String assignmentConflictReport(String date);

  /// No description provided for @transferPersonnelAlreadyInTarget.
  ///
  /// In tr, this message translates to:
  /// **'Bu personel zaten hedef faaliyette mevcut.'**
  String get transferPersonnelAlreadyInTarget;

  /// No description provided for @bulkImportDuplicateWarningContent.
  ///
  /// In tr, this message translates to:
  /// **'{dates} tarihli bu içerik {recordDate} tarihinde {user} tarafından kaydedilmiş.\n\nVeritabanında bu listeye ait {count} personel kaydı aktif duruyor. Eksik olanları tamamlamak veya yeniden aktarmak istiyor musunuz?'**
  String bulkImportDuplicateWarningContent(
      String dates, String recordDate, String user, int count);

  /// No description provided for @bulkImportDefaultSquad.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılan Tim'**
  String get bulkImportDefaultSquad;

  /// No description provided for @bulkImportBlockPersonnelCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel'**
  String bulkImportBlockPersonnelCount(int count);

  /// No description provided for @bulkImportFocusedError.
  ///
  /// In tr, this message translates to:
  /// **'ODAKLANILAN HATA'**
  String get bulkImportFocusedError;

  /// No description provided for @bulkImportInspectedCard.
  ///
  /// In tr, this message translates to:
  /// **'İNCELENEN KART'**
  String get bulkImportInspectedCard;

  /// No description provided for @bulkImportEmptyCard.
  ///
  /// In tr, this message translates to:
  /// **'Boş Kart'**
  String get bulkImportEmptyCard;

  /// No description provided for @bulkImportUnmatchedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} Eşleşmedi'**
  String bulkImportUnmatchedCount(int count);

  /// No description provided for @bulkImportWarningCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} Uyarı'**
  String bulkImportWarningCount(int count);

  /// No description provided for @bulkImportCardActionsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kart işlemleri'**
  String get bulkImportCardActionsTooltip;

  /// No description provided for @bulkImportCardActionsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kart İşlemleri'**
  String get bulkImportCardActionsTitle;

  /// No description provided for @bulkImportCardActionsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'İçe aktarma kartını yönet'**
  String get bulkImportCardActionsSubtitle;

  /// No description provided for @bulkImportEditCardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kartı düzenle'**
  String get bulkImportEditCardTitle;

  /// No description provided for @bulkImportEditCardSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet ve personel bilgilerini güncelle'**
  String get bulkImportEditCardSubtitle;

  /// No description provided for @bulkImportDeleteCardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kartı sil'**
  String get bulkImportDeleteCardTitle;

  /// No description provided for @bulkImportDeleteCardSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kartı içe aktarma listesinden kaldır'**
  String get bulkImportDeleteCardSubtitle;

  /// No description provided for @bulkImportProblemNoPersonnelInCard.
  ///
  /// In tr, this message translates to:
  /// **'{title} kartında personel bulunamadı.'**
  String bulkImportProblemNoPersonnelInCard(String title);

  /// No description provided for @bulkImportProblemInvalidDate.
  ///
  /// In tr, this message translates to:
  /// **'Kart #{cardNumber}: Geçerli bir tarih bulunamadı.'**
  String bulkImportProblemInvalidDate(int cardNumber);

  /// No description provided for @bulkImportProblemMissingTeam.
  ///
  /// In tr, this message translates to:
  /// **'Kart #{cardNumber}: Takım adı belirtilmedi (Personelin kayıtlı timi kullanılacak).'**
  String bulkImportProblemMissingTeam(int cardNumber);

  /// No description provided for @bulkImportProblemUnknownActivity.
  ///
  /// In tr, this message translates to:
  /// **'Kart #{cardNumber}: Görev türü tanınamadı.'**
  String bulkImportProblemUnknownActivity(int cardNumber);

  /// No description provided for @bulkImportProblemPersonnelNotSelected.
  ///
  /// In tr, this message translates to:
  /// **'{prefix}{rank} {name} - Personel seçilmedi.'**
  String bulkImportProblemPersonnelNotSelected(
      String prefix, String rank, String name);

  /// No description provided for @bulkImportProblemConflictingDuty.
  ///
  /// In tr, this message translates to:
  /// **'{prefix}{rank} {name} - Çakışan görev ekli.'**
  String bulkImportProblemConflictingDuty(
      String prefix, String rank, String name);

  /// No description provided for @bulkImportProblemCheckTeam.
  ///
  /// In tr, this message translates to:
  /// **'Tim kontrolü gerektiriyor.'**
  String get bulkImportProblemCheckTeam;

  /// No description provided for @bulkImportProblemCheckMatch.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşme kontrolü gerektiriyor.'**
  String get bulkImportProblemCheckMatch;

  /// No description provided for @bulkImportProblemLinePrefix.
  ///
  /// In tr, this message translates to:
  /// **'Satır {lineNumber}: '**
  String bulkImportProblemLinePrefix(int lineNumber);

  /// No description provided for @temgundrapIssuingUnitRequired.
  ///
  /// In tr, this message translates to:
  /// **'Çıkaran birlik zorunludur.'**
  String get temgundrapIssuingUnitRequired;

  /// No description provided for @temgundrapCommanderRequired.
  ///
  /// In tr, this message translates to:
  /// **'Operasyon komutanı seçilmelidir.'**
  String get temgundrapCommanderRequired;

  /// No description provided for @temgundrapCommanderPhoneRequired.
  ///
  /// In tr, this message translates to:
  /// **'Komutan telefonu zorunludur.'**
  String get temgundrapCommanderPhoneRequired;

  /// No description provided for @temgundrapEndTimeMustBeAfterStart.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş zamanı başlangıçtan sonra olmalıdır.'**
  String get temgundrapEndTimeMustBeAfterStart;

  /// No description provided for @temgundrapPurposeRequired.
  ///
  /// In tr, this message translates to:
  /// **'Operasyon maksadı zorunludur.'**
  String get temgundrapPurposeRequired;

  /// No description provided for @temgundrapVehiclePlateAlreadyExists.
  ///
  /// In tr, this message translates to:
  /// **'Bu plaka zaten eklendi.'**
  String get temgundrapVehiclePlateAlreadyExists;

  /// No description provided for @temgundrapPlateHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. 23 ABC 123'**
  String get temgundrapPlateHint;

  /// No description provided for @temgundrapAreaHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: ELAZIĞ ...'**
  String get temgundrapAreaHint;

  /// No description provided for @temgundrapPlateLabel.
  ///
  /// In tr, this message translates to:
  /// **'Plaka'**
  String get temgundrapPlateLabel;

  /// No description provided for @commonConfirmAndSave.
  ///
  /// In tr, this message translates to:
  /// **'Onayla ve Kaydet'**
  String get commonConfirmAndSave;

  /// No description provided for @monthlyMatrixOriginalDate.
  ///
  /// In tr, this message translates to:
  /// **'{duty} • Asıl tarih: {date}'**
  String monthlyMatrixOriginalDate(String duty, String date);

  /// No description provided for @monthlyMatrixContinuedFromPreviousDay.
  ///
  /// In tr, this message translates to:
  /// **'Önceki günden devam'**
  String get monthlyMatrixContinuedFromPreviousDay;

  /// No description provided for @monthlyMatrixActivePersonnelLabel.
  ///
  /// In tr, this message translates to:
  /// **'Aktif Personel'**
  String get monthlyMatrixActivePersonnelLabel;

  /// No description provided for @monthlyMatrixMissingData.
  ///
  /// In tr, this message translates to:
  /// **'Veri eksik'**
  String get monthlyMatrixMissingData;

  /// No description provided for @activityDetailPersonnelFallback.
  ///
  /// In tr, this message translates to:
  /// **'Personel #{id}'**
  String activityDetailPersonnelFallback(int id);

  /// No description provided for @bulkImportSuccessMessage.
  ///
  /// In tr, this message translates to:
  /// **'{blockCount} blok → {requestCount} günlük faaliyet, {personnelCount} personel başarıyla eklendi.'**
  String bulkImportSuccessMessage(
      int blockCount, int requestCount, int personnelCount);

  /// No description provided for @bulkImportDuplicateDatePersonnelWarning.
  ///
  /// In tr, this message translates to:
  /// **'Aynı personel aynı tarihte birden fazla görevde bulunuyor. Aktarmadan önce önizlemedeki tekrarları düzeltin.'**
  String get bulkImportDuplicateDatePersonnelWarning;

  /// No description provided for @bulkImportNoPersonnelLeftInCard.
  ///
  /// In tr, this message translates to:
  /// **'Bu kartta personel kalmadı. Kartı silin veya metni yeniden ayrıştırın.'**
  String get bulkImportNoPersonnelLeftInCard;

  /// No description provided for @temgundrapSigned.
  ///
  /// In tr, this message translates to:
  /// **'(İMZALI)'**
  String get temgundrapSigned;

  /// No description provided for @temgundrapCommanderLabel.
  ///
  /// In tr, this message translates to:
  /// **'Komutan'**
  String get temgundrapCommanderLabel;

  /// No description provided for @temgundrapForceLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kuvvet'**
  String get temgundrapForceLabel;

  /// No description provided for @temgundrapTimeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Zaman'**
  String get temgundrapTimeLabel;

  /// No description provided for @temgundrapExportDocumentTitle.
  ///
  /// In tr, this message translates to:
  /// **'{unitTitle} {date} TARİHİNDE PLANLANAN OPERASYON TAKİP ÇİZELGESİ'**
  String temgundrapExportDocumentTitle(String unitTitle, String date);

  /// No description provided for @temgundrapExportColSequence.
  ///
  /// In tr, this message translates to:
  /// **'S.NU'**
  String get temgundrapExportColSequence;

  /// No description provided for @temgundrapExportColIssuingUnit.
  ///
  /// In tr, this message translates to:
  /// **'ÇIKARAN BİRLİK'**
  String get temgundrapExportColIssuingUnit;

  /// No description provided for @temgundrapExportColOperationArea.
  ///
  /// In tr, this message translates to:
  /// **'OPERASYON BÖLGESİ'**
  String get temgundrapExportColOperationArea;

  /// No description provided for @temgundrapExportColForceHeader.
  ///
  /// In tr, this message translates to:
  /// **'OPERASYON KUVVETİ'**
  String get temgundrapExportColForceHeader;

  /// No description provided for @temgundrapExportColForce.
  ///
  /// In tr, this message translates to:
  /// **'KUVVETİ'**
  String get temgundrapExportColForce;

  /// No description provided for @temgundrapExportColCommander.
  ///
  /// In tr, this message translates to:
  /// **'OPERASYON KOMUTANI'**
  String get temgundrapExportColCommander;

  /// No description provided for @temgundrapExportColPresent.
  ///
  /// In tr, this message translates to:
  /// **'MEVCUT'**
  String get temgundrapExportColPresent;

  /// No description provided for @temgundrapExportColStartTime.
  ///
  /// In tr, this message translates to:
  /// **'BAŞLAMA ZAMANI'**
  String get temgundrapExportColStartTime;

  /// No description provided for @temgundrapExportColEndTime.
  ///
  /// In tr, this message translates to:
  /// **'BİTİŞ ZAMANI'**
  String get temgundrapExportColEndTime;

  /// No description provided for @temgundrapExportColPurpose.
  ///
  /// In tr, this message translates to:
  /// **'OPERASYON MAKSADI'**
  String get temgundrapExportColPurpose;

  /// No description provided for @temgundrapExportColDescription.
  ///
  /// In tr, this message translates to:
  /// **'AÇIKLAMA'**
  String get temgundrapExportColDescription;

  /// No description provided for @temgundrapExportTotal.
  ///
  /// In tr, this message translates to:
  /// **'TOPLAM'**
  String get temgundrapExportTotal;

  /// No description provided for @temgundrapExportShareText.
  ///
  /// In tr, this message translates to:
  /// **'TEMGÜNDRAP operasyon takip çizelgesi'**
  String get temgundrapExportShareText;

  /// No description provided for @temgundrapExportShareTextExcel.
  ///
  /// In tr, this message translates to:
  /// **'TEMGÜNDRAP operasyon takip çizelgesi Excel çıktısı'**
  String get temgundrapExportShareTextExcel;

  /// No description provided for @bulkImportParsedActivityFallback.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıştırılan Faaliyet'**
  String get bulkImportParsedActivityFallback;

  /// No description provided for @rosterSignaturesSaveError.
  ///
  /// In tr, this message translates to:
  /// **'İmza bilgileri kaydedilemedi. Tekrar deneyin.'**
  String get rosterSignaturesSaveError;

  /// No description provided for @rosterSignaturesLoadError.
  ///
  /// In tr, this message translates to:
  /// **'İmza bilgileri yüklenemedi. Tekrar deneyin.'**
  String get rosterSignaturesLoadError;

  /// No description provided for @commonPhoneHint.
  ///
  /// In tr, this message translates to:
  /// **'5XX XXX XX XX'**
  String get commonPhoneHint;

  /// No description provided for @commonTryAgain.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get commonTryAgain;

  /// No description provided for @commonApply.
  ///
  /// In tr, this message translates to:
  /// **'Uygula'**
  String get commonApply;

  /// No description provided for @commonUpdateLabel.
  ///
  /// In tr, this message translates to:
  /// **'Güncelle'**
  String get commonUpdateLabel;

  /// No description provided for @commonSelectAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü seç'**
  String get commonSelectAll;

  /// No description provided for @commonDeselectAll.
  ///
  /// In tr, this message translates to:
  /// **'Seçimi kaldır'**
  String get commonDeselectAll;

  /// No description provided for @commonSelectAllTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü Seç'**
  String get commonSelectAllTitle;

  /// No description provided for @commonDeselectAllTitle.
  ///
  /// In tr, this message translates to:
  /// **'Seçimi Kaldır'**
  String get commonDeselectAllTitle;

  /// No description provided for @commonMoveUp.
  ///
  /// In tr, this message translates to:
  /// **'Yukarı taşı'**
  String get commonMoveUp;

  /// No description provided for @commonMoveDown.
  ///
  /// In tr, this message translates to:
  /// **'Aşağı taşı'**
  String get commonMoveDown;

  /// No description provided for @commonUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmiyor'**
  String get commonUnknown;

  /// No description provided for @commonNoRecord.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt yok'**
  String get commonNoRecord;

  /// No description provided for @commonUnknownTeam.
  ///
  /// In tr, this message translates to:
  /// **'Timi bilinmiyor'**
  String get commonUnknownTeam;

  /// No description provided for @commonOutsideTeam.
  ///
  /// In tr, this message translates to:
  /// **'Tim dışı'**
  String get commonOutsideTeam;

  /// No description provided for @commonSavingEllipsis.
  ///
  /// In tr, this message translates to:
  /// **'Kaydediliyor…'**
  String get commonSavingEllipsis;

  /// No description provided for @commonLoadingEllipsis.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor…'**
  String get commonLoadingEllipsis;

  /// No description provided for @commonOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get commonOther;

  /// No description provided for @notificationDismissTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimi kapat'**
  String get notificationDismissTooltip;

  /// No description provided for @startupStorageUnavailableMessage.
  ///
  /// In tr, this message translates to:
  /// **'Kalıcı ve güvenli tarayıcı depolaması kullanılamıyor. Gizli pencere yerine normal bir tarayıcı penceresi kullanın ve site depolamasına izin verin. Sorun sürerse Android uygulamasını kullanın.'**
  String get startupStorageUnavailableMessage;

  /// No description provided for @startupGenericFailureMessage.
  ///
  /// In tr, this message translates to:
  /// **'Nizam başlatılamadı. Mevcut kayıtlar silinmedi. Uygulamayı yeniden açın; sorun sürerse destek alın.'**
  String get startupGenericFailureMessage;

  /// No description provided for @backupFileTypeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Nizam yedek dosyası'**
  String get backupFileTypeLabel;

  /// No description provided for @backupShareSubject.
  ///
  /// In tr, this message translates to:
  /// **'Nizam uygulama yedeği'**
  String get backupShareSubject;

  /// No description provided for @backupShareText.
  ///
  /// In tr, this message translates to:
  /// **'Bu dosyayı cihazın yerel depolamasında güvenli bir klasöre kaydedin.'**
  String get backupShareText;

  /// No description provided for @backupConfirmSaveButton.
  ///
  /// In tr, this message translates to:
  /// **'Yedeği kaydet'**
  String get backupConfirmSaveButton;

  /// No description provided for @backupConfirmPickButton.
  ///
  /// In tr, this message translates to:
  /// **'Yedeği seç'**
  String get backupConfirmPickButton;

  /// No description provided for @backupLibraryName.
  ///
  /// In tr, this message translates to:
  /// **'Nizam yedekleme'**
  String get backupLibraryName;

  /// No description provided for @dashboardTeamAnalyticsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim Görev Analizi'**
  String get dashboardTeamAnalyticsTitle;

  /// No description provided for @dashboardTeamAnalyticsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Katılım, görev günleri ve karşılaştırmalar'**
  String get dashboardTeamAnalyticsSubtitle;

  /// No description provided for @dashboardTemgundrapTitle.
  ///
  /// In tr, this message translates to:
  /// **'TEMGÜNDRAP'**
  String get dashboardTemgundrapTitle;

  /// No description provided for @dashboardRepairTaskTeamTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev timi geçmişini onar'**
  String get dashboardRepairTaskTeamTitle;

  /// No description provided for @dashboardRepairTaskTeamSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme ve doğrulanmış tam yedek ile güvenli onarım'**
  String get dashboardRepairTaskTeamSubtitle;

  /// No description provided for @watchRosterAppBarTitle.
  ///
  /// In tr, this message translates to:
  /// **'NÖBET'**
  String get watchRosterAppBarTitle;

  /// No description provided for @watchRosterSelectMonthTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ay seç'**
  String get watchRosterSelectMonthTitle;

  /// No description provided for @watchRosterPreviousYearTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Önceki yıl'**
  String get watchRosterPreviousYearTooltip;

  /// No description provided for @watchRosterNextYearTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki yıl'**
  String get watchRosterNextYearTooltip;

  /// No description provided for @watchRosterIntroText.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet başlangıç tarihine göre onaylı kayıtlar. Personeli görmek için takvimden bir gün seçin.'**
  String get watchRosterIntroText;

  /// No description provided for @watchRosterLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet kayıtları yüklenemedi.'**
  String get watchRosterLoadFailed;

  /// No description provided for @watchRosterApprovedDayLegend.
  ///
  /// In tr, this message translates to:
  /// **'Onaylı nöbet kaydı bulunan gün'**
  String get watchRosterApprovedDayLegend;

  /// No description provided for @watchRosterEmptyMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay için görüntülenebilir onaylı nöbet kaydı yok.'**
  String get watchRosterEmptyMonth;

  /// No description provided for @watchRosterDayHasRecord.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet kaydı var'**
  String get watchRosterDayHasRecord;

  /// No description provided for @weekdayShortMon.
  ///
  /// In tr, this message translates to:
  /// **'Pzt'**
  String get weekdayShortMon;

  /// No description provided for @weekdayShortTue.
  ///
  /// In tr, this message translates to:
  /// **'Sal'**
  String get weekdayShortTue;

  /// No description provided for @weekdayShortWed.
  ///
  /// In tr, this message translates to:
  /// **'Çar'**
  String get weekdayShortWed;

  /// No description provided for @weekdayShortThu.
  ///
  /// In tr, this message translates to:
  /// **'Per'**
  String get weekdayShortThu;

  /// No description provided for @weekdayShortFri.
  ///
  /// In tr, this message translates to:
  /// **'Cum'**
  String get weekdayShortFri;

  /// No description provided for @weekdayShortSat.
  ///
  /// In tr, this message translates to:
  /// **'Cmt'**
  String get weekdayShortSat;

  /// No description provided for @weekdayShortSun.
  ///
  /// In tr, this message translates to:
  /// **'Paz'**
  String get weekdayShortSun;

  /// No description provided for @temgundrapAllSelectedAlreadyAdded.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen tüm faaliyetler zaten formda ekli.'**
  String get temgundrapAllSelectedAlreadyAdded;

  /// No description provided for @temgundrapPreparingDocument.
  ///
  /// In tr, this message translates to:
  /// **'Belge hazırlanıyor...'**
  String get temgundrapPreparingDocument;

  /// No description provided for @temgundrapDateAndOperationCount.
  ///
  /// In tr, this message translates to:
  /// **'{date} • {count} operasyon'**
  String temgundrapDateAndOperationCount(String date, int count);

  /// No description provided for @temgundrapStatusDraft.
  ///
  /// In tr, this message translates to:
  /// **'TASLAK'**
  String get temgundrapStatusDraft;

  /// No description provided for @temgundrapStatusCompleted.
  ///
  /// In tr, this message translates to:
  /// **'TAMAMLANDI'**
  String get temgundrapStatusCompleted;

  /// No description provided for @temgundrapPurposeShortLabel.
  ///
  /// In tr, this message translates to:
  /// **'Maksat'**
  String get temgundrapPurposeShortLabel;

  /// No description provided for @temgundrapImportPersonnelAssigned.
  ///
  /// In tr, this message translates to:
  /// **'{count} Personel Görevli'**
  String temgundrapImportPersonnelAssigned(int count);

  /// No description provided for @temgundrapImportPersonnelAssignedAlreadyAdded.
  ///
  /// In tr, this message translates to:
  /// **'{count} Personel Görevli • (Zaten Eklendi)'**
  String temgundrapImportPersonnelAssignedAlreadyAdded(int count);

  /// No description provided for @temgundrapStrengthTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut'**
  String get temgundrapStrengthTitle;

  /// No description provided for @temgundrapStrengthTotal.
  ///
  /// In tr, this message translates to:
  /// **'TOPLAM: {total}'**
  String temgundrapStrengthTotal(int total);

  /// No description provided for @personnelCountLabel.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel'**
  String personnelCountLabel(int count);

  /// No description provided for @personnelEmptyTeam.
  ///
  /// In tr, this message translates to:
  /// **'Bu timde personel yok.'**
  String get personnelEmptyTeam;

  /// No description provided for @personnelCloseSearchTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Aramayı kapat'**
  String get personnelCloseSearchTooltip;

  /// No description provided for @personnelCreateNewRecordSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni personel kaydı oluştur'**
  String get personnelCreateNewRecordSubtitle;

  /// No description provided for @personnelEditOrderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamayı düzenle'**
  String get personnelEditOrderTitle;

  /// No description provided for @personnelSearchFieldHint.
  ///
  /// In tr, this message translates to:
  /// **'Personel, rütbe veya tim ara'**
  String get personnelSearchFieldHint;

  /// No description provided for @personnelClearSearchTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Aramayı temizle'**
  String get personnelClearSearchTooltip;

  /// No description provided for @personnelOrderSaved.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama kaydedildi.'**
  String get personnelOrderSaved;

  /// No description provided for @personnelOrderSaveFailedRetry.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilemedi. Liste veya yetkiniz değişmiş olabilir. İptal edip listeyi yeniden açın.'**
  String get personnelOrderSaveFailedRetry;

  /// No description provided for @personnelOrderDialogInstruction.
  ///
  /// In tr, this message translates to:
  /// **'Sürükleyin veya oklarla taşıyın. Kaydet ile uygulayın.'**
  String get personnelOrderDialogInstruction;

  /// No description provided for @personnelOrderEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Sıralanacak kayıt yok.'**
  String get personnelOrderEmpty;

  /// No description provided for @personnelOrderUnsavedChanges.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikler kaydedilmedi'**
  String get personnelOrderUnsavedChanges;

  /// No description provided for @personnelOrderLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Liste yüklenemedi. Tekrar deneyin.'**
  String get personnelOrderLoadFailed;

  /// No description provided for @personnelOrderInlineSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilemedi. Liste veya yetkiniz değişmiş olabilir. Taslağınız korunuyor; gerekirse vazgeçip yeniden açın.'**
  String get personnelOrderInlineSaveFailed;

  /// No description provided for @personnelOrderInlineInstruction.
  ///
  /// In tr, this message translates to:
  /// **'Timleri ve personelleri sağdaki tutamaçtan sürükleyin.'**
  String get personnelOrderInlineInstruction;

  /// No description provided for @personnelOrderUnassignedGroup.
  ///
  /// In tr, this message translates to:
  /// **'Time atanmamış personel'**
  String get personnelOrderUnassignedGroup;

  /// No description provided for @personnelOrderUnknownTeamGroup.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmeyen tim'**
  String get personnelOrderUnknownTeamGroup;

  /// No description provided for @personnelOrderSortTeamSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} timini sırala'**
  String personnelOrderSortTeamSemantics(String name);

  /// No description provided for @personnelOrderSortPersonSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{name} sırasını değiştir'**
  String personnelOrderSortPersonSemantics(String name);

  /// No description provided for @bulkPersonnelSampleHint.
  ///
  /// In tr, this message translates to:
  /// **'1. J.Asb.Çvş. Örnek PERSONEL\n2. J.Uzm.Çvş. Ali YILMAZ'**
  String get bulkPersonnelSampleHint;

  /// No description provided for @taskTeamRepairAdminRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem için yönetici yetkisi gerekir.'**
  String get taskTeamRepairAdminRequired;

  /// No description provided for @taskTeamRepairRepairedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kayıt onarıldı.'**
  String taskTeamRepairRepairedCount(int count);

  /// No description provided for @taskTeamRepairRefreshPreview.
  ///
  /// In tr, this message translates to:
  /// **'Önizlemeyi yenile'**
  String get taskTeamRepairRefreshPreview;

  /// No description provided for @taskTeamRepairVerifySavedBackup.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilen yedeği doğrula'**
  String get taskTeamRepairVerifySavedBackup;

  /// No description provided for @taskTeamRepairActionFailed.
  ///
  /// In tr, this message translates to:
  /// **'İşlem tamamlanamadı. Yetkinizi ve verileri kontrol edip önizlemeyi yenileyin.'**
  String get taskTeamRepairActionFailed;

  /// No description provided for @taskTeamRepairReselectToVerify.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi kaydettiğiniz yedeği yeniden seçip doğrulayın.'**
  String get taskTeamRepairReselectToVerify;

  /// No description provided for @taskTeamRepairBackupNotSaved.
  ///
  /// In tr, this message translates to:
  /// **'Yedek kaydedilmedi. Hiçbir kayıt değiştirilmedi.'**
  String get taskTeamRepairBackupNotSaved;

  /// No description provided for @taskTeamRepairBackupVerified.
  ///
  /// In tr, this message translates to:
  /// **'Yedek doğrulandı. Onarımı Uygula ile başlatabilirsiniz.'**
  String get taskTeamRepairBackupVerified;

  /// No description provided for @taskTeamRepairBackupVerifyFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yedek doğrulanamadı. Kaydettiğiniz dosyayı seçin. Hiçbir kayıt değiştirilmedi.'**
  String get taskTeamRepairBackupVerifyFailed;

  /// No description provided for @taskTeamRepairPreviewDescription.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız güvenilir tarihçesi bulunan boş görev timleri doldurulur. Dolu alanlar ve belirsiz kayıtlar korunur. Henüz hiçbir veri değiştirilmedi.'**
  String get taskTeamRepairPreviewDescription;

  /// No description provided for @taskTeamRepairPreviewCounts.
  ///
  /// In tr, this message translates to:
  /// **'Belirsiz: {unknownCount} (korunur). Tim dışı: {outsideCount}.'**
  String taskTeamRepairPreviewCounts(int unknownCount, int outsideCount);

  /// No description provided for @taskTeamRepairNoCandidates.
  ///
  /// In tr, this message translates to:
  /// **'Onarılabilecek kayıt yok.'**
  String get taskTeamRepairNoCandidates;

  /// No description provided for @taskTeamRepairSuggestedHeader.
  ///
  /// In tr, this message translates to:
  /// **'{count} kayıt için önerilen görev timi:'**
  String taskTeamRepairSuggestedHeader(int count);

  /// No description provided for @taskTeamRepairCandidateTitle.
  ///
  /// In tr, this message translates to:
  /// **'Atama #{assignmentId} · Faaliyet #{activityId} · Personel #{personnelId}'**
  String taskTeamRepairCandidateTitle(
      int assignmentId, int activityId, int personnelId);

  /// No description provided for @taskTeamRepairCandidateSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{date} → {teamName} (Tim ID: {teamId})'**
  String taskTeamRepairCandidateSubtitle(
      String date, String teamName, String teamId);

  /// No description provided for @taskTeamRepairNoneId.
  ///
  /// In tr, this message translates to:
  /// **'yok'**
  String get taskTeamRepairNoneId;

  /// No description provided for @taskTeamRepairSecurityNotice.
  ///
  /// In tr, this message translates to:
  /// **'Tam yedek hassas bilgiler içerir. Güvenli bir konuma kaydedin; ardından aynı dosyayı yeniden seçip doğrulayın. Uygula seçilene kadar onarım yapılmaz.'**
  String get taskTeamRepairSecurityNotice;

  /// No description provided for @matrixQuickCardHeybet.
  ///
  /// In tr, this message translates to:
  /// **'HEYBET'**
  String get matrixQuickCardHeybet;

  /// No description provided for @matrixQuickCardReadyForce.
  ///
  /// In tr, this message translates to:
  /// **'HAZIR KITA'**
  String get matrixQuickCardReadyForce;

  /// No description provided for @matrixQuickCardGuluskur.
  ///
  /// In tr, this message translates to:
  /// **'GÜLÜŞKÜR'**
  String get matrixQuickCardGuluskur;

  /// No description provided for @matrixQuickCardWatch.
  ///
  /// In tr, this message translates to:
  /// **'NÖBET'**
  String get matrixQuickCardWatch;

  /// No description provided for @matrixQuickCardLeaveReport.
  ///
  /// In tr, this message translates to:
  /// **'İZİN / RAPOR'**
  String get matrixQuickCardLeaveReport;

  /// No description provided for @matrixBatchAddSegment.
  ///
  /// In tr, this message translates to:
  /// **'Seri Ekle'**
  String get matrixBatchAddSegment;

  /// No description provided for @matrixBatchRemoveSegment.
  ///
  /// In tr, this message translates to:
  /// **'Seri Çıkar'**
  String get matrixBatchRemoveSegment;

  /// No description provided for @matrixBatchSelectDutyHint.
  ///
  /// In tr, this message translates to:
  /// **'Görev seç'**
  String get matrixBatchSelectDutyHint;

  /// No description provided for @matrixBatchDutyLabel.
  ///
  /// In tr, this message translates to:
  /// **'Görev'**
  String get matrixBatchDutyLabel;

  /// No description provided for @matrixBatchSelectCardHint.
  ///
  /// In tr, this message translates to:
  /// **'Kart seç'**
  String get matrixBatchSelectCardHint;

  /// No description provided for @matrixBatchFallbackCardLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kart (yoksa)'**
  String get matrixBatchFallbackCardLabel;

  /// No description provided for @matrixBatchTapDaysToAdd.
  ///
  /// In tr, this message translates to:
  /// **'Eklemek istediğiniz günlere dokunun (günde tek kart varsa ona eklenir).'**
  String get matrixBatchTapDaysToAdd;

  /// No description provided for @matrixBatchTapDaysToRemove.
  ///
  /// In tr, this message translates to:
  /// **'Çıkarmak istediğiniz dolu günlere dokunun.'**
  String get matrixBatchTapDaysToRemove;

  /// No description provided for @matrixBatchRemoveCountButton.
  ///
  /// In tr, this message translates to:
  /// **'Çıkar ({count})'**
  String matrixBatchRemoveCountButton(int count);

  /// No description provided for @matrixBatchAddCountButton.
  ///
  /// In tr, this message translates to:
  /// **'Ekle ({count})'**
  String matrixBatchAddCountButton(int count);

  /// No description provided for @matrixDayEnterCardNameError.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet kartı adı girin.'**
  String get matrixDayEnterCardNameError;

  /// No description provided for @matrixDaySelectCardError.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet kartı seçin.'**
  String get matrixDaySelectCardError;

  /// No description provided for @matrixDaySelectDutyOrStatusError.
  ///
  /// In tr, this message translates to:
  /// **'Görev veya durum seçin.'**
  String get matrixDaySelectDutyOrStatusError;

  /// No description provided for @matrixDayRecordSentForApproval.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt yönetici onayına gönderildi.'**
  String get matrixDayRecordSentForApproval;

  /// No description provided for @matrixDayRecordAddedForPerson.
  ///
  /// In tr, this message translates to:
  /// **'{name} için kayıt eklendi.'**
  String matrixDayRecordAddedForPerson(String name);

  /// No description provided for @matrixDayConflictWarning.
  ///
  /// In tr, this message translates to:
  /// **'Çakışma: {name} için {date} tarihinde başka bir kayıt veya rapor var.'**
  String matrixDayConflictWarning(String name, String date);

  /// No description provided for @matrixDayAddFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt eklenemedi: {error}'**
  String matrixDayAddFailed(String error);

  /// No description provided for @matrixDayExistingCardSegment.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut Kart'**
  String get matrixDayExistingCardSegment;

  /// No description provided for @matrixDayNewCardSegment.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Kart'**
  String get matrixDayNewCardSegment;

  /// No description provided for @matrixDaySelectActivityCardHint.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet kartı seçin'**
  String get matrixDaySelectActivityCardHint;

  /// No description provided for @matrixDayDailyActivityCardLabel.
  ///
  /// In tr, this message translates to:
  /// **'Günün Faaliyet Kartı'**
  String get matrixDayDailyActivityCardLabel;

  /// No description provided for @matrixDayActivityCardNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Kartı Adı'**
  String get matrixDayActivityCardNameLabel;

  /// No description provided for @matrixDaySelectDutyStatusHint.
  ///
  /// In tr, this message translates to:
  /// **'Görev / durum seçin'**
  String get matrixDaySelectDutyStatusHint;

  /// No description provided for @matrixDayDutyStatusLabel.
  ///
  /// In tr, this message translates to:
  /// **'Görev / Durum'**
  String get matrixDayDutyStatusLabel;

  /// No description provided for @matrixDayOptionalNoteLabel.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama (opsiyonel)'**
  String get matrixDayOptionalNoteLabel;

  /// No description provided for @matrixDayMovedToDate.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihine taşındı.'**
  String matrixDayMovedToDate(String date);

  /// No description provided for @matrixDayTargetConflict.
  ///
  /// In tr, this message translates to:
  /// **'Çakışma: hedef günde başka bir kayıt var.'**
  String get matrixDayTargetConflict;

  /// No description provided for @matrixDayMoveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Taşınamadı: {error}'**
  String matrixDayMoveFailed(String error);

  /// No description provided for @matrixDayCopiedDaysPart.
  ///
  /// In tr, this message translates to:
  /// **'{count} güne kopyalandı'**
  String matrixDayCopiedDaysPart(int count);

  /// No description provided for @matrixDayConflictDaysPart.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün çakışma'**
  String matrixDayConflictDaysPart(int count);

  /// No description provided for @matrixDayFailedDaysPart.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün hata'**
  String matrixDayFailedDaysPart(int count);

  /// No description provided for @matrixDayCopyFailedSummary.
  ///
  /// In tr, this message translates to:
  /// **'Kopyalanamadı ({summary})'**
  String matrixDayCopyFailedSummary(String summary);

  /// No description provided for @matrixDayCopyMultiSegment.
  ///
  /// In tr, this message translates to:
  /// **'Kopyala (Çoklu)'**
  String get matrixDayCopyMultiSegment;

  /// No description provided for @matrixDayMoveSingleSegment.
  ///
  /// In tr, this message translates to:
  /// **'Taşı (Tek Gün)'**
  String get matrixDayMoveSingleSegment;

  /// No description provided for @matrixDayMoveToSelectedButton.
  ///
  /// In tr, this message translates to:
  /// **'Seçili Güne Taşı'**
  String get matrixDayMoveToSelectedButton;

  /// No description provided for @matrixDayCopyToSelectedCountButton.
  ///
  /// In tr, this message translates to:
  /// **'Seçili {count} Güne Kopyala'**
  String matrixDayCopyToSelectedCountButton(int count);

  /// No description provided for @matrixDropSelectDutyFirst.
  ///
  /// In tr, this message translates to:
  /// **'Önce görev veya durum seçin.'**
  String get matrixDropSelectDutyFirst;

  /// No description provided for @matrixDropSentForApproval.
  ///
  /// In tr, this message translates to:
  /// **'{date} kaydı yönetici onayına gönderildi.'**
  String matrixDropSentForApproval(String date);

  /// No description provided for @matrixDropAddedToDate.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihine eklendi.'**
  String matrixDropAddedToDate(String date);

  /// No description provided for @matrixDropConflictPersonTarget.
  ///
  /// In tr, this message translates to:
  /// **'Çakışma: {name} için hedef günde başka bir kayıt var.'**
  String matrixDropConflictPersonTarget(String name);

  /// No description provided for @matrixDropActionFailed.
  ///
  /// In tr, this message translates to:
  /// **'İşlem başarısız: {error}'**
  String matrixDropActionFailed(String error);

  /// No description provided for @matrixDropSourceInfo.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak: {activityName} ({duty})'**
  String matrixDropSourceInfo(String activityName, String duty);

  /// No description provided for @matrixDropCopySegment.
  ///
  /// In tr, this message translates to:
  /// **'Kopyala'**
  String get matrixDropCopySegment;

  /// No description provided for @matrixDropMoveSegment.
  ///
  /// In tr, this message translates to:
  /// **'Taşı'**
  String get matrixDropMoveSegment;

  /// No description provided for @matrixDropSelectDutyHint.
  ///
  /// In tr, this message translates to:
  /// **'Görev seçin'**
  String get matrixDropSelectDutyHint;

  /// No description provided for @matrixDropMoveHereButton.
  ///
  /// In tr, this message translates to:
  /// **'Buraya Taşı'**
  String get matrixDropMoveHereButton;

  /// No description provided for @matrixDropCopyHereButton.
  ///
  /// In tr, this message translates to:
  /// **'Buraya Kopyala'**
  String get matrixDropCopyHereButton;

  /// No description provided for @matrixDropTargetDayCardsHeader.
  ///
  /// In tr, this message translates to:
  /// **'Hedef Günün Görev Kartları'**
  String get matrixDropTargetDayCardsHeader;

  /// No description provided for @matrixDropNoCardsOnDay.
  ///
  /// In tr, this message translates to:
  /// **'Bu günde henüz faaliyet kartı yok.'**
  String get matrixDropNoCardsOnDay;

  /// No description provided for @matrixDropCreateNewCardButton.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Görev Kartı Oluştur'**
  String get matrixDropCreateNewCardButton;

  /// No description provided for @matrixManageEditDutyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görevi Düzenle • {activityName}'**
  String matrixManageEditDutyTitle(String activityName);

  /// No description provided for @matrixManageNoteLabel.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get matrixManageNoteLabel;

  /// No description provided for @matrixManageAssignmentUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Atama güncellendi.'**
  String get matrixManageAssignmentUpdated;

  /// No description provided for @matrixManageConflictOnDate.
  ///
  /// In tr, this message translates to:
  /// **'Çakışma: bu personelin {date} tarihinde başka bir kaydı var.'**
  String matrixManageConflictOnDate(String date);

  /// No description provided for @matrixManageUpdateFailed.
  ///
  /// In tr, this message translates to:
  /// **'Güncellenemedi: {error}'**
  String matrixManageUpdateFailed(String error);

  /// No description provided for @matrixManageRemoveContinuationWarning.
  ///
  /// In tr, this message translates to:
  /// **'{name}, \"{activityName}\" kartından çıkarılacak.\n\nUyarı: Bu kayıt {sourceDate} tarihli görevden devrediyor; çıkarırsanız her iki gündeki kayıt da silinir.'**
  String matrixManageRemoveContinuationWarning(
      String name, String activityName, String sourceDate);

  /// No description provided for @matrixManageRemoveConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{name}, \"{activityName}\" ({sourceDate}) kartından çıkarılsın mı?'**
  String matrixManageRemoveConfirm(
      String name, String activityName, String sourceDate);

  /// No description provided for @matrixManageRemovePersonTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personeli Çıkar'**
  String get matrixManageRemovePersonTitle;

  /// No description provided for @matrixManageRemoveAction.
  ///
  /// In tr, this message translates to:
  /// **'Çıkar'**
  String get matrixManageRemoveAction;

  /// No description provided for @matrixManageCleanEmptyCardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Boş Kartı Temizle'**
  String get matrixManageCleanEmptyCardTitle;

  /// No description provided for @matrixManageCleanEmptyCardConfirm.
  ///
  /// In tr, this message translates to:
  /// **'\"{activityName}\" kartında başka personel kalmadı. Boş faaliyet kartını da silmek ister misiniz?'**
  String matrixManageCleanEmptyCardConfirm(String activityName);

  /// No description provided for @matrixManageKeepCard.
  ///
  /// In tr, this message translates to:
  /// **'Kalsın'**
  String get matrixManageKeepCard;

  /// No description provided for @matrixManageDeleteCard.
  ///
  /// In tr, this message translates to:
  /// **'Kartı Sil'**
  String get matrixManageDeleteCard;

  /// No description provided for @matrixManagePersonRemoved.
  ///
  /// In tr, this message translates to:
  /// **'{name} karttan çıkarıldı.'**
  String matrixManagePersonRemoved(String name);

  /// No description provided for @matrixManageRemoveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Çıkarılamadı: {error}'**
  String matrixManageRemoveFailed(String error);

  /// No description provided for @matrixManageNoRecordsOnDate.
  ///
  /// In tr, this message translates to:
  /// **'Bu tarihte kayıtlı görev veya izin yok.'**
  String get matrixManageNoRecordsOnDate;

  /// No description provided for @matrixManageNotePrefix.
  ///
  /// In tr, this message translates to:
  /// **'Not: {note}'**
  String matrixManageNotePrefix(String note);

  /// No description provided for @matrixManageCopyMoveTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Başka güne kopyala / taşı'**
  String get matrixManageCopyMoveTooltip;

  /// No description provided for @matrixManageEditDutyTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Görevi düzenle'**
  String get matrixManageEditDutyTooltip;

  /// No description provided for @matrixManageRemovePersonTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Personeli çıkar'**
  String get matrixManageRemovePersonTooltip;

  /// No description provided for @matrixManageAddRecordToday.
  ///
  /// In tr, this message translates to:
  /// **'Bu Güne Kayıt Ekle'**
  String get matrixManageAddRecordToday;

  /// No description provided for @matrixManageAddAnotherRecordToday.
  ///
  /// In tr, this message translates to:
  /// **'Bu Güne Başka Kayıt Ekle'**
  String get matrixManageAddAnotherRecordToday;

  /// No description provided for @matrixCalendarRemoveRecordTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı Çıkar'**
  String get matrixCalendarRemoveRecordTitle;

  /// No description provided for @matrixCalendarRemoveDayConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{name} • {day}.{month} tarihindeki {count} kayıt çıkarılsın mı?'**
  String matrixCalendarRemoveDayConfirm(
      String name, int day, int month, int count);

  /// No description provided for @matrixCalendarRecordsRemoved.
  ///
  /// In tr, this message translates to:
  /// **'{count} kayıt çıkarıldı.'**
  String matrixCalendarRecordsRemoved(int count);

  /// No description provided for @matrixCalendarRemoveSingleFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt çıkarılamadı.'**
  String get matrixCalendarRemoveSingleFailed;

  /// No description provided for @matrixCalendarBatchRemoveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Toplu Çıkar'**
  String get matrixCalendarBatchRemoveTitle;

  /// No description provided for @matrixCalendarBatchRemoveConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{name} için seçili {count} gündeki kayıtlar çıkarılsın mı?'**
  String matrixCalendarBatchRemoveConfirm(String name, int count);

  /// No description provided for @matrixCalendarRecordsRemovedPartial.
  ///
  /// In tr, this message translates to:
  /// **'{removed} kayıt çıkarıldı, {failed} kayıt çıkarılamadı.'**
  String matrixCalendarRecordsRemovedPartial(int removed, int failed);

  /// No description provided for @matrixCalendarRecordsRemoveFailedCount.
  ///
  /// In tr, this message translates to:
  /// **'{failed} kayıt çıkarılamadı.'**
  String matrixCalendarRecordsRemoveFailedCount(int failed);

  /// No description provided for @matrixCalendarAddedDaysPart.
  ///
  /// In tr, this message translates to:
  /// **'{count} güne eklendi'**
  String matrixCalendarAddedDaysPart(int count);

  /// No description provided for @matrixCalendarAddFailedSummary.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt eklenemedi ({summary})'**
  String matrixCalendarAddFailedSummary(String summary);

  /// No description provided for @matrixCalendarBatchOpenChip.
  ///
  /// In tr, this message translates to:
  /// **'Seri Açık'**
  String get matrixCalendarBatchOpenChip;

  /// No description provided for @matrixCalendarBatchToggleChip.
  ///
  /// In tr, this message translates to:
  /// **'Seri Ekle/Çıkar'**
  String get matrixCalendarBatchToggleChip;

  /// No description provided for @matrixCalendarDropToRemove.
  ///
  /// In tr, this message translates to:
  /// **'Çıkarmak için buraya bırak'**
  String get matrixCalendarDropToRemove;

  /// No description provided for @matrixGroupCountLabel.
  ///
  /// In tr, this message translates to:
  /// **'{count} grup'**
  String matrixGroupCountLabel(int count);

  /// No description provided for @matrixFreeOrEmptyDay.
  ///
  /// In tr, this message translates to:
  /// **'Boş / Serbest'**
  String get matrixFreeOrEmptyDay;

  /// No description provided for @matrixDutyStatusGroupCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} görev / durum'**
  String matrixDutyStatusGroupCount(int count);

  /// No description provided for @matrixExcelSheetName.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Faaliyet Matrisi'**
  String get matrixExcelSheetName;

  /// No description provided for @matrixExcelColSequence.
  ///
  /// In tr, this message translates to:
  /// **'S.No'**
  String get matrixExcelColSequence;

  /// No description provided for @matrixExcelColRank.
  ///
  /// In tr, this message translates to:
  /// **'Rütbesi'**
  String get matrixExcelColRank;

  /// No description provided for @matrixExcelColFullName.
  ///
  /// In tr, this message translates to:
  /// **'Adı Soyadı'**
  String get matrixExcelColFullName;

  /// No description provided for @matrixExcelColTotalX.
  ///
  /// In tr, this message translates to:
  /// **'Toplam X'**
  String get matrixExcelColTotalX;

  /// No description provided for @matrixExcelShareText.
  ///
  /// In tr, this message translates to:
  /// **'Nizam - Aylık Faaliyet Matrisi Excel Çıktısı'**
  String get matrixExcelShareText;

  /// No description provided for @matrixMedicalReportCardName.
  ///
  /// In tr, this message translates to:
  /// **'Tıbbi Rapor'**
  String get matrixMedicalReportCardName;

  /// No description provided for @analyticsXCountValue.
  ///
  /// In tr, this message translates to:
  /// **'{count} X'**
  String analyticsXCountValue(String count);

  /// No description provided for @analyticsHeroTotalXLabel.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Çarpı · Ort. {avg} X'**
  String analyticsHeroTotalXLabel(String avg);

  /// No description provided for @analyticsHeroTotalTasksValue.
  ///
  /// In tr, this message translates to:
  /// **'{count} Görev'**
  String analyticsHeroTotalTasksValue(String count);

  /// No description provided for @analyticsHeroActiveTeamsOnly.
  ///
  /// In tr, this message translates to:
  /// **'{count} Aktif Tim'**
  String analyticsHeroActiveTeamsOnly(int count);

  /// No description provided for @analyticsHeroTeamsAndTopDuty.
  ///
  /// In tr, this message translates to:
  /// **'{count} Tim · En yoğun: {duty}'**
  String analyticsHeroTeamsAndTopDuty(int count, String duty);

  /// No description provided for @analyticsEffectivePercentValue.
  ///
  /// In tr, this message translates to:
  /// **'%{pct} Fiili'**
  String analyticsEffectivePercentValue(int pct);

  /// No description provided for @analyticsHeroEffectiveSublabel.
  ///
  /// In tr, this message translates to:
  /// **'Müsait güne oran · {recorded}/{total} aktif gün'**
  String analyticsHeroEffectiveSublabel(int recorded, int total);

  /// No description provided for @analyticsHeroCompactTotalX.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Çarpı'**
  String get analyticsHeroCompactTotalX;

  /// No description provided for @analyticsHeroCompactCompletedTasks.
  ///
  /// In tr, this message translates to:
  /// **'Yapılan Görev'**
  String get analyticsHeroCompactCompletedTasks;

  /// No description provided for @analyticsHeroCompactEffectiveRate.
  ///
  /// In tr, this message translates to:
  /// **'Fiili Oran'**
  String get analyticsHeroCompactEffectiveRate;

  /// No description provided for @analyticsInsightsBanner.
  ///
  /// In tr, this message translates to:
  /// **'{count} Tespit: {insights}'**
  String analyticsInsightsBanner(int count, String insights);

  /// No description provided for @analyticsUnitBalanceScoreTitle.
  ///
  /// In tr, this message translates to:
  /// **'BİRLİK DENGE SKORU'**
  String get analyticsUnitBalanceScoreTitle;

  /// No description provided for @analyticsScoreOutOf100.
  ///
  /// In tr, this message translates to:
  /// **'{score} / 100'**
  String analyticsScoreOutOf100(int score);

  /// No description provided for @analyticsPeopleFormattedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kişi'**
  String analyticsPeopleFormattedCount(String count);

  /// No description provided for @analyticsPeopleOutOfHeadcount.
  ///
  /// In tr, this message translates to:
  /// **'{unique} / {headcount} kişi'**
  String analyticsPeopleOutOfHeadcount(String unique, String headcount);

  /// No description provided for @analyticsKpiTotalXTitle.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Çarpı (X)'**
  String get analyticsKpiTotalXTitle;

  /// No description provided for @analyticsAvgXPerPerson.
  ///
  /// In tr, this message translates to:
  /// **'Ort. {avg} X / kişi'**
  String analyticsAvgXPerPerson(String avg);

  /// No description provided for @analyticsTasksFormattedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} görev'**
  String analyticsTasksFormattedCount(String count);

  /// No description provided for @analyticsTopDutyLabel.
  ///
  /// In tr, this message translates to:
  /// **'En yoğun: {duty}'**
  String analyticsTopDutyLabel(String duty);

  /// No description provided for @analyticsActiveTeamTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aktif Tim'**
  String get analyticsActiveTeamTitle;

  /// No description provided for @analyticsTeamsFormattedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} tim'**
  String analyticsTeamsFormattedCount(String count);

  /// No description provided for @analyticsActivityDayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet Günü'**
  String get analyticsActivityDayTitle;

  /// No description provided for @analyticsActiveDaysInSelectedRange.
  ///
  /// In tr, this message translates to:
  /// **'Seçili aralıkta aktif gün'**
  String get analyticsActiveDaysInSelectedRange;

  /// No description provided for @analyticsMetricTeamParticipationTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim Katılımı'**
  String get analyticsMetricTeamParticipationTitle;

  /// No description provided for @analyticsMetricTeamParticipationTooltip.
  ///
  /// In tr, this message translates to:
  /// **'En az bir tim personelinin görevlendirildiği faaliyet; tam tim demek değildir'**
  String get analyticsMetricTeamParticipationTooltip;

  /// No description provided for @analyticsMetricDutyDayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev Günü'**
  String get analyticsMetricDutyDayTitle;

  /// No description provided for @analyticsMetricDutyDayTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Görevlendirme bulunan benzersiz takvim günü'**
  String get analyticsMetricDutyDayTooltip;

  /// No description provided for @analyticsMetricUniquePersonnelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Benzersiz Personel'**
  String get analyticsMetricUniquePersonnelTitle;

  /// No description provided for @analyticsMetricUniquePersonnelTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Görev alan kişi sayısı'**
  String get analyticsMetricUniquePersonnelTooltip;

  /// No description provided for @analyticsMetricPersonTaskTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kişi–Görev'**
  String get analyticsMetricPersonTaskTitle;

  /// No description provided for @analyticsMetricPersonTaskTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kişi-faaliyet tekil ataması'**
  String get analyticsMetricPersonTaskTooltip;

  /// No description provided for @analyticsMetricPersonDayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel–Gün'**
  String get analyticsMetricPersonDayTitle;

  /// No description provided for @analyticsMetricPersonDayTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Adam-gün toplam yükü'**
  String get analyticsMetricPersonDayTooltip;

  /// No description provided for @analyticsDutyComparisonTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev Karşılaştırması'**
  String get analyticsDutyComparisonTitle;

  /// No description provided for @analyticsParticipationShareLabel.
  ///
  /// In tr, this message translates to:
  /// **'Katılım Payı'**
  String get analyticsParticipationShareLabel;

  /// No description provided for @analyticsNoDutyDataToShow.
  ///
  /// In tr, this message translates to:
  /// **'Gösterilecek görev verisi yok.'**
  String get analyticsNoDutyDataToShow;

  /// No description provided for @analyticsDutyParticipationSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{duty}: {count} katılım (%{pct})'**
  String analyticsDutyParticipationSemantics(
      String duty, int count, String pct);

  /// No description provided for @analyticsTeamParticipationsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} tim katılımı'**
  String analyticsTeamParticipationsCount(int count);

  /// No description provided for @analyticsMonthlyTrendTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Trend'**
  String get analyticsMonthlyTrendTitle;

  /// No description provided for @analyticsLegendTeamParticipation.
  ///
  /// In tr, this message translates to:
  /// **'Tim katılımı'**
  String get analyticsLegendTeamParticipation;

  /// No description provided for @analyticsLegendDay.
  ///
  /// In tr, this message translates to:
  /// **'Gün'**
  String get analyticsLegendDay;

  /// No description provided for @analyticsNoMonthlyTrendToShow.
  ///
  /// In tr, this message translates to:
  /// **'Gösterilecek aylık trend yok.'**
  String get analyticsNoMonthlyTrendToShow;

  /// No description provided for @analyticsMonthRowSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{month}: {participations} katılım, {days} gün'**
  String analyticsMonthRowSemantics(String month, int participations, int days);

  /// No description provided for @analyticsParticipationsAbbrev.
  ///
  /// In tr, this message translates to:
  /// **'{count} k.'**
  String analyticsParticipationsAbbrev(int count);

  /// No description provided for @analyticsDaysAbbrev.
  ///
  /// In tr, this message translates to:
  /// **'{count} g.'**
  String analyticsDaysAbbrev(int count);

  /// No description provided for @analyticsNoDutyDetailsFound.
  ///
  /// In tr, this message translates to:
  /// **'Açılımı yapılacak görev detayı bulunamadı.'**
  String get analyticsNoDutyDetailsFound;

  /// No description provided for @analyticsDutyDetailBreakdownTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim ve Personel Görev Detay Açılımı'**
  String get analyticsDutyDetailBreakdownTitle;

  /// No description provided for @analyticsTeamFallbackName.
  ///
  /// In tr, this message translates to:
  /// **'Tim #{id}'**
  String analyticsTeamFallbackName(int id);

  /// No description provided for @analyticsTeamCardSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{participations} Katılım · {days} Gün · {people} Kişi · {tasks} Personel–Görev'**
  String analyticsTeamCardSubtitle(
      int participations, int days, int people, int tasks);

  /// No description provided for @analyticsDutyTileSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{participations} Katılım · {days} Gün · {people} Kişi'**
  String analyticsDutyTileSubtitle(int participations, int days, int people);

  /// No description provided for @analyticsActivitiesCountLabel.
  ///
  /// In tr, this message translates to:
  /// **'{count} Faaliyet'**
  String analyticsActivitiesCountLabel(int count);

  /// No description provided for @analyticsActivitySubtitleSameDay.
  ///
  /// In tr, this message translates to:
  /// **'{count} Personel · Durum: {status}'**
  String analyticsActivitySubtitleSameDay(int count, String status);

  /// No description provided for @analyticsActivitySubtitleWithSourceDate.
  ///
  /// In tr, this message translates to:
  /// **'{count} Personel · Durum: {status} · Başlangıç: {sourceDate}'**
  String analyticsActivitySubtitleWithSourceDate(
      int count, String status, String sourceDate);

  /// No description provided for @analyticsUnknownHistoricalAssignmentsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Timi Bilinmeyen Geçmiş Atamalar'**
  String get analyticsUnknownHistoricalAssignmentsTitle;

  /// No description provided for @analyticsUnknownHistoricalAssignmentsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Timi eşleşmeyen kayıtlar tim toplamlarına dahil edilmemiştir.'**
  String get analyticsUnknownHistoricalAssignmentsSubtitle;

  /// No description provided for @monthlyAnalyticsShareText.
  ///
  /// In tr, this message translates to:
  /// **'Aylık görev analizi'**
  String get monthlyAnalyticsShareText;

  /// No description provided for @monthlyAnalyticsExcelExportFailed.
  ///
  /// In tr, this message translates to:
  /// **'Excel dışa aktarılamadı. Tekrar deneyin.'**
  String get monthlyAnalyticsExcelExportFailed;

  /// No description provided for @monthlyAnalyticsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Görev Özeti'**
  String get monthlyAnalyticsTitle;

  /// No description provided for @monthlyAnalyticsSelectedPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Seçili dönem: {start} — {end} ({days} gün)'**
  String monthlyAnalyticsSelectedPeriod(String start, String end, String days);

  /// No description provided for @monthlyAnalyticsScopeLine.
  ///
  /// In tr, this message translates to:
  /// **'{team} · {duty} · Durum: {status}'**
  String monthlyAnalyticsScopeLine(String team, String duty, String status);

  /// No description provided for @monthlyAnalyticsPreparingExcel.
  ///
  /// In tr, this message translates to:
  /// **'Excel hazırlanıyor…'**
  String get monthlyAnalyticsPreparingExcel;

  /// No description provided for @monthlyAnalyticsExportExcel.
  ///
  /// In tr, this message translates to:
  /// **'Excel dışa aktar'**
  String get monthlyAnalyticsExportExcel;

  /// No description provided for @monthlyAnalyticsNoDutyInPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen dönemde görev kaydı bulunamadı.'**
  String get monthlyAnalyticsNoDutyInPeriod;

  /// No description provided for @monthlyAnalyticsDataScopeQualityTitle.
  ///
  /// In tr, this message translates to:
  /// **'Veri kapsamı ve kalite'**
  String get monthlyAnalyticsDataScopeQualityTitle;

  /// No description provided for @monthlyAnalyticsDataScopeQualitySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{unknown} timi bilinmeyen · {unclassified} sınıflandırılmamış'**
  String monthlyAnalyticsDataScopeQualitySubtitle(
      String unknown, String unclassified);

  /// No description provided for @monthlyAnalyticsQualityReferenceNote.
  ///
  /// In tr, this message translates to:
  /// **'Referans: {asOf}. Gelecek tarihler planlanandır; geçmiş kayıtlar tamamlanmayı kanıtlamaz. Kayıt yok, görev yapılmadığı anlamına gelmez.'**
  String monthlyAnalyticsQualityReferenceNote(String asOf);

  /// No description provided for @monthlyAnalyticsQualityTeamCoverageNote.
  ///
  /// In tr, this message translates to:
  /// **'Tim bilgisi bilinen: {known}; bilinmeyen: {unknown}; sınıflandırılmamış: {unclassified}. Tim kapsamı, tim bilgisi bilinen görevlendirmelerin payıdır.'**
  String monthlyAnalyticsQualityTeamCoverageNote(
      String known, String unknown, String unclassified);

  /// No description provided for @monthlyAnalyticsQualityCountingNote.
  ///
  /// In tr, this message translates to:
  /// **'Sayılar faaliyet başlangıç tarihindeki kişi-görev kayıtlarıdır. İki güne yayılan görev ikinci kez sayılmaz. Görev alanına karışmış personel satırları yalnız doğrulanabiliyorsa faaliyet başlığındaki görevle gösterilir. Kaynak kayıtlar değiştirilmez; belirsiz etiketler korunur.'**
  String get monthlyAnalyticsQualityCountingNote;

  /// No description provided for @monthlyAnalyticsQualityDuplicatesNote.
  ///
  /// In tr, this message translates to:
  /// **'Kaynakta yinelenen atama: {duplicates}; olası yinelenen faaliyet: {activities}.'**
  String monthlyAnalyticsQualityDuplicatesNote(
      String duplicates, String activities);

  /// No description provided for @analyticsStatusApprovedLong.
  ///
  /// In tr, this message translates to:
  /// **'Onaylanan'**
  String get analyticsStatusApprovedLong;

  /// No description provided for @analyticsStatusPending.
  ///
  /// In tr, this message translates to:
  /// **'Bekleyen'**
  String get analyticsStatusPending;

  /// No description provided for @analyticsStatusRejected.
  ///
  /// In tr, this message translates to:
  /// **'Reddedilen'**
  String get analyticsStatusRejected;

  /// No description provided for @analyticsStatusApprovedShort.
  ///
  /// In tr, this message translates to:
  /// **'Onaylı'**
  String get analyticsStatusApprovedShort;

  /// No description provided for @monthlyDailyAssignmentsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük görevlendirmeler'**
  String get monthlyDailyAssignmentsTitle;

  /// No description provided for @monthlyDailySelectDay.
  ///
  /// In tr, this message translates to:
  /// **'Gün seç'**
  String get monthlyDailySelectDay;

  /// No description provided for @monthlyDailyRecorded.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı'**
  String get monthlyDailyRecorded;

  /// No description provided for @monthlyDailyPlanned.
  ///
  /// In tr, this message translates to:
  /// **'Planlanan'**
  String get monthlyDailyPlanned;

  /// No description provided for @monthlyDailyDashNoRecord.
  ///
  /// In tr, this message translates to:
  /// **'— Kayıt yok'**
  String get monthlyDailyDashNoRecord;

  /// No description provided for @monthlyDailyPeakAssignments.
  ///
  /// In tr, this message translates to:
  /// **'En yüksek: {max} atama'**
  String monthlyDailyPeakAssignments(String max);

  /// No description provided for @monthlyDailyTouchHint.
  ///
  /// In tr, this message translates to:
  /// **'Günlük personel ataması · Ayrıntı için güne dokunun.'**
  String get monthlyDailyTouchHint;

  /// No description provided for @monthlyDailyBarSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{date}: {count} atama · {state}'**
  String monthlyDailyBarSemantics(String date, String count, String state);

  /// No description provided for @monthlyDailyPickerHelpText.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntısı görüntülenecek gün'**
  String get monthlyDailyPickerHelpText;

  /// No description provided for @monthlyDetailUniquePersonnelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev alan farklı kişi'**
  String get monthlyDetailUniquePersonnelTitle;

  /// No description provided for @monthlyDetailTotalAssignmentsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Toplam görevlendirme'**
  String get monthlyDetailTotalAssignmentsTitle;

  /// No description provided for @monthlyDetailPersonUnit.
  ///
  /// In tr, this message translates to:
  /// **'kişi'**
  String get monthlyDetailPersonUnit;

  /// No description provided for @monthlyDetailAssignmentUnit.
  ///
  /// In tr, this message translates to:
  /// **'atama'**
  String get monthlyDetailAssignmentUnit;

  /// No description provided for @monthlyDetailUniquePersonnelCompact.
  ///
  /// In tr, this message translates to:
  /// **'Farklı kişi'**
  String get monthlyDetailUniquePersonnelCompact;

  /// No description provided for @monthlyDetailAssignmentCountCompact.
  ///
  /// In tr, this message translates to:
  /// **'Atama sayısı'**
  String get monthlyDetailAssignmentCountCompact;

  /// No description provided for @monthlyDetailDutiesHeader.
  ///
  /// In tr, this message translates to:
  /// **'Görevler'**
  String get monthlyDetailDutiesHeader;

  /// No description provided for @monthlyDetailDutySemantics.
  ///
  /// In tr, this message translates to:
  /// **'{duty}: {count} atama'**
  String monthlyDetailDutySemantics(String duty, String count);

  /// No description provided for @monthlyDetailAssignmentsPill.
  ///
  /// In tr, this message translates to:
  /// **'{count} atama'**
  String monthlyDetailAssignmentsPill(String count);

  /// No description provided for @monthlyDetailTeamsHeader.
  ///
  /// In tr, this message translates to:
  /// **'Timler'**
  String get monthlyDetailTeamsHeader;

  /// No description provided for @monthlyDetailNoTeamRecords.
  ///
  /// In tr, this message translates to:
  /// **'Tim bilgisi bulunan kayıt yok.'**
  String get monthlyDetailNoTeamRecords;

  /// No description provided for @monthlyDetailTeamSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{team}: {people} farklı kişi · {total} görevlendirme'**
  String monthlyDetailTeamSemantics(String team, String people, String total);

  /// No description provided for @monthlyDetailUniquePeoplePill.
  ///
  /// In tr, this message translates to:
  /// **'{count} farklı kişi'**
  String monthlyDetailUniquePeoplePill(String count);

  /// No description provided for @monthlyDetailSinglePersonCaveat.
  ///
  /// In tr, this message translates to:
  /// **'Bir kişinin atanması tam tim görevi anlamına gelmez.'**
  String get monthlyDetailSinglePersonCaveat;

  /// No description provided for @monthlyDetailTeamsAssignedNote.
  ///
  /// In tr, this message translates to:
  /// **'{count} timden personel görevlendirildi.'**
  String monthlyDetailTeamsAssignedNote(String count);

  /// No description provided for @monthlyDetailTeamsTabWithCount.
  ///
  /// In tr, this message translates to:
  /// **'Timler ({count})'**
  String monthlyDetailTeamsTabWithCount(int count);

  /// No description provided for @monthlyDetailEmptyDayCaveat.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün için görev kaydı bulunamadı. Görev yapılmadığı sonucu çıkarılamaz.'**
  String get monthlyDetailEmptyDayCaveat;

  /// No description provided for @monthlyDetailPlannedDayCaveat.
  ///
  /// In tr, this message translates to:
  /// **'İleri tarihli görevlendirmeler planlanandır.'**
  String get monthlyDetailPlannedDayCaveat;

  /// No description provided for @monthlyDetailRecordedDayCaveat.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt bulunması görevin tamamlandığını göstermez.'**
  String get monthlyDetailRecordedDayCaveat;

  /// No description provided for @monthlyDetailUnknownTeamCount.
  ///
  /// In tr, this message translates to:
  /// **'Tim bilgisi bulunmayan: {count} atama'**
  String monthlyDetailUnknownTeamCount(String count);

  /// No description provided for @monthlyDetailHeaderOverline.
  ///
  /// In tr, this message translates to:
  /// **'Günlük ayrıntı'**
  String get monthlyDetailHeaderOverline;

  /// No description provided for @monthlyPeriodPreviousMonthTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ay'**
  String get monthlyPeriodPreviousMonthTooltip;

  /// No description provided for @monthlyPeriodPickerHelpText.
  ///
  /// In tr, this message translates to:
  /// **'Görüntülenecek ayı seçin'**
  String get monthlyPeriodPickerHelpText;

  /// No description provided for @monthlyPeriodSelectedRangeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Seçili dönem'**
  String get monthlyPeriodSelectedRangeLabel;

  /// No description provided for @monthlyPeriodNextMonthTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ay'**
  String get monthlyPeriodNextMonthTooltip;

  /// No description provided for @monthlySummaryHeadcountTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel mevcudu (güncel)'**
  String get monthlySummaryHeadcountTitle;

  /// No description provided for @monthlySummaryTotalXLowerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Toplam çarpı (X)'**
  String get monthlySummaryTotalXLowerTitle;

  /// No description provided for @monthlySummaryCoverageLine.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt bulunan gün: {recorded} / {total} · Tim bilgisi kapsaması: %{coverage}'**
  String monthlySummaryCoverageLine(
      String recorded, String total, String coverage);

  /// No description provided for @monthlySummaryHeadcountUnknownNote.
  ///
  /// In tr, this message translates to:
  /// **'Güncel personel mevcudu bilinmiyor; görev kayıtlarından türetilmez.'**
  String get monthlySummaryHeadcountUnknownNote;

  /// No description provided for @monthlySummaryHeadcountKnownNote.
  ///
  /// In tr, this message translates to:
  /// **'Güncel mevcut{asOfPart}: yetkili aktif, demo olmayan personel. Ay, görev ve durum filtresinden bağımsızdır.'**
  String monthlySummaryHeadcountKnownNote(String asOfPart);

  /// No description provided for @monthlyReportDutyDistributionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev dağılımı'**
  String get monthlyReportDutyDistributionTitle;

  /// No description provided for @monthlyReportDutyDistributionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Yüzdeler, seçili dönemdeki tüm görevlendirmelerin payıdır.'**
  String get monthlyReportDutyDistributionSubtitle;

  /// No description provided for @monthlyReportTeamDutyMatrixTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim × görev matrisi'**
  String get monthlyReportTeamDutyMatrixTitle;

  /// No description provided for @monthlyReportTeamDutyMatrixSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Her hücre farklı kişi / atama sayısıdır. Satır toplamındaki kişiler görevler arasında tekilleştirilir. Yana kaydırın.'**
  String get monthlyReportTeamDutyMatrixSubtitle;

  /// No description provided for @monthlyReportNoAuthorizedTeams.
  ///
  /// In tr, this message translates to:
  /// **'Yetkili tim kaydı bulunamadı.'**
  String get monthlyReportNoAuthorizedTeams;

  /// No description provided for @monthlyReportColTeam.
  ///
  /// In tr, this message translates to:
  /// **'Tim'**
  String get monthlyReportColTeam;

  /// No description provided for @monthlyReportColTotal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get monthlyReportColTotal;

  /// No description provided for @monthlyReportDutyRowLabel.
  ///
  /// In tr, this message translates to:
  /// **'{duty} · {count} atama · %{pct}'**
  String monthlyReportDutyRowLabel(String duty, String count, String pct);

  /// No description provided for @monthlyReportMatrixCellValue.
  ///
  /// In tr, this message translates to:
  /// **'{people} kişi / {assignments} atama'**
  String monthlyReportMatrixCellValue(String people, String assignments);

  /// No description provided for @personnelCalendarNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Personel kaydı bulunamadı.'**
  String get personnelCalendarNotFound;

  /// No description provided for @personnelCalendarOpenFullMatrix.
  ///
  /// In tr, this message translates to:
  /// **'Tam Aylık Matrisi Aç'**
  String get personnelCalendarOpenFullMatrix;

  /// No description provided for @personnelXOpenTeamCalendarFailed.
  ///
  /// In tr, this message translates to:
  /// **'Tim takvimi açılamadı: {error}'**
  String personnelXOpenTeamCalendarFailed(String error);

  /// No description provided for @personnelXTrackingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Personel Çarpı (X) Takibi'**
  String get personnelXTrackingTitle;

  /// No description provided for @personnelXMatrixButton.
  ///
  /// In tr, this message translates to:
  /// **'Matris'**
  String get personnelXMatrixButton;

  /// No description provided for @personnelXNoRecordsInPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen dönemde çarpı (X) kaydı bulunamadı.'**
  String get personnelXNoRecordsInPeriod;

  /// No description provided for @personnelXTeamMonthlyCalendarTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Tim aylık takvimi'**
  String get personnelXTeamMonthlyCalendarTooltip;

  /// No description provided for @personnelXStreakShort.
  ///
  /// In tr, this message translates to:
  /// **'{days}g seri'**
  String personnelXStreakShort(int days);

  /// No description provided for @personnelXLeaveShort.
  ///
  /// In tr, this message translates to:
  /// **'{days}g iz/rap'**
  String personnelXLeaveShort(int days);

  /// No description provided for @personnelXBreakdownDayItem.
  ///
  /// In tr, this message translates to:
  /// **'{duty}: {days}g'**
  String personnelXBreakdownDayItem(String duty, int days);

  /// No description provided for @personnelXRibbonLeaveBadge.
  ///
  /// In tr, this message translates to:
  /// **'İZ {days}'**
  String personnelXRibbonLeaveBadge(int days);

  /// No description provided for @personnelXLeaveReportLegend.
  ///
  /// In tr, this message translates to:
  /// **'İZ/RAP'**
  String get personnelXLeaveReportLegend;

  /// No description provided for @personnelXDutyColorsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev Renkleri ({count})'**
  String personnelXDutyColorsTitle(int count);

  /// No description provided for @personnelXLegendCollapse.
  ///
  /// In tr, this message translates to:
  /// **'Daralt'**
  String get personnelXLegendCollapse;

  /// No description provided for @analyticsDatePickerHelp.
  ///
  /// In tr, this message translates to:
  /// **'Görev tarihi'**
  String get analyticsDatePickerHelp;

  /// No description provided for @analyticsRangePickerHelp.
  ///
  /// In tr, this message translates to:
  /// **'Rapor dönemi · en fazla 366 gün'**
  String get analyticsRangePickerHelp;

  /// No description provided for @analyticsMax366DaysError.
  ///
  /// In tr, this message translates to:
  /// **'En fazla 366 gün seçin.'**
  String get analyticsMax366DaysError;

  /// No description provided for @analyticsPreviousDayTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Önceki gün'**
  String get analyticsPreviousDayTooltip;

  /// No description provided for @analyticsNextDayTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki gün'**
  String get analyticsNextDayTooltip;

  /// No description provided for @analyticsTodayButton.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get analyticsTodayButton;

  /// No description provided for @analyticsSelectPeriodButton.
  ///
  /// In tr, this message translates to:
  /// **'Dönem seç'**
  String get analyticsSelectPeriodButton;

  /// No description provided for @analyticsHideFilters.
  ///
  /// In tr, this message translates to:
  /// **'Filtreleri gizle'**
  String get analyticsHideFilters;

  /// No description provided for @analyticsShowFilters.
  ///
  /// In tr, this message translates to:
  /// **'Tim, görev ve onay filtreleri'**
  String get analyticsShowFilters;

  /// No description provided for @analyticsAllTeamsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tüm timler'**
  String get analyticsAllTeamsLabel;

  /// No description provided for @analyticsSelectedTeamFallback.
  ///
  /// In tr, this message translates to:
  /// **'Seçili tim'**
  String get analyticsSelectedTeamFallback;

  /// No description provided for @analyticsAllDutiesLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tüm görevler'**
  String get analyticsAllDutiesLabel;

  /// No description provided for @analyticsActiveFilterSummary.
  ///
  /// In tr, this message translates to:
  /// **'Aktif filtre: {team} · {duty} · {status}'**
  String analyticsActiveFilterSummary(String team, String duty, String status);

  /// No description provided for @analyticsAllAuthorizedTeams.
  ///
  /// In tr, this message translates to:
  /// **'Tüm yetkili timler'**
  String get analyticsAllAuthorizedTeams;

  /// No description provided for @analyticsSelectedTeamUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Seçili tim kullanılamıyor'**
  String get analyticsSelectedTeamUnavailable;

  /// No description provided for @analyticsDutyFieldLabel.
  ///
  /// In tr, this message translates to:
  /// **'Görev'**
  String get analyticsDutyFieldLabel;

  /// No description provided for @analyticsApprovalStatusFieldLabel.
  ///
  /// In tr, this message translates to:
  /// **'Onay durumu'**
  String get analyticsApprovalStatusFieldLabel;

  /// No description provided for @analyticsRecordChecksTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt kontrolleri'**
  String get analyticsRecordChecksTitle;

  /// No description provided for @analyticsRecordChecksDetail.
  ///
  /// In tr, this message translates to:
  /// **'{duplicates} tekrarlanan atama tekilleştirildi. {activities} olası mükerrer faaliyet ayrı tutuldu.'**
  String analyticsRecordChecksDetail(int duplicates, int activities);

  /// No description provided for @analyticsUnknownTeamsCountTitle.
  ///
  /// In tr, this message translates to:
  /// **'{count} atamanın tim bilgisi eksik'**
  String analyticsUnknownTeamsCountTitle(int count);

  /// No description provided for @analyticsUnknownTeamsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Nedenini ve kayıtları görüntüle'**
  String get analyticsUnknownTeamsSubtitle;

  /// No description provided for @analyticsUnknownTeamsDetailTitle.
  ///
  /// In tr, this message translates to:
  /// **'Timi belirlenemeyen atamalar'**
  String get analyticsUnknownTeamsDetailTitle;

  /// No description provided for @analyticsUnknownTeamsDetailExplanation.
  ///
  /// In tr, this message translates to:
  /// **'Görev tarihindeki tim bilgisi kayıtlı değil. Güncel tim bilgisi geçmişe uygulanmaz.'**
  String get analyticsUnknownTeamsDetailExplanation;

  /// No description provided for @analyticsPdfShareText.
  ///
  /// In tr, this message translates to:
  /// **'Görev, Tim ve Çarpı (X) Analiz Raporu'**
  String get analyticsPdfShareText;

  /// No description provided for @analyticsPdfExportFailed.
  ///
  /// In tr, this message translates to:
  /// **'PDF raporu oluşturulamadı. Tekrar deneyin.'**
  String get analyticsPdfExportFailed;

  /// No description provided for @analyticsWatchRosterTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet çizelgesi'**
  String get analyticsWatchRosterTooltip;

  /// No description provided for @analyticsPdfSummaryTooltip.
  ///
  /// In tr, this message translates to:
  /// **'PDF özet raporu'**
  String get analyticsPdfSummaryTooltip;

  /// No description provided for @analyticsSettingsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Analiz ayarları'**
  String get analyticsSettingsTooltip;

  /// No description provided for @analyticsLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Analiz yüklenemedi.'**
  String get analyticsLoadFailed;

  /// No description provided for @analyticsAdvancedChartsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Grafikler ve aylık eğilimler'**
  String get analyticsAdvancedChartsTitle;

  /// No description provided for @analyticsTeamActivityDetailsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim bazında faaliyet ayrıntıları'**
  String get analyticsTeamActivityDetailsTitle;

  /// No description provided for @analyticsTabTeams.
  ///
  /// In tr, this message translates to:
  /// **'Timler'**
  String get analyticsTabTeams;

  /// No description provided for @analyticsTabMonthlyBreakdown.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Döküm'**
  String get analyticsTabMonthlyBreakdown;

  /// No description provided for @analyticsTabRecordDetails.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt Ayrıntısı'**
  String get analyticsTabRecordDetails;

  /// No description provided for @analyticsFiltersLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Filtreler yüklenemedi.'**
  String get analyticsFiltersLoadFailed;

  /// No description provided for @analyticsMethodologyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Analiz Metodolojisi'**
  String get analyticsMethodologyTitle;

  /// No description provided for @analyticsToggleTheme.
  ///
  /// In tr, this message translates to:
  /// **'Temayı değiştir'**
  String get analyticsToggleTheme;

  /// No description provided for @analyticsRefresh.
  ///
  /// In tr, this message translates to:
  /// **'Yenile'**
  String get analyticsRefresh;

  /// No description provided for @analyticsMethodologyDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev kayıtları nasıl sayılır?'**
  String get analyticsMethodologyDialogTitle;

  /// No description provided for @analyticsMethodologyDialogBody.
  ///
  /// In tr, this message translates to:
  /// **'Her tim seçilen tarihte bir kez listelenir. Kişi sayıları tekil personeldir. Her faaliyet ve görev ayrı bir görev kaydıdır; matriste birden fazla güne işaretlenmesi yeni kayıt oluşturmaz. Önceki günden devam eden görevin başlangıç tarihi detayda korunur. Bir kişinin katılımı tüm timin görevlendirildiği anlamına gelmez. Bu ekran kayıtları değiştirmez.'**
  String get analyticsMethodologyDialogBody;

  /// No description provided for @teamReportDailyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Tim Görevleri'**
  String get teamReportDailyTitle;

  /// No description provided for @teamReportPeriodTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim Görev Raporu'**
  String get teamReportPeriodTitle;

  /// No description provided for @teamReportHeaderStats.
  ///
  /// In tr, this message translates to:
  /// **'Personel görevlendirilen timler: {teams} · {people} farklı kişi'**
  String teamReportHeaderStats(int teams, int people);

  /// No description provided for @teamReportEmptyPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen dönemde görevlendirme kaydı yok.'**
  String get teamReportEmptyPeriod;

  /// No description provided for @teamReportInactiveTeamsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı olmayan timler ({count})'**
  String teamReportInactiveTeamsTitle(int count);

  /// No description provided for @teamReportZeroRecords.
  ///
  /// In tr, this message translates to:
  /// **'0 kayıt'**
  String get teamReportZeroRecords;

  /// No description provided for @teamReportAvgXPart.
  ///
  /// In tr, this message translates to:
  /// **' · Ort. {avg} X'**
  String teamReportAvgXPart(String avg);

  /// No description provided for @teamReportDetailsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Tim detayları'**
  String get teamReportDetailsTooltip;

  /// No description provided for @teamReportCardSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{tasks} görev · {people} kişi{avgPart}'**
  String teamReportCardSubtitle(int tasks, int people, String avgPart);

  /// No description provided for @teamLoadRangeTitle.
  ///
  /// In tr, this message translates to:
  /// **'TİM YÜK ARALIĞI · MİN — ORT — MAX'**
  String get teamLoadRangeTitle;

  /// No description provided for @teamLoadRangeUnitAvg.
  ///
  /// In tr, this message translates to:
  /// **'Birlik Ort: {avg} X'**
  String teamLoadRangeUnitAvg(String avg);

  /// No description provided for @teamLoadRangeRowStats.
  ///
  /// In tr, this message translates to:
  /// **'{min}–{max} X  (Ort. {avg})'**
  String teamLoadRangeRowStats(int min, int max, String avg);

  /// No description provided for @teamMonthlyEmptyFiltered.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen filtrelerde aylık tim görev kaydı bulunamadı.'**
  String get teamMonthlyEmptyFiltered;

  /// No description provided for @teamMonthlyBalanceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Timler Arası Görev Denge Analizi'**
  String get teamMonthlyBalanceTitle;

  /// No description provided for @teamMonthlyBalanceDescription.
  ///
  /// In tr, this message translates to:
  /// **'Tim bazında görev alan farklı kişiler ve görevlendirmeler gösterilir. Bir kişinin atanması tam tim görevi anlamına gelmez. Kişi-görev sayısı personel mevcudu değildir.'**
  String get teamMonthlyBalanceDescription;

  /// No description provided for @teamMonthlyDistributionTableTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Tim Görev Dağılım Tablosu'**
  String get teamMonthlyDistributionTableTitle;

  /// No description provided for @teamMonthlyStatPersonTask.
  ///
  /// In tr, this message translates to:
  /// **'kişi-görev'**
  String get teamMonthlyStatPersonTask;

  /// No description provided for @teamMonthlyStatDutyDay.
  ///
  /// In tr, this message translates to:
  /// **'görev günü'**
  String get teamMonthlyStatDutyDay;

  /// No description provided for @teamMonthlyStatUniquePerson.
  ///
  /// In tr, this message translates to:
  /// **'farklı kişi'**
  String get teamMonthlyStatUniquePerson;

  /// No description provided for @teamMonthlyDutyRowSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{tasks} kişi-görev · {people} farklı kişi · {days} gün'**
  String teamMonthlyDutyRowSubtitle(int tasks, int people, int days);

  /// No description provided for @teamMonthlyMonthSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{tasks} kişi-görev · {days} gün'**
  String teamMonthlyMonthSubtitle(int tasks, int days);

  /// No description provided for @teamMonthlyMonthDutySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{tasks} kişi-görev · {people} kişi · {days} gün'**
  String teamMonthlyMonthDutySubtitle(int tasks, int people, int days);

  /// No description provided for @teamMonthlyPersonnelInDutyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görevdeki Personel'**
  String get teamMonthlyPersonnelInDutyTitle;

  /// No description provided for @teamMonthlyPersonnelInDutyStats.
  ///
  /// In tr, this message translates to:
  /// **'{tasks} kişi-görev · {people} farklı kişi'**
  String teamMonthlyPersonnelInDutyStats(int tasks, int people);

  /// No description provided for @teamMonthlyNoNewAssignmentsInPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemde başlayan yeni görevlendirme yok.'**
  String get teamMonthlyNoNewAssignmentsInPeriod;

  /// No description provided for @teamReportDetailsHeaderStats.
  ///
  /// In tr, this message translates to:
  /// **'{records} görev kaydı · {people} farklı kişi'**
  String teamReportDetailsHeaderStats(int records, int people);

  /// No description provided for @teamReportDetailsDateAndPeople.
  ///
  /// In tr, this message translates to:
  /// **'{date} · {people} kişi'**
  String teamReportDetailsDateAndPeople(String date, int people);

  /// No description provided for @analyticsExcelSheetSummary.
  ///
  /// In tr, this message translates to:
  /// **'Özet'**
  String get analyticsExcelSheetSummary;

  /// No description provided for @analyticsExcelSheetDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get analyticsExcelSheetDaily;

  /// No description provided for @analyticsExcelSheetDuties.
  ///
  /// In tr, this message translates to:
  /// **'Görevler'**
  String get analyticsExcelSheetDuties;

  /// No description provided for @analyticsExcelSheetTeamMatrix.
  ///
  /// In tr, this message translates to:
  /// **'Tim Matrisi'**
  String get analyticsExcelSheetTeamMatrix;

  /// No description provided for @analyticsExcelSheetQuality.
  ///
  /// In tr, this message translates to:
  /// **'Kalite'**
  String get analyticsExcelSheetQuality;

  /// No description provided for @analyticsExcelSheetPersonnelX.
  ///
  /// In tr, this message translates to:
  /// **'Personel X'**
  String get analyticsExcelSheetPersonnelX;

  /// No description provided for @analyticsExcelSummaryColMetric.
  ///
  /// In tr, this message translates to:
  /// **'Aylık görev özeti'**
  String get analyticsExcelSummaryColMetric;

  /// No description provided for @analyticsExcelSummaryColValue.
  ///
  /// In tr, this message translates to:
  /// **'Değer'**
  String get analyticsExcelSummaryColValue;

  /// No description provided for @analyticsExcelStartInclusive.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç (dahil)'**
  String get analyticsExcelStartInclusive;

  /// No description provided for @analyticsExcelEndInclusive.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş (dahil)'**
  String get analyticsExcelEndInclusive;

  /// No description provided for @analyticsExcelReferenceDate.
  ///
  /// In tr, this message translates to:
  /// **'Referans tarihi'**
  String get analyticsExcelReferenceDate;

  /// No description provided for @analyticsExcelTeamScope.
  ///
  /// In tr, this message translates to:
  /// **'Tim kapsamı'**
  String get analyticsExcelTeamScope;

  /// No description provided for @analyticsExcelDutyScope.
  ///
  /// In tr, this message translates to:
  /// **'Görev kapsamı'**
  String get analyticsExcelDutyScope;

  /// No description provided for @analyticsExcelStatusScope.
  ///
  /// In tr, this message translates to:
  /// **'Durum kapsamı'**
  String get analyticsExcelStatusScope;

  /// No description provided for @analyticsExcelTotalAssignmentsNotPeople.
  ///
  /// In tr, this message translates to:
  /// **'Toplam görevlendirme (kişi sayısı değil)'**
  String get analyticsExcelTotalAssignmentsNotPeople;

  /// No description provided for @analyticsExcelRecordedDays.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt bulunan gün'**
  String get analyticsExcelRecordedDays;

  /// No description provided for @analyticsExcelSelectedDays.
  ///
  /// In tr, this message translates to:
  /// **'Seçili gün'**
  String get analyticsExcelSelectedDays;

  /// No description provided for @analyticsExcelKnownTeamAssignments.
  ///
  /// In tr, this message translates to:
  /// **'Timi bilinen görevlendirme'**
  String get analyticsExcelKnownTeamAssignments;

  /// No description provided for @analyticsExcelUnknownTeamAssignments.
  ///
  /// In tr, this message translates to:
  /// **'Timi bilinmeyen görevlendirme'**
  String get analyticsExcelUnknownTeamAssignments;

  /// No description provided for @analyticsExcelTeamCoveragePct.
  ///
  /// In tr, this message translates to:
  /// **'Tim bilgisi kapsamı (%)'**
  String get analyticsExcelTeamCoveragePct;

  /// No description provided for @analyticsExcelUnrecordedDays.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt bulunmayan gün'**
  String get analyticsExcelUnrecordedDays;

  /// No description provided for @analyticsExcelPlannedAssignments.
  ///
  /// In tr, this message translates to:
  /// **'Planlanan görevlendirme'**
  String get analyticsExcelPlannedAssignments;

  /// No description provided for @analyticsExcelHeadcountDate.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut bilgisi tarihi'**
  String get analyticsExcelHeadcountDate;

  /// No description provided for @analyticsExcelColDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih'**
  String get analyticsExcelColDate;

  /// No description provided for @analyticsExcelColAssignment.
  ///
  /// In tr, this message translates to:
  /// **'Görevlendirme'**
  String get analyticsExcelColAssignment;

  /// No description provided for @analyticsExcelColDateNature.
  ///
  /// In tr, this message translates to:
  /// **'Tarih niteliği'**
  String get analyticsExcelColDateNature;

  /// No description provided for @analyticsExcelColRecordedAssignment.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı atama'**
  String get analyticsExcelColRecordedAssignment;

  /// No description provided for @analyticsExcelColPlannedAssignment.
  ///
  /// In tr, this message translates to:
  /// **'Planlanan atama'**
  String get analyticsExcelColPlannedAssignment;

  /// No description provided for @analyticsExcelPastOrToday.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş / bugün'**
  String get analyticsExcelPastOrToday;

  /// No description provided for @analyticsExcelColSharePct.
  ///
  /// In tr, this message translates to:
  /// **'Pay (%)'**
  String get analyticsExcelColSharePct;

  /// No description provided for @analyticsExcelDutyUniquePeopleCol.
  ///
  /// In tr, this message translates to:
  /// **'{duty} · farklı kişi'**
  String analyticsExcelDutyUniquePeopleCol(String duty);

  /// No description provided for @analyticsExcelDutyAssignmentCol.
  ///
  /// In tr, this message translates to:
  /// **'{duty} · görevlendirme'**
  String analyticsExcelDutyAssignmentCol(String duty);

  /// No description provided for @analyticsExcelTotalUniquePeople.
  ///
  /// In tr, this message translates to:
  /// **'Toplam farklı kişi'**
  String get analyticsExcelTotalUniquePeople;

  /// No description provided for @analyticsExcelQualityColCheck.
  ///
  /// In tr, this message translates to:
  /// **'Kontrol / tanım'**
  String get analyticsExcelQualityColCheck;

  /// No description provided for @analyticsExcelQualityColExplanation.
  ///
  /// In tr, this message translates to:
  /// **'Değer / açıklama'**
  String get analyticsExcelQualityColExplanation;

  /// No description provided for @analyticsExcelUnclassifiedDuty.
  ///
  /// In tr, this message translates to:
  /// **'Sınıflandırılmamış görev'**
  String get analyticsExcelUnclassifiedDuty;

  /// No description provided for @analyticsExcelQualityCountingUnit.
  ///
  /// In tr, this message translates to:
  /// **'Sayım birimi'**
  String get analyticsExcelQualityCountingUnit;

  /// No description provided for @analyticsExcelQualityCountingUnitDesc.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet / personel / tarihsel tim / normalize görev başına tek görevlendirme.'**
  String get analyticsExcelQualityCountingUnitDesc;

  /// No description provided for @analyticsExcelQualityDateDesc.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak faaliyet tarihi sayılır; iki günlük kapsama ayrıca eklenmez.'**
  String get analyticsExcelQualityDateDesc;

  /// No description provided for @analyticsExcelQualityTeamMatrix.
  ///
  /// In tr, this message translates to:
  /// **'Tim matrisi'**
  String get analyticsExcelQualityTeamMatrix;

  /// No description provided for @analyticsExcelQualityTeamMatrixDesc.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız bilinen tarihsel timler. Bilinmeyen timler genel toplamda yer alır.'**
  String get analyticsExcelQualityTeamMatrixDesc;

  /// No description provided for @analyticsExcelQualityPlannedDesc.
  ///
  /// In tr, this message translates to:
  /// **'Referans tarihinden sonraki kaynak tarihler planlanandır.'**
  String get analyticsExcelQualityPlannedDesc;

  /// No description provided for @analyticsExcelQualityCompletion.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanma'**
  String get analyticsExcelQualityCompletion;

  /// No description provided for @analyticsExcelQualityCompletionDesc.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş tarih tamamlanmış görev kanıtı değildir.'**
  String get analyticsExcelQualityCompletionDesc;

  /// No description provided for @analyticsExcelQualityEmptyDay.
  ///
  /// In tr, this message translates to:
  /// **'Boş gün'**
  String get analyticsExcelQualityEmptyDay;

  /// No description provided for @analyticsExcelQualityEmptyDayDesc.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt yok anlamına gelir; görev yapılmadığını kanıtlamaz.'**
  String get analyticsExcelQualityEmptyDayDesc;

  /// No description provided for @analyticsExcelQualityDutyNames.
  ///
  /// In tr, this message translates to:
  /// **'Görev adları'**
  String get analyticsExcelQualityDutyNames;

  /// No description provided for @analyticsExcelQualityDutyNamesDesc.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız açık HAZIRKITA alias eşlemesi uygulanır; diğer etiketleri gözden geçirin.'**
  String get analyticsExcelQualityDutyNamesDesc;

  /// No description provided for @analyticsExcelQualityScope.
  ///
  /// In tr, this message translates to:
  /// **'Kapsam'**
  String get analyticsExcelQualityScope;

  /// No description provided for @analyticsExcelQualityScopeDesc.
  ///
  /// In tr, this message translates to:
  /// **'Seçili başlangıç ve bitiş dahil edilir; kısmi dönem tam ay sayılmaz.'**
  String get analyticsExcelQualityScopeDesc;

  /// No description provided for @analyticsExcelQualityTeamCoverage.
  ///
  /// In tr, this message translates to:
  /// **'Tim bilgisi kapsamı'**
  String get analyticsExcelQualityTeamCoverage;

  /// No description provided for @analyticsExcelQualityTeamCoverageDesc.
  ///
  /// In tr, this message translates to:
  /// **'Timi bilinen görevlendirme / tüm görevlendirmeler; veri yoksa 0.'**
  String get analyticsExcelQualityTeamCoverageDesc;

  /// No description provided for @analyticsExcelQualityHeadcountDesc.
  ///
  /// In tr, this message translates to:
  /// **'Yetkili, aktif, demo olmayan personelin güncel mevcudu; tarih/görev/durum filtrelerinden bağımsızdır. Geçmiş ay mevcudu değildir.'**
  String get analyticsExcelQualityHeadcountDesc;

  /// No description provided for @analyticsExcelQualityUniquePeopleDesc.
  ///
  /// In tr, this message translates to:
  /// **'Seçili dönemdeki farklı personel sayısıdır. Aynı kişi birden çok görevlendirmede yer alabilir.'**
  String get analyticsExcelQualityUniquePeopleDesc;

  /// No description provided for @analyticsExcelQualityMatrixPeople.
  ///
  /// In tr, this message translates to:
  /// **'Tim matrisi kişi sayıları'**
  String get analyticsExcelQualityMatrixPeople;

  /// No description provided for @analyticsExcelQualityMatrixPeopleDesc.
  ///
  /// In tr, this message translates to:
  /// **'Görev başına farklı kişi sayıları toplanmaz. Bir görevli bütün timin görev aldığı anlamına gelmez.'**
  String get analyticsExcelQualityMatrixPeopleDesc;

  /// No description provided for @analyticsExcelColNetXDays.
  ///
  /// In tr, this message translates to:
  /// **'Net X Günü'**
  String get analyticsExcelColNetXDays;

  /// No description provided for @analyticsExcelColDutyBreakdown.
  ///
  /// In tr, this message translates to:
  /// **'Görev Kırılımı'**
  String get analyticsExcelColDutyBreakdown;

  /// No description provided for @analyticsExcelChartDrawingName.
  ///
  /// In tr, this message translates to:
  /// **'Görevlendirme {index}'**
  String analyticsExcelChartDrawingName(int index);

  /// No description provided for @analyticsPdfAllTeams.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Timler'**
  String get analyticsPdfAllTeams;

  /// No description provided for @analyticsPdfAllDuties.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Görevler'**
  String get analyticsPdfAllDuties;

  /// No description provided for @analyticsPdfDocTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Görev, Tim ve Çarpı (X) Brifing Raporu'**
  String get analyticsPdfDocTitle;

  /// No description provided for @analyticsPdfHeaderTitle.
  ///
  /// In tr, this message translates to:
  /// **'AYLIK GÖREV, TİM VE ÇARPI (X) BRİFİNG RAPORU'**
  String get analyticsPdfHeaderTitle;

  /// No description provided for @analyticsPdfFooterGenerated.
  ///
  /// In tr, this message translates to:
  /// **'NİZAM · Oluşturma: {dateTime}'**
  String analyticsPdfFooterGenerated(String dateTime);

  /// No description provided for @analyticsPdfFooterPage.
  ///
  /// In tr, this message translates to:
  /// **'Sayfa {page} / {total}'**
  String analyticsPdfFooterPage(int page, int total);

  /// No description provided for @analyticsPdfEndOfMonthInsights.
  ///
  /// In tr, this message translates to:
  /// **'Ay Sonu Tespitleri: {insights}'**
  String analyticsPdfEndOfMonthInsights(String insights);

  /// No description provided for @analyticsPdfSection1Title.
  ///
  /// In tr, this message translates to:
  /// **'1. Tim Yük ve Denge Analizi'**
  String get analyticsPdfSection1Title;

  /// No description provided for @analyticsPdfNoTeamRecords.
  ///
  /// In tr, this message translates to:
  /// **'Tim kaydı yok.'**
  String get analyticsPdfNoTeamRecords;

  /// No description provided for @analyticsPdfColMinAvgMax.
  ///
  /// In tr, this message translates to:
  /// **'Min–Ort–Max'**
  String get analyticsPdfColMinAvgMax;

  /// No description provided for @analyticsPdfColEffectivePct.
  ///
  /// In tr, this message translates to:
  /// **'Fiili %'**
  String get analyticsPdfColEffectivePct;

  /// No description provided for @analyticsPdfSection2Title.
  ///
  /// In tr, this message translates to:
  /// **'2. Görev Türü Dağılımı'**
  String get analyticsPdfSection2Title;

  /// No description provided for @analyticsPdfNoDutyRecords.
  ///
  /// In tr, this message translates to:
  /// **'Görev kaydı yok.'**
  String get analyticsPdfNoDutyRecords;

  /// No description provided for @analyticsPdfColDutyType.
  ///
  /// In tr, this message translates to:
  /// **'Görev Türü'**
  String get analyticsPdfColDutyType;

  /// No description provided for @analyticsPdfColPerson.
  ///
  /// In tr, this message translates to:
  /// **'Kişi'**
  String get analyticsPdfColPerson;

  /// No description provided for @analyticsPdfSection3Title.
  ///
  /// In tr, this message translates to:
  /// **'3. Personel Net Çarpı (X) ve Görev Kırılımı'**
  String get analyticsPdfSection3Title;

  /// No description provided for @analyticsPdfNoPersonnelXRecords.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen dönemde personel çarpı kaydı bulunamadı.'**
  String get analyticsPdfNoPersonnelXRecords;

  /// No description provided for @analyticsPdfColNetX.
  ///
  /// In tr, this message translates to:
  /// **'Net X'**
  String get analyticsPdfColNetX;

  /// No description provided for @analyticsPdfColDutyDayBreakdown.
  ///
  /// In tr, this message translates to:
  /// **'Görev Türü Gün Kırılımı'**
  String get analyticsPdfColDutyDayBreakdown;

  /// No description provided for @analyticsPdfKpiTotalX.
  ///
  /// In tr, this message translates to:
  /// **'TOPLAM ÇARPI'**
  String get analyticsPdfKpiTotalX;

  /// No description provided for @analyticsPdfKpiCompletedTasks.
  ///
  /// In tr, this message translates to:
  /// **'YAPILAN GÖREV'**
  String get analyticsPdfKpiCompletedTasks;

  /// No description provided for @analyticsPdfKpiActiveTeamPerson.
  ///
  /// In tr, this message translates to:
  /// **'AKTİF TİM / KİŞİ'**
  String get analyticsPdfKpiActiveTeamPerson;

  /// No description provided for @analyticsPdfKpiEffectiveRate.
  ///
  /// In tr, this message translates to:
  /// **'FİİLİ ORAN'**
  String get analyticsPdfKpiEffectiveRate;

  /// No description provided for @analyticsPdfKpiAvailableDayRatio.
  ///
  /// In tr, this message translates to:
  /// **'Müsait güne oran'**
  String get analyticsPdfKpiAvailableDayRatio;

  /// No description provided for @analyticsPdfKpiBalanceScore.
  ///
  /// In tr, this message translates to:
  /// **'DENGE SKORU'**
  String get analyticsPdfKpiBalanceScore;

  /// No description provided for @analyticsDaysShortValue.
  ///
  /// In tr, this message translates to:
  /// **'{days}g'**
  String analyticsDaysShortValue(int days);

  /// No description provided for @analyticsInvalidCalendarDate.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz takvim tarihi'**
  String get analyticsInvalidCalendarDate;

  /// No description provided for @analyticsRangeMustBe1To366Days.
  ///
  /// In tr, this message translates to:
  /// **'Aralık 1–366 gün olmalı'**
  String get analyticsRangeMustBe1To366Days;

  /// No description provided for @analyticsBalanceBalanced.
  ///
  /// In tr, this message translates to:
  /// **'Dengeli'**
  String get analyticsBalanceBalanced;

  /// No description provided for @analyticsBalanceModerate.
  ///
  /// In tr, this message translates to:
  /// **'Orta Denge'**
  String get analyticsBalanceModerate;

  /// No description provided for @analyticsBalanceUnbalanced.
  ///
  /// In tr, this message translates to:
  /// **'Dengesiz'**
  String get analyticsBalanceUnbalanced;

  /// No description provided for @analyticsInsightTeamAboveAvg.
  ///
  /// In tr, this message translates to:
  /// **'{teamName} ortalamadan +%{diffPct} yüklü'**
  String analyticsInsightTeamAboveAvg(String teamName, int diffPct);

  /// No description provided for @analyticsInsightConsecutiveX.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün kesintisiz X ({shortName})'**
  String analyticsInsightConsecutiveX(int days, String shortName);

  /// No description provided for @analyticsInsightHighLeaveTeam.
  ///
  /// In tr, this message translates to:
  /// **'{teamName} {leaveDays} gün İZ/RAP (%{effPct} fiili)'**
  String analyticsInsightHighLeaveTeam(
      String teamName, int leaveDays, int effPct);

  /// No description provided for @activityArchiveExportDayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günün çıktısını al'**
  String get activityArchiveExportDayTitle;

  /// No description provided for @activityArchiveExportSelectedButton.
  ///
  /// In tr, this message translates to:
  /// **'Seçilenlerin çıktısını al'**
  String get activityArchiveExportSelectedButton;

  /// No description provided for @activityDetailLoading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor…'**
  String get activityDetailLoading;

  /// No description provided for @activityDetailNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet artık mevcut değil.'**
  String get activityDetailNotFound;

  /// No description provided for @activityTemplateHeybet.
  ///
  /// In tr, this message translates to:
  /// **'Heybet'**
  String get activityTemplateHeybet;

  /// No description provided for @activityTemplateHazirKita.
  ///
  /// In tr, this message translates to:
  /// **'Hazır Kıta'**
  String get activityTemplateHazirKita;

  /// No description provided for @activityTemplateGuluskur.
  ///
  /// In tr, this message translates to:
  /// **'Gülüşkür'**
  String get activityTemplateGuluskur;

  /// No description provided for @activityTemplateNobet.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet'**
  String get activityTemplateNobet;

  /// No description provided for @activityTemplateDevriye.
  ///
  /// In tr, this message translates to:
  /// **'Devriye'**
  String get activityTemplateDevriye;

  /// No description provided for @activityTemplateGorev.
  ///
  /// In tr, this message translates to:
  /// **'Görev'**
  String get activityTemplateGorev;

  /// No description provided for @activitySelectSquadsAction.
  ///
  /// In tr, this message translates to:
  /// **'Tim seç'**
  String get activitySelectSquadsAction;

  /// No description provided for @activityCopyEmptyNotice.
  ///
  /// In tr, this message translates to:
  /// **'Kartta kopyalanacak personel yok.'**
  String get activityCopyEmptyNotice;

  /// No description provided for @activityCopyToAnotherDayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başka Güne Kopyala'**
  String get activityCopyToAnotherDayTitle;

  /// No description provided for @activityCopyToAnotherDaySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Aynı personelleri ve görevleri seçilen güne ekle'**
  String get activityCopyToAnotherDaySubtitle;

  /// No description provided for @activityCopySelectDifferentDay.
  ///
  /// In tr, this message translates to:
  /// **'Kopyalamak için başka bir gün seçin.'**
  String get activityCopySelectDifferentDay;

  /// No description provided for @activityCopyResultSummary.
  ///
  /// In tr, this message translates to:
  /// **'{added} personel kopyalandı. {already} personel zaten kayıtlı. {skipped} personel çakışma nedeniyle eklenmedi.'**
  String activityCopyResultSummary(int added, int already, int skipped);

  /// No description provided for @activityCopyStaleCardError.
  ///
  /// In tr, this message translates to:
  /// **'Kart değişti; güncel kartı açıp tekrar deneyin.'**
  String get activityCopyStaleCardError;

  /// No description provided for @activityCopyFailedError.
  ///
  /// In tr, this message translates to:
  /// **'Kart kopyalanamadı. Tekrar deneyin.'**
  String get activityCopyFailedError;

  /// No description provided for @activityDateChangeTaskTeamChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Görev timi bilgisi değişti. İşlemi yeniden deneyin.'**
  String get activityDateChangeTaskTeamChangedError;

  /// No description provided for @activityDateChangeRecordChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt değişti. İşlemi yeniden deneyin.'**
  String get activityDateChangeRecordChangedError;

  /// No description provided for @activityExportSelectedTeamsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{date} · {activity} · {teams} · {count} onaylı görev personeli'**
  String activityExportSelectedTeamsSubtitle(
      String date, String activity, String teams, int count);

  /// No description provided for @activityExportCardSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{date} · {activity} · {count} onaylı görev personeli'**
  String activityExportCardSubtitle(String date, String activity, int count);

  /// No description provided for @activityReassignExistingOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut personele görev ata'**
  String get activityReassignExistingOptionTitle;

  /// No description provided for @activityReassignExistingOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Eklenmiş personeli seçerek görevini değiştir'**
  String get activityReassignExistingOptionSubtitle;

  /// No description provided for @activityTeamPersonnelCountSummary.
  ///
  /// In tr, this message translates to:
  /// **'{teams} tim · {personnel} personel'**
  String activityTeamPersonnelCountSummary(int teams, int personnel);

  /// No description provided for @activityDetailExportAction.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyetin çıktısını al'**
  String get activityDetailExportAction;

  /// No description provided for @activityDetailCreateTemgundrapDraft.
  ///
  /// In tr, this message translates to:
  /// **'TEMGÜNDRAP taslağı oluştur'**
  String get activityDetailCreateTemgundrapDraft;

  /// No description provided for @activityCardPendingBadge.
  ///
  /// In tr, this message translates to:
  /// **'{count} bekleyen'**
  String activityCardPendingBadge(int count);

  /// No description provided for @activityCardRejectedBadge.
  ///
  /// In tr, this message translates to:
  /// **'{count} reddedilen'**
  String activityCardRejectedBadge(int count);

  /// No description provided for @archiveActionSelect.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet seç'**
  String get archiveActionSelect;

  /// No description provided for @archiveActionCombine.
  ///
  /// In tr, this message translates to:
  /// **'Kartları birleştir'**
  String get archiveActionCombine;

  /// No description provided for @archiveActionReorder.
  ///
  /// In tr, this message translates to:
  /// **'Sırala'**
  String get archiveActionReorder;

  /// No description provided for @archiveExportTakeOutputTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı Al'**
  String get archiveExportTakeOutputTitle;

  /// No description provided for @archiveExportSinglePngDesc.
  ///
  /// In tr, this message translates to:
  /// **'Tek PNG'**
  String get archiveExportSinglePngDesc;

  /// No description provided for @archiveExportChooseLayoutShareDesc.
  ///
  /// In tr, this message translates to:
  /// **'Belge düzenini seç ve paylaş'**
  String get archiveExportChooseLayoutShareDesc;

  /// No description provided for @archiveExportChooseLayoutPrintDesc.
  ///
  /// In tr, this message translates to:
  /// **'Belge düzenini seç ve yazdır'**
  String get archiveExportChooseLayoutPrintDesc;

  /// No description provided for @archiveExportForMessagingDesc.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlaşma uygulamaları için'**
  String get archiveExportForMessagingDesc;

  /// No description provided for @archiveExportTemgundrapDraftDesc.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı rapor akışında düzenlenebilir taslak oluştur'**
  String get archiveExportTemgundrapDraftDesc;

  /// No description provided for @archiveExportTimeTapToOpen.
  ///
  /// In tr, this message translates to:
  /// **'Eklemek için açın'**
  String get archiveExportTimeTapToOpen;

  /// No description provided for @collapsibleSquadPersonCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kişi'**
  String collapsibleSquadPersonCount(int count);

  /// No description provided for @collapsibleSquadHidePersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Personeli gizle'**
  String get collapsibleSquadHidePersonnel;

  /// No description provided for @collapsibleSquadShowPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Personeli göster'**
  String get collapsibleSquadShowPersonnel;

  /// No description provided for @rosterFormatSeparateTemgundrapError.
  ///
  /// In tr, this message translates to:
  /// **'Rapor için ayrı TEMGÜNDRAP işlemini kullanın.'**
  String get rosterFormatSeparateTemgundrapError;

  /// No description provided for @rosterPreviewSeparateTemgundrapError.
  ///
  /// In tr, this message translates to:
  /// **'TEMGÜNDRAP ayrı rapor akışından açılmalıdır.'**
  String get rosterPreviewSeparateTemgundrapError;

  /// No description provided for @rosterPreviewAppBarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı Hazırlığı'**
  String get rosterPreviewAppBarTitle;

  /// No description provided for @rosterRuleBadgeLabel.
  ///
  /// In tr, this message translates to:
  /// **'21+ X'**
  String get rosterRuleBadgeLabel;

  /// No description provided for @teamSelectionCloseTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Seçimi kapat'**
  String get teamSelectionCloseTooltip;

  /// No description provided for @teamSelectionSelectedTeams.
  ///
  /// In tr, this message translates to:
  /// **'{count} tim seçildi'**
  String teamSelectionSelectedTeams(int count);

  /// No description provided for @teamSelectionSelectAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü seç'**
  String get teamSelectionSelectAll;

  /// No description provided for @teamSelectionDeselectAll.
  ///
  /// In tr, this message translates to:
  /// **'Seçimi kaldır'**
  String get teamSelectionDeselectAll;

  /// No description provided for @teamSelectionPersonCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} personel'**
  String teamSelectionPersonCount(int count);

  /// No description provided for @teamSelectionReassignDuty.
  ///
  /// In tr, this message translates to:
  /// **'Görev Değiştir'**
  String get teamSelectionReassignDuty;

  /// No description provided for @teamSelectionMoreActionsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Diğer işlemler'**
  String get teamSelectionMoreActionsTooltip;

  /// No description provided for @teamSelectionRemoveFromActivity.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyetten çıkar'**
  String get teamSelectionRemoveFromActivity;

  /// No description provided for @rosterOutputUniquePeopleLabel.
  ///
  /// In tr, this message translates to:
  /// **'benzersiz kişi'**
  String get rosterOutputUniquePeopleLabel;

  /// No description provided for @rosterOutputCardCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kart'**
  String rosterOutputCardCount(int count);

  /// No description provided for @rosterOutputTodayLabel.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get rosterOutputTodayLabel;

  /// No description provided for @rosterOutputPreviousDayLabel.
  ///
  /// In tr, this message translates to:
  /// **'Önceki gün'**
  String get rosterOutputPreviousDayLabel;

  /// No description provided for @rosterOutputCountUpdatesHint.
  ///
  /// In tr, this message translates to:
  /// **'Kart seçtikçe kişi sayısı güncellenir'**
  String get rosterOutputCountUpdatesHint;

  /// No description provided for @rosterOutputNoCommonPeople.
  ///
  /// In tr, this message translates to:
  /// **'✓ Ortak kişi yok'**
  String get rosterOutputNoCommonPeople;

  /// No description provided for @rosterOutputCommonPeopleOnce.
  ///
  /// In tr, this message translates to:
  /// **'✓ {count} ortak kişi çıktıda bir kez yer alır'**
  String rosterOutputCommonPeopleOnce(int count);

  /// No description provided for @rosterOutputCalculatingCounts.
  ///
  /// In tr, this message translates to:
  /// **'Kişi sayıları hesaplanıyor…'**
  String get rosterOutputCalculatingCounts;

  /// No description provided for @rosterOutputCountsFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kişi sayıları alınamadı'**
  String get rosterOutputCountsFailed;

  /// No description provided for @rosterOutputSelectedCardCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kart seçili'**
  String rosterOutputSelectedCardCount(int count);

  /// No description provided for @rosterOutputAddedToOutput.
  ///
  /// In tr, this message translates to:
  /// **'Çıktıya eklendi'**
  String get rosterOutputAddedToOutput;

  /// No description provided for @rosterOutputTapToAdd.
  ///
  /// In tr, this message translates to:
  /// **'Eklemek için dokun'**
  String get rosterOutputTapToAdd;

  /// No description provided for @rosterOutputSelectedDateHeader.
  ///
  /// In tr, this message translates to:
  /// **'SEÇİLEN TARİH'**
  String get rosterOutputSelectedDateHeader;

  /// No description provided for @rosterOutputSelectCardsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kartları seç'**
  String get rosterOutputSelectCardsTitle;

  /// No description provided for @rosterOutputCloseSorting.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamayı kapat'**
  String get rosterOutputCloseSorting;

  /// No description provided for @rosterOutputSortShort.
  ///
  /// In tr, this message translates to:
  /// **'Sırala ↗'**
  String get rosterOutputSortShort;

  /// No description provided for @rosterOutputSortSelected.
  ///
  /// In tr, this message translates to:
  /// **'Seçilenleri sırala ↗'**
  String get rosterOutputSortSelected;

  /// No description provided for @rosterOutputPreviousDayCards.
  ///
  /// In tr, this message translates to:
  /// **'Önceki günün kartları'**
  String get rosterOutputPreviousDayCards;

  /// No description provided for @rosterOutputTodayCards.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün kartları'**
  String get rosterOutputTodayCards;

  /// No description provided for @rosterOutputSelectedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} seçili'**
  String rosterOutputSelectedCount(int count);

  /// No description provided for @rosterOutputTwoDaysFooter.
  ///
  /// In tr, this message translates to:
  /// **'İki günün kartları ayrı kalır. Ortak kişiler çıktıda bir kez yer alır.'**
  String get rosterOutputTwoDaysFooter;

  /// No description provided for @rosterOutputPreviewWithPeople.
  ///
  /// In tr, this message translates to:
  /// **'{count} kişiyle önizle'**
  String rosterOutputPreviewWithPeople(int count);

  /// No description provided for @bulkImportProblemCountPill.
  ///
  /// In tr, this message translates to:
  /// **'{problems} sorun / {total} p.'**
  String bulkImportProblemCountPill(int problems, int total);

  /// No description provided for @bulkImportDateUnspecified.
  ///
  /// In tr, this message translates to:
  /// **'Tarih belirtilmedi'**
  String get bulkImportDateUnspecified;

  /// No description provided for @bulkImportConfirmCardsPreviewDesc.
  ///
  /// In tr, this message translates to:
  /// **'Bu kartlar henüz kaydedilmemiş önizlemedir. Onayınızla tarih ve göreve göre kart oluşturulur. Aynı tarih ve görevde kart varsa mevcut kart tamamlanır.'**
  String get bulkImportConfirmCardsPreviewDesc;

  /// No description provided for @bulkImportConfirmTargetCardDesc.
  ///
  /// In tr, this message translates to:
  /// **'Bu kartlar henüz kaydedilmemiş önizlemedir. Mevcut karta eklenecek: {activity} • {date}. Yeni kart oluşturulmaz. Kaynak tarihleri aşağıdadır; farklıysa kaydetmeden önce onayınız istenir.'**
  String bulkImportConfirmTargetCardDesc(String activity, String date);

  /// No description provided for @bulkImportMetricCardLabel.
  ///
  /// In tr, this message translates to:
  /// **'kart'**
  String get bulkImportMetricCardLabel;

  /// No description provided for @bulkImportMetricAssignmentLabel.
  ///
  /// In tr, this message translates to:
  /// **'personel kaydı'**
  String get bulkImportMetricAssignmentLabel;

  /// No description provided for @bulkImportMetricDayLabel.
  ///
  /// In tr, this message translates to:
  /// **'gün'**
  String get bulkImportMetricDayLabel;

  /// No description provided for @bulkImportRecordsToAddTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eklenecek kayıtlar'**
  String get bulkImportRecordsToAddTitle;

  /// No description provided for @bulkImportTeamUnspecified.
  ///
  /// In tr, this message translates to:
  /// **'Takım belirtilmedi'**
  String get bulkImportTeamUnspecified;

  /// No description provided for @bulkImportConfirmAndSaveButton.
  ///
  /// In tr, this message translates to:
  /// **'Onayla ve Kaydet'**
  String get bulkImportConfirmAndSaveButton;

  /// No description provided for @bulkImportHeaderImageSource.
  ///
  /// In tr, this message translates to:
  /// **'Görselden okunan liste'**
  String get bulkImportHeaderImageSource;

  /// No description provided for @bulkImportHeaderMessagingSource.
  ///
  /// In tr, this message translates to:
  /// **'WhatsApp / Telegram'**
  String get bulkImportHeaderMessagingSource;

  /// No description provided for @bulkImportAdvancedOptions.
  ///
  /// In tr, this message translates to:
  /// **'Gelişmiş seçenekler'**
  String get bulkImportAdvancedOptions;

  /// No description provided for @bulkImportOutcomeAdded.
  ///
  /// In tr, this message translates to:
  /// **'Personele görev eklendi'**
  String get bulkImportOutcomeAdded;

  /// No description provided for @bulkImportOutcomeAlreadyAssigned.
  ///
  /// In tr, this message translates to:
  /// **'Bu kartta zaten kayıtlı'**
  String get bulkImportOutcomeAlreadyAssigned;

  /// No description provided for @bulkImportOutcomeConflict.
  ///
  /// In tr, this message translates to:
  /// **'Aynı gün görev kaydı var'**
  String get bulkImportOutcomeConflict;

  /// No description provided for @bulkImportOutcomeExistingRecord.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut kayıt: {description}'**
  String bulkImportOutcomeExistingRecord(String description);

  /// No description provided for @bulkImportOverviewCounts.
  ///
  /// In tr, this message translates to:
  /// **'{personnel} personel  •  {cards} kart  •  {days} gün'**
  String bulkImportOverviewCounts(int personnel, int cards, int days);

  /// No description provided for @bulkImportOverviewReviewSuffix.
  ///
  /// In tr, this message translates to:
  /// **'  •  {count} inceleme'**
  String bulkImportOverviewReviewSuffix(int count);

  /// No description provided for @bulkImportCardFallbackTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kart #{number}'**
  String bulkImportCardFallbackTitle(int number);

  /// No description provided for @bulkImportResultNoneAdded.
  ///
  /// In tr, this message translates to:
  /// **'Yeni personel eklenmedi'**
  String get bulkImportResultNoneAdded;

  /// No description provided for @bulkImportResultPartial.
  ///
  /// In tr, this message translates to:
  /// **'Kısmen tamamlandı'**
  String get bulkImportResultPartial;

  /// No description provided for @bulkImportResultCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get bulkImportResultCompleted;

  /// No description provided for @bulkImportResultTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aktarım sonucu'**
  String get bulkImportResultTitle;

  /// No description provided for @bulkImportResultAddedMetric.
  ///
  /// In tr, this message translates to:
  /// **'Eklendi'**
  String get bulkImportResultAddedMetric;

  /// No description provided for @bulkImportResultSkippedMetric.
  ///
  /// In tr, this message translates to:
  /// **'Atlandı'**
  String get bulkImportResultSkippedMetric;

  /// No description provided for @bulkImportResultActivityDateCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} faaliyet / tarih'**
  String bulkImportResultActivityDateCount(int count);

  /// No description provided for @bulkImportResultExistingPreserved.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut kayıtlar korunuyor.'**
  String get bulkImportResultExistingPreserved;

  /// No description provided for @bulkImportResultSkippedTab.
  ///
  /// In tr, this message translates to:
  /// **'Atlananlar ({count})'**
  String bulkImportResultSkippedTab(int count);

  /// No description provided for @bulkImportResultAddedTab.
  ///
  /// In tr, this message translates to:
  /// **'Eklenenler ({count})'**
  String bulkImportResultAddedTab(int count);

  /// No description provided for @bulkImportResultSkippedExplanation.
  ///
  /// In tr, this message translates to:
  /// **'Zaten kayıtlı veya aynı gün görev kaydı bulunan personeller eklenmedi.'**
  String get bulkImportResultSkippedExplanation;

  /// No description provided for @bulkImportResultAddedExplanation.
  ///
  /// In tr, this message translates to:
  /// **'Görev kaydı başarıyla eklenen personeller.'**
  String get bulkImportResultAddedExplanation;

  /// No description provided for @bulkImportResultEmptyGroup.
  ///
  /// In tr, this message translates to:
  /// **'Bu grupta personel yok.'**
  String get bulkImportResultEmptyGroup;

  /// No description provided for @bulkImportSessionChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Oturum değişti.'**
  String get bulkImportSessionChangedError;

  /// No description provided for @bulkImportSessionRequiredError.
  ///
  /// In tr, this message translates to:
  /// **'Oturum gerekli.'**
  String get bulkImportSessionRequiredError;

  /// No description provided for @bulkImportSessionAuthorityChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Oturum yetkisi değişti.'**
  String get bulkImportSessionAuthorityChangedError;

  /// No description provided for @bulkImportNewPersonnelAdminRequiredError.
  ///
  /// In tr, this message translates to:
  /// **'Yeni personel için yönetici gerekli.'**
  String get bulkImportNewPersonnelAdminRequiredError;

  /// No description provided for @bulkImportSuggestedTeamNotice.
  ///
  /// In tr, this message translates to:
  /// **'Önerilen tim: {team}. Görev tarihindeki tim henüz doğrulanmadı.'**
  String bulkImportSuggestedTeamNotice(String team);

  /// No description provided for @bulkImportConfirmTeamForDuty.
  ///
  /// In tr, this message translates to:
  /// **'Bu timi görev için doğrula'**
  String get bulkImportConfirmTeamForDuty;

  /// No description provided for @bulkImportTimeRangeSampleHint.
  ///
  /// In tr, this message translates to:
  /// **'08:00 - 19:30'**
  String get bulkImportTimeRangeSampleHint;

  /// No description provided for @importDatePastWarning.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş tarih: {date}'**
  String importDatePastWarning(String date);

  /// No description provided for @importDateFutureWarning.
  ///
  /// In tr, this message translates to:
  /// **'Bugünden 3 günden fazla ileride: {date}'**
  String importDateFutureWarning(String date);

  /// No description provided for @importDateConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt tarihini onayla'**
  String get importDateConfirmTitle;

  /// No description provided for @importDateFixTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tarihi düzeltin'**
  String get importDateFixTitle;

  /// No description provided for @importDateInvalidMessage.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz tarih: {dates}. Kayıttan önce önizlemede tarihi düzeltin.'**
  String importDateInvalidMessage(String dates);

  /// No description provided for @importDateSourceDatesLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak tarihleri: {dates}'**
  String importDateSourceDatesLabel(String dates);

  /// No description provided for @importDateTargetCardMessage.
  ///
  /// In tr, this message translates to:
  /// **'Hedef kartın tarihi: {date}. Yeni kart oluşturulmayacak; personeller bu karta ve bu tarihe eklenecek. Kaynak tarihlerini korumak için iptal edip genel toplu aktarımı kullanın.'**
  String importDateTargetCardMessage(String date);

  /// No description provided for @importDateWriteConfirmationNotice.
  ///
  /// In tr, this message translates to:
  /// **'Onay verirseniz kayıt belirtilen güne yazılacak. Henüz hiçbir kayıt yapılmadı.'**
  String get importDateWriteConfirmationNotice;

  /// No description provided for @importDateApproveAndContinue.
  ///
  /// In tr, this message translates to:
  /// **'Onayla ve devam et'**
  String get importDateApproveAndContinue;

  /// No description provided for @bulkImportAddToTeamSuffix.
  ///
  /// In tr, this message translates to:
  /// **'{team} Timine'**
  String bulkImportAddToTeamSuffix(String team);

  /// No description provided for @stagedTaskTeamConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev tarihindeki timi doğrula: {date}'**
  String stagedTaskTeamConfirmTitle(String date);

  /// No description provided for @stagedTaskTeamNewPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Yeni personel'**
  String get stagedTaskTeamNewPersonnel;

  /// No description provided for @commonOutOfSquad.
  ///
  /// In tr, this message translates to:
  /// **'Tim dışı'**
  String get commonOutOfSquad;

  /// No description provided for @bulkImportHoursNote.
  ///
  /// In tr, this message translates to:
  /// **'Saat: {times}'**
  String bulkImportHoursNote(String times);

  /// No description provided for @bulkImportAddedToTeamDraftNotice.
  ///
  /// In tr, this message translates to:
  /// **'{rank} {name} — {team} taslağına eklendi. Kaydet ile kalıcı olur.'**
  String bulkImportAddedToTeamDraftNotice(
      String rank, String name, String team);

  /// No description provided for @reassignAdminRequiredError.
  ///
  /// In tr, this message translates to:
  /// **'Görev değiştirmek için yönetici yetkisi gerekli.'**
  String get reassignAdminRequiredError;

  /// No description provided for @reassignDutyUnchangedInfo.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen personelin görevi zaten aynı.'**
  String get reassignDutyUnchangedInfo;

  /// No description provided for @reassignDutyUpdatedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} personelin görevi güncellendi.'**
  String reassignDutyUpdatedSuccess(int count);

  /// No description provided for @reassignDutyFailedError.
  ///
  /// In tr, this message translates to:
  /// **'Görevler değiştirilemedi. Güncel listeyi açıp tekrar deneyin.'**
  String get reassignDutyFailedError;

  /// No description provided for @reassignSelectedRatio.
  ///
  /// In tr, this message translates to:
  /// **'{selected} / {total} personel seçildi'**
  String reassignSelectedRatio(int selected, int total);

  /// No description provided for @reassignNewDutyButton.
  ///
  /// In tr, this message translates to:
  /// **'Yeni görev: {duty}'**
  String reassignNewDutyButton(String duty);

  /// No description provided for @reassignUpdateCountButton.
  ///
  /// In tr, this message translates to:
  /// **'{count} kişinin görevini güncelle'**
  String reassignUpdateCountButton(int count);

  /// No description provided for @taskTeamConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev tarihindeki timi doğrula'**
  String get taskTeamConfirmTitle;

  /// No description provided for @taskTeamConfirmDescription.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihindeki görev timi doğrulanamadı veya yeniden doğrulama gerekiyor. Bu seçim yalnızca görev kaydına uygulanır; personelin bağlı olduğu tim değişmez.'**
  String taskTeamConfirmDescription(String date);

  /// No description provided for @taskTeamCommonChoiceLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tümüne uygulanacak görev timi'**
  String get taskTeamCommonChoiceLabel;

  /// No description provided for @taskTeamApplyToAllButton.
  ///
  /// In tr, this message translates to:
  /// **'Bu timi tümüne uygula'**
  String get taskTeamApplyToAllButton;

  /// No description provided for @taskTeamSelectHint.
  ///
  /// In tr, this message translates to:
  /// **'Görev timini seçin'**
  String get taskTeamSelectHint;

  /// No description provided for @taskTeamConfirmChoicesButton.
  ///
  /// In tr, this message translates to:
  /// **'Seçimleri doğrula'**
  String get taskTeamConfirmChoicesButton;

  /// No description provided for @combinedHeybetInvalidDatesError.
  ///
  /// In tr, this message translates to:
  /// **'Kartlar seçilen güne veya önceki güne ait olmalı.'**
  String get combinedHeybetInvalidDatesError;

  /// No description provided for @combinedHeybetCardChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen kart değişti veya silindi. Önizlemeyi yeniden açın.'**
  String get combinedHeybetCardChangedError;

  /// No description provided for @combinedHeybetOnlyHeybetError.
  ///
  /// In tr, this message translates to:
  /// **'Birleşik çıktı yalnızca Heybet için oluşturulur.'**
  String get combinedHeybetOnlyHeybetError;

  /// No description provided for @combinedHeybetAnchorChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Ana faaliyet değişti veya silindi. Listeyi yeniden açın.'**
  String get combinedHeybetAnchorChangedError;

  /// No description provided for @rosterExportSheetName.
  ///
  /// In tr, this message translates to:
  /// **'İsim Listesi'**
  String get rosterExportSheetName;

  /// No description provided for @rosterExportMasterSheetName.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Faaliyetler'**
  String get rosterExportMasterSheetName;

  /// No description provided for @rosterHeaderSerialNo.
  ///
  /// In tr, this message translates to:
  /// **'S. NU'**
  String get rosterHeaderSerialNo;

  /// No description provided for @rosterHeaderUnit.
  ///
  /// In tr, this message translates to:
  /// **'BİRLİĞİ'**
  String get rosterHeaderUnit;

  /// No description provided for @rosterHeaderRank.
  ///
  /// In tr, this message translates to:
  /// **'RÜTBE'**
  String get rosterHeaderRank;

  /// No description provided for @rosterHeaderFullName.
  ///
  /// In tr, this message translates to:
  /// **'ADI SOYADI'**
  String get rosterHeaderFullName;

  /// No description provided for @rosterHeaderOther.
  ///
  /// In tr, this message translates to:
  /// **'DİĞER'**
  String get rosterHeaderOther;

  /// No description provided for @rosterSummarySectionTitle.
  ///
  /// In tr, this message translates to:
  /// **'GÖREV VE MEVCUT ÖZETİ'**
  String get rosterSummarySectionTitle;

  /// No description provided for @rosterGroupAllOtherPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'Diğer Tüm Personel'**
  String get rosterGroupAllOtherPersonnel;

  /// No description provided for @rosterOtherDutiesCount.
  ///
  /// In tr, this message translates to:
  /// **'Diğer Görevler: {count} Personel'**
  String rosterOtherDutiesCount(int count);

  /// No description provided for @rosterRankCountOfficer.
  ///
  /// In tr, this message translates to:
  /// **'Subay: {count}'**
  String rosterRankCountOfficer(int count);

  /// No description provided for @rosterRankCountNco.
  ///
  /// In tr, this message translates to:
  /// **'Astsubay: {count}'**
  String rosterRankCountNco(int count);

  /// No description provided for @rosterRankCountSpecialistGendarmerie.
  ///
  /// In tr, this message translates to:
  /// **'Uzman Jandarma: {count}'**
  String rosterRankCountSpecialistGendarmerie(int count);

  /// No description provided for @rosterRankCountSpecialistSergeant.
  ///
  /// In tr, this message translates to:
  /// **'Uzman Erbaş: {count}'**
  String rosterRankCountSpecialistSergeant(int count);

  /// No description provided for @rosterRankCountEnlisted.
  ///
  /// In tr, this message translates to:
  /// **'Er / Erbaş: {count}'**
  String rosterRankCountEnlisted(int count);

  /// No description provided for @rosterTotalStrengthPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'TOPLAM MEVCUT: {count} Personel'**
  String rosterTotalStrengthPersonnel(int count);

  /// No description provided for @rosterTotalStrengthCount.
  ///
  /// In tr, this message translates to:
  /// **'TOPLAM MEVCUT: {count}'**
  String rosterTotalStrengthCount(int count);

  /// No description provided for @rosterBoxTotalCount.
  ///
  /// In tr, this message translates to:
  /// **'Toplam {count}'**
  String rosterBoxTotalCount(int count);

  /// No description provided for @rosterSpecialDutyRankSummary.
  ///
  /// In tr, this message translates to:
  /// **'{label}: {total} Personel (Subay: {officer} • Astsubay: {nco} • Uzman Jandarma: {specGend} • Uzman Erbaş: {specSgt} • Diğer: {other})'**
  String rosterSpecialDutyRankSummary(String label, int total, int officer,
      int nco, int specGend, int specSgt, int other);

  /// No description provided for @rosterExcelShareText.
  ///
  /// In tr, this message translates to:
  /// **'{activity} - Resmi İsim Listesi Excel Dökümanı'**
  String rosterExcelShareText(String activity);

  /// No description provided for @rosterMasterExcelShareText.
  ///
  /// In tr, this message translates to:
  /// **'{title} - Günlük Tüm Faaliyetler Birleşik Excel Dökümanı'**
  String rosterMasterExcelShareText(String title);

  /// No description provided for @rosterPdfShareText.
  ///
  /// In tr, this message translates to:
  /// **'{activity} - Resmi İsim Listesi PDF Dökümanı'**
  String rosterPdfShareText(String activity);

  /// No description provided for @pdfStylePickerTitle.
  ///
  /// In tr, this message translates to:
  /// **'PDF Şablon Görünüm Stili Seçiniz'**
  String get pdfStylePickerTitle;

  /// No description provided for @pdfStylePickerSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı almak istediğiniz resmi PDF düzenini seçin:'**
  String get pdfStylePickerSubtitle;

  /// No description provided for @pdfStyle1Title.
  ///
  /// In tr, this message translates to:
  /// **'Stil 1: Dikey Blok Mimarisi (VIP Format)'**
  String get pdfStyle1Title;

  /// No description provided for @pdfStyle1Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlik ve özel görev alanlarını kesintisiz blok görünümünde gösterir.'**
  String get pdfStyle1Subtitle;

  /// No description provided for @pdfStyle2Title.
  ///
  /// In tr, this message translates to:
  /// **'Stil 2: Akıllı Sayfa Kırılımı Formatı'**
  String get pdfStyle2Title;

  /// No description provided for @pdfStyle2Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Klasik 5 sütunlu tablo. Her satır tam çizgili ve sayfa geçişlerine dayanıklıdır.'**
  String get pdfStyle2Subtitle;

  /// No description provided for @pdfStyle3Title.
  ///
  /// In tr, this message translates to:
  /// **'Stil 3: Askeri Şerit Başlık Formatı'**
  String get pdfStyle3Title;

  /// No description provided for @pdfStyle3Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Her Birlik/Tim grubunun ilk satırını gri bantla vurgular.'**
  String get pdfStyle3Subtitle;

  /// No description provided for @pdfRosterPageFooter.
  ///
  /// In tr, this message translates to:
  /// **'Sayfa {number} / {total} • Tarih: {date}'**
  String pdfRosterPageFooter(int number, int total, String date);

  /// No description provided for @pdfRosterRowOverflowError.
  ///
  /// In tr, this message translates to:
  /// **'Kadro tablosundaki bir satır A4 sayfasına sığmıyor.'**
  String get pdfRosterRowOverflowError;

  /// No description provided for @pdfRosterPreparedBy.
  ///
  /// In tr, this message translates to:
  /// **'Düzenleyen: Nizam'**
  String get pdfRosterPreparedBy;

  /// No description provided for @rosterImageTypeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Liste görseli'**
  String get rosterImageTypeLabel;

  /// No description provided for @rosterImageConfirmButton.
  ///
  /// In tr, this message translates to:
  /// **'Görseli seç'**
  String get rosterImageConfirmButton;

  /// No description provided for @rosterImageAndroidPickerSource.
  ///
  /// In tr, this message translates to:
  /// **'Android görsel seçici'**
  String get rosterImageAndroidPickerSource;

  /// No description provided for @rosterImageUnsupportedError.
  ///
  /// In tr, this message translates to:
  /// **'Görselden aktarım yalnızca Android ve iOS cihazlarda kullanılabilir.'**
  String get rosterImageUnsupportedError;

  /// No description provided for @rosterImageNoNamesError.
  ///
  /// In tr, this message translates to:
  /// **'Görselde eşleştirilecek personel adı bulunamadı.'**
  String get rosterImageNoNamesError;

  /// No description provided for @rosterImageEmptyFileError.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen görsel dosyası boş okunuyor.'**
  String get rosterImageEmptyFileError;

  /// No description provided for @rosterMatrixMissingPersonnelIdError.
  ///
  /// In tr, this message translates to:
  /// **'Personel kimliği eksik.'**
  String get rosterMatrixMissingPersonnelIdError;

  /// No description provided for @passwordPolicyMinLengthError.
  ///
  /// In tr, this message translates to:
  /// **'Parola en az 12 karakter olmalıdır.'**
  String get passwordPolicyMinLengthError;

  /// No description provided for @passwordHasherEmptyError.
  ///
  /// In tr, this message translates to:
  /// **'Parola boş olamaz.'**
  String get passwordHasherEmptyError;

  /// No description provided for @backupLosslessVerificationError.
  ///
  /// In tr, this message translates to:
  /// **'Yedek geri yüklenirken veri değişeceği için onarım yapılamaz.'**
  String get backupLosslessVerificationError;

  /// No description provided for @backupUnsupportedFormatError.
  ///
  /// In tr, this message translates to:
  /// **'Bu yedek biçimi veya sürümü desteklenmiyor.'**
  String get backupUnsupportedFormatError;

  /// No description provided for @backupChecksumMismatchError.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dosyasının bütünlük kontrolü başarısız. Dosya bozulmuş olabilir.'**
  String get backupChecksumMismatchError;

  /// No description provided for @backupActivityAssignmentRefLabel.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet-atama bağlantısı'**
  String get backupActivityAssignmentRefLabel;

  /// No description provided for @backupPersonnelAssignmentRefLabel.
  ///
  /// In tr, this message translates to:
  /// **'Personel-atama bağlantısı'**
  String get backupPersonnelAssignmentRefLabel;

  /// No description provided for @backupInvalidDateError.
  ///
  /// In tr, this message translates to:
  /// **'Yedek tarihi geçersiz.'**
  String get backupInvalidDateError;

  /// No description provided for @backupPreferenceClearError.
  ///
  /// In tr, this message translates to:
  /// **'{key} tercihi temizlenemedi.'**
  String backupPreferenceClearError(String key);

  /// No description provided for @backupPreferenceInvalidError.
  ///
  /// In tr, this message translates to:
  /// **'{key} tercihi geçersiz.'**
  String backupPreferenceInvalidError(String key);

  /// No description provided for @backupPreferenceSaveError.
  ///
  /// In tr, this message translates to:
  /// **'{key} tercihi kaydedilemedi.'**
  String backupPreferenceSaveError(String key);

  /// No description provided for @backupMaxSizeExceededError.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dosyası izin verilen boyutu aşıyor.'**
  String get backupMaxSizeExceededError;

  /// No description provided for @backupInvalidJsonError.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dosyası geçerli JSON içermiyor.'**
  String get backupInvalidJsonError;

  /// No description provided for @backupInvalidFieldError.
  ///
  /// In tr, this message translates to:
  /// **'{field} alanı geçersiz.'**
  String backupInvalidFieldError(String field);

  /// No description provided for @backupTableRecordsInvalidError.
  ///
  /// In tr, this message translates to:
  /// **'{key} kayıtları geçersiz veya çok büyük.'**
  String backupTableRecordsInvalidError(String key);

  /// No description provided for @backupTableRecordItemInvalidError.
  ///
  /// In tr, this message translates to:
  /// **'{key} kayıtlarından biri geçersiz.'**
  String backupTableRecordItemInvalidError(String key);

  /// No description provided for @backupInvalidRosterSignersError.
  ///
  /// In tr, this message translates to:
  /// **'Görev imzacı ayarları geçersiz.'**
  String get backupInvalidRosterSignersError;

  /// No description provided for @backupInvalidApproverDefaultsError.
  ///
  /// In tr, this message translates to:
  /// **'Onaylayan varsayılanları geçersiz.'**
  String get backupInvalidApproverDefaultsError;

  /// No description provided for @backupInvalidCardOrderError.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet kart sıralaması geçersiz.'**
  String get backupInvalidCardOrderError;

  /// No description provided for @backupInvalidTemgundrapError.
  ///
  /// In tr, this message translates to:
  /// **'TEMGÜNDRAP verisi geçersiz.'**
  String get backupInvalidTemgundrapError;

  /// No description provided for @backupDuplicateIdError.
  ///
  /// In tr, this message translates to:
  /// **'{table} tablosunda yinelenen kimlik var.'**
  String backupDuplicateIdError(String table);

  /// No description provided for @backupMissingReferenceError.
  ///
  /// In tr, this message translates to:
  /// **'{label} yedekte eksik bir kayda işaret ediyor.'**
  String backupMissingReferenceError(String label);

  /// No description provided for @repairAuditInvalidError.
  ///
  /// In tr, this message translates to:
  /// **'Onarım denetim kaydı geçersiz.'**
  String get repairAuditInvalidError;

  /// No description provided for @repairGuardBrokenReferencesError.
  ///
  /// In tr, this message translates to:
  /// **'Kayıpsız yedek oluşturulamıyor; bozuk başvurular korunuyor.'**
  String get repairGuardBrokenReferencesError;

  /// No description provided for @repairGuardUnsupportedTableError.
  ///
  /// In tr, this message translates to:
  /// **'Yedekte desteklenmeyen tablo var; onarım yapılamaz.'**
  String get repairGuardUnsupportedTableError;

  /// No description provided for @repairServiceAdminRequiredError.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem için güncel yönetici yetkisi gerekiyor.'**
  String get repairServiceAdminRequiredError;

  /// No description provided for @repairServiceBackupMismatchError.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilip yeniden açılan yedek önizleme ile eşleşmiyor.'**
  String get repairServiceBackupMismatchError;

  /// No description provided for @repairServiceDataChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Veriler değişti; yeni önizleme ve yedek gerekiyor.'**
  String get repairServiceDataChangedError;

  /// No description provided for @repairServiceCandidatesChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Onarım adayları değişti.'**
  String get repairServiceCandidatesChangedError;

  /// No description provided for @repairServiceSettingsChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar değişti; yeni önizleme ve yedek gerekiyor.'**
  String get repairServiceSettingsChangedError;

  /// No description provided for @repairServiceAssignmentChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Atama değişti.'**
  String get repairServiceAssignmentChangedError;

  /// No description provided for @personnelBackupInvalidObjectError.
  ///
  /// In tr, this message translates to:
  /// **'Yedek verisi beklenen JSON nesnesi formatında değil.'**
  String get personnelBackupInvalidObjectError;

  /// No description provided for @personnelBackupUnsupportedVersionError.
  ///
  /// In tr, this message translates to:
  /// **'Yedek sürümü desteklenmiyor.'**
  String get personnelBackupUnsupportedVersionError;

  /// No description provided for @personnelBackupTooManyRecordsError.
  ///
  /// In tr, this message translates to:
  /// **'Yedek çok fazla kayıt içeriyor.'**
  String get personnelBackupTooManyRecordsError;

  /// No description provided for @personnelBackupInvalidHistoryPersonIdError.
  ///
  /// In tr, this message translates to:
  /// **'Tim geçmişindeki personel kimliği geçersiz.'**
  String get personnelBackupInvalidHistoryPersonIdError;

  /// No description provided for @personnelBackupInvalidSortOrderError.
  ///
  /// In tr, this message translates to:
  /// **'sortOrder negatif olmayan tam sayı olmalıdır.'**
  String get personnelBackupInvalidSortOrderError;

  /// No description provided for @personnelBackupEmptyCodeBlockError.
  ///
  /// In tr, this message translates to:
  /// **'Yedek kod bloğu boş.'**
  String get personnelBackupEmptyCodeBlockError;

  /// No description provided for @personnelBackupInvalidJsonTextError.
  ///
  /// In tr, this message translates to:
  /// **'Yedek metni geçerli JSON biçiminde değil. Metnin tamamını kopyalayın.'**
  String get personnelBackupInvalidJsonTextError;

  /// No description provided for @personnelBackupFieldMustBeListError.
  ///
  /// In tr, this message translates to:
  /// **'{field} alanı bir liste olmalıdır.'**
  String personnelBackupFieldMustBeListError(String field);

  /// No description provided for @personnelBackupFieldInvalidRecordError.
  ///
  /// In tr, this message translates to:
  /// **'{field} alanında geçersiz kayıt var.'**
  String personnelBackupFieldInvalidRecordError(String field);

  /// No description provided for @personnelBackupInvalidHistoryRecordError.
  ///
  /// In tr, this message translates to:
  /// **'Tim geçmişinde geçersiz kayıt var.'**
  String get personnelBackupInvalidHistoryRecordError;

  /// No description provided for @personnelOrderSquadListChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Tim listesi değişti. Yeniden açın.'**
  String get personnelOrderSquadListChangedError;

  /// No description provided for @personnelOrderSquadNotFoundError.
  ///
  /// In tr, this message translates to:
  /// **'Tim bulunamadı.'**
  String get personnelOrderSquadNotFoundError;

  /// No description provided for @personnelOrderAdminRequiredError.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamayı yalnızca yönetici değiştirebilir.'**
  String get personnelOrderAdminRequiredError;

  /// No description provided for @personnelOrderListChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Liste değişti. Listeyi yeniden açıp sıralamayı tekrar kaydedin.'**
  String get personnelOrderListChangedError;

  /// No description provided for @personnelUpdateTargetNotFoundError.
  ///
  /// In tr, this message translates to:
  /// **'Güncellenecek personel bulunamadı.'**
  String get personnelUpdateTargetNotFoundError;

  /// No description provided for @personnelDuplicateSameNameError.
  ///
  /// In tr, this message translates to:
  /// **'Aynı adlı personel var. Mevcut kişiyi güncelleyin veya ayrı kişi oluşturmayı seçin.'**
  String get personnelDuplicateSameNameError;

  /// No description provided for @personnelCommanderAccountNotFoundError.
  ///
  /// In tr, this message translates to:
  /// **'Tim komutanı hesabı bulunamadı.'**
  String get personnelCommanderAccountNotFoundError;

  /// No description provided for @personnelActiveRealRequiredError.
  ///
  /// In tr, this message translates to:
  /// **'Aktif gerçek personel seçilmeli.'**
  String get personnelActiveRealRequiredError;

  /// No description provided for @personnelSeedDebugOnlyError.
  ///
  /// In tr, this message translates to:
  /// **'Test verisi yalnızca geliştirme sürümünde oluşturulur.'**
  String get personnelSeedDebugOnlyError;

  /// No description provided for @personnelClearDemoDebugOnlyError.
  ///
  /// In tr, this message translates to:
  /// **'Test verisi temizliği yalnızca geliştirme sürümünde yapılır.'**
  String get personnelClearDemoDebugOnlyError;

  /// No description provided for @activityRepoAdminOnlyError.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem yalnızca yöneticiler tarafından yapılabilir.'**
  String get activityRepoAdminOnlyError;

  /// No description provided for @activityRepoPersonnelNotFoundError.
  ///
  /// In tr, this message translates to:
  /// **'Atama listesindeki personelden biri bulunamadı.'**
  String get activityRepoPersonnelNotFoundError;

  /// No description provided for @activityRepoActivePersonnelRequiredError.
  ///
  /// In tr, this message translates to:
  /// **'Atama için aktif gerçek personel seçilmeli.'**
  String get activityRepoActivePersonnelRequiredError;

  /// No description provided for @activityRepoCommanderOwnSquadOnlyError.
  ///
  /// In tr, this message translates to:
  /// **'Tim komutanı yalnızca kendi timindeki personele atama yapabilir.'**
  String get activityRepoCommanderOwnSquadOnlyError;

  /// No description provided for @activityRepoDateChangedRefreshError.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet tarihi değişti; kaydı yenileyin.'**
  String get activityRepoDateChangedRefreshError;

  /// No description provided for @activityRepoDateChangedReconfirmTeamError.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet tarihi değişti; görev timini yeniden doğrulayın.'**
  String get activityRepoDateChangedReconfirmTeamError;

  /// No description provided for @activityRepoOtherRecordOnDate.
  ///
  /// In tr, this message translates to:
  /// **'Personel #{id}: {date} tarihinde başka bir kayıt bulunuyor.'**
  String activityRepoOtherRecordOnDate(int id, String date);

  /// No description provided for @activityRepoAssignmentListChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Atama listesi değişti; kaydı yenileyin.'**
  String get activityRepoAssignmentListChangedError;

  /// No description provided for @activityRepoSelectTaskTeamForDateChangeError.
  ///
  /// In tr, this message translates to:
  /// **'Tarih değişikliği için görev timi seçilmeli.'**
  String get activityRepoSelectTaskTeamForDateChangeError;

  /// No description provided for @activityRepoAutomaticDailyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Faaliyet ({date})'**
  String activityRepoAutomaticDailyTitle(String date);

  /// No description provided for @activityRepoReportLabel.
  ///
  /// In tr, this message translates to:
  /// **'Rapor'**
  String get activityRepoReportLabel;

  /// No description provided for @activityRepoSessionAuthorityInvalidError.
  ///
  /// In tr, this message translates to:
  /// **'Oturum yetkisi artık geçerli değil.'**
  String get activityRepoSessionAuthorityInvalidError;

  /// No description provided for @activityRepoCommanderAuthorityInvalidError.
  ///
  /// In tr, this message translates to:
  /// **'Tim komutanı yetkisi artık geçerli değil.'**
  String get activityRepoCommanderAuthorityInvalidError;

  /// No description provided for @activityRepoChangedReopenOutputError.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet değişti. Çıktı seçimini yeniden açın.'**
  String get activityRepoChangedReopenOutputError;

  /// No description provided for @activityRepoSelectedAssignmentsChangedError.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen atamalar değişti. Çıktı seçimini yeniden açın.'**
  String get activityRepoSelectedAssignmentsChangedError;

  /// No description provided for @activityRepoSelectedPersonnelMissingError.
  ///
  /// In tr, this message translates to:
  /// **'Seçilen personel artık bulunamıyor.'**
  String get activityRepoSelectedPersonnelMissingError;

  /// No description provided for @activityRepoNameEmptyError.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet adı boş olamaz.'**
  String get activityRepoNameEmptyError;

  /// No description provided for @activityRepoDateMergeUnsupportedError.
  ///
  /// In tr, this message translates to:
  /// **'Aynı tarihte birden fazla faaliyet desteklenir. Tarih bazlı birleştirme veri kaybına yol açar.'**
  String get activityRepoDateMergeUnsupportedError;

  /// No description provided for @activityRepoBulkImportAdminOnlyError.
  ///
  /// In tr, this message translates to:
  /// **'Toplu faaliyet içe aktarma yalnızca yöneticilere açıktır.'**
  String get activityRepoBulkImportAdminOnlyError;

  /// No description provided for @activityRepoBatchConflictDescription.
  ///
  /// In tr, this message translates to:
  /// **'{name}: {date} tarihinde mevcut kaydı nedeniyle {activity} faaliyetine eklenmedi.'**
  String activityRepoBatchConflictDescription(
      String name, String date, String activity);

  /// No description provided for @activityRepoTaskTeamRequiredMessage.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinde Personel #{id} için görev timi doğrulanamadı. Görev timini veya Tim dışı seçeneğini belirtin.'**
  String activityRepoTaskTeamRequiredMessage(String date, int id);

  /// No description provided for @activityRepoInvalidDutyDateError.
  ///
  /// In tr, this message translates to:
  /// **'Görev tarihi geçersiz.'**
  String get activityRepoInvalidDutyDateError;

  /// No description provided for @activityRepoTeamAndOutSquadConflictError.
  ///
  /// In tr, this message translates to:
  /// **'Görev timi ve Tim dışı birlikte seçilemez.'**
  String get activityRepoTeamAndOutSquadConflictError;

  /// No description provided for @activityRepoTaskTeamNotFoundError.
  ///
  /// In tr, this message translates to:
  /// **'Görev timi bulunamadı.'**
  String get activityRepoTaskTeamNotFoundError;

  /// No description provided for @activityRepoTaskTeamOutOfAuthorityError.
  ///
  /// In tr, this message translates to:
  /// **'Görev tarihindeki tim yetki kapsamınız dışında. Yöneticiye başvurun.'**
  String get activityRepoTaskTeamOutOfAuthorityError;

  /// No description provided for @activityRepoSourceNotFoundError.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak faaliyet bulunamadı: {id}'**
  String activityRepoSourceNotFoundError(int id);

  /// No description provided for @activityRepoTargetNotFoundError.
  ///
  /// In tr, this message translates to:
  /// **'Hedef faaliyet bulunamadı: {id}'**
  String activityRepoTargetNotFoundError(int id);

  /// No description provided for @activityRepoAssignmentNotFoundError.
  ///
  /// In tr, this message translates to:
  /// **'Atama bulunamadı: {id}'**
  String activityRepoAssignmentNotFoundError(int id);

  /// No description provided for @activityRepoSourceAssignmentNotFoundError.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak atama bulunamadı: {id}'**
  String activityRepoSourceAssignmentNotFoundError(int id);

  /// No description provided for @activityRepoSourceAssignmentPersonMismatchError.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak atama personeli eşleşmiyor.'**
  String get activityRepoSourceAssignmentPersonMismatchError;

  /// No description provided for @activityRepoCannotBeEmptyError.
  ///
  /// In tr, this message translates to:
  /// **'Boş olamaz.'**
  String get activityRepoCannotBeEmptyError;

  /// No description provided for @activityRepoDutyEmptyError.
  ///
  /// In tr, this message translates to:
  /// **'Görev boş olamaz.'**
  String get activityRepoDutyEmptyError;

  /// No description provided for @teamActivityCardTeamRequiredError.
  ///
  /// In tr, this message translates to:
  /// **'Tim kimliği ve adı zorunludur'**
  String get teamActivityCardTeamRequiredError;

  /// No description provided for @bulkParseDeclaredTotalMismatch.
  ///
  /// In tr, this message translates to:
  /// **'{team} {activity}: bildirilen {expected} kişi, ayrıştırılan {actual} kişi. Kaynak listeyi tamamlayıp yeniden ayrıştırın.'**
  String bulkParseDeclaredTotalMismatch(
      String team, String activity, int expected, int actual);

  /// No description provided for @bulkParseDeclaredTotalRawLine.
  ///
  /// In tr, this message translates to:
  /// **'Toplam {count}'**
  String bulkParseDeclaredTotalRawLine(int count);

  /// No description provided for @bulkImportDefaultCreator.
  ///
  /// In tr, this message translates to:
  /// **'Admin (Toplu Aktarım)'**
  String get bulkImportDefaultCreator;

  /// No description provided for @monthlyMatrixTabGrid.
  ///
  /// In tr, this message translates to:
  /// **'Matris'**
  String get monthlyMatrixTabGrid;

  /// No description provided for @monthlyMatrixTabXTracking.
  ///
  /// In tr, this message translates to:
  /// **'Çarpı (X) Takibi'**
  String get monthlyMatrixTabXTracking;

  /// No description provided for @militaryRosterPlainTextHeader.
  ///
  /// In tr, this message translates to:
  /// **'S.NU | BİRLİĞİ          | RÜTBE        | ADI SOYADI            | DİĞER'**
  String get militaryRosterPlainTextHeader;

  /// No description provided for @temgundrapDescriptionTemplatesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Matbu açıklamalar'**
  String get temgundrapDescriptionTemplatesTitle;

  /// No description provided for @temgundrapDescriptionTemplatesOpenSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Matbu açıklamalar açılamadı veya kaydedilemedi.'**
  String get temgundrapDescriptionTemplatesOpenSaveFailed;

  /// No description provided for @temgundrapDescriptionTemplatesEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz matbu açıklama eklenmedi.'**
  String get temgundrapDescriptionTemplatesEmpty;

  /// No description provided for @temgundrapDescriptionTemplatesRemoveTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Taslak listeden kaldır'**
  String get temgundrapDescriptionTemplatesRemoveTooltip;

  /// No description provided for @temgundrapDescriptionTemplatesCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get temgundrapDescriptionTemplatesCancel;

  /// No description provided for @temgundrapDescriptionTemplatesAdd.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get temgundrapDescriptionTemplatesAdd;

  /// No description provided for @temgundrapDescriptionTemplatesSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get temgundrapDescriptionTemplatesSave;

  /// No description provided for @temgundrapDescriptionTemplatesAddTitle.
  ///
  /// In tr, this message translates to:
  /// **'Matbu açıklama ekle'**
  String get temgundrapDescriptionTemplatesAddTitle;

  /// No description provided for @temgundrapDescriptionTemplatesEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Matbu açıklamayı düzenle'**
  String get temgundrapDescriptionTemplatesEditTitle;

  /// No description provided for @temgundrapDescriptionTemplatesActivityTypeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet türü'**
  String get temgundrapDescriptionTemplatesActivityTypeLabel;

  /// No description provided for @temgundrapDescriptionTemplatesPickTypeTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı türlerden seç'**
  String get temgundrapDescriptionTemplatesPickTypeTooltip;

  /// No description provided for @temgundrapDescriptionTemplatesTypeRequired.
  ///
  /// In tr, this message translates to:
  /// **'Faaliyet türü zorunlu.'**
  String get temgundrapDescriptionTemplatesTypeRequired;

  /// No description provided for @temgundrapDescriptionTemplatesTextLabel.
  ///
  /// In tr, this message translates to:
  /// **'Matbu açıklama'**
  String get temgundrapDescriptionTemplatesTextLabel;

  /// No description provided for @temgundrapDescriptionTemplatesTextRequired.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama zorunlu.'**
  String get temgundrapDescriptionTemplatesTextRequired;

  /// No description provided for @temgundrapDescriptionTemplatesApply.
  ///
  /// In tr, this message translates to:
  /// **'Uygula'**
  String get temgundrapDescriptionTemplatesApply;

  /// No description provided for @temgundrapDescriptionPickerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Matbu açıklama: {activityName}'**
  String temgundrapDescriptionPickerTitle(String activityName);

  /// No description provided for @temgundrapDescriptionUseCardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kart başlığını kullan'**
  String get temgundrapDescriptionUseCardTitle;

  /// No description provided for @temgundrapDescriptionCancelImport.
  ///
  /// In tr, this message translates to:
  /// **'Aktarımı iptal et'**
  String get temgundrapDescriptionCancelImport;

  /// No description provided for @monthlyBatchOutputTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ay Sonu Toplu Çıktı'**
  String get monthlyBatchOutputTitle;

  /// No description provided for @monthlyBatchOutputButtonLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ay Sonu Toplu'**
  String get monthlyBatchOutputButtonLabel;

  /// No description provided for @monthlyBatchPrevMonthTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ay'**
  String get monthlyBatchPrevMonthTooltip;

  /// No description provided for @monthlyBatchNextMonthTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ay'**
  String get monthlyBatchNextMonthTooltip;

  /// No description provided for @monthlyBatchCarryoverRulesTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Devreden görev kuralları'**
  String get monthlyBatchCarryoverRulesTooltip;

  /// No description provided for @monthlyBatchCarryoverRulesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Devreden Görev Kuralları'**
  String get monthlyBatchCarryoverRulesTitle;

  /// No description provided for @monthlyBatchCarryoverRulesDesc.
  ///
  /// In tr, this message translates to:
  /// **'Bir önceki günden otomatik devredecek görev/kart anahtarları. Yıl içinde değişen görevleri buradan ekleyip çıkarabilirsiniz.'**
  String get monthlyBatchCarryoverRulesDesc;

  /// No description provided for @monthlyBatchCarryoverAddHint.
  ///
  /// In tr, this message translates to:
  /// **'Yeni görev adı (örn: KULE NÖB.)'**
  String get monthlyBatchCarryoverAddHint;

  /// No description provided for @monthlyBatchCarryoverReset.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılana Sıfırla'**
  String get monthlyBatchCarryoverReset;

  /// No description provided for @monthlyBatchFormatMultiSheetExcel.
  ///
  /// In tr, this message translates to:
  /// **'Tek Excel (01, 02...)'**
  String get monthlyBatchFormatMultiSheetExcel;

  /// No description provided for @monthlyBatchFormatPdf.
  ///
  /// In tr, this message translates to:
  /// **'PDF (Gün Gün)'**
  String get monthlyBatchFormatPdf;

  /// No description provided for @monthlyBatchFormatExcel.
  ///
  /// In tr, this message translates to:
  /// **'Excel (Gün Gün)'**
  String get monthlyBatchFormatExcel;

  /// No description provided for @monthlyBatchSaveSingleExcelAction.
  ///
  /// In tr, this message translates to:
  /// **'Excel Kaydet'**
  String get monthlyBatchSaveSingleExcelAction;

  /// No description provided for @monthlyBatchShareSingleExcelAction.
  ///
  /// In tr, this message translates to:
  /// **'Excel Paylaş'**
  String get monthlyBatchShareSingleExcelAction;

  /// No description provided for @monthlyBatchSingleFileSavedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Excel dosyası kaydedildi: {path}'**
  String monthlyBatchSingleFileSavedSuccess(String path);

  /// No description provided for @monthlyBatchApplyXRuleLabel.
  ///
  /// In tr, this message translates to:
  /// **'20 Gün X Sınırı Uygula'**
  String get monthlyBatchApplyXRuleLabel;

  /// No description provided for @monthlyBatchApplyXRuleSub.
  ///
  /// In tr, this message translates to:
  /// **'Her gün kendi tarihine kadar olan X sayısına göre filtrelenir.'**
  String get monthlyBatchApplyXRuleSub;

  /// No description provided for @monthlyBatchRankOrderLabel.
  ///
  /// In tr, this message translates to:
  /// **'Rütbe Sırasına Göre'**
  String get monthlyBatchRankOrderLabel;

  /// No description provided for @monthlyBatchSummaryDays.
  ///
  /// In tr, this message translates to:
  /// **'{ready} / {total} gün hazır'**
  String monthlyBatchSummaryDays(int ready, int total);

  /// No description provided for @monthlyBatchDayRowStats.
  ///
  /// In tr, this message translates to:
  /// **'Bugün: {today} · Devreden: {carryover} · {people} kişi'**
  String monthlyBatchDayRowStats(int today, int carryover, int people);

  /// No description provided for @monthlyBatchDayNoCards.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün için kart yok'**
  String get monthlyBatchDayNoCards;

  /// No description provided for @monthlyBatchDayCustomizedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Elle düzenlendi'**
  String get monthlyBatchDayCustomizedBadge;

  /// No description provided for @monthlyBatchEditDayTitle.
  ///
  /// In tr, this message translates to:
  /// **'{date} Kart Seçimi'**
  String monthlyBatchEditDayTitle(String date);

  /// No description provided for @monthlyBatchEditTodaySection.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün Kartları'**
  String get monthlyBatchEditTodaySection;

  /// No description provided for @monthlyBatchEditPreviousSection.
  ///
  /// In tr, this message translates to:
  /// **'Önceki Günden Devredenler'**
  String get monthlyBatchEditPreviousSection;

  /// No description provided for @monthlyBatchEditNoCardsInSection.
  ///
  /// In tr, this message translates to:
  /// **'Kart bulunamadı.'**
  String get monthlyBatchEditNoCardsInSection;

  /// No description provided for @monthlyBatchSaveFolderAction.
  ///
  /// In tr, this message translates to:
  /// **'Klasöre Kaydet'**
  String get monthlyBatchSaveFolderAction;

  /// No description provided for @monthlyBatchShareZipAction.
  ///
  /// In tr, this message translates to:
  /// **'ZIP Paylaş'**
  String get monthlyBatchShareZipAction;

  /// No description provided for @monthlyBatchProgressText.
  ///
  /// In tr, this message translates to:
  /// **'{completed} / {total} gün hazırlanıyor ({date})'**
  String monthlyBatchProgressText(int completed, int total, String date);

  /// No description provided for @monthlyBatchNoExportableDays.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarılacak onaylı görev kaydı bulunamadı.'**
  String get monthlyBatchNoExportableDays;

  /// No description provided for @monthlyBatchFolderSavedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün ayrı dosya olarak kaydedildi: {path}'**
  String monthlyBatchFolderSavedSuccess(int count, String path);

  /// No description provided for @monthlyBatchZipShareText.
  ///
  /// In tr, this message translates to:
  /// **'{month} Ay Sonu Birleşik Listeler ({count} gün)'**
  String monthlyBatchZipShareText(String month, int count);

  /// No description provided for @monthlyBatchPickFolderButton.
  ///
  /// In tr, this message translates to:
  /// **'Bu Klasöre Kaydet'**
  String get monthlyBatchPickFolderButton;

  /// No description provided for @dailyBatchButtonLabel.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Toplu'**
  String get dailyBatchButtonLabel;

  /// No description provided for @dailyBatchTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Toplu Çıktı'**
  String get dailyBatchTitle;

  /// No description provided for @dailyBatchSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Seçili gün için tanımlı grupları tek seferde ayrı çıktı olarak oluşturur.'**
  String get dailyBatchSubtitle;

  /// No description provided for @dailyBatchManageGroups.
  ///
  /// In tr, this message translates to:
  /// **'Grupları Düzenle'**
  String get dailyBatchManageGroups;

  /// No description provided for @dailyBatchAddGroup.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Grup Ekle'**
  String get dailyBatchAddGroup;

  /// No description provided for @dailyBatchEditGroup.
  ///
  /// In tr, this message translates to:
  /// **'Grubu Düzenle'**
  String get dailyBatchEditGroup;

  /// No description provided for @dailyBatchDeleteGroup.
  ///
  /// In tr, this message translates to:
  /// **'Grubu Sil'**
  String get dailyBatchDeleteGroup;

  /// No description provided for @dailyBatchResetGroups.
  ///
  /// In tr, this message translates to:
  /// **'Varsayılana Sıfırla'**
  String get dailyBatchResetGroups;

  /// No description provided for @dailyBatchGroupNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı Grup Adı'**
  String get dailyBatchGroupNameLabel;

  /// No description provided for @dailyBatchGroupNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: Heybet veya Nöbet & Diğerleri'**
  String get dailyBatchGroupNameHint;

  /// No description provided for @dailyBatchTodayKeywordsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Dahil Edilecek Görev Kelimeleri (virgülle)'**
  String get dailyBatchTodayKeywordsLabel;

  /// No description provided for @dailyBatchTodayKeywordsHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: NÖBET, HAZIR KITA, GÜLÜŞKÜR, HEYBET AKŞAM'**
  String get dailyBatchTodayKeywordsHint;

  /// No description provided for @dailyBatchExcludeKeywordsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hariç Tutulacak Kelimeler (virgülle)'**
  String get dailyBatchExcludeKeywordsLabel;

  /// No description provided for @dailyBatchExcludeKeywordsHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: AKŞAM, GECE'**
  String get dailyBatchExcludeKeywordsHint;

  /// No description provided for @dailyBatchIncludeCarryoverLabel.
  ///
  /// In tr, this message translates to:
  /// **'Önceki günden devredenleri otomatik ekle'**
  String get dailyBatchIncludeCarryoverLabel;

  /// No description provided for @dailyBatchGroupStats.
  ///
  /// In tr, this message translates to:
  /// **'Bugün: {today} · Devreden: {carryover} · {people} kişi'**
  String dailyBatchGroupStats(int today, int carryover, int people);

  /// No description provided for @dailyBatchGroupEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün eşleşen kart yok'**
  String get dailyBatchGroupEmpty;

  /// No description provided for @dailyBatchApplyToSelectionTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Bu grubu seçime uygula'**
  String get dailyBatchApplyToSelectionTooltip;

  /// No description provided for @dailyBatchEditCardsTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün için kartları düzenle'**
  String get dailyBatchEditCardsTooltip;

  /// No description provided for @dailyBatchFormatMultiSheet.
  ///
  /// In tr, this message translates to:
  /// **'Tek Excel (Sekmeli)'**
  String get dailyBatchFormatMultiSheet;

  /// No description provided for @dailyBatchFormatPdf.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı PDF'**
  String get dailyBatchFormatPdf;

  /// No description provided for @dailyBatchFormatExcel.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı Excel'**
  String get dailyBatchFormatExcel;

  /// No description provided for @dailyBatchNoExportableGroups.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarılacak aktif grup veya onaylı kart bulunamadı.'**
  String get dailyBatchNoExportableGroups;

  /// No description provided for @dailyBatchShareFilesAction.
  ///
  /// In tr, this message translates to:
  /// **'Dosyaları Paylaş'**
  String get dailyBatchShareFilesAction;

  /// No description provided for @dailyBatchMultiSheetShareText.
  ///
  /// In tr, this message translates to:
  /// **'{date} Günlük Toplu Çıktı ({count} grup)'**
  String dailyBatchMultiSheetShareText(String date, int count);

  /// No description provided for @dailyBatchFolderSavedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} grup ayrı dosya olarak kaydedildi: {path}'**
  String dailyBatchFolderSavedSuccess(int count, String path);

  /// No description provided for @dailyBatchGroupAppliedMessage.
  ///
  /// In tr, this message translates to:
  /// **'{groupName} kartları seçime uygulandı.'**
  String dailyBatchGroupAppliedMessage(String groupName);

  /// No description provided for @dailyBatchPickRangeTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Tarih aralığı seç'**
  String get dailyBatchPickRangeTooltip;

  /// No description provided for @dailyBatchQuickSelectedDay.
  ///
  /// In tr, this message translates to:
  /// **'Seçili Gün'**
  String get dailyBatchQuickSelectedDay;

  /// No description provided for @dailyBatchQuickThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu Hafta'**
  String get dailyBatchQuickThisWeek;

  /// No description provided for @dailyBatchQuickThisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay'**
  String get dailyBatchQuickThisMonth;

  /// No description provided for @dailyBatchRangeGroupStats.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün · {cards} kart'**
  String dailyBatchRangeGroupStats(int days, int cards);

  /// No description provided for @dailyBatchRangeEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu tarih aralığında eşleşen kart yok'**
  String get dailyBatchRangeEmpty;

  /// No description provided for @dailyBatchRangeShareText.
  ///
  /// In tr, this message translates to:
  /// **'{range} Faaliyet Çıktıları ({count} dosya)'**
  String dailyBatchRangeShareText(String range, int count);

  /// No description provided for @dailyBatchFilesSavedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} dosya kaydedildi: {path}'**
  String dailyBatchFilesSavedSuccess(int count, String path);

  /// No description provided for @dailyBatchModeSingleDay.
  ///
  /// In tr, this message translates to:
  /// **'Tek Gün'**
  String get dailyBatchModeSingleDay;

  /// No description provided for @dailyBatchModeMonth.
  ///
  /// In tr, this message translates to:
  /// **'Ay'**
  String get dailyBatchModeMonth;

  /// No description provided for @dailyBatchModeRange.
  ///
  /// In tr, this message translates to:
  /// **'Aralık'**
  String get dailyBatchModeRange;

  /// No description provided for @dailyBatchActiveGroupsSummary.
  ///
  /// In tr, this message translates to:
  /// **'{active} / {total} grup aktif'**
  String dailyBatchActiveGroupsSummary(int active, int total);

  /// No description provided for @dailyBatchAddGroupShort.
  ///
  /// In tr, this message translates to:
  /// **'Grup Ekle'**
  String get dailyBatchAddGroupShort;

  /// No description provided for @dailyBatchGroupDaysCount.
  ///
  /// In tr, this message translates to:
  /// **'{active}/{total}'**
  String dailyBatchGroupDaysCount(int active, int total);

  /// No description provided for @dailyBatchDayCardsPeopleStats.
  ///
  /// In tr, this message translates to:
  /// **'Kart: {cards} · {people} kişi'**
  String dailyBatchDayCardsPeopleStats(int cards, int people);

  /// No description provided for @archiveSelectAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü Seç'**
  String get archiveSelectAll;

  /// No description provided for @archiveClearSelection.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get archiveClearSelection;

  /// No description provided for @archiveBatchReadyGroups.
  ///
  /// In tr, this message translates to:
  /// **'{count} grup hazır'**
  String archiveBatchReadyGroups(int count);

  /// No description provided for @archiveBatchGroupsButton.
  ///
  /// In tr, this message translates to:
  /// **'Gruplar'**
  String get archiveBatchGroupsButton;

  /// No description provided for @archiveBatchActiveShort.
  ///
  /// In tr, this message translates to:
  /// **'{active}/{total} aktif'**
  String archiveBatchActiveShort(int active, int total);

  /// No description provided for @archiveBatchSelectCardsAction.
  ///
  /// In tr, this message translates to:
  /// **'Kartları Seç'**
  String get archiveBatchSelectCardsAction;

  /// No description provided for @archiveBatchApplyArchiveAction.
  ///
  /// In tr, this message translates to:
  /// **'Arşivde Seç'**
  String get archiveBatchApplyArchiveAction;

  /// No description provided for @archiveBatchResetShort.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get archiveBatchResetShort;

  /// No description provided for @archiveBatchManageSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik eşleştirme kuralları'**
  String get archiveBatchManageSubtitle;

  /// No description provided for @archiveBatchEditorSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Eşleştirme ve devreden ayarları'**
  String get archiveBatchEditorSubtitle;

  /// No description provided for @archiveBatchCarryoverIncludedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Devreden dahil'**
  String get archiveBatchCarryoverIncludedBadge;

  /// No description provided for @archiveBatchCarryoverHelper.
  ///
  /// In tr, this message translates to:
  /// **'Devreden nöbet kartları otomatik eklenir'**
  String get archiveBatchCarryoverHelper;

  /// No description provided for @archiveCardPickerSelectedSummary.
  ///
  /// In tr, this message translates to:
  /// **'{cards} kart seçili · {people} kişi'**
  String archiveCardPickerSelectedSummary(int cards, int people);

  /// No description provided for @archiveExportFormatsHeader.
  ///
  /// In tr, this message translates to:
  /// **'FORMAT SEÇİN'**
  String get archiveExportFormatsHeader;

  /// No description provided for @archiveExportOtherHeader.
  ///
  /// In tr, this message translates to:
  /// **'DİĞER AKTARIMLAR'**
  String get archiveExportOtherHeader;

  /// No description provided for @archiveReorderDoneButton.
  ///
  /// In tr, this message translates to:
  /// **'Bitti'**
  String get archiveReorderDoneButton;

  /// No description provided for @archiveExportSelectedCount.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı Al ({count})'**
  String archiveExportSelectedCount(int count);

  /// No description provided for @monthlyBatchRulesAction.
  ///
  /// In tr, this message translates to:
  /// **'Kurallar'**
  String get monthlyBatchRulesAction;

  /// No description provided for @monthlyBatchFormatSingleExcelShort.
  ///
  /// In tr, this message translates to:
  /// **'Tek Excel'**
  String get monthlyBatchFormatSingleExcelShort;

  /// No description provided for @monthlyBatchFormatSeparatePdfShort.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı PDF'**
  String get monthlyBatchFormatSeparatePdfShort;

  /// No description provided for @monthlyBatchFormatSeparateExcelShort.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı Excel'**
  String get monthlyBatchFormatSeparateExcelShort;

  /// No description provided for @monthlyBatchDailyPlanHeader.
  ///
  /// In tr, this message translates to:
  /// **'GÜNLÜK PLAN ({count} GÜN)'**
  String monthlyBatchDailyPlanHeader(int count);

  /// No description provided for @monthlyBatchTotalPeoplePill.
  ///
  /// In tr, this message translates to:
  /// **'{count} toplam kişi'**
  String monthlyBatchTotalPeoplePill(String count);

  /// No description provided for @monthlyBatchTodayCountPill.
  ///
  /// In tr, this message translates to:
  /// **'Bugün: {count}'**
  String monthlyBatchTodayCountPill(int count);

  /// No description provided for @monthlyBatchCarryoverCountPill.
  ///
  /// In tr, this message translates to:
  /// **'Devreden: {count}'**
  String monthlyBatchCarryoverCountPill(int count);

  /// No description provided for @monthlyBatchPeopleCountPill.
  ///
  /// In tr, this message translates to:
  /// **'{count} kişi'**
  String monthlyBatchPeopleCountPill(int count);

  /// No description provided for @monthlyBatchActiveRulesHeader.
  ///
  /// In tr, this message translates to:
  /// **'AKTİF KURALLAR ({count})'**
  String monthlyBatchActiveRulesHeader(int count);

  /// No description provided for @monthlyBatchCarryoverInfoHint.
  ///
  /// In tr, this message translates to:
  /// **'Kurallar büyük/küçük harf duyarsız eşleşir. Kaydedildiğinde ay planı yeniden hesaplanır.'**
  String get monthlyBatchCarryoverInfoHint;

  /// No description provided for @monthlyBatchCarryoverSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Önceki günden otomatik devredecek görev adları'**
  String get monthlyBatchCarryoverSubtitle;

  /// No description provided for @analyticsExportMenuTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktar (PDF / Excel)'**
  String get analyticsExportMenuTooltip;

  /// No description provided for @analyticsExportPdfMenuItem.
  ///
  /// In tr, this message translates to:
  /// **'16:9 Brifing PDF Özeti'**
  String get analyticsExportPdfMenuItem;

  /// No description provided for @analyticsExportExcelMenuItem.
  ///
  /// In tr, this message translates to:
  /// **'Detaylı Excel Raporu (.xlsx)'**
  String get analyticsExportExcelMenuItem;

  /// No description provided for @analyticsScaleAll.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Görevler'**
  String get analyticsScaleAll;

  /// No description provided for @analyticsScaleTeamOnly.
  ///
  /// In tr, this message translates to:
  /// **'Tim Görevleri'**
  String get analyticsScaleTeamOnly;

  /// No description provided for @analyticsScaleIndividualOnly.
  ///
  /// In tr, this message translates to:
  /// **'Ferdi Görevler'**
  String get analyticsScaleIndividualOnly;

  /// No description provided for @analyticsResetToThisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay'**
  String get analyticsResetToThisMonth;

  /// No description provided for @analyticsClearFiltersAction.
  ///
  /// In tr, this message translates to:
  /// **'Filtreyi Temizle'**
  String get analyticsClearFiltersAction;

  /// No description provided for @analyticsKpiUnitAvgTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlik Kişi Başı Ort.'**
  String get analyticsKpiUnitAvgTitle;

  /// No description provided for @analyticsKpiUnitAvgSub.
  ///
  /// In tr, this message translates to:
  /// **'Toplam {totalX} X · {sefer} sefer'**
  String analyticsKpiUnitAvgSub(String totalX, String sefer);

  /// No description provided for @analyticsKpiEffectiveLoadTitle.
  ///
  /// In tr, this message translates to:
  /// **'Müsait Güne Yük'**
  String get analyticsKpiEffectiveLoadTitle;

  /// No description provided for @analyticsKpiBalanceSub.
  ///
  /// In tr, this message translates to:
  /// **'Denge: {score}/100 ({label})'**
  String analyticsKpiBalanceSub(int score, String label);

  /// No description provided for @analyticsKpiTeamSpreadTitle.
  ///
  /// In tr, this message translates to:
  /// **'Timler Arası Makas'**
  String get analyticsKpiTeamSpreadTitle;

  /// No description provided for @analyticsKpiTeamSpreadValue.
  ///
  /// In tr, this message translates to:
  /// **'{minAvg} – {maxAvg} X'**
  String analyticsKpiTeamSpreadValue(String minAvg, String maxAvg);

  /// No description provided for @analyticsKpiTeamSpreadSub.
  ///
  /// In tr, this message translates to:
  /// **'{teamCount} yetkili tim'**
  String analyticsKpiTeamSpreadSub(int teamCount);

  /// No description provided for @analyticsKpiRosterTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dönem Kadrosu'**
  String get analyticsKpiRosterTitle;

  /// No description provided for @analyticsKpiRosterValue.
  ///
  /// In tr, this message translates to:
  /// **'{active} / {roster} kişi'**
  String analyticsKpiRosterValue(String active, String roster);

  /// No description provided for @analyticsKpiRosterSub.
  ///
  /// In tr, this message translates to:
  /// **'{zeroCount} kişi 0 X · {leaveDays} İZ/RAP günü'**
  String analyticsKpiRosterSub(int zeroCount, int leaveDays);

  /// No description provided for @analyticsInsightZeroDutyPersonnel.
  ///
  /// In tr, this message translates to:
  /// **'{count} aktif personelde henüz görev (0 X) yok'**
  String analyticsInsightZeroDutyPersonnel(int count);

  /// No description provided for @analyticsV3TabTeamComparison.
  ///
  /// In tr, this message translates to:
  /// **'Tim Kıyaslama'**
  String get analyticsV3TabTeamComparison;

  /// No description provided for @analyticsV3TabCrossMatrix.
  ///
  /// In tr, this message translates to:
  /// **'Tim × Görev Matrisi'**
  String get analyticsV3TabCrossMatrix;

  /// No description provided for @analyticsV3TabPersonnelWorkload.
  ///
  /// In tr, this message translates to:
  /// **'Personel Yük'**
  String get analyticsV3TabPersonnelWorkload;

  /// No description provided for @analyticsTeamCardAvgBadge.
  ///
  /// In tr, this message translates to:
  /// **'Ort. {avg} X'**
  String analyticsTeamCardAvgBadge(String avg);

  /// No description provided for @analyticsTeamCardRosterLine.
  ///
  /// In tr, this message translates to:
  /// **'Kadro: {roster} · Görev alan: {active} · 0 X: {zero} · İZ/RAP: {leaves} gün'**
  String analyticsTeamCardRosterLine(
      int roster, int active, int zero, int leaves);

  /// No description provided for @analyticsTeamCardScaleSplit.
  ///
  /// In tr, this message translates to:
  /// **'Tim Görevi: {teamX} X ({teamOcc} sefer) · Ferdi: {indivX} X ({indivOcc} sefer)'**
  String analyticsTeamCardScaleSplit(
      String teamX, int teamOcc, String indivX, int indivOcc);

  /// No description provided for @analyticsTeamCardRangeCaption.
  ///
  /// In tr, this message translates to:
  /// **'Min {minX} X — Mak. {maxX} X (Birlik ort. {unitAvg} X)'**
  String analyticsTeamCardRangeCaption(int minX, int maxX, String unitAvg);

  /// No description provided for @analyticsTeamCardNoDutyYet.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemde seçili kapsamda görev kaydı yok.'**
  String get analyticsTeamCardNoDutyYet;

  /// No description provided for @analyticsTeamComparisonEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Seçili kapsamda görüntülenecek yetkili tim bulunamadı.'**
  String get analyticsTeamComparisonEmpty;

  /// No description provided for @analyticsMatrixHeaderHint.
  ///
  /// In tr, this message translates to:
  /// **'Hücrelerde toplam Adam-Gün (X) ve sefer sayısı yer alır. Detay için hücreye dokunun.'**
  String get analyticsMatrixHeaderHint;

  /// No description provided for @analyticsMatrixEmptyDuties.
  ///
  /// In tr, this message translates to:
  /// **'Seçili dönem ve filtrede görev kaydı bulunmuyor.'**
  String get analyticsMatrixEmptyDuties;

  /// No description provided for @analyticsMatrixCellSub.
  ///
  /// In tr, this message translates to:
  /// **'{sefer} sefer · {people} kişi'**
  String analyticsMatrixCellSub(int sefer, int people);

  /// No description provided for @analyticsMatrixRowTotalSub.
  ///
  /// In tr, this message translates to:
  /// **'{sefer} sefer · Ort. {avg} X'**
  String analyticsMatrixRowTotalSub(int sefer, String avg);

  /// No description provided for @analyticsCellSheetStats.
  ///
  /// In tr, this message translates to:
  /// **'{xDays} X · {sefer} sefer · {people} farklı personel'**
  String analyticsCellSheetStats(String xDays, int sefer, int people);

  /// No description provided for @analyticsScaleBadgeTeam.
  ///
  /// In tr, this message translates to:
  /// **'Tim Görevi'**
  String get analyticsScaleBadgeTeam;

  /// No description provided for @analyticsScaleBadgeIndividual.
  ///
  /// In tr, this message translates to:
  /// **'Ferdi Görev'**
  String get analyticsScaleBadgeIndividual;

  /// No description provided for @analyticsOccurrenceMeta.
  ///
  /// In tr, this message translates to:
  /// **'{date} · {people} kişi · {xDays} X'**
  String analyticsOccurrenceMeta(String date, int people, int xDays);

  /// No description provided for @analyticsPersonFilterHigh.
  ///
  /// In tr, this message translates to:
  /// **'En Çok Yük'**
  String get analyticsPersonFilterHigh;

  /// No description provided for @analyticsPersonFilterLow.
  ///
  /// In tr, this message translates to:
  /// **'En Az / 0 X'**
  String get analyticsPersonFilterLow;

  /// No description provided for @analyticsPersonFilterStreak.
  ///
  /// In tr, this message translates to:
  /// **'Ardışık (4+ Gün)'**
  String get analyticsPersonFilterStreak;

  /// No description provided for @analyticsPersonFilterByTeam.
  ///
  /// In tr, this message translates to:
  /// **'Tim Gruplu'**
  String get analyticsPersonFilterByTeam;

  /// No description provided for @analyticsPersonStreakFilterEmpty.
  ///
  /// In tr, this message translates to:
  /// **'4 veya daha fazla ardışık görev günü olan personel bulunmuyor.'**
  String get analyticsPersonStreakFilterEmpty;

  /// No description provided for @analyticsPersonSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Personel veya tim ara…'**
  String get analyticsPersonSearchHint;

  /// No description provided for @analyticsV3MethodologyBody.
  ///
  /// In tr, this message translates to:
  /// **'• Ana Birim — Adam-Gün (X): Bir personelin görevli olduğu her takvim günü 1 X sayılır (24 saatlik ertesi güne sarkan görevler kapsadığı her gün için 1 X üretir). Aylık Matris\'teki Çarpı (X) sayısıyla birebir aynıdır.\n• Dönem Kadrosu & 0 X Dahiliyeti: Dönem sonu itibarıyla aktif kadrodaki tüm personel (hiç görev almamış 0 X personel dahil) tim ortalaması, Min–Mak aralığı ve denge skoru paydasına dahildir.\n• Müsait Gün: Dönem gün sayısından personelin izin, istirahat, sevk ve sağlık raporu günleri düşülerek hesaplanır.\n• Tim Görevi vs Ferdi Görev: Aynı faaliyete bir timden en az 3 personel (veya tim mevcudunun en az %40\'ı ve min. 2 kişi) katıldığında \'Tim Görevi\', tekil/ikili görevlendirmeler \'Ferdi Görev\' sayılır.'**
  String get analyticsV3MethodologyBody;

  /// No description provided for @analyticsTeamSheetRosterHeader.
  ///
  /// In tr, this message translates to:
  /// **'TİM KADROSU VE GÖREV YÜKÜ ({count})'**
  String analyticsTeamSheetRosterHeader(int count);

  /// No description provided for @analyticsTeamSheetOccurrencesHeader.
  ///
  /// In tr, this message translates to:
  /// **'GÖREV SEFERLERİ ({count})'**
  String analyticsTeamSheetOccurrencesHeader(int count);

  /// No description provided for @analyticsTeamSheetTapHint.
  ///
  /// In tr, this message translates to:
  /// **'Personelin aylık takvimini açmak için satıra dokunun'**
  String get analyticsTeamSheetTapHint;

  /// No description provided for @dashboardBackupCurrent.
  ///
  /// In tr, this message translates to:
  /// **'Yedek'**
  String get dashboardBackupCurrent;

  /// No description provided for @dashboardBackupNeeded.
  ///
  /// In tr, this message translates to:
  /// **'Yedek Al'**
  String get dashboardBackupNeeded;

  /// No description provided for @dashboardRoleAdminShort.
  ///
  /// In tr, this message translates to:
  /// **'Yönetici'**
  String get dashboardRoleAdminShort;

  /// No description provided for @dashboardRoleCommanderShort.
  ///
  /// In tr, this message translates to:
  /// **'Tim Komutanı'**
  String get dashboardRoleCommanderShort;

  /// No description provided for @dashboardTabToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün · {day}'**
  String dashboardTabToday(String day);

  /// No description provided for @dashboardTabTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın · {day}'**
  String dashboardTabTomorrow(String day);

  /// No description provided for @dashboardMissingCardsBadge.
  ///
  /// In tr, this message translates to:
  /// **'{count} Eksik'**
  String dashboardMissingCardsBadge(int count);

  /// No description provided for @dashboardExportReadyAction.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı Al →'**
  String get dashboardExportReadyAction;

  /// No description provided for @dashboardAddCardShort.
  ///
  /// In tr, this message translates to:
  /// **'+ Gir'**
  String get dashboardAddCardShort;

  /// No description provided for @dashboardTomorrowCardSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'{title} · Yarın ({date})'**
  String dashboardTomorrowCardSheetTitle(String title, String date);

  /// No description provided for @dashboardTomorrowCardSheetSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu faaliyet kartını yarına nasıl eklemek istersiniz?'**
  String get dashboardTomorrowCardSheetSubtitle;

  /// No description provided for @dashboardCopyFromTodayAction.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü Karttan Yarına Kopyala'**
  String get dashboardCopyFromTodayAction;

  /// No description provided for @dashboardCopyFromTodaySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'İzin/rapor çakışmaları süzülerek yarına aktarılır'**
  String get dashboardCopyFromTodaySubtitle;

  /// No description provided for @dashboardCreateNewForTomorrowAction.
  ///
  /// In tr, this message translates to:
  /// **'Yarın İçin Sıfırdan Oluştur'**
  String get dashboardCreateNewForTomorrowAction;

  /// No description provided for @dashboardCreateNewForTomorrowSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Tarih ve faaliyet adı hazır seçili açılır'**
  String get dashboardCreateNewForTomorrowSubtitle;

  /// No description provided for @dashboardLeaveAndTotalSummary.
  ///
  /// In tr, this message translates to:
  /// **'{leave} İzin/Rapor · {total} Mevcut'**
  String dashboardLeaveAndTotalSummary(int leave, int total);

  /// No description provided for @dashboardUnassignedBadge.
  ///
  /// In tr, this message translates to:
  /// **'{count} Atanmamış →'**
  String dashboardUnassignedBadge(int count);

  /// No description provided for @dashboardAllAssignedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Tümü Atandı ✓'**
  String get dashboardAllAssignedBadge;

  /// No description provided for @dashboardNoCardsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz faaliyet kartı girilmedi'**
  String get dashboardNoCardsYet;

  /// No description provided for @dashboardUnassignedSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Atanmamış Personel ({count})'**
  String dashboardUnassignedSheetTitle(int count);

  /// No description provided for @dashboardUnassignedSheetSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinde görev, nöbet veya izin/rapor kaydı bulunmayan personel'**
  String dashboardUnassignedSheetSubtitle(String date);

  /// No description provided for @dashboardAssignDutyForDateAction.
  ///
  /// In tr, this message translates to:
  /// **'Bu Tarihe Görev Gir'**
  String get dashboardAssignDutyForDateAction;

  /// No description provided for @dashboardUnassignedTeamFallback.
  ///
  /// In tr, this message translates to:
  /// **'Tim Dışı'**
  String get dashboardUnassignedTeamFallback;

  /// No description provided for @dashboardClipboardDetected.
  ///
  /// In tr, this message translates to:
  /// **'Panoda görev listesi algılandı · Eşleştir'**
  String get dashboardClipboardDetected;

  /// No description provided for @dashboardClipboardDismissTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get dashboardClipboardDismissTooltip;

  /// No description provided for @dashboardQuickTextTitle.
  ///
  /// In tr, this message translates to:
  /// **'Metinden'**
  String get dashboardQuickTextTitle;

  /// No description provided for @dashboardQuickTextSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'WhatsApp'**
  String get dashboardQuickTextSubtitle;

  /// No description provided for @dashboardQuickOcrTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görselden'**
  String get dashboardQuickOcrTitle;

  /// No description provided for @dashboardQuickOcrSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'OCR Tara'**
  String get dashboardQuickOcrSubtitle;

  /// No description provided for @dashboardMatrixChipGrid.
  ///
  /// In tr, this message translates to:
  /// **'Matris'**
  String get dashboardMatrixChipGrid;

  /// No description provided for @dashboardMatrixChip20X.
  ///
  /// In tr, this message translates to:
  /// **'20-X'**
  String get dashboardMatrixChip20X;

  /// No description provided for @dashboardWatchRosterChip.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet Çizelgesi →'**
  String get dashboardWatchRosterChip;

  /// No description provided for @dashboardOutputCenterTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı Merkezi'**
  String get dashboardOutputCenterTitle;

  /// No description provided for @dashboardOutputCenterSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'A4 PDF · XLS · PNG'**
  String get dashboardOutputCenterSubtitle;

  /// No description provided for @dashboardPersonnelCountSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'{people} Kişi · {squads} Tim'**
  String dashboardPersonnelCountSubtitle(int people, int squads);

  /// No description provided for @dashboardTemgundrapDraftBadge.
  ///
  /// In tr, this message translates to:
  /// **'Taslak'**
  String get dashboardTemgundrapDraftBadge;

  /// No description provided for @dashboardTemgundrapArchivedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Arşiv'**
  String get dashboardTemgundrapArchivedBadge;

  /// No description provided for @dashboardTemgundrapOpsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {count} faaliyet'**
  String dashboardTemgundrapOpsSubtitle(int count);

  /// No description provided for @dashboardBalanceBadge.
  ///
  /// In tr, this message translates to:
  /// **'{score}/100'**
  String dashboardBalanceBadge(int score);

  /// No description provided for @dashboardBalanceSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Denge: {label}'**
  String dashboardBalanceSubtitle(String label);

  /// No description provided for @dashboardCardsCountBadge.
  ///
  /// In tr, this message translates to:
  /// **'{count} Kart'**
  String dashboardCardsCountBadge(int count);

  /// No description provided for @dashboardFillRateBadge.
  ///
  /// In tr, this message translates to:
  /// **'%{rate}'**
  String dashboardFillRateBadge(int rate);

  /// No description provided for @dashboardDefaultCardNobet.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet'**
  String get dashboardDefaultCardNobet;

  /// No description provided for @dashboardDefaultCardHeybet.
  ///
  /// In tr, this message translates to:
  /// **'Heybet'**
  String get dashboardDefaultCardHeybet;

  /// No description provided for @dashboardDefaultCardHazirKita.
  ///
  /// In tr, this message translates to:
  /// **'Hazır Kıta'**
  String get dashboardDefaultCardHazirKita;

  /// No description provided for @dashboardDefaultCardMeti.
  ///
  /// In tr, this message translates to:
  /// **'METİ'**
  String get dashboardDefaultCardMeti;

  /// No description provided for @analyticsUi1TabTeamBalance.
  ///
  /// In tr, this message translates to:
  /// **'Tim Dengesi'**
  String get analyticsUi1TabTeamBalance;

  /// No description provided for @analyticsUi1TabDutyMatrix.
  ///
  /// In tr, this message translates to:
  /// **'Görev × Tim'**
  String get analyticsUi1TabDutyMatrix;

  /// No description provided for @analyticsUi1TabPersonnel20X.
  ///
  /// In tr, this message translates to:
  /// **'Personel & 20-X'**
  String get analyticsUi1TabPersonnel20X;

  /// No description provided for @analyticsScaleShortAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get analyticsScaleShortAll;

  /// No description provided for @analyticsScaleShortTeam.
  ///
  /// In tr, this message translates to:
  /// **'Tim'**
  String get analyticsScaleShortTeam;

  /// No description provided for @analyticsScaleShortIndividual.
  ///
  /// In tr, this message translates to:
  /// **'Ferdi'**
  String get analyticsScaleShortIndividual;

  /// No description provided for @analyticsCommandRecEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'SIRADAKİ TİM GÖREVİ ÖNERİSİ'**
  String get analyticsCommandRecEyebrow;

  /// No description provided for @analyticsCommandOverviewEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'DÖNEM GÖREV ÖZETİ'**
  String get analyticsCommandOverviewEyebrow;

  /// No description provided for @analyticsCommandRecHeadline.
  ///
  /// In tr, this message translates to:
  /// **'{teamName} · Ort. {avg} X'**
  String analyticsCommandRecHeadline(String teamName, String avg);

  /// No description provided for @analyticsCommandRecSubRest.
  ///
  /// In tr, this message translates to:
  /// **'{restDays} gündür istirahatte · {avail}/{roster} müsait'**
  String analyticsCommandRecSubRest(int restDays, int avail, int roster);

  /// No description provided for @analyticsCommandRecSubActiveToday.
  ///
  /// In tr, this message translates to:
  /// **'Son gün görevde · {avail}/{roster} müsait'**
  String analyticsCommandRecSubActiveToday(int avail, int roster);

  /// No description provided for @analyticsCommandRecSubNoDuty.
  ///
  /// In tr, this message translates to:
  /// **'Dönemde henüz görev yok · {avail}/{roster} müsait'**
  String analyticsCommandRecSubNoDuty(int avail, int roster);

  /// No description provided for @analyticsCommandOverviewHeadline.
  ///
  /// In tr, this message translates to:
  /// **'Birim Ort. {avg} X · %{score} Denge'**
  String analyticsCommandOverviewHeadline(String avg, int score);

  /// No description provided for @analyticsCommandOverviewSub.
  ///
  /// In tr, this message translates to:
  /// **'Toplam {totalX} X · {sefer} sefer · {active}/{roster} aktif'**
  String analyticsCommandOverviewSub(
      String totalX, String sefer, String active, String roster);

  /// No description provided for @analyticsCommandWarningsPill.
  ///
  /// In tr, this message translates to:
  /// **'{count} Uyarı ▸'**
  String analyticsCommandWarningsPill(int count);

  /// No description provided for @analyticsCommandMetricUnitAvg.
  ///
  /// In tr, this message translates to:
  /// **'Birim Ort.'**
  String get analyticsCommandMetricUnitAvg;

  /// No description provided for @analyticsCommandMetricBalance.
  ///
  /// In tr, this message translates to:
  /// **'Denge'**
  String get analyticsCommandMetricBalance;

  /// No description provided for @analyticsCommandMetricBalanceVal.
  ///
  /// In tr, this message translates to:
  /// **'%{score} {label}'**
  String analyticsCommandMetricBalanceVal(int score, String label);

  /// No description provided for @analyticsCommandMetricRoster.
  ///
  /// In tr, this message translates to:
  /// **'Aktif Kadro'**
  String get analyticsCommandMetricRoster;

  /// No description provided for @analyticsCommandWarningsSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tespit ve Yük Uyarıları ({count})'**
  String analyticsCommandWarningsSheetTitle(int count);

  /// No description provided for @analyticsCommandWarningsInspectAction.
  ///
  /// In tr, this message translates to:
  /// **'Personel & 20-X Sekmesinde İncele'**
  String get analyticsCommandWarningsInspectAction;

  /// No description provided for @analyticsLegendTeamDeploy.
  ///
  /// In tr, this message translates to:
  /// **'Tim Seferi'**
  String get analyticsLegendTeamDeploy;

  /// No description provided for @analyticsLegendIndividualWatch.
  ///
  /// In tr, this message translates to:
  /// **'Ferdi Nöbet'**
  String get analyticsLegendIndividualWatch;

  /// No description provided for @analyticsLegendUnitBenchmark.
  ///
  /// In tr, this message translates to:
  /// **'Çizgi: Ort. {avg} X'**
  String analyticsLegendUnitBenchmark(String avg);

  /// No description provided for @analyticsTeamCardAvailAndRest.
  ///
  /// In tr, this message translates to:
  /// **'{avail}/{roster} müsait · {restDays}g istirahat'**
  String analyticsTeamCardAvailAndRest(int avail, int roster, int restDays);

  /// No description provided for @analyticsTeamCardAvailAndDuty.
  ///
  /// In tr, this message translates to:
  /// **'{avail}/{roster} müsait · {duty}'**
  String analyticsTeamCardAvailAndDuty(int avail, int roster, String duty);

  /// No description provided for @analyticsTeamCardAvailOnly.
  ///
  /// In tr, this message translates to:
  /// **'{avail}/{roster} müsait'**
  String analyticsTeamCardAvailOnly(int avail, int roster);

  /// No description provided for @analyticsTeamNear20XBadge.
  ///
  /// In tr, this message translates to:
  /// **'{count}×20X'**
  String analyticsTeamNear20XBadge(int count);

  /// No description provided for @analyticsTeamDualFooter.
  ///
  /// In tr, this message translates to:
  /// **'Tim Seferi: {teamX} X ({teamOcc} sefer) · Nöbet: {indivX} X'**
  String analyticsTeamDualFooter(String teamX, int teamOcc, String indivX);

  /// No description provided for @analyticsTeamRosterAction.
  ///
  /// In tr, this message translates to:
  /// **'Kadro ▸'**
  String get analyticsTeamRosterAction;

  /// No description provided for @analyticsOutsideTeamCardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim Dışı (Karargâh / Ferdi) · {count} kişi'**
  String analyticsOutsideTeamCardTitle(int count);

  /// No description provided for @analyticsOutsideTeamCardValue.
  ///
  /// In tr, this message translates to:
  /// **'{totalX} X (Ort. {avg})'**
  String analyticsOutsideTeamCardValue(String totalX, String avg);

  /// No description provided for @analyticsOutsideTeamSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tim Dışı Görev Kayıtları'**
  String get analyticsOutsideTeamSheetTitle;

  /// No description provided for @analyticsTeamSheetDutiesHeader.
  ///
  /// In tr, this message translates to:
  /// **'GÖREV DAĞILIMI ({count})'**
  String analyticsTeamSheetDutiesHeader(int count);

  /// No description provided for @analyticsTeamSheetDutyTapHint.
  ///
  /// In tr, this message translates to:
  /// **'Sefer ve gün detayı için görev kutusuna dokunun'**
  String get analyticsTeamSheetDutyTapHint;

  /// No description provided for @analyticsNear20XAlertChip.
  ///
  /// In tr, this message translates to:
  /// **'20-X!'**
  String get analyticsNear20XAlertChip;

  /// No description provided for @analyticsMatrixOutsideTeamRow.
  ///
  /// In tr, this message translates to:
  /// **'Tim Dışı'**
  String get analyticsMatrixOutsideTeamRow;

  /// No description provided for @analyticsMatrixWatchRosterCardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet Çizelgesi (MEBS · GARAJ · TTZA · NÖB.SB)'**
  String get analyticsMatrixWatchRosterCardTitle;

  /// No description provided for @analyticsMatrixWatchRosterCardAction.
  ///
  /// In tr, this message translates to:
  /// **'Çizelge ▸'**
  String get analyticsMatrixWatchRosterCardAction;

  /// No description provided for @analyticsPersonFilterNear20X.
  ///
  /// In tr, this message translates to:
  /// **'20-X Yakın ({count})'**
  String analyticsPersonFilterNear20X(int count);

  /// No description provided for @analyticsPersonNear20XEmpty.
  ///
  /// In tr, this message translates to:
  /// **'18 X ve üzeri (20-X sınırına yakın) personel bulunmuyor.'**
  String get analyticsPersonNear20XEmpty;

  /// No description provided for @analyticsPersonCeilingValue.
  ///
  /// In tr, this message translates to:
  /// **'{xDays}/20'**
  String analyticsPersonCeilingValue(String xDays);

  /// No description provided for @analyticsPersonScaleSplitShort.
  ///
  /// In tr, this message translates to:
  /// **'T:{teamX} · N:{indivX}'**
  String analyticsPersonScaleSplitShort(int teamX, int indivX);

  /// No description provided for @temgundrapLoadLastDay.
  ///
  /// In tr, this message translates to:
  /// **'Son günü getir'**
  String get temgundrapLoadLastDay;

  /// No description provided for @temgundrapLoadLastDayEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Önceki kayıtlı çizelge bulunamadı.'**
  String get temgundrapLoadLastDayEmpty;

  /// No description provided for @temgundrapLoadLastDayConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Son günün operasyonları yüklensin mi?'**
  String get temgundrapLoadLastDayConfirmTitle;

  /// No description provided for @temgundrapLoadLastDayConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut operasyonlar temizlenip {sourceDate} tarihli {count} operasyon {targetDate} tarihine kaydırılarak yüklenecek.'**
  String temgundrapLoadLastDayConfirmBody(
      String sourceDate, int count, String targetDate);

  /// No description provided for @temgundrapLoadLastDaySuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} operasyon {date} tarihine kaydırılarak yüklendi.'**
  String temgundrapLoadLastDaySuccess(int count, String date);

  /// No description provided for @temgundrapPickFromArchive.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişten seç'**
  String get temgundrapPickFromArchive;

  /// No description provided for @temgundrapArchivePickerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş Çizelgeden Seç'**
  String get temgundrapArchivePickerTitle;

  /// No description provided for @temgundrapArchivePickerEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Aktarılabilecek geçmiş çizelge bulunamadı.'**
  String get temgundrapArchivePickerEmpty;

  /// No description provided for @temgundrapArchiveImportAllDay.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Günü Aktar'**
  String get temgundrapArchiveImportAllDay;

  /// No description provided for @temgundrapArchiveAddSelected.
  ///
  /// In tr, this message translates to:
  /// **'Seçilileri Ekle ({count})'**
  String temgundrapArchiveAddSelected(int count);

  /// No description provided for @temgundrapArchiveMonthAll.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Aylar'**
  String get temgundrapArchiveMonthAll;

  /// No description provided for @temgundrapArchiveOperationsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} operasyon'**
  String temgundrapArchiveOperationsCount(int count);

  /// No description provided for @temgundrapArchiveAddedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} operasyon seçili tarihe kaydırılarak eklendi.'**
  String temgundrapArchiveAddedSuccess(int count);

  /// No description provided for @temgundrapDuplicateOperationTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Operasyonu çoğalt'**
  String get temgundrapDuplicateOperationTooltip;

  /// No description provided for @temgundrapConflictTitle.
  ///
  /// In tr, this message translates to:
  /// **'Saat Çakışması Tespit Edildi'**
  String get temgundrapConflictTitle;

  /// No description provided for @temgundrapConflictCommanderLine.
  ///
  /// In tr, this message translates to:
  /// **'Komutan çakışması: {name} ({index}. operasyon, {window})'**
  String temgundrapConflictCommanderLine(String name, int index, String window);

  /// No description provided for @temgundrapConflictVehicleLine.
  ///
  /// In tr, this message translates to:
  /// **'Araç çakışması: {plate} ({index}. operasyon, {window})'**
  String temgundrapConflictVehicleLine(String plate, int index, String window);

  /// No description provided for @temgundrapConflictSaveAnyway.
  ///
  /// In tr, this message translates to:
  /// **'Yine de kaydet'**
  String get temgundrapConflictSaveAnyway;

  /// No description provided for @temgundrapConflictBannerCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} operasyonda komutan/araç saat çakışması var.'**
  String temgundrapConflictBannerCount(int count);

  /// No description provided for @temgundrapConflictBadgeLabel.
  ///
  /// In tr, this message translates to:
  /// **'{count} çakışma'**
  String temgundrapConflictBadgeLabel(int count);

  /// No description provided for @temgundrapPlusOneDay.
  ///
  /// In tr, this message translates to:
  /// **'+1 Gün'**
  String get temgundrapPlusOneDay;

  /// No description provided for @temgundrapCompactTimeHint.
  ///
  /// In tr, this message translates to:
  /// **'0700 veya 07:30'**
  String get temgundrapCompactTimeHint;

  /// No description provided for @temgundrapCompactTimeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı saat'**
  String get temgundrapCompactTimeLabel;

  /// No description provided for @temgundrapCompactTimeInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Saat formatı geçersiz (örn: 0700 veya 07:30).'**
  String get temgundrapCompactTimeInvalid;

  /// No description provided for @temgundrapPresetSectionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev Kalıpları'**
  String get temgundrapPresetSectionTitle;

  /// No description provided for @temgundrapPresetSelectHint.
  ///
  /// In tr, this message translates to:
  /// **'Hazır veya kayıtlı kalıp seçin'**
  String get temgundrapPresetSelectHint;

  /// No description provided for @temgundrapPresetSavedTag.
  ///
  /// In tr, this message translates to:
  /// **'[Kayıtlı] {name}'**
  String temgundrapPresetSavedTag(String name);

  /// No description provided for @temgundrapPresetSaveAction.
  ///
  /// In tr, this message translates to:
  /// **'Kalıp kaydet'**
  String get temgundrapPresetSaveAction;

  /// No description provided for @temgundrapPresetDeleteAction.
  ///
  /// In tr, this message translates to:
  /// **'Kalıbı sil'**
  String get temgundrapPresetDeleteAction;

  /// No description provided for @temgundrapPresetNamePromptTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görev Kalıbı Kaydet'**
  String get temgundrapPresetNamePromptTitle;

  /// No description provided for @temgundrapPresetNamePromptLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kalıp adı'**
  String get temgundrapPresetNamePromptLabel;

  /// No description provided for @temgundrapPresetSavedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'“{name}” kalıbı kaydedildi.'**
  String temgundrapPresetSavedSuccess(String name);

  /// No description provided for @temgundrapPresetDeletedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'“{name}” kalıbı silindi.'**
  String temgundrapPresetDeletedSuccess(String name);

  /// No description provided for @temgundrapPresetBuiltInProtected.
  ///
  /// In tr, this message translates to:
  /// **'Dahili hazır kalıplar silinemez.'**
  String get temgundrapPresetBuiltInProtected;

  /// No description provided for @temgundrapPresetMissingFields.
  ///
  /// In tr, this message translates to:
  /// **'Kalıp kaydetmek için bölge veya açıklama girin.'**
  String get temgundrapPresetMissingFields;

  /// No description provided for @temgundrapUseDescriptionTemplate.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama şablonu'**
  String get temgundrapUseDescriptionTemplate;

  /// No description provided for @temgundrapNoDescriptionTemplates.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kayıtlı açıklama şablonu yok.'**
  String get temgundrapNoDescriptionTemplates;

  /// No description provided for @temgundrapCatalogManagerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Katalog Yönetimi'**
  String get temgundrapCatalogManagerTitle;

  /// No description provided for @temgundrapCatalogVehiclesTab.
  ///
  /// In tr, this message translates to:
  /// **'Araç / Plaka'**
  String get temgundrapCatalogVehiclesTab;

  /// No description provided for @temgundrapCatalogAreasTab.
  ///
  /// In tr, this message translates to:
  /// **'Bölgeler'**
  String get temgundrapCatalogAreasTab;

  /// No description provided for @temgundrapCatalogPurposesTab.
  ///
  /// In tr, this message translates to:
  /// **'Maksatlar'**
  String get temgundrapCatalogPurposesTab;

  /// No description provided for @temgundrapCatalogAddAreaLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yeni operasyon bölgesi'**
  String get temgundrapCatalogAddAreaLabel;

  /// No description provided for @temgundrapCatalogAddPurposeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yeni operasyon maksadı'**
  String get temgundrapCatalogAddPurposeLabel;

  /// No description provided for @temgundrapCatalogModelLabel.
  ///
  /// In tr, this message translates to:
  /// **'Araç türü / modeli'**
  String get temgundrapCatalogModelLabel;

  /// No description provided for @temgundrapCatalogSaved.
  ///
  /// In tr, this message translates to:
  /// **'Katalog güncellendi.'**
  String get temgundrapCatalogSaved;

  /// No description provided for @temgundrapLoadAllConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Aktar'**
  String get temgundrapLoadAllConfirm;

  /// No description provided for @personnelBulkPhoneOptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Toplu telefon ata'**
  String get personnelBulkPhoneOptionTitle;

  /// No description provided for @personnelBulkPhoneOptionSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Metin, Excel/CSV veya rehberden numaraları eşleştir'**
  String get personnelBulkPhoneOptionSubtitle;

  /// No description provided for @personnelBulkPhoneDialogTitle.
  ///
  /// In tr, this message translates to:
  /// **'Toplu Telefon Numarası Ata'**
  String get personnelBulkPhoneDialogTitle;

  /// No description provided for @personnelBulkPhoneTextHint.
  ///
  /// In tr, this message translates to:
  /// **'Örnek satırlar:\nAhmet Yılmaz\t0532 111 22 33\nJ.Asb.Üçvş. Mehmet Kaya - 0555 444 33 22\n05331234567 ; Ali Demir'**
  String get personnelBulkPhoneTextHint;

  /// No description provided for @personnelBulkPhoneInputLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ad Soyad ve telefon listesi'**
  String get personnelBulkPhoneInputLabel;

  /// No description provided for @personnelBulkPhonePreviewAction.
  ///
  /// In tr, this message translates to:
  /// **'Eşleştir ve Önizle'**
  String get personnelBulkPhonePreviewAction;

  /// No description provided for @personnelBulkPhonePickFileAction.
  ///
  /// In tr, this message translates to:
  /// **'Excel / CSV Seç'**
  String get personnelBulkPhonePickFileAction;

  /// No description provided for @personnelBulkPhoneContactsAction.
  ///
  /// In tr, this message translates to:
  /// **'Rehberden Eşleştir'**
  String get personnelBulkPhoneContactsAction;

  /// No description provided for @personnelBulkPhoneOverwriteLabel.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut numaraların üzerine yaz'**
  String get personnelBulkPhoneOverwriteLabel;

  /// No description provided for @personnelBulkPhoneOnlyUnmatchedToggle.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşmeyen ve geçersizleri gizle'**
  String get personnelBulkPhoneOnlyUnmatchedToggle;

  /// No description provided for @personnelBulkPhoneSummary.
  ///
  /// In tr, this message translates to:
  /// **'{ready} hazır • {conflict} farklı • {same} aynı • {unmatched} eşleşmedi'**
  String personnelBulkPhoneSummary(
      int ready, int conflict, int same, int unmatched);

  /// No description provided for @personnelBulkPhoneStatusMatched.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşti'**
  String get personnelBulkPhoneStatusMatched;

  /// No description provided for @personnelBulkPhoneStatusSame.
  ///
  /// In tr, this message translates to:
  /// **'Aynı'**
  String get personnelBulkPhoneStatusSame;

  /// No description provided for @personnelBulkPhoneStatusConflict.
  ///
  /// In tr, this message translates to:
  /// **'Farklı no var'**
  String get personnelBulkPhoneStatusConflict;

  /// No description provided for @personnelBulkPhoneStatusAmbiguous.
  ///
  /// In tr, this message translates to:
  /// **'Birden fazla aday'**
  String get personnelBulkPhoneStatusAmbiguous;

  /// No description provided for @personnelBulkPhoneStatusUnmatched.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşmedi'**
  String get personnelBulkPhoneStatusUnmatched;

  /// No description provided for @personnelBulkPhoneStatusInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz numara'**
  String get personnelBulkPhoneStatusInvalid;

  /// No description provided for @personnelBulkPhoneCurrentNumber.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut: {phone}'**
  String personnelBulkPhoneCurrentNumber(String phone);

  /// No description provided for @personnelBulkPhoneSelectTarget.
  ///
  /// In tr, this message translates to:
  /// **'Personel seç'**
  String get personnelBulkPhoneSelectTarget;

  /// No description provided for @personnelBulkPhoneApplyButton.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet ({count})'**
  String personnelBulkPhoneApplyButton(int count);

  /// No description provided for @personnelBulkPhoneBackToInput.
  ///
  /// In tr, this message translates to:
  /// **'Girişe Dön'**
  String get personnelBulkPhoneBackToInput;

  /// No description provided for @personnelBulkPhoneNoValidEntries.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıştırılabilir ad-telefon satırı bulunamadı.'**
  String get personnelBulkPhoneNoValidEntries;

  /// No description provided for @personnelBulkPhoneNoMatchesInContacts.
  ///
  /// In tr, this message translates to:
  /// **'Rehberde mevcut personelle eşleşen numara bulunamadı.'**
  String get personnelBulkPhoneNoMatchesInContacts;

  /// No description provided for @personnelBulkPhoneContactsDenied.
  ///
  /// In tr, this message translates to:
  /// **'Rehber erişim izni verilmedi.'**
  String get personnelBulkPhoneContactsDenied;

  /// No description provided for @personnelBulkPhoneFileError.
  ///
  /// In tr, this message translates to:
  /// **'Dosya okunamadı: {error}'**
  String personnelBulkPhoneFileError(String error);

  /// No description provided for @personnelBulkPhoneAppliedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{updated} personelin telefonu güncellendi ({skipped} atlandı).'**
  String personnelBulkPhoneAppliedSuccess(int updated, int skipped);

  /// No description provided for @temgundrapTimelineTitle.
  ///
  /// In tr, this message translates to:
  /// **'24 Saatlik Operasyon Çizelgesi'**
  String get temgundrapTimelineTitle;

  /// No description provided for @temgundrapSummaryOperations.
  ///
  /// In tr, this message translates to:
  /// **'Operasyon'**
  String get temgundrapSummaryOperations;

  /// No description provided for @temgundrapSummaryForce.
  ///
  /// In tr, this message translates to:
  /// **'Kuvvet'**
  String get temgundrapSummaryForce;

  /// No description provided for @temgundrapSummaryVehicles.
  ///
  /// In tr, this message translates to:
  /// **'Araç'**
  String get temgundrapSummaryVehicles;

  /// No description provided for @temgundrapSummaryConflicts.
  ///
  /// In tr, this message translates to:
  /// **'Çakışma'**
  String get temgundrapSummaryConflicts;

  /// No description provided for @temgundrapLivePreviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Canlı EK-A Özeti'**
  String get temgundrapLivePreviewTitle;

  /// No description provided for @temgundrapQuickTimeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı saat'**
  String get temgundrapQuickTimeLabel;

  /// No description provided for @temgundrapApproverExpandHint.
  ///
  /// In tr, this message translates to:
  /// **'Düzenlemek için dokun'**
  String get temgundrapApproverExpandHint;

  /// No description provided for @temgundrapDocumentStatsLine.
  ///
  /// In tr, this message translates to:
  /// **'{ops} op • {force} personel • {vehicles} araç'**
  String temgundrapDocumentStatsLine(int ops, int force, int vehicles);

  /// No description provided for @temgundrapConflictChipShort.
  ///
  /// In tr, this message translates to:
  /// **'{count} çakışma'**
  String temgundrapConflictChipShort(int count);

  /// No description provided for @temgundrapForceSummaryChip.
  ///
  /// In tr, this message translates to:
  /// **'({total}) PERSONEL'**
  String temgundrapForceSummaryChip(int total);

  /// No description provided for @temgundrapHeaderSummaryLabel.
  ///
  /// In tr, this message translates to:
  /// **'Birlik Başlığı ve Tarih'**
  String get temgundrapHeaderSummaryLabel;

  /// No description provided for @temgundrapOvernightShortTag.
  ///
  /// In tr, this message translates to:
  /// **'+1g'**
  String get temgundrapOvernightShortTag;

  /// No description provided for @backupSequencesInvalidError.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz yedek sıra numaraları.'**
  String get backupSequencesInvalidError;

  /// No description provided for @backupSequenceHighWaterInvalidError.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz yedek sıra üst sınırı.'**
  String get backupSequenceHighWaterInvalidError;

  /// No description provided for @backupSequenceBelowRowIdError.
  ///
  /// In tr, this message translates to:
  /// **'Yedek sıra numarası mevcut kayıt kimliğinden küçük olamaz.'**
  String get backupSequenceBelowRowIdError;

  /// No description provided for @matrixMoveRequiresPermissionAndAssignmentError.
  ///
  /// In tr, this message translates to:
  /// **'Taşıma işlemi için kaldırma yetkisi ve mevcut bir görevlendirme gereklidir.'**
  String get matrixMoveRequiresPermissionAndAssignmentError;

  /// No description provided for @matrixExcelEncodeError.
  ///
  /// In tr, this message translates to:
  /// **'Matris Excel dosyası oluşturulamadı.'**
  String get matrixExcelEncodeError;

  /// No description provided for @watchExcelEncodeError.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet Excel dosyası oluşturulamadı.'**
  String get watchExcelEncodeError;

  /// No description provided for @watchExcelArchiveEncodeError.
  ///
  /// In tr, this message translates to:
  /// **'Nöbet Excel arşivi yeniden oluşturulamadı.'**
  String get watchExcelArchiveEncodeError;

  /// No description provided for @watchPngEncodeError.
  ///
  /// In tr, this message translates to:
  /// **'PNG görseli oluşturulamadı.'**
  String get watchPngEncodeError;

  /// No description provided for @rosterShortRankCountOfficer.
  ///
  /// In tr, this message translates to:
  /// **'SB. {count}'**
  String rosterShortRankCountOfficer(int count);

  /// No description provided for @rosterShortRankCountNco.
  ///
  /// In tr, this message translates to:
  /// **'ASB. {count}'**
  String rosterShortRankCountNco(int count);

  /// No description provided for @rosterShortRankCountSpecialistGendarmerie.
  ///
  /// In tr, this message translates to:
  /// **'UZM.J. {count}'**
  String rosterShortRankCountSpecialistGendarmerie(int count);

  /// No description provided for @rosterShortRankCountSpecialistSergeant.
  ///
  /// In tr, this message translates to:
  /// **'J.UZM.ÇVŞ. {count}'**
  String rosterShortRankCountSpecialistSergeant(int count);

  /// No description provided for @rosterShortRankCountEnlisted.
  ///
  /// In tr, this message translates to:
  /// **'ER/SÖZ.ER {count}'**
  String rosterShortRankCountEnlisted(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
