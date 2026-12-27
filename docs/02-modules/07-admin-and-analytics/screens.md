# Modül 7 — Ekranlar ve Tasarım Düzeni (`07-admin-and-analytics/screens.md`)

## 1. Ekran 16 — Gardırop İstatistikleri (`/analytics`)

Gardırop İstatistikleri görünümü:
- Sade beyaz üst özet başlığı (`Space Mono` ile `X / Y parça giyildi`).
- **Kart 1 — Gardırop Kullanımı:** Turuncu yatay ilerleme çubuğu (`%X`) + `#111111` rozet.
- **Kart 2 — Değer & Giyim Başına Maliyet:** Toplam gardırop değeri (`₺`), ortalama `₺ / giyim` ve toplam giyilme kaydı.
- **Kart 3 — `#111111` "Dolabımda Neler Var?":** Özel `CustomPainter` çok renkli halka grafik (`AppColors.chartPalette`) + kategori dağılım listesi.
- **Kart 4 — En Çok Giyilenler:** 3 sütunlu mini kartlar (`#111111` `X kez` rozeti + `₺/giyim`).
- **Kart 5 — Dolapta Unutulanlar (`Hiç Giyilmeyenler`):** Hızlı inceleme listesi.

---

## 2. Ekran 17 — Profil, Ayarlar ve Bildirim Merkezi (`/profile`)

2 çizgili editoryal sekme:
1. **`Bildirimler`:** Okunmamış nokta işaretli bildirim kartları, dokununca okundu işaretleme ve silme.
2. **`Profil & Ayarlar`:** Ad Soyad, Hava Durumu Şehri (`TurkeyCities`), 3 Stil Etiketi düzenleme + `#111111` **`Profili Güncelle`** ve **`Çıkış Yap`**.

---

## 3. Ekran 18 — Admin Paneli (`/admin`)

3 çizgili editoryal sekme:
1. **`Kullanıcılar & Roller`:** Tüm kullanıcılar, rol açılır seçicisi (`user / stylist / moderator / admin`) ve aktif/pasif anahtarı.
2. **`Kataloglar`:** Kategori, Renk ve Gidilecek Yer ekleme/silme + **"Varsayılan Katalogları & Örnek Keşfet Kombinlerini Yükle"** butonu.
3. **`Sistem Özeti`:** `Space Mono` sayaç kartları (Toplam Kullanıcı, Kıyafet, Kombin, Keşfet Gönderisi, Stil Talebi, Açık Şikayet).
