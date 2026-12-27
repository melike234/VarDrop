# 03 — Cloud Firestore Veritabanı Şeması (Database Schema)

Bu doküman, **VarDrop** uygulamasının **16 anlamlı Cloud Firestore koleksiyonunu**, alan tiplerini, ilişkilerini, doküman ID stratejilerini ve gerekli bileşik indeksleri tanımlar. Tüm Dart modelleri ve `firestore.rules` kuralları bu şemayı tek kaynak (*Single Source of Truth*) olarak kullanır.

---

## 1. Genel Şema Kuralları

- **Üst Düzey Koleksiyon Yaklaşımı:** Tüm 16 koleksiyon kök seviyede (*top-level*) tanımlanır. Böylece hem çapraz sorgular (Moderatör/Admin listeleri, Analitik) hem de `firestore.rules` sahiplik kontrolleri yalın ve güvenli kalır.
- **İsimlendirme:** Koleksiyon adları `snake_case`, alan adları `camelCase` kullanılır.
- **Zaman Damgaları:** Oluşturma ve güncelleme zamanları Firestore `Timestamp` (`FieldValue.serverTimestamp()`) olarak saklanır.
- **Görsel Referansları:** Cloudinary üzerinden yüklenen görsellerin `imageUrl` (`secure_url`) ve `imagePublicId` (`public_id`) alanları birlikte tutulur.

---

## 2. 16 Koleksiyonluk Genel Envanter

| # | Koleksiyon Adı | Amaç | İlgili Modül |
|---|---|---|---|
| 1 | `users` | Kullanıcı profilleri, rol bilgisi (`user/stylist/moderator/admin`), şehir/hava konumu | Modül 1, 7 |
| 2 | `categories` | Kıyafet kategori kataloğu ve kombin katmanı (`top/bottom/outerwear/shoes/...`) | Modül 2, 3, 7 |
| 3 | `colors` | Renk kataloğu, hex kodu ve uyumlu renk ID'leri (Renk Uyumu Motoru) | Modül 2, 5, 7 |
| 4 | `occasions` | Gidilecek yer/ortam kataloğu (Ofis, Okul, Davet, Spor, Günlük vb.) | Modül 2, 3, 7 |
| 5 | `wardrobe_items` | Kullanıcının dijital gardırobundaki kıyafetler | Modül 2, 3, 4, 5, 7 |
| 6 | `wear_logs` | Kıyafet/kombin giyilme kayıtları (istatistik ve son giyilme geçmişi) | Modül 2, 3, 7 |
| 7 | `outfits` | Kullanıcının oluşturduğu veya öneriden kaydettiği kombinler | Modül 3, 4, 7 |
| 8 | `outfit_schedules` | Kombin takvimi (hangi tarihe hangi kombin planlandı) | Modül 3 |
| 9 | `discover_posts` | Keşfet akışı kombin gönderileri (Stylist/Admin oluşturur, Moderator onaylar) | Modül 4, 6 |
| 10 | `discover_post_items` | Keşfet gönderilerinin **"Parçaları Gör"** alt parçaları ve opsiyonel ürün linkleri | Modül 4, 6 |
| 11 | `post_likes` | Keşfet gönderisi beğenileri (*Beğendiklerim* listesi) | Modül 4 |
| 12 | `saved_collections` | İsimlendirilebilir Kaydedilenler koleksiyonları (*"Ofis Kombinlerim"* vb.) | Modül 4 |
| 13 | `saved_collection_items` | Klasör içi öğeler (hem kendi dolap/kombinlerin hem Keşfet paylaşımları) | Modül 4 |
| 14 | `style_requests` | Stil Danışmanına Sor talepleri (**1 soru + 1 stylist yanıtı**) | Modül 5, 6 |
| 15 | `content_reports` | Keşfet gönderileri için kullanıcı şikayetleri ve moderasyon kararları | Modül 4, 6 |
| 16 | `notifications` | Uygulama içi kullanıcı bildirimleri | Modül 6, 7 |

