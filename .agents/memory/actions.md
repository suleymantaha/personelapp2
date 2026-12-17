# Takip Aksiyonları ve İyileştirme Kuyruğu

> Konuşmalardan çıkan ancak o an kapsam dışı kalan somut iyileştirme, kural güncellemesi veya teknik borç aksiyonları.
> Durumlar: `OPEN` · `IN_PROGRESS` · `DONE` · `DROPPED`
> `SessionStart` kancası `OPEN` ve `IN_PROGRESS` satırlarını oturum başında ajana hatırlatır.

| ID | Tarih | Öncelik | Durum | Aksiyon | Kaynak / Tetikleyici |
|---|---|---|---|---|---|
| ACT-001 | 2026-12-14 | P2 | DONE | Proje içi sürekli öğrenme ve aksiyon hafızası (`.agents/memory/`, kural, skill, `hooks.json`) kurulumu | Kullanıcı talebi |
| ACT-002 | 2026-12-15 | P1 | DONE | Aylık Matris denetim bulgularının (atomik transfer, 20-X kapsamı, `Tim dışı` + `RaporKayitTable` entegrasyonu, DST, UI/dark-mode kontrastı ve `roster_export_*` temizliği) TDD ile kapatılması | Matris kod tabanı analizi ve düzeltme talebi |
| ACT-003 | 2026-12-15 | P1 | DONE | Kod tabanındaki tüm elle girilmiş UI/export/hata metinlerinin `app_tr.arb` (`flutter gen-l10n`) yapısına taşınması, örnek telefon/plaka/kişi ve eski marka literallerinin temizlenmesi, `tool/find_hardcoded.dart` denetiminin 0 UI ihlaline indirilmesi | Hardcoded metin ve veri temizliği talebi |
| ACT-004 | 2026-12-15 | P1 | DONE | `feat/ui-shell-and-entry-revision` hariç tüm dalların (Raporlama V2 kokpit, Matris içi X sekmesi, `DutyColorPalette`, Matris denetimi, l10n tam temizliği ve TEMGÜNDRAP matbu açıklama şablonları) `main` dalında birleştirilmesi, GitHub'a gönderilmesi ve `1.0.33+10357` APK üretimi | Çoklu konuşma ve dal konsolidasyonu talebi |
| ACT-005 | 2026-12-17 | P1 | DONE | Tüm `lib/` kod tabanının 6 paralel araştırma ajanıyla denetlenmesi, 65 bulgunun (4 paket, 66 dosya) düzeltilmesi, 9 regresyon testi (`audit_hardening_regression_test.dart`) ve `main` (`6bbbedc`) birleştirmesi | Kapsamlı kod tabanı denetimi ve sertleştirme talebi |
| ACT-006 | 2026-12-17 | P2 | OPEN | `6ea7633` kaynaklı `test/features/activity/activity_card_selection_test.dart` içindeki 6 mevcut test kırığının giderilmesi (`IconData(U+0E157)` eksikliği ve kart yüksekliği `83.0 > 80`) | Tam `flutter test` doğrulaması |
| ACT-007 | 2026-12-17 | P3 | OPEN | `dart run tool/check_file_lengths.dart --update-baseline` çalıştırılarak audit sırasında küçülen 9 baseline dosyasının yeni alt sınırının kilitlenmesi | `check_file_lengths.dart` çıktısı |
