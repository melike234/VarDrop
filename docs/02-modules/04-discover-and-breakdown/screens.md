# Modül 4 — Ekranlar ve Tasarım Düzeni (`04-discover-and-breakdown/screens.md`)

Tüm ekranlar `docs/01-core/05-ui-ux-design-system.md` (Minimalist Editoryal tasarım dili) kurallarına uyar.

---

## 1. Ekran 10 — Keşfet Akışı ve "Parçaları Gör" (`/discover`)

- **Üst Bar:** `Keşfet` başlığı ve sağda **`Beğendiklerim (N)`** (`/collections`) geçiş butonu; altında yatay **Gidilecek Yer** filtre çipleri (`Tümü`, `Günlük`, `Ofis`, `Okul`, `Davet`, `Spor`).
- **Editoryal Sosyal Kombin Kartı:**
  - Üstte stil danışmanı avatarı, `@stylist` adı ve ortam etiketi + sağda **`Şikayet Et` (`⚠️`)** aksiyonu.
  - Ortada tam genişlik kombin görseli ve sağ alt köşesinde **`#111111` "Parçaları Gör"** butonu.
  - Altta aksiyon çubuğu: **Beğen (Kalp + `Space Mono` sayaç)** ve **Beğenmedim (`👎` → `low_quality` moderasyon bildirimi)**.
- **"Parçaları Gör" Bottom Sheet:**
  - Kombini oluşturan her alt parça `#F4F4F4` kart içinde listelenir.
  - Yanında otomatik dolap eşleştirme rozeti (**"Dolabında benzeri var ✓"** / **"Yakın alternatifin var"** / **"Dolabında benzeri yok"**).
  - `productUrl` alanı doluysa harici tarayıcıda (`url_launcher`) açan **"Ürüne Git ↗"** veya **"Parçayı Ara"** aksiyonu.

---

## 2. Ekran 11 — Beğendiklerim Galerisi (`/collections`)

- Kullanıcının Keşfet akışında beğendiği gönderiler doğrudan 2 sütunlu `#F4F4F4` galeri ızgarasında listelenir (ayrı Klasör/Valiz sekmesi yerine sade `Beğendiklerim` galerisi).
- Karta dokunulduğunda kombin önizlemesi, **"Parçaları Gör"** / **"Parçayı Ara"** ve beğeniyi kaldırma aksiyonu sunulur.
