# VarDrop — Güncel Türkçe Dosya ve Klasör Haritası

> **Bu dosya ne işe yarar?**
> Proje kodları Flutter standartlarına uygun olarak İngilizce adlandırılmıştır. Bu rehber diskteki **79 `lib/` dosyası** (`3` kök + `18` `core/` + `58` `features/`), **49 `docs/` PDD dokümanı**, **11 `test/` dosyası (`31` otomatik test)**, **97 yerel görsel (`assets/`)** ve **2 `tool/` scripti** ile birebir senkrondur. Android Studio veya VS Code'da yan sekmede açık tutarak hangi dosyanın ne işe yaradığını 1 saniyede görebilirsin.

---

## 1. Ana Klasörler ve Kök Dosyalar

| Klasör / Dosya | Türkçe Karşılığı | İçerik & Ne İşe Yarar? |
|---|---|---|
| [`lib/`](lib/) | **Uygulama Kodları** | Toplam **79 Dart dosyası**: kök (`3`) + `core/` (`18`) + `features/` (`58`). |
| [`docs/`](docs/README.md) | **PDD Dokümantasyon Merkezi** | Toplam **49 Markdown dosyası**: ana prompt, izlenebilirlik matrisi, 7 çekirdek belge, 7 modül (`× 5`) ve 4 revizyon kaydı. |
| [`test/`](test/) | **Otomatik Testler** | Toplam **11 test dosyası / 31 test** (`AC-x.y` kabul kriterlerine bağlı). |
| [`assets/`](assets/) | **Yerel Görsel Varlıklar** | Toplam **97 görsel**: `branding/` (`1`), `wardrobe/women/` (`39`), `wardrobe/men/` (`23`), `discover/` (`34`). |
| [`tool/`](tool/) | **Veri Tohumlama (Seed) Scriptleri** | Toplam **2 script**: canlı Firestore için demo hesap ve Keşfet galerisi yükleyicileri. |
| [`android/`](android/) | **Android Yapılandırması** | Özel **`VARDROP`** adaptive/legacy ikonu (`#222222`), açılış ekranı (splash) ve ağ/izin ayarları. |
| [`ios/`](ios/) | **iOS Yapılandırması** | iOS derleme ayarları. |
| [`DevDocs_Media/`](DevDocs_Media/) | **Tasarım Akış Görselleri** | Geliştirici dokümantasyonunda kullanılan arşivlenmiş arayüz görselleri. |
| [`firestore.rules`](firestore.rules) | **Veritabanı Güvenlik Kuralları** | **16 koleksiyon** ve **4 rol** (`user`, `stylist`, `moderator`, `admin`) için sunucu tarafı yetki kuralları. |
| [`firestore.indexes.json`](firestore.indexes.json) | **Veritabanı İndeksleri** | Firestore bileşik sorgularının hızlı çalışması için indeks tanımları. |
| [`pubspec.yaml`](pubspec.yaml) | **Paket & Asset Listesi** | Bağımlılıklar (`firebase_*`, `provider`, `go_router`, `fl_chart`, `flutter_localizations` vb.) ve `assets/` tanımları. |
| [`README.md`](README.md) | **Proje Tanıtımı** | GitHub ana sayfasında görünen genel proje özeti, teknoloji yığını ve yol haritası. |
| [`DeveloperDocs.md`](DeveloperDocs.md) | **Geliştirici Dokümanı** | Mimari, ekranlar, API yüzeyi, testler ve sorun giderme rehberi. |
| [`DOSYA_HARITASI.md`](DOSYA_HARITASI.md) | **Dosya Haritası (Bu Dosya)** | Projedeki tüm klasör ve dosyaların güncel Türkçe rehberi. |

---

## 2. `lib/` — Kök Giriş Dosyaları (3 Dosya)

