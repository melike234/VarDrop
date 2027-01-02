# Modül 2 — Ekranlar ve Tasarım Düzeni (`02-wardrobe-management/screens.md`)

Tüm ekranlar `docs/01-core/05-ui-ux-design-system.md` (Minimalist Editoryal tasarım dili) ve %100 Türkçe arayüz kurallarına uyar.

---

## 1. Ekran 4 — Dijital Gardırop (`/wardrobe`)

- **Minimalist Tek Satır Üst Bar:** Sol üstte `VARDROP` marka başlığı ve hemen yanında canlı hava durumu hapı (`3°` — dokunulduğunda şehir, anlık sıcaklık, hava durumu ve **Günün Giyim Notu** alt penceresini açar); sağ üstte **yalnızca 3 ikon butonu**: **İstatistiklerim** (`/analytics`), **Stil** (`/assistant`), **Takvim** (`/calendar`). (Ayrı profil bandı veya alt sekme şeridi bulunmaz; profil bilgileri `/profile` sekmesindedir.)
- **Arama ve Filtre Satırı:** Yuvarlatılmış `#F4F4F4` `Ara` alanı + 3/2 sütun geçiş butonu + Favori / Çoklu Filtre çekmecesi (Kategori, Mevsim, Gidilecek Yer çoklu seçimi).
- **Arşivlenenler Satırı:** Arşivli parça varsa katlanabilir **`Arşivlenenler (N)`** satırı; açıldığında arşivli parçalar görüntülenip tek dokunuşla arşivden çıkarılabilir.
- **3/2 Sütunlu Ferah Kıyafet Izgarası:** Çerçevesiz `#F4F4F4` kartlar (varsayılan 3 sütun, tek dokunuşla 2 sütun), sağ üstte favori kalbi, altta sade marka/parça adı.
- **FAB:** Sağ altta belirgin keskin siyah `+` kıyafet ekleme butonu (`/wardrobe/new`).

---

## 2. Ekran 5 — Kıyafet Ekle / Düzenle (`/wardrobe/new`, `/wardrobe/:id/edit`)

- `SafeArea` + `SingleChildScrollView` içinde taşmasız form.
- Üstte büyük `#F4F4F4` kare fotoğraf alanı (**Galeriden Seç**, **Kamera** veya **Görsel Linki**).
- Ad, Marka (opsiyonel), **Fiyat ₺ (opsiyonel — Cost-Per-Wear)**, Kategori hap seçicisi, Renk dairesi seçicisi, Mevsim çoklu seçicisi, Gidilecek Yer çoklu seçicisi ve Not alanı.
- Altta tam genişlik `#111111` **`Kaydet`** hap butonu.

---

## 3. Ekran 6 — Kıyafet Detay (`/wardrobe/:id`)

- Büyük `#F4F4F4` ürün görseli + sağ üstte Favori kalbi ve Düzenle/Sil aksiyonları.
- `Space Mono` 3 sütunlu sade özet şeridi (**`Xx Giyildi`** · **`₺Y Giyim başı`** · **`₺Z Fiyat`**).
- Açılır-kapanır **`Parça Detayları`** (`ExpansionTile`): kategori, renk noktası, mevsimler, gidilecek yerler, son giyilme tarihi ve notlar.
- Alt aksiyonlar: Tam genişlik `#111111` **`Bugün Giydim`** butonu + ikincil **`Arşivle / Arşivden Çıkar`** ve **`Sil`** (onay diyaloğu ile).
