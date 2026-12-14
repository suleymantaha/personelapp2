---
description: Her konuşmadan öğrenen, proje içi hafızayı referans alan ve somut aksiyon üreten sürekli öğrenme kuralı.
---

# Sürekli Öğrenme ve Aksiyon Kuralı

Bu projede `.agents/memory/` dizini konuşmalar arası ortak proje hafızasıdır.

## 1. Konuşma Başında Referans Al
- `SessionStart` kancasının enjekte ettiği `.agents/memory/INDEX.md` özetini ve açık `actions.md` kayıtlarını başlangıç bağlamı olarak kullan.
- Görev mimari karar, geçmiş hata, kullanıcı tercihi veya açık aksiyonla ilgiliyse ilgili detay dosyasını (`decisions.md`, `lessons.md`, `preferences.md`, `actions.md`) doğrudan oku.
- Hafızada zaten kayıtlı bir kullanıcı tercihini tekrar sorma; kayıtlı bir hatayı tekrarlama.

## 2. Konuşma Sırasında Yakala
Aşağıdaki sinyallerden biri ortaya çıktığında bunu kalıcı öğrenme adayı olarak işaretle:
- Kullanıcının verdiği açık düzeltme veya yeni çalışma/UI/teslim tercihi → `preferences.md`
- Kalıcı teknik, veri modeli, mimari veya ürün kararı → `decisions.md`
- Çözülen gerçek bir hata, kök neden, ortam/araç tuzağı → `lessons.md`
- Kapsam dışı kaldığı için hemen yapılmayan ama takip edilmesi gereken somut iş/iyileştirme → `actions.md`

## 3. Konuşma Sonunda Aksiyon Al
Görev veya anlamlı bir çalışma tamamlanmadan önce kısa öğrenme kapanışını yap (detay prosedür için `project-learning-loop` skill'ini kullan):
1. Yeni bir kalıcı öğrenme varsa ilgili `.agents/memory/*.md` dosyasını güncelle ve `sessions.jsonl` sonuna tek satır özet ekle.
2. Çekirdek özet değiştiyse `.agents/memory/INDEX.md` dosyasını taze tut.
3. Aynı ders veya sürtünme 2+ kez tekrarlandıysa yalnızca not alma: kalıcı aksiyon al (kural/skill/script güncelle veya `actions.md` içine öncelikli `OPEN` aksiyon aç).
4. Bu konuşmada yeni ve kalıcı bir öğrenme çıkmadıysa hafıza dosyalarını gereksiz yere değiştirme.

## 4. Hijyen ve Güvenlik Sınırları
- **Asla** secret, API anahtarı, token, parola, imza bilgisi veya kişisel personel verisi kaydetme.
- Geçici görev detaylarını değil, sonraki konuşmalarda gerçekten işe yarayacak kalıcı bilgiyi yaz.
- Her markdown hafıza dosyasını 200 satırın altında tut; şişen veya geçersizleşen kayıtları güncelle/birleştir.
