# Proje Hafızası — Özet İndeks

> Bu dosya her konuşma başında `SessionStart` kancasıyla otomatik referans alınır.
> Kısa ve taranabilir tutulur (en fazla ~100 satır). Detaylar ilgili dosyalardadır.

## Dosya Haritası
- [preferences.md](preferences.md) — Kullanıcı iletişim, çalışma ve teslim tercihleri
- [decisions.md](decisions.md) — Mimari, teknoloji ve ürün kararları
- [lessons.md](lessons.md) — Kök nedenler, tekrarlanmaması gereken hatalar ve tuzaklar
- [actions.md](actions.md) — Açık takip aksiyonları (`OPEN` / `IN_PROGRESS` / `DONE`)
- [sessions.jsonl](sessions.jsonl) — Konuşma bazlı kısa öğrenme ve aksiyon günlüğü

## Çekirdek Tercihler (Özet)
- İletişim dili Türkçe; teknik terimler ve API adları özgün biçiminde kalır.
- Gereksiz soru sormadan, minimal diff ve kök neden odaklı ilerle; çalışan kodu ve mevcut operasyonel ekran düzenini koru (`feat/ui-shell-and-entry-revision` 4 sekmeli kabuk reddedildi).
- İş bitiminde yeni branch aç, commit at, push et ve PR hatırlat (`.agents/AGENTS.md`).

## Çekirdek Kararlar (Özet)
- Nizam / PersonelApp2 yerel-öncelikli (`offline-first`) Flutter 3.50+ (`package:material_ui/material_ui.dart`) uygulamasıdır (Drift, Riverpod, GoRouter).
- Bulut backend kapsam dışıdır; veriler yerel SQLite ve Excel/PDF ihracı ile yönetilir.
- Tüm kullanıcı arayüzü, dışa aktarım ve kullanıcı hata metinleri `lib/l10n/app_tr.arb` + `flutter gen-l10n` üzerinden yönetilir (`dart run tool/find_hardcoded.dart` UI hedefi: `0` ihlal).
- Ana ekran (`DashboardScreen`) sekmesiz doğrudan erişimi koruyan Bento Komuta Kokpiti + akıllı `Bugün / Yarın (T+1)` kart hatırlatıcısı (`DEC-007`) yapısında çalışır; Çarpı (X) takibi tim odaklı kartlarla `MonthlyMatrixScreen` sekmesinde (`Matris` / `Çarpı (X) Takibi`), birleşik görev renkleri `DutyColorPalette` üzerinde, Tim Görev Analizi ise tek kanonik `PeriodDutyLedger` + **Komuta Karar Kokpiti (UI 1)** (`Sıradaki Tim Önerisi`, çift segmentli `Tim Seferi vs Ferdi Nöbet` barı, `Tim Dışı` özeti, `20-X Yakın` filtresi, 2 sütunlu eşit görev kutulu ve rütbe sıralı `TeamDetailSheet`, `PersonnelCalendarSheet`, 16:9 PDF/Excel) yapısında çalışır; TEMGÜNDRAP aktarımında matbu açıklama şablonları desteklenir.
- Her konuşmadan öğrenen ve aksiyon alan proje içi hafıza sistemi `.agents/memory/` + `hooks.json` ile yürütülür.

## Kritik Dersler & Kırmızı Çizgiler (Özet)
- APK tesliminde gerçek `versionCode`, imza SHA-256 eşleşmesi ve ayrı test AVD (`nizam-nobet-test`) üzerinde `adb install -r` yükseltme + veri koruma doğrulaması zorunludur.
- Eski dal entegrasyonunda `package:material_ui/material_ui.dart`, `app_tr.arb` yerelleştirmesi ve güncel A4 sayfalama (`924a924`) uyumu birlikte doğrulanır.
- Çalıştırılmayan test/komut için "geçti" denmez; gerçek çıktı raporlanır.
- Secret, parola, token veya kişisel personel verisi hafıza dosyalarına ve loglara asla yazılmaz.