---

## 3. Detaylı Koleksiyon Şemaları

### 3.1. `users` *(Doküman ID: `FirebaseAuth.uid`)*
| Alan | Tip | Zorunlu | Açıklama / Varsayılan |
|---|---|---|---|
| `uid` | `string` | Evet | Firebase Auth kullanıcı ID'si |
| `email` | `string` | Evet | E-posta adresi |
| `displayName` | `string` | Evet | Ad Soyad / Görünen ad |
| `photoUrl` | `string?` | Hayır | Profil fotoğrafı (Cloudinary URL) |
| `role` | `string` | Evet | `user` \| `stylist` \| `moderator` \| `admin` *(varsayılan: `user`)* |
| `cityName` | `string` | Evet | Hava durumu için şehir adı *(varsayılan: `İstanbul`)* |
| `cityLat` | `number` | Evet | Şehir enlemi *(Open-Meteo için)* |
| `cityLon` | `number` | Evet | Şehir boylamı *(Open-Meteo için)* |
| `favoriteStyleTags` | `string[]` | Hayır | Onboarding stil etiketleri (örn. `["minimalist", "casual"]`) |
| `onboardingCompleted` | `bool` | Evet | İlk kurulum tamamlandı mı *(varsayılan: `false`)* |
| `isActive` | `bool` | Evet | Hesap aktiflik durumu *(varsayılan: `true`)* |
| `createdAt` | `timestamp` | Evet | Kayıt zamanı |
| `updatedAt` | `timestamp` | Evet | Son güncelleme zamanı |

### 3.2. `categories` *(Katalog — Admin yönetir)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `name` | `string` | Evet | Kategori adı (örn. *Tişört*, *Jean*, *Ceket*, *Sneaker*, *Elbise*) |
| `slotType` | `string` | Evet | `top` \| `bottom` \| `outerwear` \| `shoes` \| `fullbody` \| `accessory` |
| `iconName` | `string` | Evet | UI ikon anahtarı |
| `sortOrder` | `int` | Evet | Listeleme sırası |
| `isActive` | `bool` | Evet | Aktif mi *(varsayılan: `true`)* |

### 3.3. `colors` *(Katalog — Admin yönetir)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `name` | `string` | Evet | Renk adı (örn. *Siyah*, *Beyaz*, *Lacivert*, *Bej*, *Bordo*) |
| `hexCode` | `string` | Evet | Hex renk kodu (örn. `#1E293B`) |
| `colorGroup` | `string` | Evet | `neutral` \| `warm` \| `cool` \| `earth` \| `pastel` |
| `compatibleColorIds` | `string[]` | Evet | Renk Uyumu Motoru için uyumlu renk doküman ID listesi |
| `isActive` | `bool` | Evet | Aktif mi *(varsayılan: `true`)* |

### 3.4. `occasions` *(Katalog — Admin yönetir)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `name` | `string` | Evet | Gidilecek yer/ortam adı (*Günlük*, *Okul*, *Ofis*, *Davet*, *Spor*, *Akşam Yemeği*) |
| `iconName` | `string` | Evet | UI ikon anahtarı |
| `sortOrder` | `int` | Evet | Listeleme sırası |
| `isActive` | `bool` | Evet | Aktif mi *(varsayılan: `true`)* |

