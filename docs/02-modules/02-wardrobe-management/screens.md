# Modül 2 — Ekranlar ve Tasarım Düzeni (`02-wardrobe-management/screens.md`)

Tüm ekranlar `docs/01-core/05-ui-ux-design-system.md` (Minimalist Editoryal tasarım dili) ve %100 Türkçe arayüz kurallarına uyar.

---

## 1. Ekran 4 — Dijital Gardırop & Profil (`/wardrobe`)

- **Sade beyaz Üst Profil Bandı (`#F4F4F4`):** Yuvarlak kullanıcı avatarı (baş harfler veya fotoğraf), sağ üstte 3 yuvarlak kısayol butonu (**Klasörlerim**, **İstatistiklerim**, **Bildirimler**) + `⋮` menü *(Rol panelleri + Çıkış Yap)*.
- **Kimlik & Etiketler:** Ortalanmış Ad Soyad, `@kullaniciadi`, rol rozeti + şehir (`İstanbul`) ve kullanıcının 3 stil etiketi hapları.
- **4'lü Metrik Sekme Çubuğu:** `Parçalar (N) | Kombinler (N) | Klasörler (N) | Beğeniler (N)` (seçili sekmede ince `#111111` alt çizgi).
- **Kategori Çemberleri:** Yatay kayan yuvarlak kategori çemberleri (`Tümü` `#111111` lime halkalı aktif, `Üst`, `Alt`, `Dış Giyim`, `Ayakkabı`, `Elbise`, `Aksesuar`).
- **Arşivlenenler Satırı:** Arşivli parça varsa katlanabilir **`Arşivlenenler (N)`** satırı; açıldığında arşivli parçalar görüntülenip tek dokunuşla arşivden çıkarılabilir.
- **Arama ve Filtre Satırı:** Yuvarlatılmış `#F4F4F4` `Ara` alanı + Favori (Kalp) ve Filtre (Mevsim / Gidilecek Yer) ikon butonları.
- **2 Sütunlu Ferah Kıyafet Izgarası:** Çerçevesiz `#F4F4F4` kare kartlar, sağ üstte favori kalbi, altta sade parça adı ve `Space Mono` giyilme rozeti.
- **FAB:** Sağ altta belirgin yuvarlak `+` kıyafet ekleme butonu (`/wardrobe/new`).

---

## 2. Ekran 5 — Kıyafet Ekle / Düzenle (`/wardrobe/new`, `/wardrobe/:id/edit`)

- `SafeArea` + `SingleChildScrollView` içinde taşmasız form.
- Üstte büyük `#F4F4F4` kare fotoğraf alanı (**Galeriden Seç**, **Kamera** veya **Görsel Linki**).
- Ad, Marka (opsiyonel), **Fiyat ₺ (opsiyonel — Cost-Per-Wear)**, Kategori hap seçicisi, Renk dairesi seçicisi, Mevsim çoklu seçicisi, Gidilecek Yer çoklu seçicisi ve Not alanı.
- Altta tam genişlik `#111111` **`Kaydet`** hap butonu.

---

## 3. Ekran 6 — Kıyafet Detay (`/wardrobe/:id`)

- Büyük `#F4F4F4` ürün görseli + sağ üstte Favori kalbi ve Düzenle/Sil aksiyonları.
- `Space Mono` bilgi rozetleri: **`X kez giyildi`**, **`₺Y / giyim`** *(fiyat ve giyilme varsa)* ve son giyilme tarihi.
- Kategori, renk noktası, mevsimler ve gidilecek yer etiketleri.
- Alt aksiyonlar: Tam genişlik `#111111` **`Bugün Giydim`** butonu + ikincil **`Arşivle / Arşivden Çıkar`** ve **`Sil`** (onay diyaloğu ile).