| Dosya Yolu | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`lib/main.dart`](lib/main.dart) | **Başlangıç Noktası** | `Firebase.apps.isEmpty` korumasıyla Firebase'i başlatır ve `VarDropApp` uygulamasını ayağa kaldırır. |
| [`lib/app.dart`](lib/app.dart) | **Ana Uygulama Çatısı** | Tüm `Provider` durum yöneticilerini, `Locale('tr', 'TR')` yerelleştirmesini, temayı ve `GoRouter`'ı bağlar. |
| [`lib/firebase_options.dart`](lib/firebase_options.dart) | **Firebase Bağlantı Ayarları** | `vardrop-74854` Firebase projesinin otomatik bağlantı yapılandırması. |

---

## 3. `lib/core/` — Çekirdek Altyapı (18 Dosya)

Tüm modüllerin ortaklaşa kullandığı sabitler, yönlendirme, servisler, tema, yardımcılar ve ortak widget'lar bu blokta toplanır.

### 3.1. `lib/core/constants/` (4 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`app_config.dart`](lib/core/constants/app_config.dart) | Uygulama Ayarları | Cloudinary ve dış servis yapılandırma sabitleri. |
| [`app_roles.dart`](lib/core/constants/app_roles.dart) | Kullanıcı Rolleri | 4 rolün (`user`, `stylist`, `moderator`, `admin`) Türkçe adları ve yetki yardımcıları. |
| [`firestore_paths.dart`](lib/core/constants/firestore_paths.dart) | Koleksiyon Adları | 16 Firestore koleksiyonunun tek merkezden yönetilen isim sabitleri. |
| [`turkey_cities.dart`](lib/core/constants/turkey_cities.dart) | Türkiye Şehirleri (81 İl) | **81 ilin tamamı** (Malatya dâhil), koordinatlar ve Türkçe karakter duyarsız arama normalizasyonu. |

### 3.2. `lib/core/router/` (1 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`app_router.dart`](lib/core/router/app_router.dart) | Sayfa Yönlendirme (`GoRouter`) | 4 alt sekme (`Dolabım · Kombinler · Keşfet · Profil`) ve özel rol çalışma alanları (`/stylist`, `/moderator`, `/admin`) için yönlendirme & erişim koruması. |

### 3.3. `lib/core/services/` (2 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`cloudinary_service.dart`](lib/core/services/cloudinary_service.dart) | Fotoğraf Yükleme Servisi | Kıyafet/kombin fotoğraflarını Cloudinary'ye sıkıştırarak yükler (tanımlı değilse yerel fallback çalışır). |
| [`weather_service.dart`](lib/core/services/weather_service.dart) | Konum & Hava Durumu Servisi | **GeoJS** otomatik IP konumu + **Open-Meteo** canlı sıcaklık ve yağış verisi (8 sn zaman aşımı + fallback). |

### 3.4. `lib/core/theme/` (1 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`app_theme.dart`](lib/core/theme/app_theme.dart) | Tasarım Sistemi (Minimalist Editoryal) | Renk token'ları (`#FFFFFF`, `#F4F4F4`, `#111111`, `#E50010`, `#E5E5E5`) ve tipografi (`Manrope`, `Fraunces`, `Space Mono`). |

### 3.5. `lib/core/utils/` (2 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`error_mapper.dart`](lib/core/utils/error_mapper.dart) | Hata Çevirici | Firebase, ağ ve SSL hatalarını anlaşılır Türkçe mesajlara çevirir. |
| [`validators.dart`](lib/core/utils/validators.dart) | Form Doğrulayıcı | Ad soyad, e-posta, şifre, şifre tekrar ve opsiyonel fiyat kontrolleri. |

