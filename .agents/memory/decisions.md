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
