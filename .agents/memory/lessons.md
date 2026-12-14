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
