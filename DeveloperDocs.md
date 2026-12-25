# VarDrop — Geliştirici Dokümantasyonu (DeveloperDocs)

**VarDrop**, kullanıcıların kendi gardıroplarını dijital olarak yönetebildiği, anlık hava durumu ve gidilecek yere göre kombin önerileri alabildiği, *Dress Me* katmanlı kaydırma stüdyosuyla kombin oluşturup haftalık/aylık takvime planlayabildiği, Keşfet akışındaki kombinleri parçalarına ayırıp (*"Parçaları Gör"*) kendi dolabındaki benzer parçalarla eşleştirebildiği **Flutter & Firebase** tabanlı mobil uygulamadır.

Proje **Prompt Driven Development (PDD)** metodolojisiyle geliştirilmiştir: özel bir backend sunucusu yazılmaz; kimlik doğrulama **Firebase Auth**, veritabanı **Cloud Firestore (16 koleksiyon)**, sunucu tarafı yetkilendirme **Firestore Security Rules**, fotoğraf depolama **Cloudinary (veya yerel sıkıştırılmış data URI fallback)**, otomatik konum **GeoJS** ve canlı hava durumu **Open-Meteo** üzerinden yürütülür. Tüm 7 modül (18 ekran), 16 koleksiyonluk `firestore.rules`, **H&M Editoryal** tasarım sistemi, 62 yerel gardırop + 34 Keşfet stüdyo görseli (`assets/wardrobe/`, `assets/discover/`), 81 il aramalı seçici, özel rol çalışma alanları (`stylist`/`moderator`/`admin`), Türkçe yerelleştirme (`Locale('tr', 'TR')`), `P-x.y`/`AC-x.y` izlenebilirlik etiketleri ve 31 otomatik test tamamlanmıştır.

---

## 1. Mimari

### Proje Klasör Yapısı ve Organizasyon

```text
vardrop/
├── DeveloperDocs.md                      # Kök geliştirici dokümantasyonu (bu dosya)
├── DevDocs_Media/                        # Arşivlenmiş görsel referanslar (.jpg, q=90)
│   ├── ref_play_01_intro.jpg             # Whering Play Store: Açılış ve marka kimliği
│   ├── ref_play_02_wardrobe.jpg          # Whering Play Store: Dolabım, profil, arşiv, 2 sütunlu ızgara
│   ├── ref_play_03_stats.jpg             # Whering Play Store: İstatistiklerim ve Cost-Per-Wear
│   ├── ref_play_04_dress_me.jpg          # Whering Play Store: Dress Me 3 katmanlı kaydırma & Pin
│   ├── ref_play_05_discover.jpg          # Whering Play Store: Sosyal Keşfet akışı & parça önizleme
│   ├── ref_play_07_weather_suggest.jpg   # Whering Play Store: Hava durumlu günlük kombin önerisi
│   ├── ref_play_08_week_planner.jpg      # Whering Play Store: Haftalık takvim & valiz kısayolu
│   ├── ref_web_calendar_modal.jpg        # Whering Web: Aylık takvim & planlama çekmecesi
│   └── ref_web_collection_packing.jpg    # Whering Web: Klasör / Valiz 2 sütunlu koleksiyon görünümü
├── assets/wardrobe/                      # 62 yerel H&M stüdyo görseli (women/ 39 + men/ 23, 0ms yükleme)
├── assets/discover/                      # 34 yerel Keşfet stüdyo görseli (look_01..34.jpg, 0ms yükleme)
├── README.md                             # Proje genel tanıtımı ve yol haritası
└── pdd/                                  # Hiyerarşik Prompt Driven Development (PDD) merkezi
    ├── README.md                         # PDD metodolojisi ve ilerleme tablosu
    ├── 00-master-prompt.md               # Tüm projeyi yöneten ana orkestrasyon promptu
    ├── 01-core/                          # Değişmez proje anayasası (5 çekirdek doküman)
    │   ├── 01-project-overview.md        # Vizyon, kapsam, 18 ekran envanteri, başarı kriterleri
    │   ├── 02-architecture-rules.md      # Sade Feature-First mimari, Provider, GoRouter, servisler
    │   ├── 03-database-schema.md         # 16 Cloud Firestore koleksiyonu, ER ilişkileri, indeksler
    │   ├── 04-auth-and-roles.md          # 4 rol (user/stylist/moderator/admin) ve firestore.rules
    │   └── 05-ui-ux-design-system.md     # H&M Editoryal tasarım dili, renk/tipografi, 4 durum kuralları
    ├── 02-modules/                       # 7 modülün PDD dosyaları (core/roles/logic/screens/prompt + P-x.y/AC-x.y)
    └── 03-changelog-prompts/             # Revizyon prompt kayıtları
        ├── 001-whering-design-system.md  # İlk Whering tasarım referansı ve 4 ek özellik revizyonu
        ├── 002-pastel-rose-creme-design.md # Pastel Rose & Creme tasarım ve P-x.y/AC-x.y izlenebilirlik revizyonu
        ├── 003-hm-editorial-and-studio-assets.md # H&M Editoryal tema, 62 stüdyo görseli, TR locale & UX düzeltmeleri
        └── 004-ux-simplification-and-dedicated-role-workspaces.md # Flat-lay kolajlar, 81 il, oto hava & özel rol panelleri
```