### 3.6. `lib/core/widgets/` (8 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`app_empty_view.dart`](lib/core/widgets/app_empty_view.dart) | Boş Durum Ekranı | Liste boşken yönlendirici mesaj ve aksiyon butonu (CTA) gösteren ortak görünüm. |
| [`app_error_view.dart`](lib/core/widgets/app_error_view.dart) | Hata Ekranı | Hata oluştuğunda *"Tekrar Dene"* butonlu ortak görünüm. |
| [`app_loading_view.dart`](lib/core/widgets/app_loading_view.dart) | Yükleniyor Ekranı | Veri beklenirken gösterilen ortak yükleme bileşeni. |
| [`app_network_image.dart`](lib/core/widgets/app_network_image.dart) | Akıllı Görsel Bileşeni | Yerel `assets/` (`Image.asset`), galeriden `base64` (`Image.memory`) ve ağ URL'lerini (`CachedNetworkImage`) tek yerde gösterir. |
| [`pastel_backdrop.dart`](lib/core/widgets/pastel_backdrop.dart) | Sade Sayfa Zemini | Minimalist Editoryal saf beyaz (`#FFFFFF`) arka plan sarmalayıcısı. |
| [`role_guard.dart`](lib/core/widgets/role_guard.dart) | Rol Koruyucu | Yetkisiz rollerin özel buton veya panelleri görmesini engeller. |
| [`turkey_city_picker_sheet.dart`](lib/core/widgets/turkey_city_picker_sheet.dart) | 81 İl Seçici Pencere | Türkçe karakter duyarsız arama destekli alt çekmece şehir seçici. |
| [`whering_bottom_nav.dart`](lib/core/widgets/whering_bottom_nav.dart) | 4 Sekmeli Alt Menü Çubuğu | Standart kullanıcı alt barı: **Dolabım · Kombinler · Keşfet · Profil** (sekme geçişinde klavyeyi kapatır). |

---

## 4. `lib/features/` — 7 Özellik Modülü (58 Dosya)

Her özellik modülü kendi içinde tutarlı **Feature-First** katman yapısını izler: `models/` (veri modeli) → `data/` (Firestore deposu) → `providers/` (durum ve iş mantığı) → `presentation/screens/` & `widgets/` (arayüz).

### 4.1. `auth/` — Kimlik Doğrulama ve İlk Kurulum (8 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`models/user_model.dart`](lib/features/auth/models/user_model.dart) | Kullanıcı Modeli | Ad, e-posta, rol, şehir, stil etiketleri ve aktiflik durumu (`toCreateFirestoreMap` ile rol yükseltme engeli). |
| [`data/auth_repository.dart`](lib/features/auth/data/auth_repository.dart) | Giriş Veritabanı Servisi | Firebase Auth ve `users/{uid}` koleksiyonu okuma/yazma işlemleri. |
| [`providers/auth_provider.dart`](lib/features/auth/providers/auth_provider.dart) | Oturum Yöneticisi | Giriş, kayıt, profil güncelleme, çıkış ve aktif rol bilgisini tutar. |
| [`presentation/screens/splash_screen.dart`](lib/features/auth/presentation/screens/splash_screen.dart) | **Açılış Ekranı** | Oturumu ve rolü kontrol edip doğru çalışma alanına yönlendirir. |
| [`presentation/screens/login_screen.dart`](lib/features/auth/presentation/screens/login_screen.dart) | **Giriş Ekranı** | E-posta/şifre formu ve **11 hazır çoklu-rol test hesabı** açılır liste çekmecesi (`DraggableScrollableSheet`). |
| [`presentation/screens/register_screen.dart`](lib/features/auth/presentation/screens/register_screen.dart) | **Kayıt Ekranı** | Yeni hesap oluşturma (varsayılan rol: `user`, `isActive: true`). |
| [`presentation/screens/onboarding_screen.dart`](lib/features/auth/presentation/screens/onboarding_screen.dart) | **İlk Stil Profili** | İlk girişte 81 il aramalı şehir seçici ve 1–3 stil etiketi tercihi. |
| [`presentation/screens/account_disabled_screen.dart`](lib/features/auth/presentation/screens/account_disabled_screen.dart) | **Askıya Alınan Hesap** | `isActive == false` hesaplar için bilgilendirme ve çıkış ekranı. |

