# Aylık NÖBET çizelgesi çıktıları

Tier 2. Aylık takvim ve onaylı gün detayları Excel, PDF ve PNG dosyalarında seçili aya uymalıdır. Kaynak mevcut WatchRoster, paylaşım mevcut dosya yardımcısı ve platform paylaşım menüsüdür.

- Çalışma alanı F:/personelapp2, main, temel dfbdb5b. Mevcut Gradle raporu kullanıcı değişikliğidir.
- Koordinatör Codex. Üç dosya biçiminin uygulama ve testleri ayrı sahiplerde, ekran, ortak veri, yerelleştirme ve entegrasyon koordinatördedir.
- Şema ve yetki sözleşmeleri değişmez. Yayın NOT_REQUESTED.
- 2026-12-05 20:48 UTC, yukarıdaki cwd. `flutter analyze --no-pub` PASS. `flutter test --no-pub test build/watch-roster-samples/sample_test.dart` PASS (örnek üretimi dahil 1155 geçti, 1 atlandı). Son ekran düzeniyle `flutter test --no-pub test/features/watch_roster` PASS (21). Tümü exit 0.
- Modül ve test dosyalarının tam yol sırasıyla SHA-256 değerleri '/' ile birleştirilip UTF-8 SHA-256 alındı: 620A7E1C8BBA5DD227383E553728C017EABB3A3BC6A3DDC1973CF06BA1187529.
- Sentetik örnekler build/watch-roster-samples altında. Paylaşım kanalı testte taklit edildi, ek dosyaları gerçek üreticiler oluşturdu. Fiziksel cihaz ve APK NOT_RUN.

## 1.0.23+10347 sürüm teslimi

- 20:52 UTC. Önceki dağıtılmış APK, test AVD’si ve ELI-NX9 üzerindeki eski APK aynı 10346 paketiydi. Yeni APK aynı applicationId ve imzayla oluşturuldu. SHA-256: DC97A727F8EC5C882655356AE8E7EDCF5F384BE97AE55500C2DB13C297AD26AE.
- nizam-nobet-test üzerinde mevcut 10346 üzerine 10347 kurulumu ve açılış PASS. İki sentetik personel kaydı içeren veritabanı ve koyu tema ayar dosyası bayt düzeyinde korundu.
- Wi-Fi telefonunda üzerine kurulum ve açılış PASS. İlk kurulum tarihi korundu. Kurulu base.apk hash değeri teslim edilen dosyayla eşleşti. Kişisel kayıtlar incelenmedi. Yerel kanıtlar build/release-10347 altında.
- Bağımsız kod incelemesinde yayın engeli bulunmadı. Fiziksel telefonda çıktı paylaşım menüsü denenmedi.

## 1.0.25+10349 takvim hücreleri ve telefon güncellemesi

- Takvim gün kutularına nöbet türü ve personel isimleri eklendi. PNG artık aylık isimli takvimi verir. PDF yatay A4'te isimleri takvim hücrelerine koyar; 31 günlük sentetik örnek tek sayfaya sığdı. XLSX takviminde uzun haftalar devam satırlarına bölünür, ayrıntı sayfası filtresi korunur. KAZANCI kapsam dışıdır.
- 2026-12-05 21:16 UTC. flutter test --no-pub test/features/watch_roster PASS (24); isimli 31 günlük örnek dosya üretimi PASS; flutter analyze --no-pub temiz. APK build PASS.
- İmzalı APK SHA-256 E308DFF2295B9190A5671D3EA69602FD89168E79C08CC0348B07F7124EF28A7B. nizam-nobet-test üzerinde 10348 → 10349 kurulum/açılış PASS; DB ve tercihler 10348 kanıtındaki sentetik durumla bayt düzeyinde eşleşti. ELI-NX9 üzerinde 10348 → 10349 kurulum/açılış PASS, ilk kurulum zamanı ve kurulu APK hash'i korundu.
- Commit c8c686b ve GitHub main push PASS; remote başı c8c686b7cacba8bcf3cb0b9432306017588072c4 ile eşleşiyor. Working tree'de yalnız önceden var olan android/build/reports/problems/problems-report.html değişikliği kaldı.
- GitHub Actions 47570280775 FAILED; iş hesabın faturalandırma kilidi nedeniyle başlatılmadı. Yerel test, analiz, imzalı APK ve cihaz/AVD güncelleme kanıtları mevcut.
