# VarDrop — Türkçe Dosya ve Klasör Haritası

> **Bu dosya ne işe yarar?**
> Proje kodları Flutter standartlarına uygun olarak İngilizce adlandırılmıştır. VS Code'da bu dosyayı **yan sekmede açık tutarak** hangi klasörün veya dosyanın Türkçe ne anlama geldiğini ve ne işe yaradığını 1 saniyede görebilir, sunumda rahatça anlatabilirsin.

---

## 1. Ana Klasörler ve Kök Dosyalar

| İngilizce Ad | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| `lib/` | **Uygulama Kodları** | VarDrop'un tüm ekranları, tasarımları ve iş mantığı (Flutter/Dart). |
| `docs/` | **PDD Dokümanları** | Hocanın istediği hiyerarşik Türkçe tasarım ve prompt belgeleri. |
| `test/` | **Otomatik Testler** | Uygulamanın doğru çalıştığını doğrulayan 22 birim/widget testi. |
| `android/` | **Android Ayarları** | Android telefon/emülatör derleme ve izin ayarları. |
| `web/` | **Web Ayarları** | Chrome tarayıcıda çalıştırmak için gerekli ayarlar. |
| `DevDocs_Media/` | **Tasarım Görselleri** | Arayüz tasarım akış görselleri. |
| `firestore.rules` | **Veritabanı Güvenlik Kuralları** | 4 rolün (`user`, `stylist`, `moderator`, `admin`) sunucu tarafı yetki kuralları. |
| `firestore.indexes.json` | **Veritabanı İndeksleri** | Firestore sorgularının hızlı çalışması için bileşik indeks tanımları. |
| `pubspec.yaml` | **Paket Listesi** | Projede kullanılan kütüphaneler (Firebase, Provider, GoRouter, Google Fonts vb.). |
| `README.md` | **Proje Tanıtımı** | GitHub ana sayfasında görünen genel proje özeti ve kurulum rehberi. |
| `DeveloperDocs.md` | **Geliştirici Dokümanı** | Mimari, ekranlar, kurulum ve sorun giderme rehberi. |
| `DOSYA_HARITASI.md` | **Dosya Haritası (Bu Dosya)** | Tüm İngilizce dosya ve klasörlerin Türkçe rehberi. |

---

## 2. Uygulama Başlangıcı ve Çekirdek (`lib/` ve `lib/core/`)

| Dosya Yolu | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| `lib/main.dart` | **Başlangıç Noktası** | Firebase'i başlatır ve VarDrop uygulamasını ekrana getirir. |
| `lib/app.dart` | **Ana Uygulama Çatısı** | Tüm Provider (durum yönetimi) sınıflarını ve temayı uygulamaya bağlar. |
| `lib/firebase_options.dart` | **Firebase Bağlantı Ayarları** | `vardrop-74854` Firebase projesinin otomatik bağlantı anahtarları. |
| `lib/core/constants/app_config.dart` | **Uygulama Ayarları** | Cloudinary ve Open-Meteo API ayar sabitleri. |
| `lib/core/constants/app_roles.dart` | **Kullanıcı Rolleri** | 4 rolün (`user`, `stylist`, `moderator`, `admin`) Türkçe adları ve yetki yardımcıları. |
| `lib/core/constants/firestore_paths.dart` | **Koleksiyon Adları** | 16 Firestore koleksiyonunun tek merkezden yönetilen isimleri. |
| `lib/core/constants/turkey_cities.dart` | **Türkiye Şehirleri** | Hava durumu için 81 ilin koordinat listesi. |
| `lib/core/router/app_router.dart` | **Sayfa Yönlendirme (Router)** | 18 ekran arasındaki geçişleri ve rol bazlı sayfa kilitlerini yönetir. |
| `lib/core/services/cloudinary_service.dart` | **Fotoğraf Yükleme Servisi** | Kıyafet/kombin fotoğraflarını Cloudinary'ye yükler. |
| `lib/core/services/weather_service.dart` | **Hava Durumu Servisi** | Open-Meteo'dan anlık sıcaklık ve yağış bilgisini çeker. |
| `lib/core/theme/app_theme.dart` | **Tasarım Sistemi (Minimalist Editoryal)** | Renk paleti (beyaz, stüdyo grisi, siyah, kırmızı vurgu) ve yazı tipleri (`Manrope`, `Fraunces`). |
| `lib/core/utils/error_mapper.dart` | **Hata Çevirici** | Firebase/ağ hatalarını anlaşılır Türkçe mesajlara çevirir. |
| `lib/core/utils/validators.dart` | **Form Doğrulayıcı** | E-posta, şifre ve zorunlu alan kontrolleri. |
| `lib/core/widgets/app_loading_view.dart` | **Yükleniyor Ekranı** | Veri beklenirken gösterilen ortak yükleme bileşeni. |
| `lib/core/widgets/app_error_view.dart` | **Hata Ekranı** | Hata oluştuğunda "Tekrar Dene" butonlu ortak görünüm. |
| `lib/core/widgets/app_empty_view.dart` | **Boş Durum Ekranı** | Liste boşken yönlendirici butonla gösterilen ortak görünüm. |
| `lib/core/widgets/app_network_image.dart` | **İnternet Görsel Kutusu** | Fotoğrafları önbellekli ve hata korumalı gösterir. |
| `lib/core/widgets/role_guard.dart` | **Rol Koruyucu** | Yetkisiz kullanıcıların özel buton/panelleri görmesini engeller. |
| `lib/core/widgets/whering_bottom_nav.dart` | **Alt Menü Çubuğu** | 5 sekmeli alt bar: *Keşfet · Takvim · Stil · Stüdyo · Dolabım*. |