### 4.2. `wardrobe/` — Dolabım (İnteraktif Dijital Gardırop, 12 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`models/catalog_models.dart`](lib/features/wardrobe/models/catalog_models.dart) | Katalog Modelleri | Kategori, renk ve gidilecek yer (ortam) tanımları ile varsayılan katalog verileri. |
| [`models/wardrobe_item_model.dart`](lib/features/wardrobe/models/wardrobe_item_model.dart) | Kıyafet Modeli | Fotoğraf, kategori, renk, mevsim, ortam, opsiyonel fiyat, giyilme sayısı ve parça başı maliyet (`CPW`). |
| [`data/catalog_repository.dart`](lib/features/wardrobe/data/catalog_repository.dart) | Katalog Servisi | `categories`, `colors` ve `occasions` koleksiyonlarını okur. |
| [`data/wardrobe_repository.dart`](lib/features/wardrobe/data/wardrobe_repository.dart) | Gardırop Servisi | Kıyafet CRUD işlemleri ve atomik *"Bugün Giydim"* (`wear_logs`) kaydı. |
| [`providers/catalog_provider.dart`](lib/features/wardrobe/providers/catalog_provider.dart) | Katalog Yöneticisi | Filtre ve formlardaki kategori/renk/ortam listelerini yönetir. |
| [`providers/wardrobe_provider.dart`](lib/features/wardrobe/providers/wardrobe_provider.dart) | Gardırop Yöneticisi | Arama, **çoklu seçimli (`Set<String>`)** filtreleme, favori ve arşiv yönetimi. |
| [`presentation/screens/wardrobe_screen.dart`](lib/features/wardrobe/presentation/screens/wardrobe_screen.dart) | **Dolabım Ana Ekranı** | Tek satır üst bar (solda `VARDROP` + hava durumu, sağda `İstatistiklerim · Stil · Takvim`), 3/2 sütunlu ızgara ve katlanabilir `Arşivlenenler (N)`. |
| [`presentation/screens/wardrobe_item_form_screen.dart`](lib/features/wardrobe/presentation/screens/wardrobe_item_form_screen.dart) | **Kıyafet Ekle / Düzenle** | Galeri (`base64` fallback), kamera, Cloudinary veya URL ile fotoğraf ve parça detay formu. |
| [`presentation/screens/wardrobe_item_detail_screen.dart`](lib/features/wardrobe/presentation/screens/wardrobe_item_detail_screen.dart) | **Kıyafet Detay Ekranı** | *"Bugün Giydim"*, giyilme sayısı, `₺ / giyim` maliyeti, arşivleme, düzenleme ve silme. |
| [`presentation/widgets/wardrobe_filter_sheet.dart`](lib/features/wardrobe/presentation/widgets/wardrobe_filter_sheet.dart) | Çoklu Filtre Çekmecesi | Kategori, mevsim, ortam, renk (çoklu seçim) ve favori filtreleme alt penceresi. |
| [`presentation/widgets/wardrobe_item_card.dart`](lib/features/wardrobe/presentation/widgets/wardrobe_item_card.dart) | Kıyafet Kartı | Izgaradaki `#F4F4F4` stüdyo grisi tekil kıyafet kutusu (`BoxFit.contain`). |
| [`presentation/widgets/wardrobe_profile_header.dart`](lib/features/wardrobe/presentation/widgets/wardrobe_profile_header.dart) | Dolap Üst Başlık Bileşeni | Yardımcı profil üst başlık widget'ı. |

