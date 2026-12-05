# Heybet akşam kartı

Tier 2. Metin ayrıştırıcı, önizleme ve yeniden aktarım aynı kart adını kullanır. Görev değeri HEYBET olarak saklanır. Önceki görsel aktarım değişiklikleri korundu. Koordinatör ve uygulayıcı Codex. Şema değişikliği yok.

- Dal ve çalışma dizini: main, F:/personelapp2
- Taban: 39a97d9a9a66d3e91ff332b92d2af83e2caf08fc
- Değişen kaynak ve testlerin SHA-256 manifest özeti (tasks hariç): 6854bb5337b7b0ca72530c690e5dfa567e8628737dc4973db2d2e2d6f6c64b78
- Doğrulama zamanı (UTC): 2026-12-05T18:01:35.4334940Z
- İlk regresyon testi FAIL (exit 1). Kaçışlı numaralar atlandı ve VII.KAD.ÇVŞ. isimde kaldı.
- flutter test --no-pub test/features/activity/heybet_evening_import_test.dart: PASS (exit 0). Sentetik SQLite üzerinde iki aktarım, 3 kart, 14 kayıt.
- flutter test --no-pub --reporter expanded --timeout 2m: PASS (1131 geçti, 1 atlandı, exit 0).
- flutter analyze --no-pub, git diff --check, python scripts/check_source_lines.py: PASS (exit 0).
- Cihaz testi NOT_RUN. Yayın NOT_REQUESTED. Yerel görev DONE.
