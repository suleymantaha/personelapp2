# Takip Aksiyonları ve İyileştirme Kuyruğu

> Konuşmalardan çıkan ancak o an kapsam dışı kalan somut iyileştirme, kural güncellemesi veya teknik borç aksiyonları.
> Durumlar: `OPEN` · `IN_PROGRESS` · `DONE` · `DROPPED`
> `SessionStart` kancası `OPEN` ve `IN_PROGRESS` satırlarını oturum başında ajana hatırlatır.

| ID | Tarih | Öncelik | Durum | Aksiyon | Kaynak / Tetikleyici |
|---|---|---|---|---|---|
| ACT-001 | 2026-12-14 | P2 | DONE | Proje içi sürekli öğrenme ve aksiyon hafızası (`.agents/memory/`, kural, skill, `hooks.json`) kurulumu | Kullanıcı talebi |
| ACT-002 | 2026-12-15 | P1 | DONE | Aylık Matris denetim bulgularının (atomik transfer, 20-X kapsamı, `Tim dışı` + `RaporKayitTable` entegrasyonu, DST, UI/dark-mode kontrastı ve `roster_export_*` temizliği) TDD ile kapatılması | Matris kod tabanı analizi ve düzeltme talebi |
| ACT-003 | 2026-12-15 | P1 | DONE | Kod tabanındaki tüm elle girilmiş UI/export/hata metinlerinin `app_tr.arb` (`flutter gen-l10n`) yapısına taşınması, örnek telefon/plaka/kişi ve eski marka literallerinin temizlenmesi, `tool/find_hardcoded.dart` denetiminin 0 UI ihlaline indirilmesi | Hardcoded metin ve veri temizliği talebi |
