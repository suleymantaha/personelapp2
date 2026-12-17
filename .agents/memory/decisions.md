# Mimari ve Ürün Kararları

> Kalıcı teknik veya ürün kararlarını kısa ADR biçiminde kaydet.
> Geçersizleşen kararları `SUPERSEDED` olarak işaretle veya arşivle; dosyayı 200 satırın altında tut.

## DEC-001 — Yerel-Öncelikli Mimari
- **Tarih:** 2026-12-14
- **Durum:** ACTIVE
- **Karar:** Uygulama Flutter + Drift (SQLite) + Riverpod + GoRouter üzerinde offline-first çalışır; harici bulut backend yoktur.
- **Neden:** Saha/ekip kullanımında kesintisiz yerel veri bütünlüğü ve bağımsız çalışma gereksinimi (`PROJECT.md`).

## DEC-002 — Proje İçi Öğrenme ve Aksiyon Hafızası
- **Tarih:** 2026-12-14
- **Durum:** ACTIVE
- **Karar:** Proje hafızası `.agents/memory/` altında yapılandırılmış markdown + `sessions.jsonl` olarak tutulur; `.agents/hooks.json` (`SessionStart` ve `Stop`) ile her oturuma otomatik bağlanır.
- **Neden:** Konuşmalar arası bağlam kaybını önlemek, tekrarlayan hataları engellemek ve öğrenilenleri somut aksiyona dönüştürmek.

## DEC-003 — Merkezi Yerelleştirme (`flutter gen-l10n`) ve Sabit Veri Sınırı
- **Tarih:** 2026-12-15
- **Durum:** ACTIVE
- **Karar:** Kullanıcıya görünen tüm UI metinleri, dışa aktarım başlıkları/mesajları (PDF, Excel, HTML, XML, PNG, yedekleme) ve repository/servis kullanıcı hata mesajları `lib/l10n/app_tr.arb` üzerinden (`l10n.yaml` + `flutter gen-l10n`) üretilir; widget'larda `context.l10n`, servis/domain katmanında `lookupAppLocalizations(const Locale('tr'))` kullanılır. Koda örnek telefon/plaka/kişi verisi veya eski ürün adı yazılmaz; yalnızca kanonik DB durum/rol kodları ve resmi tabur alan sözleşmeleri domain sabiti olarak tutulur.
- **Neden:** Tüm ekran ve çıktılarda dil/terminoloji tutarlılığı sağlamak, sızmış örnek verileri temizlemek ve `dart run tool/find_hardcoded.dart` ile sıfır hardcoded UI metni kapısını korumak.

## DEC-004 — Raporlama V2 Kokpit, Birleşik `DutyColorPalette` ve Matris İçi X Sekmesi
- **Tarih:** 2026-12-15
- **Durum:** ACTIVE
- **Karar:** Çarpı (X) takibi tim odaklı hizalı kartlarla `MonthlyMatrixScreen` içine sekme (`Matris` / `Çarpı (X) Takibi`) olarak taşındı; tüm görev/izin renkleri merkezi `DutyColorPalette` üzerinde birleştirildi; analitik sayfası V2 kokpit (denge skoru, tim aralık grafiği, satır içi `PersonnelCalendarSheet` yönetimi ve 16:9 PDF/Excel özeti) yapısına geçirildi.
- **Neden:** Çarpı gün sayısı, görev dağılımı ve tim dengesini tek bakışta sade biçimde izlemek ve ekranlar arası renk/veri kopukluğunu önlemek.

## DEC-005 — TEMGÜNDRAP Matbu Açıklama Şablonları
- **Tarih:** 2026-12-15
- **Durum:** ACTIVE
- **Karar:** Faaliyet kayıtlarından TEMGÜNDRAP'a aktarım yapılırken görev türüne göre eşleşen yerel matbu açıklama şablonları (`TemgundrapDescriptionTemplates` + `SharedPreferences`) otomatik veya seçmeli olarak uygulanır; eşleşme yoksa kart başlığı korunur.
- **Neden:** Standart günlük faaliyet açıklamalarının her aktarımda tekrar elle yazılmasını önlemek.

## DEC-006 — Merkezi Türkçe Harf Normalizasyonu ve Sessiz Export Hatası Yasağı
- **Tarih:** 2026-12-17
- **Durum:** ACTIVE
- **Karar:** Türkçe `İ/I/ı/i` duyarlı arama, eşleştirme ve görev/tarih ayrıştırmasında `lib/core/utils/turkish_string_normalizer.dart` (`toUpperTr`, `toLowerTr`, `toUpperDotless`, `foldAscii`) kullanılır (`analyticsDutyLabel` mevcut test sözleşmesi gereği standart `.toUpperCase()` korur). Excel/ZIP/XML üreticilerinde `encode() ?? []` ile sessiz 0-byte dosya üretilmez; `StateError` fırlatılır ve XML/sayfa adları 31 karakter + XML-escape ile sanitize edilir.
- **Neden:** Türkçe büyük/küçük harf kopukluklarını, bozuk XLSX/SpreadsheetML çıktılarını ve sessiz hata maskelemelerini ortadan kaldırmak (`6bbbedc`).
