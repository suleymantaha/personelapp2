# Kullanıcı Tercihleri

> Kullanıcı yeni bir çalışma, iletişim, UI/UX veya teslim tercihi belirttiğinde buraya ekle.
> Çelişen eski kayıt varsa sil veya güncelle; dosyayı 200 satırın altında tut.

| ID | Tarih | Alan | Tercih | Kaynak |
|---|---|---|---|---|
| PREF-001 | 2026-12-14 | İletişim | Her zaman Türkçe, teknik olarak doğrudan ve öz konuş; temel anlatım ve gereksiz giriş yapma. | `.agents/rules/code-base.md` |
| PREF-002 | 2026-12-14 | Uygulama | Açık ve güvenli işlerde gereksiz onay sorusu sormadan doğrudan uygula; minimal diff tercih et. | `.agents/rules/code-base.md` |
| PREF-003 | 2026-12-14 | Git Akışı | İş bitince otomatik yeni branch oluştur, commit at, remote'a push et ve `main` için PR hatırlat. | `.agents/AGENTS.md` |
| PREF-004 | 2026-12-14 | Sürekli Öğrenme | Her konuşmadan öğrenen, tekrar eden dersleri ve kararları proje içinde referans alan ve aksiyona dönüştüren canlı yapı kullanılsın. | Kullanıcı talebi |
| PREF-005 | 2026-12-15 | UI / Navigasyon | Mevcut operasyonel ekran ve çıktı düzeni korunmalı; 4 sekmeli kabuk revizyonu (`feat/ui-shell-and-entry-revision`) reddedildi ve `main` dışında tutulmalıdır. | Kullanıcı geri bildirimi |
| PREF-006 | 2026-12-17 | Hafıza Senkronu | `main` dalına alınan veya teslim edilen her değişiklik, ayrı hatırlatma beklemeden aynı teslimin sonunda özet olarak `.agents/memory/` altına otomatik işlenir (kalıcı karar/ders ilgili `.md` dosyasına, tüm teslimler tek satır olarak `sessions.jsonl` içine). | Kullanıcı talebi |