### 4.3. `outfits/` — Kombin Stüdyosu, Öneri & Takvim (11 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`models/outfit_model.dart`](lib/features/outfits/models/outfit_model.dart) | Kombin Modeli | Üst, alt, dış giyim ve ayakkabı parçalarından oluşan kombin kaydı. |
| [`models/outfit_schedule_model.dart`](lib/features/outfits/models/outfit_schedule_model.dart) | Takvim Planı Modeli | Belirli bir tarihe atanmış kombin ve *"Giyildi"* durumu. |
| [`data/outfit_repository.dart`](lib/features/outfits/data/outfit_repository.dart) | Kombin & Takvim Servisi | `outfits` ve `outfit_schedules` Firestore işlemleri. |
| [`providers/outfit_provider.dart`](lib/features/outfits/providers/outfit_provider.dart) | Kombin Yöneticisi | GeoJS + Open-Meteo hava durumu ve gidilecek yere göre akıllı kombin öneri motoru. |
| [`presentation/screens/studio_screen.dart`](lib/features/outfits/presentation/screens/studio_screen.dart) | **Kombinler Ekranı** | 4 sekmeli ana stüdyo: **Kayıtlılar · Öneri · Beni Giydir · Takvim**. |
| [`presentation/screens/calendar_screen.dart`](lib/features/outfits/presentation/screens/calendar_screen.dart) | **Kombin Takvimi** | Haftalık 7 günlük hızlı şerit ve aylık kombin planlayıcı. |
| [`presentation/widgets/saved_outfits_tab.dart`](lib/features/outfits/presentation/widgets/saved_outfits_tab.dart) | Kayıtlılar Sekmesi | Kaydedilen kombinleri 2×2 flat-lay kolaj kartları ve `+ Kombin Oluştur` ile listeler. |
| [`presentation/widgets/today_suggestion_tab.dart`](lib/features/outfits/presentation/widgets/today_suggestion_tab.dart) | Öneri Sekmesi | Canlı hava durumu + gidilecek ortama göre anlık kombin önerisi. |
| [`presentation/widgets/dress_me_tab.dart`](lib/features/outfits/presentation/widgets/dress_me_tab.dart) | Beni Giydir (Swipe/Zar) | `< >` oklarla katman kaydırma, sabitleme (Pin) ve karıştırarak kombin oluşturma. |
| [`presentation/widgets/manual_outfit_picker_sheet.dart`](lib/features/outfits/presentation/widgets/manual_outfit_picker_sheet.dart) | Doğrudan Parça Seçici | Tek adımda dolaptan çoklu parça seçip kombin kaydetme veya takvime planlama penceresi. |
| [`presentation/widgets/outfit_collage_preview.dart`](lib/features/outfits/presentation/widgets/outfit_collage_preview.dart) | Flat-Lay Kolaj & Detay | 2×2 kombin kolaj önizleme kartı (`OutfitCollagePreview`) ve tam detay çekmecesi (`OutfitDetailSheet`). |

### 4.4. `discover/` — Keşfet Akışı ve Beğendiklerim (7 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`models/discover_models.dart`](lib/features/discover/models/discover_models.dart) | Keşfet & Koleksiyon Modelleri | Keşfet gönderisi, parça kırılımı, beğeni ve koleksiyon modelleri. |
| [`data/discover_repository.dart`](lib/features/discover/data/discover_repository.dart) | Keşfet Veritabanı Servisi | `discover_posts`, `discover_post_items`, `post_likes`, `saved_collections` ve parça kırılım kontrolü. |
| [`providers/discover_provider.dart`](lib/features/discover/providers/discover_provider.dart) | Keşfet Yöneticisi | Akış filtreleme, beğeni, `👎` (`low_quality`) geri bildirim ve **"Dolabımda Benzeri Var mı?"** eşleştirme motoru. |
| [`presentation/screens/discover_screen.dart`](lib/features/discover/presentation/screens/discover_screen.dart) | **Keşfet Ekranı** | 40 onaylı kombinlik asimetrik ızgara, ortam filtreleri, kalp, `👎`, `⚠️` şikayet ve *Parçaları Gör*. |
| [`presentation/screens/collections_screen.dart`](lib/features/discover/presentation/screens/collections_screen.dart) | **Beğendiklerim Galerisi** | Beğenilen kombinlerin sade 2 sütunlu galerisi ve *Parçayı Ara* aksiyonu. |
| [`presentation/widgets/outfit_breakdown_sheet.dart`](lib/features/discover/presentation/widgets/outfit_breakdown_sheet.dart) | Parçaları Gör Çekmecesi | Kombindeki parçaları listeler, dolaptaki benzerini (`exact`/`similar`/`none`) gösterir ve ürün linkini açar. |
| [`presentation/widgets/save_to_collection_sheet.dart`](lib/features/discover/presentation/widgets/save_to_collection_sheet.dart) | Koleksiyona Kaydet Çekmecesi | Gönderi veya parçayı kaydedilen koleksiyona bağlayan alt pencere. |

