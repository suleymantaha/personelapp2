# Görsel aktarımda yalnızca nöbet görevlerini Nöbet kartında toplama ve Nizam 1.0.26+10350 APK

Tier 3 (yerel imzalı APK ve özel Google Drive teslimi). Görselden toplu aktarımda (`isImageImport: true`) yalnızca gerçek nöbet görevleri (`GARAJ NÖB.`, `TTZA NÖB.`, `MEBS NÖB.`, `KULE NÖB.`, `KAZANCI`, `NÖBETÇİ`, `NÖB. SB.`, `HEYBET KOMUTANI`) `Nöbet` kartında birleştirilir; akşam Heybet `Heybet Akşam` kartına, `HEYBET`, `HAZIR KITA`, `GÜLÜŞKÜR`, `METİ` ve diğer görevler metin aktarımındaki gibi kendi faaliyet kartlarına ayrılır.

- Çalışma alanı: `F:/personelapp2`, dal `main`, taban `c8c686b7cacba8bcf3cb0b9432306017588072c4`. Önceden mevcut `android/build/reports/problems/problems-report.html` ve `tasks/active/2026-12-05-watch-export.md` değişiklikleri korundu.
- Şema ve yetki sözleşmesi değişmedi.
- Doğrulama kontrolleri (`F:/personelapp2`):
  - `flutter analyze --no-pub`: PASS (exit 0, No issues found).
  - `git diff --check`: PASS (exit 0).
  - `flutter test --no-pub --timeout 2m`: PASS (1158 geçti, 1 atlandı, exit 0).

## 1.0.26+10350 APK, güncelleme ve Google Drive teslimi

- Derleme komutu: `flutter build apk --release --build-name=1.0.26 --build-number=10350` → PASS (exit 0).
- Teslim dosyası: `build/release-10350/Nizam-1.0.26+10350.apk` (ve eşleşen `C:/Users/baba/Downloads/Nizam-1.0.26+10350.apk` kopyası).
  - Paket kimliği (`aapt2`): `com.example.personelapp2`, `versionCode=10350`, `versionName=1.0.26` (önceki en yüksek sürüm `10349`).
  - Boyut: `118960773` bayt.
  - Dosya SHA-256: `99ED9455B8A72822D2F388241023AD9DDF44BB13769C3B045BFC5F3ED13EABBD`.
  - İmza sertifikası SHA-256 (`apksigner`): `afa692e51779950a263e6320220a7738d5c3fe5549c8c4b3eeda062a85ede63c` (`10349` ile birebir eşleşti).
  - `zipalign -c -P 16 4`: PASS.
- İzole AVD güncelleme testi (`build/release-10350/upgrade.json`, UTC `2026-12-06T09:31:11.7853087Z`):
  - Hedef AVD: `nizam-nobet-test` (`emulator-5556`, her adımda AVD kimliği doğrulandı; bağlı `127.0.0.1:5555` cihazına dokunulmadı).
  - Mevcut `1.0.25+10349` üzerine kaldırma/silme yapılmadan `adb install -r` ile yükseltildi; `firstInstallTime=2026-12-05 21:12:26` korundu.
  - Uygulama açılışı ve ön plan kontrolü (`com.example.personelapp2/.MainActivity`): PASS.
  - Kurulu `base.apk` SHA-256 eşleşmesi: PASS.
  - `jandarma_app.sqlite` ve `FlutterSharedPreferences.xml` güncelleme öncesi/sonrası bayt düzeyinde özdeş: PASS.
- Bağımsız sürüm denetimi (`Independent Release Auditor`): PASS (kod, yetki/veri bütünlüğü ve `AGENTS.md` APK güncelleme uyumu doğrulandı).
- Google Drive özel yükleme ve metadata geri okuma (`2026-12-06T09:32:10.315Z`):
  - Dosya ID: `1W4WO-54bwbgt1zcuIRIZdYAmEVfKPnbh`, ad `Nizam-1.0.26+10350.apk`, MIME `application/vnd.android.package-archive`, boyut `118960773` bayt, izin yalnızca hesap sahibi (`owner`).
- Fiziksel telefonda doğrudan kurulum: NOT_RUN. GitHub `main` dalına commit ve push teslim kapsamındadır.
