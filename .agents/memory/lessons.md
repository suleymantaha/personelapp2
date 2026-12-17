# Öğrenilen Dersler ve Kök Nedenler

> Hata, beklenmedik davranış, ortam tuzağı veya kullanıcı düzeltmesi yaşandığında kök neden + önleyici kuralı buraya ekle.
> Aynı desen 2+ kez tekrarlanırsa `.agents/rules/` altına kural olarak yükselt veya `actions.md` içine kalıcı düzeltme aksiyonu aç.

## LES-001 — Windows PowerShell 5.1 ve Git `safe.directory`
- **Tarih:** 2026-12-14
- **Belirti:** Bu çalışma dizininde (`F:/personelapp2`) `git` komutları `detected dubious ownership` hatası verebilir.
- **Kök Neden:** Dizin sahibi SID ile aktif Windows kullanıcı SID'si farklı görünüyor.
- **Önleyici Aksiyon:** Global git ayarını zorlamadan önce `git -c safe.directory=F:/personelapp2 <komut>` kullan.

## LES-002 — APK Yükseltme Doğrulaması
- **Tarih:** 2026-12-14
- **Belirti:** Yalnızca `pubspec.yaml` veya temiz kurulum başarısına güvenmek gerçek cihazda yükseltme/veri kaybı riski yaratır.
- **Kök Neden:** Önceki dağıtılmış `versionCode`, imza SHA-256 ve yerinde güncelleme (`adb install -r`) farkları.
- **Önleyici Aksiyon:** `AGENTS.md` APK kontrol listesini eksiksiz uygula; ayrı test emülatörü (`nizam-nobet-test`) kullan.

## LES-003 — Matris Transfer Atomikliği, DST Takvim Aritmetiği ve Sanal `timId` Mutasyonu
- **Tarih:** 2026-12-15
- **Belirti:** Matristen görev taşırken çakışmada kaynak kaydın silinmesi + boş hayalet kart kalması; ay değişiminde 30/31 günlerinin sonraki aya taşması; `timId IS NULL` komutanlarda 20-X kuralının atlanması; `Tim dışı` nöbetlerin ve `RaporKayitTable` raporlarının çapraz-modülde kaybolması.
- **Kök Neden:** `createActivityWithAssignments` çakışmada exception atmak yerine boş kart açıp atamayı sessizce atlıyordu; UI katmanı `person.copyWith(timId: ...)` ile bellek içi modeli değiştiriyordu; tarih hesaplarında `Duration(days: 1)` ve eksik `didUpdateWidget` kullanılmıştı.
- **Önleyici Aksiyon:** Tekil matris ekleme/taşıma işlemlerinde `assignOrMoveOnMatrixDate` (tek `db.transaction` + `excludeAssignmentId`) kullan; `PersonelTableData.timId` modelini görünüm gruplaması için asla mutasyona uğratma; takvim günü ilerletmelerinde `Duration(days: 1)` yerine `DateTime(y, m, d + 1)` ve gün farklarında `DateTime.utc(y, m, d)` kullan.

## LES-004 — Eski Dal Entegrasyonunda Flutter 3.50+ `material_ui`, L10n ve A4 Sayfalama Korunumu
- **Tarih:** 2026-12-15
- **Belirti:** Eski dallardan (`feat/temgundrap-templates-and-roster-pagination` vb.) doğrudan merge/cherry-pick yapıldığında `package:flutter/material.dart` importları `deprecated_member_use` üretir, sabit Türkçe UI metinleri `find_hardcoded.dart` kapısını bozar ve eski sayfalama commit'leri (`9fec30b`) güncel A4 düzeltmeleriyle (`924a924`) çakışır.
- **Kök Neden:** Flutter 3.50+ `package:material_ui/material_ui.dart` geçişi ve `DEC-003` tam `app_tr.arb` yerelleştirmesi eski dallardan sonra devreye alındı.
- **Önleyici Aksiyon:** Eski dal entegrasyonunda yalnızca güncel mimariyle uyumlu özellik commit'lerini seçerek al; yeni/taşınan dosyaları `package:material_ui/material_ui.dart` ve `app_tr.arb` (`flutter gen-l10n`) yapısına uyarla; `SharedPreferences` kullanan akışların widget testlerinde Windows `FakeAsync` takılmasını önlemek için `SharedPreferences.setMockInitialValues({})` kur ve tam `flutter test` ile doğrula.

## LES-005 — Paralel Konuşma Takibinde `RUN_STATE_IDLE` Arka Plan Görev Tuzağı
- **Tarih:** 2026-12-15
- **Belirti:** `ConversationService/GetConversation` çıktısı `RUN_STATE_IDLE` görünürken ilgili konuşmanın arka plan `flutter test` veya `flutter build` komutu hala çalışıyor olabilir ve görev bittiğinde konuşma yeniden uyanıp commit atar.
- **Kök Neden:** Asenkron arka plan komutu bekleyen konuşmalar bildirim gelene kadar sunucu tarafında `IDLE` durumunda bekler.
- **Önleyici Aksiyon:** Paralel konuşmaları beklerken `runState == RUN_STATE_IDLE` kontrolüne ek olarak `.system_generated/tasks/` loglarını, son transcript adımını ve `git status` temizliğini doğrulamadan dal birleştirmeye başlama.

## LES-006 — `WidgetRef` Gölgeleme, Re-entrant `_serialized` Deadlock ve Sınır Eksikliği Tuzakları
- **Tarih:** 2026-12-17
- **Belirti:** BottomSheet `Consumer` içinde dış `ref` değişkenini gölgelemek `Navigator.pop` sonrası disposed `WidgetRef` çökmesine yol açar; `TemgundrapRepository._serialized` içinden yine `_serialized` kullanan public metod çağırmak deadlock üretir; `_rankPattern` token sınırı olmadan `Erdem`/`Erkan`/`Albayrak` adlarını keser; Android 10+ Scoped Storage'da `Downloads` yazımı fallback olmadan patlar.
- **Kök Neden:** Lifecycle/kilit re-entrancy varsayımları ve regex/platform sınır eksikliği.
- **Önleyici Aksiyon:** Sheet/dialog `Consumer` builder'ında `sheetRef` kullan; `_serialized` kullanan repository'lerde iç çağrıları private `_write*` metoduna ayır; rütbe regex'inde zorunlu sınır `(?:\s*\.\s*|\s+|$)` kullan; dosya yazımında `getApplicationDocumentsDirectory()` fallback'i uygula.

## LES-007 — Dosya Uzunluğu Mandalı (`check_file_lengths.dart`) ve Korunan Test Sözleşmeleri
- **Tarih:** 2026-12-17
- **Belirti:** `tool/file_length_baseline.json` içindeki mevcut dosyalar 1 satır bile büyürse `dart run tool/check_file_lengths.dart` başarısız olur; `analyticsDutyLabel`, `addAssignmentsToActivity` (`alreadyAssigned`), `MonthlyAnalyticsDay.unknownTeamAssignments` (nullable) ve `task-team-choice-*` key sözleşmelerinin değişmesi mevcut testleri kırar.
- **Kök Neden:** Mandallı satır denetimi ve doğrudan modele/key'e bağlı regresyon testleri.
- **Önleyici Aksiyon:** Her düzenleme sonrası `dart run tool/check_file_lengths.dart` çalıştır; sözleşmeli alan/key/status davranışlarını değiştirmeden önce ilgili testleri kontrol et.