### 4.5. `style_assistant/` — Stil Asistanı ve Renk Uyumu (6 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`models/style_request_model.dart`](lib/features/style_assistant/models/style_request_model.dart) | Stil Sorusu Modeli | Soru, yanıt, eklenen parçalar (`attachedItems`) ve stilist önerileri (`recommendedItems`). |
| [`data/style_request_repository.dart`](lib/features/style_assistant/data/style_request_repository.dart) | Stil Sorusu Servisi | `style_requests` Firestore okuma/yazma işlemleri. |
| [`providers/style_assistant_provider.dart`](lib/features/style_assistant/providers/style_assistant_provider.dart) | Renk Uyumu Motoru | Kural tabanlı renk paleti önerisi ve dolaptan tamamlayıcı parça eşleştirme. |
| [`presentation/screens/style_assistant_screen.dart`](lib/features/style_assistant/presentation/screens/style_assistant_screen.dart) | **Stil Asistanı Ekranı** | *Renk Uyumu* ve *Stil Danışmanına Sor* sekmelerini barındırır. |
| [`presentation/widgets/color_harmony_tab.dart`](lib/features/style_assistant/presentation/widgets/color_harmony_tab.dart) | Renk Uyumu Sekmesi | Tek satır renk filtresi ve çoklu parça seçerek doğrudan kombin oluşturma. |
| [`presentation/widgets/style_requests_tab.dart`](lib/features/style_assistant/presentation/widgets/style_requests_tab.dart) | Danışmana Sor Sekmesi | 1–5 fotoğraflı stil sorusu gönderme ve açılır-kapanır kompakt yanıt kartları (`ExpansionTile`). |

### 4.6. `moderation/` — Stilist Stüdyosu ve Moderatör Paneli (7 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`models/content_report_model.dart`](lib/features/moderation/models/content_report_model.dart) | Şikayet Modeli | İçerik şikayet kaydı (`low_quality` → *Olumsuz Geri Bildirim (👎)* dâhil). |
| [`models/stylist_studio_catalog.dart`](lib/features/moderation/models/stylist_studio_catalog.dart) | Stilist Stüdyo Kataloğu | Stil danışmanının soru yanıtlarken kullandığı **8 kategorili** görsel gardırop kataloğu. |
| [`data/moderation_repository.dart`](lib/features/moderation/data/moderation_repository.dart) | Moderasyon Servisi | Lookbook gönderme, onay/reddetme, atomik soru yanıtlama (`WriteBatch`) ve şikayet çözme. |
| [`providers/moderation_provider.dart`](lib/features/moderation/providers/moderation_provider.dart) | Moderasyon Yöneticisi | Stilist ve moderatör çalışma alanlarının durum yönetimi ve RBAC kontratı. |
| [`presentation/screens/stylist_studio_screen.dart`](lib/features/moderation/presentation/screens/stylist_studio_screen.dart) | **Stilist Stüdyosu (`/stylist`)** | `stylist` özel alanı: **Sorular · Gardırop · Paylaşımlar**, `Parça Öner & Yanıtla` ve `Çıkış Yap`. |
| [`presentation/screens/moderator_panel_screen.dart`](lib/features/moderation/presentation/screens/moderator_panel_screen.dart) | **Moderatör Paneli (`/moderator`)** | `moderator` özel alanı: **Onay Kuyruğu · Şikayetler**, opsiyonel red notu diyaloğu ve `Çıkış Yap`. |
| [`presentation/widgets/create_lookbook_sheet.dart`](lib/features/moderation/presentation/widgets/create_lookbook_sheet.dart) | Yeni Lookbook Formu | Parçalı ve opsiyonel ürün linkli Keşfet kombini oluşturma penceresi. |