### 3.5. `wardrobe_items` *(Kullanıcı Gardırobu)*
| Alan | Tip | Zorunlu | Açıklama / Varsayılan |
|---|---|---|---|
| `userId` | `string` | Evet | Sahip kullanıcı UID |
| `title` | `string` | Evet | Kıyafet adı (örn. *Bej Trençkot*) |
| `categoryId` | `string` | Evet | `categories` doküman ID |
| `slotType` | `string` | Evet | `top` \| `bottom` \| `outerwear` \| `shoes` \| `fullbody` \| `accessory` |
| `colorId` | `string` | Evet | `colors` doküman ID |
| `seasons` | `string[]` | Evet | `["spring", "summer", "autumn", "winter"]` alt kümesi |
| `occasionIds` | `string[]` | Evet | Uygun gidilecek yer ID listesi |
| `brand` | `string?` | Hayır | Marka (opsiyonel) |
| `price` | `number?` | Hayır | Satın alma fiyatı `₺` *(opsiyonel — Giyim Başına Maliyet / CPW hesabı için)* |
| `notes` | `string?` | Hayır | Kişisel not |
| `imageUrl` | `string` | Evet | Cloudinary görsel URL |
| `imagePublicId` | `string?` | Hayır | Cloudinary public_id |
| `isFavorite` | `bool` | Evet | Favori işareti *(varsayılan: `false`)* |
| `isArchived` | `bool` | Evet | Arşivlendi mi *(varsayılan: `false` — `Arşivlenenler` satırında gizlenir)* |
| `wearCount` | `int` | Evet | Toplam giyilme sayısı *(varsayılan: `0`)* |
| `lastWornAt` | `timestamp?` | Hayır | En son giyilme tarihi |
| `createdAt` | `timestamp` | Evet | Eklenme zamanı |
| `updatedAt` | `timestamp` | Evet | Güncellenme zamanı |

### 3.6. `wear_logs` *(Giyilme Geçmişi & İstatistikler)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `userId` | `string` | Evet | Kullanıcı UID |
| `wardrobeItemIds` | `string[]` | Evet | O gün giyilen parça ID'leri |
| `outfitId` | `string?` | Hayır | Kombin üzerinden giyildiyse `outfits` ID |
| `wornDate` | `string` | Evet | `YYYY-MM-DD` formatında tarih |
| `occasionId` | `string?` | Hayır | Gidilen ortam ID |
| `createdAt` | `timestamp` | Evet | Kayıt zamanı |

### 3.7. `outfits` *(Kayıtlı Kombinler)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `userId` | `string` | Evet | Kullanıcı UID |
| `name` | `string` | Evet | Kombin adı (örn. *Serin Ofis Günü*) |
| `itemIds` | `string[]` | Evet | Kombini oluşturan `wardrobe_items` ID listesi (min 2 parça) |
| `occasionId` | `string?` | Hayır | Gidilecek yer ID |
| `season` | `string` | Evet | `spring` \| `summer` \| `autumn` \| `winter` \| `all` |
| `source` | `string` | Evet | `swipe` \| `suggestion` \| `manual` |
| `coverImageUrl` | `string?` | Hayır | Önizleme görseli (ilk parçanın görseli) |
| `isFavorite` | `bool` | Evet | Favori kombin mi *(varsayılan: `false`)* |
| `wearCount` | `int` | Evet | Kaç kez giyildi *(varsayılan: `0`)* |
| `createdAt` | `timestamp` | Evet | Oluşturulma zamanı |
| `updatedAt` | `timestamp` | Evet | Güncellenme zamanı |

### 3.8. `outfit_schedules` *(Kombin Takvimi)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `userId` | `string` | Evet | Kullanıcı UID |
| `dateKey` | `string` | Evet | Planlanan gün (`YYYY-MM-DD`) |
| `outfitId` | `string` | Evet | Planlanan `outfits` doküman ID |
| `outfitName` | `string` | Evet | Hızlı gösterim için kombin adı |
| `coverImageUrl` | `string?` | Hayır | Takvim kartı önizleme görseli |
| `note` | `string?` | Hayır | Günlük not (örn. *Sunum günü*) |
| `isWorn` | `bool` | Evet | Giyildi olarak işaretlendi mi *(varsayılan: `false`)* |
| `createdAt` | `timestamp` | Evet | Planlama zamanı |