---

## 3. Özellik Modülleri (`lib/features/`)

### Modül 1: `auth/` — Kimlik Doğrulama ve Giriş
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| `models/user_model.dart` | Kullanıcı Modeli | Kullanıcının ad, e-posta, rol, şehir ve aktiflik bilgisi. |
| `data/auth_repository.dart` | Giriş Veritabanı Servisi | Firebase Auth ve `users` koleksiyonu işlemleri. |
| `providers/auth_provider.dart` | Oturum Yöneticisi | Giriş/kayıt/çıkış ve aktif kullanıcı durumunu tutar. |
| `presentation/screens/splash_screen.dart` | **Açılış Ekranı** | Oturumu kontrol edip doğru sayfaya yönlendirir. |
| `presentation/screens/login_screen.dart` | **Giriş Ekranı** | E-posta ve şifre ile giriş. |
| `presentation/screens/register_screen.dart` | **Kayıt Ekranı** | Yeni hesap oluşturma (varsayılan rol: `user`). |
| `presentation/screens/onboarding_screen.dart` | **Hoş Geldin / Tanıtım** | İlk girişte şehir ve temel tercihleri alır. |
| `presentation/screens/account_disabled_screen.dart` | **Askıya Alınan Hesap** | Yönetici tarafından pasife alınan hesap uyarısı. |

### Modül 2: `wardrobe/` — Dolabım (İnteraktif Gardırop)
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| `models/catalog_models.dart` | Katalog Modelleri | Kategori, renk ve gidilecek yer (ortam) tanımları. |
| `models/wardrobe_item_model.dart` | Kıyafet Modeli | Kıyafetin fotoğrafı, kategorisi, rengi, fiyatı, giyilme sayısı ve parça başı maliyeti (CPW). |
| `data/catalog_repository.dart` | Katalog Servisi | `categories`, `colors`, `occasions` koleksiyonlarını okur. |
| `data/wardrobe_repository.dart` | Gardırop Servisi | Kıyafet ekleme, düzenleme, silme ve "Bugün Giydim" (`wear_logs`) kaydı. |
| `providers/catalog_provider.dart` | Katalog Yöneticisi | Filtre ve formlardaki kategori/renk/ortam listelerini yönetir. |
| `providers/wardrobe_provider.dart` | Gardırop Yöneticisi | Kıyafet listesi, arama, mevsim/renk/kategori filtresi ve arşivleme. |
| `presentation/screens/wardrobe_screen.dart` | **Dolabım Ana Ekranı** | 3/2 sütunlu minimalist gardırop ızgarası ve çoklu filtreler. |
| `presentation/screens/wardrobe_item_form_screen.dart` | **Kıyafet Ekle / Düzenle** | Fotoğraf yükleme, kategori, renk, mevsim, fiyat ve alışveriş linki formu. |
| `presentation/screens/wardrobe_item_detail_screen.dart` | **Kıyafet Detay Ekranı** | "Bugün Giydim", giyilme istatistiği, klasöre kaydetme, arşivleme ve silme. |
| `presentation/widgets/wardrobe_filter_sheet.dart` | Filtre Çekmecesi | Kategori, renk, mevsim ve arşiv filtreleme alt penceresi. |
| `presentation/widgets/wardrobe_item_card.dart` | Kıyafet Kartı | 2 sütunlu ızgaradaki tekil kıyafet kutusu. |
| `presentation/widgets/wardrobe_profile_header.dart` | Profil Üst Başlığı | Kullanıcı adı, toplam parça sayısı ve istatistik/koleksiyon kısayolları. |

