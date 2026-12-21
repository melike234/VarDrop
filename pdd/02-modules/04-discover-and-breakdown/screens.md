# Modül 4 — Ekranlar ve Whering Tasarım Düzeni (`04-discover-and-breakdown/screens.md`)

Tüm ekranlar `pdd/01-core/05-ui-ux-design-system.md` (Whering Play Store Screen 5 ve Web Mallorca Koleksiyon ekranı) kurallarına uyar.

---

## 1. Ekran 10 — Keşfet Akışı ve "Parçaları Gör" (`/discover`)

- **Üst Bar:** `Keşfet` başlığı ve sağda **`Klasörlerim & Valizler`** (`/collections`) geçiş butonu; altında yatay **Gidilecek Yer** filtre çipleri.
- **Whering Sosyal Kombin Kartı:**
  - Üstte stil danışmanı avatarı, `@stylist` adı ve ortam etiketi + sağda `⋮` (**Şikayet Et**).
  - Ortada tam genişlik yuvarlatılmış kombin görseli ve sağ alt köşesinde **`#C8FF00` "Parçaları Gör"** hap butonu.
  - Altta aksiyon çubuğu: **Beğen (Kalp + `Space Mono` sayaç)** ve **Klasöre Kaydet (Yer İmi)**.
- **"Parçaları Gör" Bottom Sheet:**
  - Kombini oluşturan her alt parça `#F5F5F5` kart içinde listelenir.
  - Yanında otomatik dolap eşleştirme rozeti (**"Dolabında benzeri var ✓"** / **"Yakın alternatifin var"** / **"Dolabında benzeri yok"**).
  - `productUrl` alanı doluysa harici tarayıcıda (`url_launcher`) açan **"Ürüne Git ↗"** butonu.

---

## 2. Ekran 11 — Klasörlerim, Valiz Listeleri ve Beğendiklerim (`/collections`)

- **2 Çizgili Sekme:** **`Klasörler & Valizler`** | **`Beğendiklerim`**.
- **Klasör / Valiz Izgarası & Detay (Mallorca Düzeni):**
  - 2 sütunlu klasör kartları (üzerinde *Valiz* veya *Klasör* rozeti ve öğe sayısı), sağ altta siyah `#242424` `+ Yeni Klasör / Valiz` FAB'ı.
  - Bir klasöre girildiğinde içinde hem kullanıcının kendi dolap parçaları/kombinleri hem de Keşfet paylaşımları 2 sütunlu `#F5F5F5` ızgarada listelenir ve tek dokunuşla çıkarılabilir.
