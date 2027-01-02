# Modül 2 — İş Mantığı, Filtreleme ve Validasyon (`02-wardrobe-management/logic.md`)

## 1. `WardrobeProvider` Durum Yönetimi

- **Veri & Durumlar:** `isLoading`, `isSubmitting`, `errorMessage`, `List<WardrobeItemModel> allItems`.
- **Aktif vs. Arşiv Ayrımı:**
  - `activeItems`: `isArchived == false` olan parçalar (ana 2 sütunlu ızgarada filtrelenir).
  - `archivedItems`: `isArchived == true` olan parçalar (katlanabilir `Arşivlenenler (N)` bölümünde görünür).
- **Anlık Filtreler (Çoklu Seçim Destekli):**
  - Arama metni (`title` veya `brand` içinde büyük/küçük harf duyarsız arama)
  - Çoklu kategori filtresi (`Set<String> selectedCategoryIds` — boş ise `Tümü`)
  - Yalnızca favoriler (`favoritesOnly`)
  - Çoklu mevsim (`Set<String> selectedSeasons`) ve çoklu gidilecek yer (`Set<String> selectedOccasionIds`) filtre çekmecesi
- **Atomik "Bugün Giydim" Akışı:**
  - Tek `WriteBatch` içinde hem `wardrobe_items/{id}` üzerinde `wearCount: FieldValue.increment(1)` ve `lastWornAt: serverTimestamp()` güncellenir, hem de `wear_logs` koleksiyonuna `YYYY-MM-DD` tarihli yeni kayıt eklenir.

## 2. Form Validasyonları

- **Kıyafet Adı:** Zorunlu, boş olamaz.
- **Kategori ve Renk:** Zorunlu (katalogdan 1'er seçim).
- **Mevsim ve Gidilecek Yer:** En az 1 mevsim ve en az 1 gidilecek yer seçilmelidir.
- **Fotoğraf:** Cloudinary üzerinden galeriden/kameradan yüklenir veya geçerli bir görsel URL'si girilebilir.
- **Fiyat (`₺`):** Opsiyonel; girilirse negatif olamaz (`Validators.optionalPrice`).

## 3. Hata ve Boş Durum Yönetimi

- Tüm Firestore ve Cloudinary hataları `ErrorMapper.toTurkishMessage` üzerinden Türkçe gösterilir.
- Kullanıcı çıkış yaptığında `WardrobeProvider.clear()` ile bellek temizlenir.