### 3.9. `discover_posts` *(Keşfet Akışı Gönderileri)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `authorId` | `string` | Evet | Paylaşan `stylist` veya `admin` UID |
| `authorName` | `string` | Evet | Yazar görünen adı |
| `authorRole` | `string` | Evet | `stylist` \| `admin` |
| `title` | `string` | Evet | Kombin başlığı |
| `description` | `string` | Evet | Kısa stil açıklaması |
| `imageUrl` | `string` | Evet | Kombin görseli (Cloudinary URL) |
| `imagePublicId` | `string?` | Hayır | Cloudinary public_id |
| `occasionId` | `string` | Evet | Gidilecek yer ID |
| `season` | `string` | Evet | `spring` \| `summer` \| `autumn` \| `winter` \| `all` |
| `status` | `string` | Evet | `pending` \| `approved` \| `hidden` \| `rejected` |
| `moderationNote` | `string?` | Hayır | Moderatör inceleme notu |
| `likeCount` | `int` | Evet | Beğeni sayacı *(varsayılan: `0`)* |
| `saveCount` | `int` | Evet | Kaydetme sayacı *(varsayılan: `0`)* |
| `createdAt` | `timestamp` | Evet | Oluşturulma zamanı |
| `updatedAt` | `timestamp` | Evet | Güncellenme zamanı |

### 3.10. `discover_post_items` *("Parçaları Gör" Alt Parçaları)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `postId` | `string` | Evet | Bağlı olduğu `discover_posts` ID |
| `authorId` | `string` | Evet | Gönderi sahibi UID *(güvenlik kuralları için)* |
| `title` | `string` | Evet | Parça adı (örn. *Mango Örgü Kazak*) |
| `categoryId` | `string` | Evet | `categories` ID *("Dolabımda Benzeri Var mı?" eşleştirme anahtarı)* |
| `slotType` | `string` | Evet | `top` \| `bottom` \| `outerwear` \| `shoes` \| `fullbody` \| `accessory` |
| `colorId` | `string` | Evet | `colors` ID *("Dolabımda Benzeri Var mı?" eşleştirme anahtarı)* |
| `brand` | `string?` | Hayır | Marka / model kodu (örn. *Mango 8035*) |
| `productUrl` | `string?` | Hayır | **Opsiyonel** harici ürün linki (`https://...` — varsa "Ürüne Git" çıkar) |
| `sortOrder` | `int` | Evet | Bottom sheet listeleme sırası |

### 3.11. `post_likes` *(Beğeniler — Doküman ID: `{userId}_{postId}`)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `userId` | `string` | Evet | Beğenen kullanıcı UID |
| `postId` | `string` | Evet | Beğenilen `discover_posts` ID |
| `postTitle` | `string` | Evet | *Beğendiklerim* listesi için başlık |
| `postImageUrl` | `string` | Evet | *Beğendiklerim* listesi için önizleme görseli |
| `createdAt` | `timestamp` | Evet | Beğeni zamanı |

### 3.12. `saved_collections` *(İsimlendirilebilir Kaydedilenler Klasörleri)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `userId` | `string` | Evet | Klasör sahibi UID |
| `name` | `string` | Evet | Klasör veya valiz adı (örn. *Ofis Kombinlerim*, *Antalya Valizi*) |
| `collectionType` | `string` | Evet | `lookbook` \| `packing_list` *(varsayılan: `lookbook` — Valiz/Seyahat modu için)* |
| `coverImageUrl` | `string?` | Hayır | Son eklenen öğenin kapak görseli |
| `itemCount` | `int` | Evet | Klasördeki öğe sayısı *(varsayılan: `0`)* |
| `createdAt` | `timestamp` | Evet | Oluşturulma zamanı |
| `updatedAt` | `timestamp` | Evet | Güncellenme zamanı |