### Modül 3: `outfits/` — Kombin Stüdyosu, Bugün Ne Giysem & Takvim
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| `models/outfit_model.dart` | Kombin Modeli | Üst, alt, dış giyim ve ayakkabı parçalarından oluşan kombin. |
| `models/outfit_schedule_model.dart` | Takvim Planı Modeli | Belirli bir tarihe atanmış kombin kaydı. |
| `data/outfit_repository.dart` | Kombin & Takvim Servisi | `outfits` ve `outfit_schedules` Firestore işlemleri. |
| `providers/outfit_provider.dart` | Kombin Yöneticisi | Hava durumu + gidilecek yere göre akıllı kombin öneri motoru. |
| `presentation/screens/studio_screen.dart` | **Kombin Stüdyosu** | 3 sekmeli ana ekran (*Beni Giydir*, *Bugün Ne Giysem?*, *Kayıtlı Kombinler*). |
| `presentation/screens/calendar_screen.dart` | **Kombin Takvimi** | 7 günlük hızlı şerit ve aylık kombin planlayıcı. |
| `presentation/widgets/dress_me_tab.dart` | Beni Giydir (Swipe/Zar) | Parça sabitleme (Pin) ve zarla rastgele kombin oluşturma sekmesi. |
| `presentation/widgets/today_suggestion_tab.dart` | Bugün Ne Giysem? | Canlı hava durumu + gidilecek ortama göre anlık kombin önerisi. |
| `presentation/widgets/saved_outfits_tab.dart` | Kayıtlı Kombinlerim | Kaydedilen kombinleri listeleme, takvime veya klasöre ekleme. |

### Modül 4: `discover/` — Keşfet, Beğeniler ve Klasörler
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| `models/discover_models.dart` | Keşfet & Klasör Modelleri | Keşfet gönderisi, kombin parçaları, beğeni ve klasör/bavul listesi modelleri. |
| `data/discover_repository.dart` | Keşfet Veritabanı Servisi | `discover_posts`, `post_likes`, `saved_collections` işlemleri. |
| `providers/discover_provider.dart` | Keşfet Yöneticisi | Keşfet akışı, beğenme ve **"Dolabımda Benzeri Var mı?"** eşleştirme motoru. |
| `presentation/screens/discover_screen.dart` | **Keşfet Ekranı** | Asimetrik ızgara tarzı onaylı kombin akışı, beğenme ve parça inceleme. |
| `presentation/screens/collections_screen.dart` | **Beğendiklerim ve Koleksiyonlar** | Beğenilen kombinler ve kaydedilen koleksiyonlar ekranı. |
| `presentation/widgets/outfit_breakdown_sheet.dart` | Parçaları Gör Çekmecesi | Kombindeki parçaları listeler, dolaptaki benzerini gösterir ve "Ürüne Git" linkini açar. |
| `presentation/widgets/save_to_collection_sheet.dart` | Klasöre Kaydet Çekmecesi | Kıyafeti, kombini veya keşfet gönderisini istediğin klasöre ekler. |

