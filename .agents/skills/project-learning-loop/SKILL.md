---
name: project-learning-loop
description: Her konuşma sonunda çıkarılan dersleri, tercihleri ve kararları .agents/memory/ altına kaydeder, INDEX.md özetini günceller ve tekrarlayan sorunları somut aksiyona dönüştürür.
---

# Project Learning Loop

Bu skill, konuşmalardan çıkan kalıcı bilgileri `.agents/memory/` deposuna düzenli biçimde işlemek ve pasif not almak yerine somut aksiyon üretmek için kullanılır.

## Ne Zaman Kullanılır?
- Bir özellik, hata düzeltmesi, analiz veya kullanıcı düzeltmesi içeren oturumun kapanışında.
- `Stop` kancası öğrenme kontrolü hatırlattığında.
- Kullanıcı "bunu öğren", "hafızaya kaydet", "aksiyonları gözden geçir" veya "hafızayı temizle" dediğinde.

## Adım 1 — Öğrenme Sinyallerini Sınıflandır

Oturumda gerçekten kalıcı değeri olan sinyalleri ayır (sıradan, tek seferlik sohbetleri kaydetme):

| Sinyal | Hedef Dosya | ID Biçimi |
|---|---|---|
| Kullanıcı tercihi, stil, onay/teslim beklentisi | `.agents/memory/preferences.md` | `PREF-NNN` |
| Mimari, paket, veri modeli, ürün kararı | `.agents/memory/decisions.md` | `DEC-NNN` |
| Hata kök nedeni, ortam/CI/emülatör tuzağı, kullanıcı düzeltmesi | `.agents/memory/lessons.md` | `LES-NNN` |
| Sonraki oturumda yapılacak iyileştirme, borç, otomasyon | `.agents/memory/actions.md` | `ACT-NNN` |

## Adım 2 — Pasif Not Yerine Aksiyon Kararı Ver

Her yeni bulgu için şu eşiği uygula:
1. **Tekil bilgi / karar / tercih:** İlgili `.agents/memory/*.md` dosyasına kısa ve net yaz.
2. **Mevcut görev kapsamında çözülebilen küçük sürtünme:** Doğrudan düzelt ve `actions.md` içinde `DONE` olarak kaydet.
3. **Kapsam dışı ama tekrarlanma riski yüksek sorun:** `actions.md` içine `OPEN` ve öncelik (`P1`/`P2`/`P3`) ile ekle.
4. **2+ kez tekrarlanan hata veya düzeltme:** Yalnızca `lessons.md` ile yetinme — `.agents/rules/` altında kalıcı kurala veya doğrulama script'ine yükselt (veya bunun için `P1` aksiyon aç).

## Adım 3 — Dosyaları Güncelle ve Sıkıştır
1. İlgili dosyaya yeni kaydı ekle (çelişen eski kayıt varsa güncelle veya `SUPERSEDED`/`DONE` yap).
2. `INDEX.md` içindeki çekirdek özetlerin güncel kaldığını kontrol et (`INDEX.md` ~100 satırı, diğer `.md` dosyaları 200 satırı aşmamalı).
3. `.agents/memory/sessions.jsonl` sonuna tek satır JSON ekle:
   ```json
   {"date":"YYYY-MM-DD","topic":"kisa-konu","learned":["..."],"actions":["..."]}
   ```
4. **Güvenlik kontrolü:** Yazılan satırlarda token, parola, kimlik/telefon/personel verisi veya mutlak sır bulunmadığını doğrula.

## Adım 4 — Kullanıcıya Kısa Bildir
Oturum sonu özetinde tek satırla hafızaya eklenen ders/karar veya açılan aksiyon ID'sini belirt (ör. `Hafıza güncellendi: LES-003 eklendi, ACT-004 açıldı`). Yeni öğrenme yoksa sessizce geç.
