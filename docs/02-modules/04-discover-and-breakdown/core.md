# Modül 4 — Çekirdek Tanım ve Veri Modelleri (`04-discover-and-breakdown/core.md`)

## 1. Modül Amacı

Bu modül, kullanıcının editoryal sosyal akış düzeninde onaylı kombinleri keşfetmesini, **"Parçaları Gör" (Outfit Breakdown)** çekmecesinde her parçanın kendi dolabında benzeri olup olmadığını (**"Dolabında benzeri var ✓"**) otomatik görmesini, varsa opsiyonel harici ürün linkine (**"Ürüne Git ↗"**) tıklamasını, gönderileri beğenmesini (*Beğendiklerim*), uygunsuz içerikleri şikayet etmesini ve hem kendi gardırop parçalarını/kombinlerini hem de Keşfet paylaşımlarını **isimlendirilebilir Klasörler veya Valiz / Seyahat listelerinde** toplamasını sağlar.

---

## 2. Kullanılan Cloud Firestore Koleksiyonları (6 Koleksiyon)

1. **`discover_posts`:** Onaylı (`status == 'approved'`) Keşfet kombin gönderileri.
2. **`discover_post_items`:** Gönderiyi oluşturan alt parçalar (`postId`, `title`, `categoryId`, `slotType`, `colorId`, `brand`, opsiyonel `productUrl`, `sortOrder`).
3. **`post_likes`:** Tekil beğeni kayıtları (Doküman ID: `{userId}_{postId}`).
4. **`saved_collections`:** İsimlendirilebilir klasörler ve valiz listeleri (`collectionType`: `'lookbook'` | `'packing_list'`).
5. **`saved_collection_items`:** Klasör içi karma öğeler (`targetType`: `'wardrobe_item'` | `'outfit'` | `'discover_post'`).
6. **`content_reports`:** Kullanıcı şikayet oluşturma (`status: 'open'`).

---

## 3. Dart Veri Modelleri (`lib/models/discover_models.dart`)

- `DiscoverPostModel` & `DiscoverPostItemModel`
- `PostLikeModel`
- `SavedCollectionModel` & `SavedCollectionItemModel`
- `WardrobeMatchResult` (*Tam Benzer*, *Yakın Alternatif*, *Eşleşme Yok*)