### 3.13. `saved_collection_items` *(Klasör İçi Öğeler — Kendi Parçan + Keşfet)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `collectionId` | `string` | Evet | Bağlı `saved_collections` ID |
| `userId` | `string` | Evet | Klasör sahibi UID |
| `targetType` | `string` | Evet | `wardrobe_item` \| `outfit` \| `discover_post` |
| `targetId` | `string` | Evet | İlgili koleksiyondaki hedef doküman ID |
| `previewTitle` | `string` | Evet | Kartta gösterilecek başlık |
| `previewImageUrl` | `string?` | Hayır | Kartta gösterilecek önizleme görseli |
| `createdAt` | `timestamp` | Evet | Klasöre eklenme zamanı |

### 3.14. `style_requests` *(Stil Danışmanına Sor — 1 Soru + 1 Yanıt)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `userId` | `string` | Evet | Soruyu soran kullanıcı UID |
| `userName` | `string` | Evet | Kullanıcı görünen adı |
| `wardrobeItemId` | `string?` | Hayır | Sorunun bağlandığı dolap parçası (opsiyonel) |
| `itemImageUrl` | `string?` | Hayır | Seçilen parçanın fotoğrafı |
| `occasionId` | `string` | Evet | Gidilecek yer ID |
| `question` | `string` | Evet | Kullanıcının kısa stil sorusu |
| `status` | `string` | Evet | `open` \| `answered` *(varsayılan: `open`)* |
| `stylistId` | `string?` | Hayır | Yanıtlayan `stylist` / `admin` UID |
| `stylistName` | `string?` | Hayır | Yanıtlayan danışman adı |
| `answer` | `string?` | Hayır | Danışmanın tek yanıt metni |
| `attachedItems` | `map[]` | Hayır | Kullanıcının soruya eklediği 1–5 kıyafet özeti (`{id, title, imageUrl, categoryName}`) |
| `recommendedItems` | `map[]` | Hayır | Stil danışmanının seçerek önerdiği görsel parçalar (`{id, title, imageUrl, categoryName}`) |
| `recommendedColorIds` | `string[]` | Hayır | Önerilen uyumlu renk ID'leri |
| `createdAt` | `timestamp` | Evet | Soru oluşturma zamanı |
| `answeredAt` | `timestamp?` | Hayır | Yanıtlanma zamanı |

### 3.15. `content_reports` *(Moderasyon Şikayetleri)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `postId` | `string` | Evet | Şikayet edilen `discover_posts` ID |
| `postTitle` | `string` | Evet | Şikayet edilen gönderi başlığı |
| `reporterId` | `string` | Evet | Şikayet eden kullanıcı UID |
| `reason` | `string` | Evet | `inappropriate` \| `spam` \| `broken_link` \| `low_quality` *(👎 olumsuz geri bildirim)* \| `other` |
| `details` | `string?` | Hayır | Ek açıklama |
| `status` | `string` | Evet | `open` \| `resolved` \| `dismissed` *(varsayılan: `open`)* |
| `reviewedBy` | `string?` | Hayır | İnceleyen `moderator` / `admin` UID |
| `actionTaken` | `string?` | Hayır | `post_hidden` \| `no_action` |
| `createdAt` | `timestamp` | Evet | Şikayet zamanı |
| `reviewedAt` | `timestamp?` | Hayır | İnceleme zamanı |

### 3.16. `notifications` *(Bildirim Merkezi)*
| Alan | Tip | Zorunlu | Açıklama |
|---|---|---|---|
| `userId` | `string` | Evet | Bildirimin alıcısı UID |
| `type` | `string` | Evet | `style_answered` \| `post_approved` \| `post_hidden` \| `role_changed` \| `system` |
| `title` | `string` | Evet | Kısa bildirim başlığı |
| `body` | `string` | Evet | Bildirim açıklaması |
| `relatedId` | `string?` | Hayır | Tıklanınca gidilecek ilgili kayıt ID'si |
| `isRead` | `bool` | Evet | Okundu mu *(varsayılan: `false`)* |
| `createdAt` | `timestamp` | Evet | Bildirim zamanı |

---

## 4. Koleksiyonlar Arası İlişki Özeti

