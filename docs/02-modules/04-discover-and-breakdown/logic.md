# Modül 4 — İş Mantığı ve Dolap Eşleştirme Kuralları (`04-discover-and-breakdown/logic.md`)

## 1. "Dolabımda Benzeri Var mı?" Eşleştirme Motoru

`DiscoverProvider.matchWithWardrobe(DiscoverPostItemModel piece, List<WardrobeItemModel> wardrobe, List<ColorModel> colors)` her alt parça için kullanıcının aktif dolabını tarar:

1. **Tam Benzer (`exact`):** Aynı `categoryId` **ve** aynı `colorId` -> Yeşil rozet: **"Dolabında benzeri var ✓ (<Parça Adı>)"**.
2. **Yakın Alternatif (`similar`):** Aynı `categoryId` (veya aynı `slotType`) **ve** aynı `colorGroup` -> Yumuşak sade gri rozet: **"Yakın alternatifin var (<Parça Adı>)"**.
3. **Eşleşme Yok (`none`):** Nötr gri rozet: **"Dolabında benzeri yok"** (ve `productUrl` doluysa **"Ürüne Git ↗"** vurgulanır).

---

## 2. Beğeni ve Sayaç Tutarlılığı

- Beğenildiğinde `WriteBatch` ile `post_likes/{uid}_{postId}` oluşturulur ve `discover_posts/{postId}.likeCount` `+1` artırılır.
- Beğeni geri alındığında doküman silinir ve `likeCount` `-1` azaltılır.

---

## 3. Karma Klasörler ve Valiz / Seyahat Modu

- Ortak `SaveToCollectionSheet` bileşeni hem **Keşfet gönderilerinden**, hem **Kıyafet Detay ekranından (`wardrobe_item`)**, hem de **Kombinlerim kartlarından (`outfit`)** çağrılabilir.
- Klasör oluşturulurken tür seçilir:
  - `lookbook` -> **Kombin Klasörü** (örn. *Ofis Kombinlerim*)
  - `packing_list` -> **Valiz / Seyahat Listesi** (örn. *Antalya Valizi*)