### 4.7. `admin_analytics/` — Analitik, Profil ve Yönetici Paneli (7 Dosya)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| [`models/analytics_summary.dart`](lib/features/admin_analytics/models/analytics_summary.dart) | İstatistik Özeti Modeli | Kullanım oranı, toplam gardırop değeri, ort. `CPW`, en çok/hiç giyilmeyenler ve kategori dağılımı. |
| [`models/notification_model.dart`](lib/features/admin_analytics/models/notification_model.dart) | Bildirim Modeli | Uygulama içi bildirim kaydı (`style_answered`, `post_approved`, `post_hidden` vb.). |
| [`data/admin_analytics_repository.dart`](lib/features/admin_analytics/data/admin_analytics_repository.dart) | Yönetici & Bildirim Servisi | Kullanıcı rol/aktiflik yönetimi, katalog CRUD ve bildirim işlemleri. |
| [`providers/admin_analytics_provider.dart`](lib/features/admin_analytics/providers/admin_analytics_provider.dart) | İstatistik & Admin Yöneticisi | Analitik hesaplamaları, bildirim sayacı ve yönetici işlemleri. |
| [`presentation/screens/analytics_screen.dart`](lib/features/admin_analytics/presentation/screens/analytics_screen.dart) | **Gardırop İstatistikleri (`/analytics`)** | `fl_chart` halka grafiği, kullanım oranı çubuğu ve parça başı maliyet (`CPW`) kartları. |
| [`presentation/screens/profile_notifications_screen.dart`](lib/features/admin_analytics/presentation/screens/profile_notifications_screen.dart) | **Profil & Bildirimler (`/profile`)** | **Hesabım · Bildirimler (N)** sekmeleri, tek harfli siyah avatar, 3 metrik ve açılır `Profili Düzenle` çekmecesi (81 il). |
| [`presentation/screens/admin_panel_screen.dart`](lib/features/admin_analytics/presentation/screens/admin_panel_screen.dart) | **Yönetici Paneli (`/admin`)** | `admin` özel alanı: **Sistem Özeti · Kullanıcılar · Kataloglar**, rol/askı yönetimi ve sağ üstte `⊞` panel geçiş menüsü. |

---

## 5. `docs/` — PDD Dokümantasyon Merkezi (49 Dosya)

| Konum | Dosya Sayısı | İçerik |
|---|---:|---|
| [`docs/README.md`](docs/README.md) | 1 | PDD çalışma prensibi, klasör ağacı ve dokümantasyon durum tablosu. |
| [`docs/00-master-prompt.md`](docs/00-master-prompt.md) | 1 | Tüm projeyi yöneten ana orkestrasyon promptu ve güncel kaynak önceliği. |
| [`docs/traceability.md`](docs/traceability.md) | 1 | **29 Prompt (`P-0.1`–`P-7.4`) → Kod → 31 Test (`AC-x.y`)** izlenebilirlik matrisi. |
| `docs/01-core/` | 7 | `01-project-overview`, `02-architecture-rules`, `03-database-schema`, `04-auth-and-roles`, `05-ui-ux-design-system`, [`06-functional-requirements`](docs/01-core/06-functional-requirements.md) (`FR-01`–`FR-24`), [`07-test-plan`](docs/01-core/07-test-plan.md). |
| `docs/02-modules/` | 35 | 7 modül klasörü (`01-auth-and-onboarding` .. `07-admin-and-analytics`); her birinde 5 standart dosya (`core.md`, `roles.md`, `logic.md`, `screens.md`, `prompt.md`). |
| `docs/03-changelog-prompts/` | 4 | `001` (tarihsel), `002` (tarihsel), [`003-minimalist-editorial-and-studio-assets.md`](docs/03-changelog-prompts/003-minimalist-editorial-and-studio-assets.md), [`004-ux-simplification-and-dedicated-role-workspaces.md`](docs/03-changelog-prompts/004-ux-simplification-and-dedicated-role-workspaces.md). |

---

## 6. `test/` (11 Dosya, 31 Test) ve `tool/` (2 Seed Scripti)