### Kaynak Sorumluluk Eşlemesi

| Yol | Sorumluluk | Temel Giriş Noktaları |
|---|---|---|
| **[`README.md`](README.md)** | Ürün özeti, teknoloji yığını, roller ve faz yol haritası | **[`Temel Özellikler`](README.md#L9)** |
| **[`pdd/00-master-prompt.md`](pdd/00-master-prompt.md)** | Tüm modüller için zorunlu okuma sırası ve kalite kuralları | **[`Zorunlu Referans Sırası`](pdd/00-master-prompt.md#L11)** |
| **[`pdd/01-core/01-project-overview.md`](pdd/01-core/01-project-overview.md)** | 7 modül kapsamı, 18 ekran envanteri ve uçtan uca senaryolar | **[`Planlanan Ekran Envanteri`](pdd/01-core/01-project-overview.md#L58)** |
| **[`pdd/01-core/02-architecture-rules.md`](pdd/01-core/02-architecture-rules.md)** | Feature-First klasörleme, Provider, GoRouter, Cloudinary ve Open-Meteo | **[`Proje Klasör Yapısı`](pdd/01-core/02-architecture-rules.md#L21)** |
| **[`pdd/01-core/03-database-schema.md`](pdd/01-core/03-database-schema.md)** | 16 Firestore koleksiyonu, alan tipleri ve bileşik indeksler | **[`16 Koleksiyonluk Genel Envanter`](pdd/01-core/03-database-schema.md#L17)** |
| **[`pdd/01-core/04-auth-and-roles.md`](pdd/01-core/04-auth-and-roles.md)** | 4 rol CRUD yetki matrisi, `firestore.rules` ve güvenlik testleri | **[`16 Koleksiyon CRUD Yetki Matrisi`](pdd/01-core/04-auth-and-roles.md#L33)** |
| **[`pdd/01-core/05-ui-ux-design-system.md`](pdd/01-core/05-ui-ux-design-system.md)** | Görsel tasarım dili, bileşenler, 4 durum ve responsive kuralları | **[`Renk Paleti`](pdd/01-core/05-ui-ux-design-system.md#L16)** |

### Ana Mimari ve Veri Akışı

```mermaid
flowchart LR
    UI["Flutter UI (18 Ekran, 4'lü Alt Menü, PastelBackdrop)"] --> Prov["Provider (ChangeNotifier Durum Yönetimi)"]
    UI --> Router["GoRouter (Oturum & Rol Korumalı Yönlendirme)"]
    Prov --> Data["Feature Data / Servis Katmanı"]
    Data --> Auth["Firebase Auth"]
    Data --> FS["Cloud Firestore (16 Koleksiyon + firestore.rules)"]
    Data --> Cloud["Cloudinary (Unsigned Upload Preset)"]
    Data --> Weather["Open-Meteo (Ücretsiz Hava Durumu API)"]
```

### Mimari Kararlar

#### Sunucusuz Firebase + Harici Ücretsiz Servisler
- **Bağlam / Gerekçe:** Özel backend yazılmaması, kart gerektirmeyen ücretsiz fotoğraf depolama ve API anahtarsız hava durumu gereksinimi.
- **Karar:** Kimlik doğrulama ve veritabanı tamamen Firebase (Auth + Cloud Firestore + `firestore.rules`), görseller Cloudinary Unsigned Upload Preset (`api_secret` istemcide bulunmaz), hava durumu ise Open-Meteo üzerinden alınır (ağ hatasında manuel seçime düşer).

#### Sade Feature-First + Provider + GoRouter
- **Bağlam / Gerekçe:** Gereksiz soyutlama (use-case/DTO kopyalama) oluşturmadan 7 modülü ve 18 ekranı temiz, okunabilir ve bakımı kolay tutmak.
- **Karar:** Her modül `models/`, `data/`, `providers/`, `presentation/` olmak üzere en fazla 4 katmandan oluşur; `FirebaseFirestore` erişimi yalnızca `data/` katmanında yapılır.

#### Çift Katmanlı Çoklu Rol Güvenliği (RBAC)
- **Bağlam / Gerekçe:** Yalnızca UI'da buton gizlemek gerçek güvenlik sağlamaz; 4 rolün (`user`, `stylist`, `moderator`, `admin`) sunucu tarafında da doğrulanması zorunludur.
- **Karar:** İstemcide `RoleGuard` + `GoRouter.redirect`, sunucuda ise `firestore.rules` sahiplik, aktiflik, rol yükseltme engeli ve sayaç (±1) koruması birlikte uygulanır.

#### H&M Editoryal Görsel Kimlik ve Yerel Stüdyo Ürün Varlıkları
- **Bağlam / Gerekçe:** Göz yormayan, tamamen ürün fotoğraflarını öne çıkaran modern bir moda uygulaması estetiği yakalamak; yavaş/kırık dış görsel URL'lerini ortadan kaldırmak.
- **Karar:** Merkezi **[`AppColors`](lib/core/theme/app_theme.dart#L7)** token'ları **H&M Editoryal** (`#FFFFFF` saf beyaz, `#F4F4F4` stüdyo grisi, `#111111` keskin siyah butonlar/FAB, `#E50010` H&M imza kırmızısı) ve 4 sade alt sekme (`Dolabım · Kombinler · Keşfet · Profil`) olarak standardize edildi. 62 kategorize edilmiş insansız H&M stüdyo görseli (`assets/wardrobe/women/` + `assets/wardrobe/men/`) **[`AppNetworkImage`](lib/core/widgets/app_network_image.dart#L8)** üzerinden `0ms` gecikmeyle yüklenir. Düşük eforlu 4 özellik (*Cost-Per-Wear*, *Valiz/Seyahat Modu*, *Arşivlenenler*, *Haftalık Plan Şeridi*) kapsamda tutulur.

---

## 2. Hızlı Başlangıç

### Ön Koşullar (Doğrulanmış Geliştirme Ortamı)
- **Flutter:** `3.47.7` · **Dart:** `3.13.5`
- **Android SDK:** `36` · **Emülatör:** `Pixel_6a`
- **Git:** `2.53.0` · **Node.js:** `v24.16.0`
- **Firebase CLI / FlutterFire CLI:** Faz 2 başında kurulup bağlanacaktır.

### Standart Çalışma Akışı (PDD Disiplini)
1. Yeni bir modüle veya değişikliğe başlamadan önce **`pdd/00-master-prompt.md`** ve ilgili **`pdd/01-core/`** dokümanlarını oku.
2. Önce PDD dokümanını güncelle ve ayrı bir `docs(pdd): ...` commit'i at.
3. Ardından Flutter kodunu üret, `flutter analyze` ile sıfır hata doğrula ve `feat(...): ...` commit'i at.

---

## 3. Veri ve Kalıcılık

### Depolama Yapısı

| Depo | Ortam | Konum / Anahtar | Amaç ve Ömür |
|---|---|---|---|
| **Kimlik & Oturum** | Firebase Auth | `FirebaseAuth.instance` | E-posta/şifre oturumu ve UID üretimi |
| **Uygulama Verisi** | Cloud Firestore | 16 üst düzey koleksiyon | Tüm kullanıcı, katalog, gardırop, kombin, keşfet, klasör, moderasyon ve bildirim verileri |
| **Kıyafet & Kombin Görselleri** | Cloudinary Free Tier | `imageUrl` + `imagePublicId` | Sıkıştırılmış (`maxWidth: 1080`, `imageQuality: 80`) fotoğraf depolama |

### 16 Koleksiyon Özeti
Detaylı alan tipleri, ilişkiler ve bileşik indeksler **[`03-database-schema.md`](pdd/01-core/03-database-schema.md#L17)** dosyasında tanımlıdır:
- **Hesap & Kataloglar (4):** `users`, `categories`, `colors`, `occasions`
- **Gardırop & Kombinler (4):** `wardrobe_items`, `wear_logs`, `outfits`, `outfit_schedules`
- **Keşfet, Beğeni & Klasörler (5):** `discover_posts`, `discover_post_items`, `post_likes`, `saved_collections`, `saved_collection_items`
- **Stil, Moderasyon & Bildirim (3):** `style_requests`, `content_reports`, `notifications`

> **Şema Notu:** Koleksiyon sayısı 16'da sabit kalır; `wardrobe_items.price` (`number?`), `wardrobe_items.isArchived` (`bool`) ve `saved_collections.collectionType` (`lookbook` | `packing_list`) alanları **[`03-database-schema.md`](pdd/01-core/03-database-schema.md#L84)** içine işlenmiştir.

---

## 4. API ve Entegrasyon Yüzeyi

| Servis / Arayüz | Yön / Metot | Girdi -> Çıktı | Notlar (Hata, Zaman Aşımı, Fallback) |
|---|---|---|---|
| **Cloudinary Upload API** | `POST /v1_1/<cloud>/image/upload` | `multipart/form-data` (görsel + `upload_preset`) -> `secure_url`, `public_id` | Unsigned preset kullanılır; `api_secret` kodda tutulmaz |
| **Open-Meteo Forecast API** | `GET /v1/forecast` | `latitude`, `longitude`, `current=temperature_2m,weather_code` -> anlık sıcaklık & hava kodu | 8 sn zaman aşımı; hata durumunda manuel hava durumu seçimine düşer |
| **Harici Ürün Linkleri** | `url_launcher` (İstemci) | Opsiyonel `discover_post_items.productUrl` -> harici tarayıcı | Uygulama içi sepet/ödeme yok; yalnızca harici yönlendirme |

---

## 5. Kullanıcı Arayüzü ve Tasarım Rehberi

### Tasarım Sistemi (H&M Editoryal Minimalizm)
- **Renkler (Merkezi `app_theme.dart` Token'ları):** Saf beyaz zemin (`#FFFFFF`), temiz stüdyo grisi ürün kutuları (`#F4F4F4`), keskin siyah ana metin/buton/FAB (`#111111`), temiz arduvaz ikincil metin (`#6B6B6B`), ince kenarlık (`#E5E5E5`) ve H&M imza kırmızısı beğeni/vurgu rengi (`#E50010`).
- **H&M Stüdyo Görsel Varlıkları (`assets/wardrobe/`):** 39 kadın + 23 erkek olmak üzere 62 kategorize edilmiş insansız stüdyo ürün görseli (`assets/wardrobe/women/`, `assets/wardrobe/men/`) **[`AppNetworkImage`](lib/core/widgets/app_network_image.dart#L8)** üzerinden `0ms` gecikmeyle yüklenir; harici Cloudinary/URL görselleri `CachedNetworkImage` ile çalışmaya devam eder.
- **Tipografi:** `Manrope` (arayüz), `Fraunces` (editoryal serif vurgular), `Space Mono` (istatistik ve maliyet sayaçları).
- **Navigasyon:** 4 sade ikonlu alt menü (`Dolabım · Kombinler · Keşfet · Profil`) ve 3/2 sütunlu ferah Dolabım ızgarası.
- **Zorunlu Durumlar:** Her veri ekranı `AppLoadingView`, `AppErrorView` (*Tekrar Dene*) ve `AppEmptyView` (CTA) durumlarını taşmasız responsive düzenle sunar.

### Referans Mobil Ekran Hedefleri

![Whering Dolabım ve 2 Sütunlu Izgara Referansı](DevDocs_Media/ref_play_02_wardrobe.jpg)

![Whering Hava Durumlu Günlük Kombin Önerisi Referansı](DevDocs_Media/ref_play_07_weather_suggest.jpg)

![Whering Dress Me 3 Katmanlı Kombin Stüdyosu Referansı](DevDocs_Media/ref_play_04_dress_me.jpg)

![Whering Gardırop İstatistikleri ve Cost-Per-Wear Referansı](DevDocs_Media/ref_play_03_stats.jpg)

---

## 6. Uygulanan Özellikler (Mevcut Durum)

### 1. PDD Proje Anayasası ve Çekirdek Dokümantasyon (Faz 0 & Faz 1)
- **Dosyalar:** **[`pdd/00-master-prompt.md`](pdd/00-master-prompt.md)**, **[`pdd/01-core/01-project-overview.md`](pdd/01-core/01-project-overview.md)**, **[`pdd/01-core/02-architecture-rules.md`](pdd/01-core/02-architecture-rules.md)**, **[`pdd/01-core/03-database-schema.md`](pdd/01-core/03-database-schema.md)**, **[`pdd/01-core/04-auth-and-roles.md`](pdd/01-core/04-auth-and-roles.md)**, **[`pdd/01-core/05-ui-ux-design-system.md`](pdd/01-core/05-ui-ux-design-system.md)**
- **Durum:** 18 ekranlık kapsam, 16 Firestore koleksiyonu, 4 rol yetki matrisi, Whering tasarım sistemi ve Modül 1 PDD dokümanları tamamlandı.

### 2. Flutter İskeleti, Whering Teması, 16 Koleksiyonluk `firestore.rules` ve Modül 1 Auth (Faz 2 — Adım 2)
- **Dosyalar:** **[`firestore.rules`](firestore.rules#L1)**, **[`firestore.indexes.json`](firestore.indexes.json#L1)**, **[`AppTheme`](lib/core/theme/app_theme.dart#L36)**, **[`WheringBottomNav`](lib/core/widgets/whering_bottom_nav.dart#L6)**, **[`AppRouter`](lib/core/router/app_router.dart#L17)**, **[`AuthProvider`](lib/features/auth/providers/auth_provider.dart#L11)**, **[`UserModel`](lib/features/auth/models/user_model.dart#L6)**
- **Davranış:** Whering renk token'ları (`#C8FF00`, `#A891EA`, `#00AEFF`, `#242424`, `#F5F5F5`) ve `Manrope`/`Fraunces`/`Space Mono` tipografisi kuruldu; 5 ikonlu alt navigasyon, 4 rol korumalı `GoRouter`, Splash/Giriş/Kayıt/Onboarding/Pasif Hesap ekranları ve 16 koleksiyonluk sunucu tarafı `firestore.rules` eklendi.
- **Sınırlar:** Firebase projesi (`vardrop-74854`), Email/Password Authentication, Cloud Firestore (`eur3`) ve 16 koleksiyonluk `firestore.rules` canlı yayında bağlıdır (`lib/firebase_options.dart`).

### 3. Modül 2 — İnteraktif Dijital Gardırop CRUD ve Whering Dolabım (Faz 3)
- **Dosyalar:** **[`WardrobeItemModel`](lib/features/wardrobe/models/wardrobe_item_model.dart#L6)**, **[`DefaultCatalogs`](lib/features/wardrobe/models/catalog_models.dart#L204)**, **[`CloudinaryService`](lib/core/services/cloudinary_service.dart#L19)**, **[`WardrobeRepository`](lib/features/wardrobe/data/wardrobe_repository.dart#L7)**, **[`WardrobeProvider`](lib/features/wardrobe/providers/wardrobe_provider.dart#L7)**, **[`WardrobeScreen`](lib/features/wardrobe/presentation/screens/wardrobe_screen.dart#L16)**, **[`WardrobeItemFormScreen`](lib/features/wardrobe/presentation/screens/wardrobe_item_form_screen.dart#L16)**, **[`WardrobeItemDetailScreen`](lib/features/wardrobe/presentation/screens/wardrobe_item_detail_screen.dart#L14)**
- **Davranış:** Lavanta üst profil şeridi, 4'lü metrik sekmeleri, yatay yuvarlak kategori çemberleri, katlanabilir `Arşivlenenler (N)` satırı, arama/favori/mevsim/ortam/renk filtreleri, 2 sütunlu `#F5F5F5` kıyafet kartları, `#00AEFF` yuvarlak `+` FAB, Cloudinary fotoğraf yükleme (veya URL/örnek görsel), opsiyonel fiyat ile `₺ / giyim` (*Cost-Per-Wear*) ve atomik *"Bugün Giydim"* (`wearCount` + `wear_logs`) canlı Firestore ile çalışır.
- **Sınırlar:** Cloudinary `cloudName`/`uploadPreset` henüz girilmediyse kullanıcı doğrudan görsel URL'si veya hazır örnek moda fotoğraflarıyla kesintisiz kayıt açabilir.

### 4. Modül 3 — *Dress Me* Kombin Stüdyosu, Open-Meteo "Bugün Ne Giysem?" ve Takvim (Faz 3)
- **Dosyalar:** **[`WeatherService`](lib/core/services/weather_service.dart#L100)**, **[`OutfitModel`](lib/features/outfits/models/outfit_model.dart#L5)**, **[`OutfitScheduleModel`](lib/features/outfits/models/outfit_schedule_model.dart#L4)**, **[`OutfitRepository`](lib/features/outfits/data/outfit_repository.dart#L7)**, **[`OutfitProvider`](lib/features/outfits/providers/outfit_provider.dart#L25)**, **[`StudioScreen`](lib/features/outfits/presentation/screens/studio_screen.dart#L8)**, **[`DressMeTab`](lib/features/outfits/presentation/widgets/dress_me_tab.dart#L14)**, **[`TodaySuggestionTab`](lib/features/outfits/presentation/widgets/today_suggestion_tab.dart#L15)**, **[`CalendarScreen`](lib/features/outfits/presentation/screens/calendar_screen.dart#L15)**
- **Davranış:** Open-Meteo + GeoJS otomatik konum/hava durumu algılama + gidilecek yer + renk uyumu ile kombin önerisi (`👍/👎` + Kaydet & Bugüne Planla), **`ManualOutfitPickerSheet`** ile dolaptan doğrudan çoklu parça seçerek kombin oluşturma/planlama, *Dress Me* 3/4 katmanlı kaydırma + Sabitle (Pin) + Zarla Karıştır, 7 günlük hızlı plan şeridi + açılır aylık takvim + yalnızca Valiz Listelerini açan valiz kısayolu ve atomik *"Giyildi İşaretle"* (`outfit_schedules`, `outfits`, `wardrobe_items`, `wear_logs`) çalışır.
- **Sınırlar:** Ağ kesintisinde Open-Meteo 8 sn içinde manuel hava durumu ön ayarlarına (*Sıcak / Ilık / Serin / Yağmurlu / Soğuk*) düşer. Android NDK `28.2.13676358` kurulumu da tamamlanmıştır.

### 5. Modül 4 — Keşfet Akışı, "Parçaları Gör", Dolap Eşleştirme ve Klasörler / Valizler (Faz 3)
- **Dosyalar:** **[`DiscoverPostModel`](lib/features/discover/models/discover_models.dart#L6)**, **[`DiscoverRepository`](lib/features/discover/data/discover_repository.dart#L6)**, **[`DiscoverProvider`](lib/features/discover/providers/discover_provider.dart#L9)**, **[`DiscoverScreen`](lib/features/discover/presentation/screens/discover_screen.dart#L17)**, **[`CollectionsScreen`](lib/features/discover/presentation/screens/collections_screen.dart#L11)**, **[`OutfitBreakdownSheet`](lib/features/discover/presentation/widgets/outfit_breakdown_sheet.dart#L12)**, **[`SaveToCollectionSheet`](lib/features/discover/presentation/widgets/save_to_collection_sheet.dart#L9)**
- **Davranış:** Onaylı (`status == 'approved'`) Keşfet akışı, tekil beğeni (`post_likes/{uid}_{postId}`), şikayet oluşturma (`content_reports`), *"Parçaları Gör"* çekmecesinde **"Dolabımda Benzeri Var mı?"** (*Tam Benzer / Yakın Alternatif / Eşleşme Yok*) + opsiyonel harici **`Ürüne Git ↗`** linki ve hem kendi parçalarını/kombinlerini hem Keşfet gönderilerini toplayan **`Kombin Klasörü` / `Valiz Listesi`** çalışır.

### 6. Modül 5 — Stil Asistanı ve Renk Uyumu Motoru (Faz 3)
- **Dosyalar:** **[`StyleRequestModel`](lib/features/style_assistant/models/style_request_model.dart#L4)**, **[`StyleRequestRepository`](lib/features/style_assistant/data/style_request_repository.dart#L6)**, **[`StyleAssistantProvider`](lib/features/style_assistant/providers/style_assistant_provider.dart#L9)**, **[`StyleAssistantScreen`](lib/features/style_assistant/presentation/screens/style_assistant_screen.dart#L7)**, **[`ColorHarmonyTab`](lib/features/style_assistant/presentation/widgets/color_harmony_tab.dart#L14)**, **[`StyleRequestsTab`](lib/features/style_assistant/presentation/widgets/style_requests_tab.dart#L13)**
- **Davranış:** `colors.compatibleColorIds` renk teorisi matrisiyle uyumlu renk paleti çipleri (*Color Swatches*), dolaptan farklı katman tamamlayıcı eşleştirme, tek dokunuşla *"İkiliyi Kombin Yap"* ve 1 soru + 1 stylist yanıtı (`style_requests`) akışı çalışır.

### 7. Modül 6 — Özel Stilist Stüdyosu ve Moderatör Paneli (Faz 3 & Revizyon 004)
- **Dosyalar:** **[`ContentReportModel`](lib/features/moderation/models/content_report_model.dart#L4)**, **[`StylistStudioCatalog`](lib/features/moderation/models/stylist_studio_catalog.dart#L17)**, **[`ModerationRepository`](lib/features/moderation/data/moderation_repository.dart#L9)**, **[`ModerationProvider`](lib/features/moderation/providers/moderation_provider.dart#L10)**, **[`StylistStudioScreen`](lib/features/moderation/presentation/screens/stylist_studio_screen.dart#L17)**, **[`CreateLookbookSheet`](lib/features/moderation/presentation/widgets/create_lookbook_sheet.dart#L14)**, **[`ModeratorPanelScreen`](lib/features/moderation/presentation/screens/moderator_panel_screen.dart#L14)**
- **Davranış:** `stylist` giriş yapınca doğrudan **`Stilist Stüdyosu`** (`Sorular | Gardırop | Paylaşımlar`) açılır; kullanıcının attığı parçalar veya 8 kategorili Stüdyo Gardırobu üzerinden görsel parça seçerek stil sorularını yanıtlar ve `pending` kombin paylaşır. `moderator` giriş yapınca doğrudan **`Moderatör Paneli`** açılır; onay kuyruğunda opsiyonel reddetme notu ile inceleme yapar ve `⚠️` / `👎` (`Olumsuz Geri Bildirim`) şikayetlerini yönetir.

### 8. Modül 7 — Gardırop İstatistikleri, Editoryal Profil ve Özel Yönetici Paneli (Faz 3 & Revizyon 004)
- **Dosyalar:** **[`NotificationModel`](lib/features/admin_analytics/models/notification_model.dart#L4)**, **[`WardrobeAnalyticsSummary`](lib/features/admin_analytics/models/analytics_summary.dart#L17)**, **[`TurkeyCityPickerSheet`](lib/core/widgets/turkey_city_picker_sheet.dart#L7)**, **[`AdminAnalyticsRepository`](lib/features/admin_analytics/data/admin_analytics_repository.dart#L10)**, **[`AdminAnalyticsProvider`](lib/features/admin_analytics/providers/admin_analytics_provider.dart#L10)**, **[`AnalyticsScreen`](lib/features/admin_analytics/presentation/screens/analytics_screen.dart#L14)**, **[`ProfileNotificationsScreen`](lib/features/admin_analytics/presentation/screens/profile_notifications_screen.dart#L19)**, **[`AdminPanelScreen`](lib/features/admin_analytics/presentation/screens/admin_panel_screen.dart#L15)**
- **Davranış:** Gardırop İstatistikleri ekranı (kullanım oranı, dolap değeri, ort. CPW, halka grafik), sade editoryal **`Profil`** (`Hesabım | Bildirimler`, `Profili Düzenle` alt çekmecesinde 81 il aramalı şehir seçici) ve `admin` girişinde doğrudan açılan **`Yönetici Paneli`** (`Sistem Özeti | Kullanıcılar | Kataloglar` + diğer panellere geçiş menüsü `⊞`) tamamlanmıştır.

---

## 7. Testler (Otomatik ve Regresyon)

### Test Komutu
Flutter iskeleti Faz 2'de oluşturulduktan sonra her modül sonunda aşağıdaki doğrulama komutları çalıştırılıp sonuçları bu bölüme işlenecektir:

```powershell
flutter analyze
flutter test
```

- **Doğrulanan Sonuç (`2026-12-26`):**
  - `flutter analyze`: **0 hata / 0 uyarı** (`No issues found!`)
  - `flutter test`: **31/31 test geçti** (`All tests passed!`)

| Test Dosyası | Test | Kapsam ve Regresyon Korumaları |
|---|---:|---|
| **[`test/analytics_summary_test.dart`](test/analytics_summary_test.dart#L1)** | 1 | `AC-7.2` — Kullanım oranı, toplam değer, ort. CPW, en çok/hiç giyilmeyenler hesabı |
| **[`test/color_harmony_test.dart`](test/color_harmony_test.dart#L1)** | 2 | `AC-5.2` — Renk uyumu çipleri ve farklı katman tamamlayıcı eşleştirme |
| **[`test/moderation_rules_contract_test.dart`](test/moderation_rules_contract_test.dart#L1)** | 1 | `AC-6.2` — Stylist gönderilerinin `pending`, Admin gönderilerinin `approved` başlaması (RBAC kontratı) |
| **[`test/outfit_suggestion_test.dart`](test/outfit_suggestion_test.dart#L1)** | 2 | `AC-3.2` — Soğuk/yağışlı havada otomatik dış giyim ekleme, sıcak yaz havasında dış giyimi çıkarma |
| **[`test/pastel_theme_test.dart`](test/pastel_theme_test.dart#L1)** | 3 | `AC-0.5` / `AC-0.1` — H&M Editoryal token'ları (`#FFFFFF`, `#F4F4F4`, `#111111`, `#E50010`), `PastelBackdrop` ve 4 sekmeli `WheringBottomNav` |
| **[`test/role_routing_and_cities_test.dart`](test/role_routing_and_cities_test.dart#L1)** | 5 | `AC-0.9` / `AC-6.3` — 81 il (Malatya dahil) & Türkçe arama, 8 kategorili Stüdyo Kataloğu, çoklu görsel stil sorusu ve `👎` şikayet etiketi |
| **[`test/user_model_test.dart`](test/user_model_test.dart#L1)** | 3 | `AC-1.2` / `AC-1.3` — Varsayılan `user` rolü, kayıtta rol yükseltme engeli (`toCreateFirestoreMap`), `fromMap` ayrıştırma |
| **[`test/validators_test.dart`](test/validators_test.dart#L1)** | 5 | `AC-1.2` / `AC-1.5` — Ad soyad, e-posta, şifre, şifre tekrar ve opsiyonel fiyat validasyonları |
| **[`test/wardrobe_item_model_test.dart`](test/wardrobe_item_model_test.dart#L1)** | 5 | `AC-2.2` — Giyim Başına Maliyet (`costPerWear`), çoklu seçimli kategori/mevsim/ortam/renk ve favori filtreleme |
| **[`test/wardrobe_match_test.dart`](test/wardrobe_match_test.dart#L1)** | 3 | `AC-4.2` — "Dolabımda Benzeri Var mı?" (*exact / similar / none*) eşleştirmesi ve ürün linki kontrolü |
| **[`test/widget_test.dart`](test/widget_test.dart#L1)** | 1 | `AC-1.2` / `AC-1.5` — Oturumsuz kullanıcının Türkçe `LoginScreen` ekranına yönlendirilmesi |

---

## 8. Manuel Doğrulama Kontrol Listesi

Faz 2 ve sonrasında `Pixel_6a` emülatöründe doğrulanacak temel kontroller:
1. Giriş yapmamış kullanıcı korumalı rotalara (`/wardrobe`, `/admin`) erişmeye çalışır -> `/login` ekranına yönlendirilir.
2. `user` rolündeki kullanıcı kendi profil belgesinde rol yükseltme dener -> `firestore.rules` isteği sunucu tarafında reddeder.
3. 4 alt sekme arası geçiş, klavye açılışı ve 3/2 sütunlu Dolabım ızgarası -> sıfır `RenderFlex overflow` ile akıcı çalışır.
4. Ağ kesikken *"Bugün Ne Giysem?"* açılır -> 8 sn içinde manuel hava durumu seçimine düşer, ekran kilitlenmez.

---

## 9. Sorun Giderme

| Belirti | Çözüm |
|---|---|
| `fast-web-inspect` Play Store gibi dinamik sayfalarda `fetch failed` döndürüyor | Tier 3 tarayıcı incelemesine geçilir; statik sayfalar için önce `inspect_url.mjs` çalıştırılır. |
| Open-Meteo isteği zaman aşımına uğruyor | 8 sn timeout sonrası manuel sıcaklık/hava durumu seçici devreye girer. |
| Cloudinary görsel yükleme hatası | `app_config.dart` içindeki `cloudName` ve Unsigned `uploadPreset` değerlerinin Cloudinary paneliyle eşleştiğini doğrula. |
| Gradle `PKIX path building failed` veya Emülatörde `Giriş işlemi sırasında bir hata oluştu (unknown)` (`CertPathValidatorException`) | Bilgisayardaki antivirüsün (ör. **Avast Web Kalkanı — HTTPS Taraması**) HTTPS trafiğini kendi kök sertifikasıyla yeniden imzalamasından kaynaklanır; Android emülatörü bu sertifikaya güvenmediği için Firebase Auth/Firestore bağlantısı reddedilir. Avast'ta **HTTPS Taraması**nı kapatın (veya `qemu-system-x86_64.exe` istisnasına ekleyin) ya da uygulamayı doğrudan gerçek Android telefonda çalıştırın. |

---

## 10. Önemli Hata Düzeltmeleri

### Android Ağ ve Harici Link İzinleri
#### Bug: Release/Emülatör Yapısında İnternet İzni ve `url_launcher` Sorgu Eksikliği
- **Belirti:** Android 11+ cihazlarda *"Parçaları Gör"* çekmecesindeki **"Ürüne Git"** linki açılamayabilir; release derlemesinde Firebase, Open-Meteo ve görseller ağ hatası verebilirdi.
- **Kök Neden:** `flutter create` varsayılan **[`AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml#L1)** dosyasında `INTERNET` izni ve `https`/`http` `<queries>` tanımları eksikti ve uygulama etiketi küçük harf `vardrop` idi.
- **Düzeltme:** `android.permission.INTERNET`, `http`/`https` `ACTION_VIEW` `<queries>` blokları ve `android:label="VarDrop"` eklendi.
- **Doğrulama:** `flutter analyze` (0 hata), `flutter test` (22/22) ve Android debug APK derlemesi ile doğrulandı.

---

## 11. Açık Konular

### Cloudinary Canlı Yükleme Ayarları (Opsiyonel)
- **Belirti:** Fotoğraf galerisinden/kameradan canlı Cloudinary yüklemesi yapabilmek için **`AppConfig`](lib/core/constants/app_config.dart#L3)** içinde kullanıcının kendi ücretsiz Cloudinary `cloudName` ve Unsigned `uploadPreset` değerlerinin girilmesi gerekir.
- **Durum / Sonraki Adım:** Değerler girilmeden de kullanıcılar doğrudan görsel URL'si veya uygulama içi hazır örnek moda fotoğraflarıyla tüm akışları eksiksiz test edebilir ve sunumda gösterebilir.

---

## 12. Referanslar ve Arşivlenmiş Medya (`DevDocs_Media/`)

| Referans | Orijinal Kaynak | Arşivlenmiş Yerel Medya | Bağlam / Projede Kullanılan Detay |
|---|---|---|---|
| **Whering — Açılış & Marka Kimliği** | https://play.google.com/store/apps/details?id=com.whering.app | **[`ref_play_01_intro.jpg`](DevDocs_Media/ref_play_01_intro.jpg)** | Lavanta zemin + `#C8FF00` wordmark, editoryal serif başlık ve yuvarlatılmış kombin kartı estetiği (Splash / Giriş ekranları) |
| **Whering — Dijital Gardırop & Profil** | https://play.google.com/store/apps/details?id=com.whering.app | **[`ref_play_02_wardrobe.jpg`](DevDocs_Media/ref_play_02_wardrobe.jpg)** | Profil üst şeridi, 4'lü metrik sekme, yuvarlak kategori çemberleri, `Arşivlenenler` satırı ve 2 sütunlu `#F5F5F5` kıyafet ızgarası |
| **Whering — Gardırop İstatistikleri & CPW** | https://play.google.com/store/apps/details?id=com.whering.app | **[`ref_play_03_stats.jpg`](DevDocs_Media/ref_play_03_stats.jpg)** | Kullanım çubuğu (`%65`), kategori filtreli halka grafik, `#C8FF00` `X kez giyildi` rozetleri ve Giyim Başına Maliyet (`₺ / giyim`) kartları |
| **Whering — Dress Me Kombin Stüdyosu** | https://play.google.com/store/apps/details?id=com.whering.app | **[`ref_play_04_dress_me.jpg`](DevDocs_Media/ref_play_04_dress_me.jpg)** | 3 yatay kaydırılabilir katman şeridi, sağ üst Sabitle (Pin) ikonu, `#C8FF00` Kaydet ve siyah Zar (`Karıştır`) butonu |
| **Whering — Sosyal Keşfet Akışı** | https://play.google.com/store/apps/details?id=com.whering.app | **[`ref_play_05_discover.jpg`](DevDocs_Media/ref_play_05_discover.jpg)** | Sosyal kombin kartları, avatar/kullanıcı başlığı, köşe parça önizleme (*"Parçaları Gör"*) ve beğeni/kaydetme alt çubuğu |
| **Whering — Hava Durumlu Kombin Önerisi** | https://play.google.com/store/apps/details?id=com.whering.app | **[`ref_play_07_weather_suggest.jpg`](DevDocs_Media/ref_play_07_weather_suggest.jpg)** | Üstte hava durumu + şehir hap rozeti, 7 günlük şerit, kaydırılabilir kombin öneri kartları ve `#C8FF00` Kaydet + `👍/👎` geri bildirim butonları (*"Bugün Ne Giysem?"*) |
| **Whering — Haftalık Takvim & Valiz Kısayolu** | https://play.google.com/store/apps/details?id=com.whering.app | **[`ref_play_08_week_planner.jpg`](DevDocs_Media/ref_play_08_week_planner.jpg)** | Üstte sıcaklık/tarih + bavul (valiz) ikonu, `#C8FF00` aktif gün kareli haftalık şerit ve günlük kombin kartı |
| **Whering — Aylık Takvim & Planlama Modalı** | https://www.whering.co/ | **[`ref_web_calendar_modal.jpg`](DevDocs_Media/ref_web_calendar_modal.jpg)** | Aylık 7 sütunlu takvim ızgarası, `#C8FF00` seçili gün dairesi, yan yana `#5E548E` `Klasöre Ekle` ve `#C8FF00` `Takvime Ekle` butonları |
| **Whering — Klasör & Valiz Koleksiyonu** | https://www.whering.co/ | **[`ref_web_collection_packing.jpg`](DevDocs_Media/ref_web_collection_packing.jpg)** | `< Antalya Valizi` / `< Ofis Kombinlerim` sade beyaz üst bar, `Ara` + filtre, 2 sütunlu `#F5F5F5` öğe ızgarası ve `#242424` `+` FAB |
| **Whering Web — Marka Token'ları & Tipografi** | https://www.whering.co/ | *(Yukarıdaki görsellerde arşivlendi)* | Kesin renk kodları (`#C8FF00`, `#A891EA`, `#00AEFF`, `#242424`, `#F5F5F5`), `Manrope` / `Recoleta` (`Fraunces`) / `Space Mono` tipografi hiyerarşisi |