### Modül 5: `style_assistant/` — Stil Asistanı ve Renk Uyumu
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| `models/style_request_model.dart` | Stil Sorusu Modeli | Kullanıcının sorusu ve stil danışmanının cevabı. |
| `data/style_request_repository.dart` | Stil Sorusu Servisi | `style_requests` Firestore işlemleri. |
| `providers/style_assistant_provider.dart` | Renk Uyumu Motoru | Kural tabanlı renk uyumu skoru ve dolaptan tamamlayıcı parça önerisi. |
| `presentation/screens/style_assistant_screen.dart` | **Stil Asistanı Ekranı** | *Renk Uyumu* ve *Stil Danışmanına Sor* sekmeleri. |
| `presentation/widgets/color_harmony_tab.dart` | Renk Uyumu Sekmesi | Seçilen parçaya uyumlu renkleri ve dolaptaki eşleşmeleri gösterir. |
| `presentation/widgets/style_requests_tab.dart` | Stil Soruları Sekmesi | 1 soru - 1 stilist yanıtı kartları. |

### Modül 6: `moderation/` — Stilist Stüdyosu ve Moderatör Paneli
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| `models/content_report_model.dart` | Şikayet Modeli | Uygunsuz içerik rapor kaydı. |
| `data/moderation_repository.dart` | Moderasyon Servisi | Lookbook gönderme, onaylama/reddetme ve şikayet çözme işlemleri. |
| `providers/moderation_provider.dart` | Moderasyon Yöneticisi | Stilist ve moderatör ekranlarının canlı durum yönetimi. |
| `presentation/screens/stylist_studio_screen.dart` | **Stilist Stüdyosu** | Stilistlerin Keşfet'e Lookbook göndermesi ve gelen stil sorularını yanıtlaması. |
| `presentation/screens/moderator_panel_screen.dart` | **Moderatör Paneli** | Onay bekleyen gönderileri onaylama/reddetme ve şikayetleri yönetme. |
| `presentation/widgets/create_lookbook_sheet.dart` | Yeni Lookbook Formu | Stilistlerin parçalı ve ürün linkli kombin oluşturma penceresi. |

### Modül 7: `admin_analytics/` — Gardırop İstatistikleri, Profil & Yönetici Paneli
| Dosya | Türkçe Karşılığı | Ne İşe Yarar? |
|---|---|---|
| `models/analytics_summary.dart` | İstatistik Özeti | Toplam değer, parça başı maliyet (CPW), en çok/hiç giyilmeyenler ve renk dağılımı. |
| `models/notification_model.dart` | Bildirim Modeli | Uygulama içi bildirim kaydı. |
| `data/admin_analytics_repository.dart` | Yönetici Servisi | Rol değiştirme, hesap askıya alma, katalog ve örnek veri yükleme. |
| `providers/admin_analytics_provider.dart` | İstatistik & Admin Yöneticisi | İstatistik hesaplamaları, bildirimler ve yönetici işlemleri. |
| `presentation/screens/analytics_screen.dart` | **Gardırop İstatistikleri** | Halka grafik, kullanım oranı çubuğu ve parça başı maliyet analizi. |
| `presentation/screens/profile_notifications_screen.dart` | **Profil ve Bildirimler** | Profil düzenleme, şehir değiştirme, rol kısayolları ve bildirim listesi. |
| `presentation/screens/admin_panel_screen.dart` | **Yönetici (Admin) Paneli** | Kullanıcı rolü atama, hesap açma/kapatma ve tek tıkla örnek veri yükleme. |

---

## 4. 16 Firestore Koleksiyonu — İngilizce / Türkçe Sözlük

| Koleksiyon Adı | Türkçe Karşılığı |
|---|---|
| `users` | Kullanıcılar ve rolleri |
| `categories` | Kıyafet kategorileri |
| `colors` | Renk kataloğu |
| `occasions` | Gidilecek yerler / ortamlar |
| `wardrobe_items` | Dolaptaki kıyafetler |
| `wear_logs` | "Bugün Giydim" kayıtları |
| `outfits` | Kaydedilen kombinler |
| `outfit_schedules` | Takvime planlanan kombinler |
| `discover_posts` | Keşfet gönderileri (Lookbook) |
| `discover_post_items` | Keşfet kombinindeki parçalar ve ürün linkleri |
| `post_likes` | Beğeniler (*Beğendiklerim*) |
| `saved_collections` | Özel klasörler ve Bavul Listeleri |
| `saved_collection_items` | Klasörlerin içindeki kayıtlı öğeler |
| `style_requests` | Stil danışmanı soru-cevap kayıtları |
| `content_reports` | Moderatöre giden içerik şikayetleri |
| `notifications` | Kullanıcı bildirimleri |
