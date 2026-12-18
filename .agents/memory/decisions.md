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
- **Durum:** SUPERSEDED (analitik kısmı `DEC-006` ile güncellendi; `DutyColorPalette` ve Matris X sekmesi aktif)
- **Karar:** Çarpı (X) takibi tim odaklı hizalı kartlarla `MonthlyMatrixScreen` içine sekme (`Matris` / `Çarpı (X) Takibi`) olarak taşındı; tüm görev/izin renkleri merkezi `DutyColorPalette` üzerinde birleştirildi.
- **Neden:** Çarpı gün sayısı ve görev renklerini ekranlar arasında tutarlı yönetmek.

## DEC-005 — TEMGÜNDRAP Matbu Açıklama Şablonları
- **Tarih:** 2026-12-15
- **Durum:** ACTIVE
- **Karar:** Faaliyet kayıtlarından TEMGÜNDRAP'a aktarım yapılırken görev türüne göre eşleşen yerel matbu açıklama şablonları (`TemgundrapDescriptionTemplates` + `SharedPreferences`) otomatik veya seçmeli olarak uygulanır; eşleşme yoksa kart başlığı korunur.
- **Neden:** Standart günlük faaliyet açıklamalarının her aktarımda tekrar elle yazılmasını önlemek.

## DEC-006 — Tek Kanonik `PeriodDutyLedger` ve Tim Görev Analizi Komuta Karar Kokpiti (UI 1)
- **Tarih:** 2026-12-18
- **Durum:** ACTIVE
- **Karar:** Tim Görev Analizi modülü, dönem sonu aktif kadrosunu (`PersonelTable` + `TimUyelikGecmisiTable`, `0 X` görev almayan personel dahil) temel alan tek kanonik `PeriodDutyLedger` + `AnalyticsCommandCockpit` üzerine kuruldu. Göz yoran çoklu KPI kutuları ve tim kartı içi serbest renkli `Wrap` çipleri kaldırılarak **UI 1 — Komuta Karar Kokpiti** (`Tim Dengesi`, `Görev × Tim`, `Personel & 20-X` alt çizgili sekme yapısı) benimsendi: üstte izin/rapor ve dinlenme gününe göre `Sıradaki Tim Görevi Önerisi` + tıklanabilir `Uyarı ▸` çekmecesi, tim kartlarında yalnızca `Tim Seferi vs Ferdi Nöbet` çift segmentli bar + birim ortalaması çizgisi + `20-X` rozeti, altta `Tim Dışı` satırı; detay görev kutuları (2 eşit sütun) ve rütbe/kıdem sıralı kadro ise `TeamDetailSheet` içinde açılır.
- **Neden:** Kutu/çip yığılmasından kaynaklanan görsel yorgunluğu gidermek ve komutanın "Sıradaki göreve hangi tim çıkmalı, kim 20-X sınırında?" sorularına ilk bakışta yanıt vermek.

## DEC-007 — Bento Komuta Kokpiti ve Akıllı `Bugün / Yarın (T+1)` Planlama Kartı
- **Tarih:** 2026-12-18
- **Durum:** ACTIVE
- **Karar:** Ana ekran (`DashboardScreen`), `PREF-005` gereği tek ekranda sekmesiz doğrudan erişimi koruyarak 8x tekrarlanan ay-yıldız filigranı/32 köşebent yerine asimetrik Bento Komuta Kokpiti (koyu modda grafit-obsidyen, açık modda kurumsal kağıt-mürekkep + 3px üst bayrak şeridi) yapısına geçirildi. Üst özet kartı doğrudan o günün açılmış `GunlukFaaliyetTable` kart sayılarını (`DutyColorPalette` renkleriyle) gösterir ve bugün doluysa otomatik `Yarın (T+1)` odağında açılarak eksik standart kartları `+ Gir` (tarih/şablon ön-seçili `ActivityFormScreen` veya `copyActivityToDate` ile bugünden kopyalama) olarak hatırlatır; `Atanmamış` personel çekmecesi, `20-X` (`?tab=x`), `Nöbet Çizelgesi`, `Çıktı Merkezi`, `PeriodDutyLedger` denge rozeti ve `nizam_last_backup_iso` yedek kapsülü doğrudan yüzeye taşındı.
- **Neden:** Saha kullanımında bir sonraki günün kartları önceden girildiği için yarın planını otomatik hatırlatmak, tarih seçme yükünü kaldırmak ve gizli kalmış modüllere tek dokunuşla erişmek.