```mermaid
erDiagram
    users ||--o{ wardrobe_items : owns
    users ||--o{ outfits : creates
    users ||--o{ outfit_schedules : plans
    users ||--o{ wear_logs : logs
    users ||--o{ saved_collections : owns
    users ||--o{ post_likes : likes
    users ||--o{ style_requests : asks
    users ||--o{ notifications : receives

    categories ||--o{ wardrobe_items : classifies
    colors ||--o{ wardrobe_items : colors
    occasions ||--o{ outfits : targets

    outfits ||--o{ outfit_schedules : scheduled_on
    saved_collections ||--o{ saved_collection_items : contains

    discover_posts ||--o{ discover_post_items : breaks_down
    discover_posts ||--o{ post_likes : liked_by
    discover_posts ||--o{ content_reports : reported_in
```

---

## 5. Temel Sorgular ve Bileşik İndeksler (`firestore.indexes.json`)

| Koleksiyon | Bileşik İndeks Alanları | Kullanım Yeri |
|---|---|---|
| `wardrobe_items` | `userId ASC`, `createdAt DESC` | Gardırop ana listesi |
| `wardrobe_items` | `userId ASC`, `slotType ASC`, `createdAt DESC` | "Bugün Ne Giysem?" & Swipe Stüdyo |
| `outfits` | `userId ASC`, `createdAt DESC` | Kayıtlı kombinlerim |
| `outfit_schedules` | `userId ASC`, `dateKey ASC` | Kombin takvimi (aylık/haftalık görünüm) |
| `wear_logs` | `userId ASC`, `wornDate DESC` | Gardırop istatistikleri & son giyilenler |
| `discover_posts` | `status ASC`, `createdAt DESC` | Keşfet ana akışı (`approved`) & Moderatör onay kuyruğu (`pending`) |
| `discover_posts` | `authorId ASC`, `createdAt DESC` | Stylist kendi Lookbook listesi |
| `discover_post_items` | `postId ASC`, `sortOrder ASC` | "Parçaları Gör" Bottom Sheet |
| `post_likes` | `userId ASC`, `createdAt DESC` | *Beğendiklerim* listesi |
| `saved_collections` | `userId ASC`, `updatedAt DESC` | Kaydedilenler klasör listesi |
| `saved_collection_items` | `collectionId ASC`, `createdAt DESC` | Klasör içi öğeler |
| `style_requests` | `userId ASC`, `createdAt DESC` | Kullanıcının kendi stil talepleri |
| `style_requests` | `status ASC`, `createdAt DESC` | Stylist açık talep kuyruğu |
| `content_reports` | `status ASC`, `createdAt DESC` | Moderatör açık şikayet kuyruğu |
| `notifications` | `userId ASC`, `createdAt DESC` | Bildirim merkezi |

---

## 6. Önemli Veri Tasarımı Kararları

1. **"Dolabımda Benzeri Var mı?" Eşleştirmesi:** `discover_post_items` içindeki her parça, kullanıcının `wardrobe_items` listesiyle istemci tarafında eşleştirilir:
   - Aynı `categoryId` + aynı `colorId` → **Tam Benzer (%95+)**
   - Aynı `categoryId` + aynı `colorGroup` (veya uyumlu renk) → **Yakın Alternatif**
   - Eşleşme yoksa → *"Dolabında benzeri yok"* (ve varsa `productUrl` üzerinden **"Ürüne Git"** gösterilir).
2. **Tekil Beğeni Kuralı:** `post_likes` doküman ID'si `{userId}_{postId}` olarak üretilir; aynı kullanıcı aynı gönderiyi iki kez beğenemez.
3. **Karma Klasörleme:** `saved_collection_items` koleksiyonundaki `targetType` (`wardrobe_item`, `outfit`, `discover_post`) alanı sayesinde kullanıcı aynı klasörün içine hem kendi dolap parçalarını/kombinlerini hem de Keşfet paylaşımlarını koyabilir.