| Dosya | Tür | Ne Doğrular / Ne Yapar? |
|---|---|---|
| [`test/analytics_summary_test.dart`](test/analytics_summary_test.dart) | Test (1) | Kullanım oranı, toplam değer, ort. CPW, en çok/hiç giyilmeyenler hesabı. |
| [`test/color_harmony_test.dart`](test/color_harmony_test.dart) | Test (2) | Renk uyumu çipleri ve tamamlayıcı katman eşleştirme. |
| [`test/moderation_rules_contract_test.dart`](test/moderation_rules_contract_test.dart) | Test (1) | `stylist` → `pending`, `admin` → `approved` RBAC kontratı. |
| [`test/outfit_suggestion_test.dart`](test/outfit_suggestion_test.dart) | Test (2) | Hava durumuna göre otomatik dış giyim ekleme / çıkarma. |
| [`test/pastel_theme_test.dart`](test/pastel_theme_test.dart) | Test (3) | Minimalist Editoryal token'ları, `PastelBackdrop` ve 4 sekmeli `WheringBottomNav`. |
| [`test/role_routing_and_cities_test.dart`](test/role_routing_and_cities_test.dart) | Test (5) | 81 il Türkçe arama, 8 kategorili Stüdyo Kataloğu, çoklu fotoğraflı soru ve `low_quality` etiketi. |
| [`test/user_model_test.dart`](test/user_model_test.dart) | Test (3) | Varsayılan `user` rolü, rol yükseltme engeli ve `fromMap`. |
| [`test/validators_test.dart`](test/validators_test.dart) | Test (5) | Ad soyad, e-posta, şifre, şifre tekrar ve opsiyonel fiyat validasyonları. |
| [`test/wardrobe_item_model_test.dart`](test/wardrobe_item_model_test.dart) | Test (5) | `CPW` hesabı, çoklu seçimli filtreler (`Set<String>`) ve favori filtresi. |
| [`test/wardrobe_match_test.dart`](test/wardrobe_match_test.dart) | Test (3) | *"Dolabımda Benzeri Var mı?"* (`exact` / `similar` / `none`) eşleştirmesi. |
| [`test/widget_test.dart`](test/widget_test.dart) | Test (1) | Oturumsuz kullanıcının `LoginScreen` ekranına ve `11 Hazır Kullanıcı` butonuna düşmesi. |
| [`tool/seed_demo_data.mjs`](tool/seed_demo_data.mjs) | Seed Script | Test kullanıcıları, gardırop parçaları, kombinler ve başlangıç Keşfet verilerini Firestore'a yükler. |
| [`tool/seed_discover_gallery.mjs`](tool/seed_discover_gallery.mjs) | Seed Script | `assets/discover/look_01..34.jpg` görsellerini Keşfet akışına onaylı gönderi olarak yükler. |

---

## 7. 16 Cloud Firestore Koleksiyonu — İngilizce / Türkçe Sözlük

| # | Koleksiyon Adı | Türkçe Karşılığı |
|---:|---|---|
| 1 | `users` | Kullanıcılar, rolleri ve aktiflik durumları |
| 2 | `categories` | Kıyafet kategorileri |
| 3 | `colors` | Renk kataloğu |
| 4 | `occasions` | Gidilecek yerler / ortamlar |
| 5 | `wardrobe_items` | Dolaptaki kıyafetler |
| 6 | `wear_logs` | *"Bugün Giydim"* kayıtları |
| 7 | `outfits` | Kaydedilen kombinler |
| 8 | `outfit_schedules` | Takvime planlanan kombinler |
| 9 | `discover_posts` | Keşfet gönderileri (Lookbook) |
| 10 | `discover_post_items` | Keşfet kombinindeki parçalar ve ürün linkleri |
| 11 | `post_likes` | Beğeniler (*Beğendiklerim*) |
| 12 | `saved_collections` | Koleksiyon listeleri |
| 13 | `saved_collection_items` | Koleksiyon öğeleri |
| 14 | `style_requests` | Stil danışmanı soru-cevap kayıtları (`attachedItems`, `recommendedItems`) |
| 15 | `content_reports` | Moderatöre giden içerik şikayetleri (`low_quality` dâhil) |
| 16 | `notifications` | Uygulama içi kullanıcı bildirimleri |
