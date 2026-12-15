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
