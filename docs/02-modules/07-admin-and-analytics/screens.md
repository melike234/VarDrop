# Modül 7 — Ekranlar ve Tasarım Düzeni (`07-admin-and-analytics/screens.md`)

## 1. Ekran 16 — Gardırop İstatistikleri (`/analytics`)

Gardırop İstatistikleri görünümü:
- Sade beyaz üst özet başlığı (`Space Mono` ile `X / Y parça giyildi`).
- **Kart 1 — Gardırop Kullanımı:** Turuncu yatay ilerleme çubuğu (`%X`) + `#111111` rozet.
- **Kart 2 — Değer & Giyim Başına Maliyet:** Toplam gardırop değeri (`₺`), ortalama `₺ / giyim` ve toplam giyilme kaydı.
- **Kart 3 — `#111111` "Dolabımda Neler Var?":** `fl_chart` çok renkli halka grafik (`AppColors.chartPalette`) + kategori dağılım listesi.
- **Kart 4 — En Çok Giyilenler:** 3 sütunlu mini kartlar (`#111111` `X kez` rozeti + `₺/giyim`).
- **Kart 5 — Dolapta Unutulanlar (`Hiç Giyilmeyenler`):** Hızlı inceleme listesi.

---

## 2. Ekran 17 — Profil ve Bildirim Merkezi (`/profile`)

2 çizgili editoryal sekme:
1. **`Hesabım`:** Monogram avatar, ad/e-posta/rol, `#stil` etiketleri, 3'lü özet şeridi (`Parça · Kombin · Beğeni`), `Profili Düzenle` alt çekmecesi (81 il aramalı `TurkeyCityPickerSheet` + stil etiketleri) ve güvenli **`Çıkış Yap`**.
2. **`Bildirimler`:** Okunmamış nokta işaretli bildirim kartları, dokununca okundu işaretleme ve silme.

---

## 3. Ekran 18 — Yönetici Paneli (`/admin`)

Sağ üstte diğer panellere geçiş menüsü (**`⊞`**) ve **`Çıkış Yap`** aksiyonu ile 3 çizgili editoryal sekme:
1. **`Sistem Özeti`:** Hesap & Rol Dağılımı + ikonlu 6 `Space Mono` sayaç kartı (Toplam Kullanıcı, Kıyafet, Kombin, Keşfet Gönderisi, Stil Talebi, Açık Şikayet).
2. **`Kullanıcılar`:** Aramalı kullanıcı listesi, `Aktif` / `Askıda` / `Sen` rozetleri, rol açılır seçicisi (`user / stylist / moderator / admin`) ve aktif/pasif anahtarı.
3. **`Kataloglar`:** Kategori, Renk ve Gidilecek Yer ekleme/silme + varsayılan katalog yükleme aksiyonu.
