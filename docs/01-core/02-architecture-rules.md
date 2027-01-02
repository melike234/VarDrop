# 02 — Mimari ve Kodlama Kuralları (Architecture Rules)

Bu doküman, **VarDrop** Flutter uygulamasının klasör yapısını, katman sınırlarını, state management, yönlendirme, harici servis entegrasyonlarını ve kod standartlarını tanımlar. Tüm modüller bu kurallara uymak zorundadır.

---

## 1. Mimari Yaklaşım: Sade Katmanlı Yapı (Layer-First)

VarDrop, gereksiz soyutlama (use-case/DTO kopyalama) oluşturmayan **sade, okunabilir ve katmanlı (Layer-First)** bir Flutter mimarisi kullanır.

Uygulama kodları (`lib/`) net sorumluluk sınırlarıyla 7 katmana ayrılır:

| Katman | Klasör | Sorumluluk |
|---|---|---|
| **Çekirdek** | `lib/core/` | Sabitler (`constants/`), tema (`theme/`), yönlendirme (`router/`) ve yardımcılar (`utils/`). |
| **Model** | `lib/models/` | Firestore dökümanlarını temsil eden immutable Dart sınıfları (`fromFirestore`, `toFirestore`, `copyWith`). |
| **Veri Deposu** | `lib/repositories/` | Cloud Firestore CRUD sorguları. `FirebaseFirestore` erişimi **yalnızca** bu katmanda yapılır. |
| **Harici Servisler** | `lib/services/` | Cloudinary görsel yükleme (`cloudinary_service.dart`) ve GeoJS / Open-Meteo hava durumu (`weather_service.dart`). |
| **Durum Yönetimi** | `lib/providers/` | `ChangeNotifier` (Provider) sınıfları; `loading / error / data` durumlarını, filtreleri ve iş kurallarını yönetir. |
| **Ekranlar** | `lib/screens/` | 18 tam sayfa ekran; iş mantığı veya doğrudan veritabanı çağrısı içermez. |
| **Bileşenler** | `lib/widgets/` | Ortak durum bileşenleri (`AppLoadingView`, `AppErrorView`, `AppEmptyView`, `AppBottomNav`, `RoleGuard`) ve sekme/alt çekmece widget'ları. |

---

## 2. Proje Klasör Yapısı (`lib/`)

```text
lib/
├── main.dart                         # Firebase başlatma ve MultiProvider kökü
├── app.dart                          # MaterialApp.router, tema, Locale('tr', 'TR') ve GoRouter bağlantısı
├── firebase_options.dart             # FlutterFire CLI tarafından üretilir
│
├── core/
│   ├── constants/                    # app_config, app_roles, firestore_paths, turkey_cities (81 il)
│   ├── router/                       # app_router.dart (GoRouter + rol bazlı redirect koruması)
│   ├── theme/                        # app_theme.dart (Minimalist Editoryal palet & tipografi)
│   └── utils/                        # validators.dart, error_mapper.dart
│
├── models/                           # 11 veri modeli (UserModel, WardrobeItemModel, OutfitModel, StyleRequestModel vb.)
├── repositories/                     # 8 Firestore deposu (Auth, Wardrobe, Catalog, Outfit, Discover, StyleRequest, Moderation, AdminAnalytics)
├── providers/                        # 8 ChangeNotifier Provider (Auth, Wardrobe, Catalog, Outfit, Discover, StyleAssistant, Moderation, AdminAnalytics)
├── services/                         # cloudinary_service.dart, weather_service.dart
├── screens/                          # 18 uygulama ekranı (Giriş, Dolabım, Kombinler, Keşfet, Stil Asistanı, Stilist, Moderatör, Yönetici, Profil vb.)
└── widgets/                          # 21 ortak ve ekrana özel bileşen (AppBottomNav, RoleGuard, filtre/kolaj/çekmece widget'ları)
```

---

## 3. Resmi Paket Standardı (`pubspec.yaml`)

Gereksiz üçüncü parti bağımlılık eklenmez. Temel paket seti aşağıdadır:

| Kategori | Paketler | Kullanım Amacı |
|---|---|---|
| **Firebase** | `firebase_core`, `firebase_auth`, `cloud_firestore` | Kimlik doğrulama ve 16 koleksiyonlu canlı veritabanı |
| **State & Routing** | `provider`, `go_router` | Sade durum yönetimi ve rol korumalı navigasyon |
| **Ağ & Görsel** | `http`, `image_picker`, `cached_network_image`, `url_launcher` | Cloudinary yükleme, Open-Meteo, önbellekli görseller ve harici ürün linkleri |
| **UI & Tarih & Grafik** | `google_fonts`, `intl`, `flutter_localizations`, `flutter_staggered_grid_view`, `fl_chart` | Manrope/Fraunces/Space Mono fontları, Türkçe yerelleştirme (`tr_TR`), keşfet ızgarası, gardırop grafikleri |

> Yeni bir paket gereksinimi doğarsa önce bu dosya güncellenir ve `docs/03-changelog-prompts/` altında kayıt altına alınır.

---

## 4. State Management (Provider) Kuralları

1. **Kök Provider'lar:** `AuthProvider` (oturum + aktif kullanıcı profili + rol) ve `CatalogProvider` (kategoriler, renkler, gidilecek yerler/ortamlar) uygulama kökünde `MultiProvider` ile sunulur.
2. **Standart Durum Deseni:** Veri yükleyen her `ChangeNotifier` şu 3 temel durumu açıkça tutar:
   - `bool isLoading`
   - `String? errorMessage`
   - Veri listesi veya nesnesi (boşsa UI `AppEmptyView` gösterir)
