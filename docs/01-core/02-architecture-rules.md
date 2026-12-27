# 02 — Mimari ve Kodlama Kuralları (Architecture Rules)

Bu doküman, **VarDrop** Flutter uygulamasının klasör yapısını, katman sınırlarını, state management, yönlendirme, harici servis entegrasyonlarını ve kod standartlarını tanımlar. Tüm modüller bu kurallara uymak zorundadır.

---

## 1. Mimari Yaklaşım: Sade Feature-First Katmanlı Yapı

VarDrop, gereksiz soyutlama (use-case/DTO kopyalama) oluşturmayan **sade, okunabilir ve modüler** bir Feature-First mimari kullanır.

Her özellik (`lib/features/<modul>/`) en fazla 4 net alt katmandan oluşur:

| Katman | Klasör | Sorumluluk |
|---|---|---|
| **Model** | `models/` | Firestore dökümanlarını temsil eden immutable Dart sınıfları (`fromFirestore`, `toFirestore`, `copyWith`). |
| **Veri / Servis** | `data/` | Cloud Firestore CRUD sorguları ve harici API çağrıları. `FirebaseFirestore` erişimi **yalnızca** bu katmanda yapılır. |
| **Durum Yönetimi** | `providers/` | `ChangeNotifier` (Provider) sınıfları; `loading / error / data` durumlarını, filtreleri ve UI aksiyonlarını yönetir. |
| **Arayüz** | `presentation/` | Ekranlar (`screens/`) ve modüle özel bileşenler (`widgets/`). İş mantığı veya doğrudan veritabanı çağrısı içermez. |

---

## 2. Proje Klasör Yapısı (`lib/`)

```text
lib/
├── main.dart                         # Firebase başlatma ve MultiProvider kökü
├── app.dart                          # MaterialApp.router, tema ve GoRouter bağlantısı
├── firebase_options.dart             # FlutterFire CLI tarafından üretilir
│
├── core/
│   ├── constants/
│   │   ├── app_config.dart           # Cloudinary cloudName, uploadPreset, Open-Meteo URL
│   │   ├── firestore_paths.dart      # 16 koleksiyon adının tek merkezi sabiti
│   │   └── app_roles.dart            # user, stylist, moderator, admin sabitleri
│   ├── theme/
│   │   └── app_theme.dart            # Renk paleti, tipografi, Material 3 ThemeData
│   ├── router/
│   │   └── app_router.dart           # GoRouter tanımları ve rol bazlı redirect koruması
│   ├── services/
│   │   ├── cloudinary_service.dart   # Unsigned fotoğraf yükleme servisi
│   │   └── weather_service.dart      # Open-Meteo anlık hava durumu servisi
│   ├── utils/
│   │   ├── validators.dart           # Form doğrulama yardımcıları
│   │   └── error_mapper.dart         # Firebase / ağ hatalarını Türkçe mesajlara çevirir
│   └── widgets/
│       ├── app_loading_view.dart     # Standart yükleniyor görünümü
│       ├── app_error_view.dart       # Hata + "Tekrar Dene" aksiyonlu görünüm
│       ├── app_empty_view.dart       # Boş durum + CTA aksiyonlu görünüm
│       ├── app_network_image.dart    # CachedNetworkImage + local asset + base64 sarmalayıcısı (#F0F0F0 shimmer)
│       ├── pastel_backdrop.dart      # Saf beyaz (#FFFFFF) Minimalist Editoryal sayfa zemini
│       ├── whering_bottom_nav.dart   # 4 ikonlu (#111111 / #F2F2F2 hap) alt navigasyon çubuğu
│       └── role_guard.dart           # Rol bazlı UI bileşen koruyucusu
│
└── features/
    ├── auth/                         # Modül 1: Giriş, Kayıt, Onboarding, Oturum
    ├── wardrobe/                     # Modül 2: Gardırop CRUD, Filtre, Detay
    ├── outfits/                      # Modül 3: Bugün Ne Giysem, Swipe Stüdyo, Takvim
    ├── discover/                     # Modül 4: Keşfet, Parçaları Gör, Dolap Eşleştirme
    ├── style_assistant/              # Modül 5: Renk Uyumu Motoru & Stil Talepleri
    ├── moderation/                   # Modül 6: Stylist Stüdyosu & Moderatör Paneli
    └── admin_analytics/              # Modül 7: Admin Paneli, Profil, Bildirim, İstatistikler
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
   - **İkincil & Rol Rotaları:** `/calendar`, `/assistant`, `/collections` (`Beğendiklerim`), `/analytics`, `/stylist`, `/moderator`, `/admin`.

---

## 6. Harici Servis Entegrasyon Kuralları

### 6.1. Cloudinary (Ücretsiz Katman — Kartsız Görsel Depolama)
- Fotoğraflar `image_picker` ile seçilirken istemci tarafında boyut/kalite sınırı uygulanır (`maxWidth: 1080`, `imageQuality: 80`).
- Yükleme işlemi **Unsigned Upload Preset** kullanılarak `POST https://api.cloudinary.com/v1_1/<cloud_name>/image/upload` adresine `multipart/form-data` ile yapılır.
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