3. **Oturum Temizliği:** Kullanıcı çıkış yaptığında (`signOut`) kullanıcıya özel state'ler sıfırlanır; başka bir hesapla girişte eski veri görünmez.
4. **Hata Yakalama:** Tüm Firestore ve HTTP çağrıları `try / catch` ile sarılır; ham Firebase İngilizce hata kodları `ErrorMapper` üzerinden anlaşılır Türkçe mesajlara dönüştürülür.

---

## 5. Yönlendirme (`GoRouter`) ve Navigasyon Kuralları

1. **Merkezi Rota Tablosu:** Tüm ekran rotaları `lib/core/router/app_router.dart` dosyasında tanımlanır; `Navigator.push` ile dağınık geçişler yerine GoRouter (`context.go`, `context.push`) kullanılır.
2. **Otomatik Oturum & Rol Koruması (`redirect`):**
   - Oturum yoksa yalnızca `/login` ve `/register` erişilebilirdir; diğer tüm rotalar `/login`'e yönlendirilir.
   - Oturum varsa ancak `onboardingCompleted == false` ise `user` rolü `/onboarding`'e yönlendirilir.
   - **Özel Rol Çalışma Alanları:** `stylist` girişte doğrudan `/stylist`, `moderator` doğrudan `/moderator`, `admin` doğrudan `/admin` rotasına yönlendirilir (`admin` üstteki `⊞` butonuyla diğer panellere geçebilir). Yetkisiz rol erişimleri kendi ana çalışma alanına yönlendirilir.
3. **Ana Alt Menü (`StatefulShellRoute` — Standart Kullanıcı İçin 4 Sade Sekme):**
   - **Dolabım** (`/wardrobe` — Doğrudan arama/çoklu filtre + 3/2 sütunlu stüdyo ızgarası + katlanabilir `Arşivlenenler (N)`; üst çubukta İstatistikler, Stil Asistanı ve Takvim kısayolları)
   - **Kombinler** (`/studio` — 4 sekme: `Kayıtlılar` flat-lay kolajlar + `+ Kombin Oluştur`, `Öneri` otomatik konum/hava durumu, `Beni Giydir` *Dress Me* stüdyosu ve gömülü `Takvim`)
   - **Keşfet** (`/discover` — 40 onaylı kombinlik akış, *"Parçaları Gör"*, Dolap Eşleştirme, Beğeni, `Beğendiklerim` galerisi, `👎` ve `⚠️` şikayet)
   - **Profil** (`/profile` — 2 sekme: `Hesabım` monogram avatar + 3 metrik + `Profili Düzenle` 81 il seçici + `Çıkış Yap`, ve `Bildirimler`)
   - **İkincil & Rol Rotaları:** `/wardrobe/new`, `/wardrobe/:id`, `/wardrobe/:id/edit`, `/calendar`, `/assistant`, `/collections` (`Beğendiklerim`), `/analytics`, `/stylist`, `/moderator`, `/admin`.

---

## 6. Harici Servis Entegrasyon Kuralları

### 6.1. Cloudinary (Ücretsiz Katman — Kartsız Görsel Depolama)
- Fotoğraflar `image_picker` ile seçilirken istemci tarafında boyut/kalite sınırı uygulanır (`maxWidth: 720`, `imageQuality: 78`).
- Yükleme işlemi **Unsigned Upload Preset** kullanılarak `POST https://api.cloudinary.com/v1_1/<cloud_name>/image/upload` adresine `multipart/form-data` ile yapılır; Cloudinary yapılandırılmamışsa veya çevrimdışı fallback gerektiğinde görsel doğrudan `data:image/jpeg;base64,...` formatında Firestore'a kaydedilir.
- **Güvenlik:** Cloudinary `api_secret` **asla** uygulama kodunda yer almaz. Yalnızca `cloudName` ve `uploadPreset` kullanılır (`lib/core/constants/app_config.dart`).
- Dönen `secure_url` ve `public_id` değerleri ilgili Cloud Firestore dökümanına kaydedilir.

### 6.2. Open-Meteo (Ücretsiz, API Anahtarsız Hava Durumu)
- Kullanıcının profilinde seçtiği şehrin enlem/boylam bilgisiyle `https://api.open-meteo.com/v1/forecast?latitude=<lat>&longitude=<lon>&current=temperature_2m,weather_code` çağrısı yapılır.
- **Kesintisiz Deneyim (Fallback):** Ağ hatası veya zaman aşımı (8 sn) durumunda ekran kilitlenmez; kullanıcı manuel sıcaklık/hava durumu seçerek (*Sıcak / Ilık / Serin / Soğuk / Yağmurlu*) kombin önerisi almaya devam edebilir.

---

## 7. Kod Standartları ve Kalite Kapıları

- **İsimlendirme:** Dosyalar `snake_case.dart`, sınıflar `UpperCamelCase`, değişken/metotlar ve Firestore alan adları `camelCase`.
- **Koleksiyon Adları:** Firestore koleksiyon adları metin olarak dağıtılmaz; `FirestorePaths` sabitlerinden okunur.
- **Widget Bölme:** 250 satırı aşan ekranlar mantıksal alt widget'lara bölünür; mümkün olan her yerde `const` kullanılır.
- **PDD İzlenebilirlik (`P-x.y` & `AC-x.y`):** Her modülün `prompt.md` dosyası numaralı prompt kimlikleri (`P-M.N`), ölçülebilir kabul kriterleri (`AC-M.N`), kapsam dışı listesi ve beklenen çıktı dosyalarını içerir. Ana Dart dosyaları ve testler bu kimliklere yorum/açıklama ile bağlanır.
- **Sıfır Hata Kuralı:** Her modül tamamlandığında `flutter analyze` hatasız (0 error) ve `flutter test` tamamen yeşil geçmek zorundadır.
