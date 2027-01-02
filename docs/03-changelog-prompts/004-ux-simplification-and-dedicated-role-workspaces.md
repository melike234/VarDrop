# Changelog Prompt 004 — Uçtan Uca UX Sadeleştirmesi, Flat-Lay Kolajlar, Otomatik Konum/Hava, 81 İl Seçici ve Özel Rol Çalışma Alanları

- **Tarih:** 2026-12-26
- **Kapsam:** `lib/core/router/app_router.dart`, `lib/core/constants/turkey_cities.dart`, `lib/widgets/turkey_city_picker_sheet.dart`, `lib/services/weather_service.dart`, `lib/widgets/app_network_image.dart`, `lib/models/{catalog_models,wardrobe_item_model}.dart`, `lib/repositories/{catalog,wardrobe}_repository.dart`, `lib/providers/{catalog,wardrobe}_provider.dart`, `lib/screens/wardrobe*.dart`, `lib/widgets/wardrobe*.dart`, `lib/models/outfit*.dart`, `lib/repositories/outfit_repository.dart`, `lib/providers/outfit_provider.dart`, `lib/screens/{studio,calendar}_screen.dart`, `lib/widgets/{dress_me_tab,today_suggestion_tab,saved_outfits_tab,manual_outfit_picker_sheet,outfit_collage_preview}.dart`, `lib/models/discover_models.dart`, `lib/repositories/discover_repository.dart`, `lib/providers/discover_provider.dart`, `lib/screens/{discover,collections}_screen.dart`, `lib/widgets/{outfit_breakdown_sheet,save_to_collection_sheet}.dart`, `lib/models/style_request_model.dart`, `lib/repositories/style_request_repository.dart`, `lib/providers/style_assistant_provider.dart`, `lib/screens/style_assistant_screen.dart`, `lib/widgets/{color_harmony_tab,style_requests_tab}.dart`, `lib/models/{content_report_model,stylist_studio_catalog}.dart`, `lib/repositories/moderation_repository.dart`, `lib/providers/moderation_provider.dart`, `lib/screens/{stylist_studio,moderator_panel}_screen.dart`, `lib/widgets/create_lookbook_sheet.dart`, `lib/models/{analytics_summary,notification_model}.dart`, `lib/repositories/admin_analytics_repository.dart`, `lib/providers/admin_analytics_provider.dart`, `lib/screens/{analytics,profile_notifications,admin_panel}_screen.dart`, `assets/discover/*`, `tool/seed_discover_gallery.mjs`, `test/role_routing_and_cities_test.dart`

> **Tekrarlanabilirlik Notu (Çoklu-AI Doğrulama Standardı):** Bu dokümandaki her prompt, `00-master-prompt.md` + `01-core/*` + `02-modules/*` + `003-minimalist-editorial-and-studio-assets.md` üzerine uygulandığında başka bir yapay zekâ modelinin bire bir aynı ekran düzenini, sekme hiyerarşisini ve rol akışlarını üretmesi için kesin ve yoruma kapalı yazılmıştır.

---

## Promptlar

### P-0.5 – 81 İl Aramalı Şehir Seçici, Otomatik Konum/Hava ve Galeriden Doğrudan Fotoğraf Desteği
```text
1. lib/core/constants/turkey_cities.dart içinde Türkiye'nin 81 ilini (Adana -> Zonguldak) alfabetik
   ve gerçek enlem/boylam koordinatlarıyla tanımla (Malatya dahil) ve Türkçe karakter toleranslı
   normalizeForSearch() yardımcı fonksiyonunu ekle.
2. lib/widgets/turkey_city_picker_sheet.dart altında aramalı şehir seçici Bottom Sheet
   (useRootNavigator: true) oluştur; hem OnboardingScreen hem ProfileNotificationsScreen >
   Profili Düzenle içinde Dropdown yerine bu aramalı seçiciyi kullan.
3. lib/services/weather_service.dart içine GeoJS (https://get.geojs.io/v1/ip/geo.json, UTF-8)
   ile otomatik şehir/koordinat algılayan detectCurrentLocation() ve fetchAutoWeather() ekle;
   OutfitProvider.refreshWeather() varsayılan olarak konumu otomatik algılayıp Open-Meteo'dan
   canlı sıcaklık çeksin (ağ yoksa profildeki yedek şehre düşsün).
4. AppNetworkImage içine data:image/ (Image.memory + base64Decode) desteği ekle;
   WardrobeItemFormScreen ve CreateLookbookSheet içinde Cloudinary yapılandırılmamışsa galeriden
   seçilen sıkıştırılmış (maxWidth: 720, imageQuality: 78) fotoğrafı doğrudan data URI olarak kaydet.
5. Tüm showModalBottomSheet çağrılarına useRootNavigator: true ekle (alt navigasyon çubuğunun
   arkasında kesilmeyi engelle).
```

### P-2.4 – Sade Dolabım Izgarası, Çoklu Filtreleme ve Katlanabilir Arşivlenenler
```text
1. WardrobeScreen (Dolabım) ekranındaki ara PARÇALAR | KOMBİNLER | KLASÖRLER sekme çubuğunu kaldır:
   Dolabım açıldığında doğrudan üst bar (VARDROP + canlı sıcaklık hapı + İstatistik + 'Stil' hap
   butonu + Takvim), arama, 2/3 sütun geçişi, filtre butonu ve kıyafet ızgarası gelsin.
2. WardrobeItemCard içindeki görselleri BoxFit.contain ve #F4F4F4 zeminle göster (kıyafet kırpılmasın).
3. WardrobeProvider ve WardrobeFilterSheet'i çoklu seçimli (Set<String>) yap: kullanıcı Kategori,
   Mevsim, Gidilecek Yer ve Renk gruplarında birden fazla çipi aynı anda seçebilsin + Yalnızca Favoriler
   anahtarı olsun; aynı grup içinde VEYA, gruplar arası VE mantığı uygula.
4. WardrobeScreen altında arşivlenmiş parça varsa katlanabilir "Arşivlenenler (N)" bölümü göster;
   kıyafet ekle/düzenle/sil/arşivle/giydim işlemlerinde hata durumunda SnackBar göster.
```

### P-3.4 – Tek Merkezde Kombinler, Dolaptan Doğrudan Seçici ve Editoryal Flat-Lay Kolajlar
```text
1. StudioScreen (Kombinler) sekmesini 4 sade sekmeye oturt: Kayıtlılar | Öneri | Beni Giydir | Takvim.
2. ManualOutfitPickerSheet oluştur: tüm aktif dolabı aramalı 3 sütunlu ızgarada listeler, 2+ parça
   seçtirerek tek adımda kombin kaydeder veya (scheduleDate verildiyse) doğrudan o güne planlar.
3. OutfitCollagePreview & OutfitDetailSheet oluştur: Kayıtlılar ve Takvim kartlarında tek kapak
   yerine kombindeki tüm parçaları stüdyo zemininde flat-lay kolaj olarak göster; karta dokununca
   tam ekran flat-lay kombin detayı + tıklanabilir parça listesi + Takvime Ekle açılsın.
4. DressMeTab (Beni Giydir) katmanlarını sol/sağ < > oklarıyla tam ortalı (viewportFraction: 1.0)
   ve BoxFit.contain olarak göster.
5. CalendarScreen'de valiz karmaşasını kaldır; "Kombin Planla" kayıtlı kombin yoksa doğrudan
   ManualOutfitPickerSheet açsın, varsa "Dolabımdan Parça Seçerek Oluştur" veya "Kayıtlı
   Kombinlerinden Seç" sunsun.
```

### P-4.4 – Sade Keşfet, Beğendiklerim, 40 Kombinlik Akış ve Olumsuz Geri Bildirim (👎)
```text
1. assets/discover/ altına 34 galeri fotoğrafı (look_01.jpg..look_34.jpg) paketle ve
   tool/seed_discover_gallery.mjs ile onaylı Keşfet gönderilerini yükle; ilk 6 küratörlü gönderinin
   parçalarını fotoğraflarıyla bire bir eşle. "Parçaları Gör" butonunu yalnızca gerçek parça kırılımı
   bulunan gönderilerde göster (DiscoverRepository.fetchPostIdsWithBreakdown).
2. Keşfet sağ üstte "Beğendiklerim (N)" butonu olsun; CollectionsScreen klasör/valiz karmaşası
   olmadan doğrudan Beğendiklerim 2 sütunlu galerisini göstersin. Herhangi bir karta dokununca
   üstte kompakt kalp ikonu (♥/♡) ve altta "Parçayı Ara" butonu olan önizleme penceresi açılsın.
3. Keşfet kartlarında şikayet ikonunu Icons.report_problem_outlined (⚠️) yap ve kalbin yanına
   👎 (Beğenmedim) butonu ekle; basıldığında ContentReportModel(reason: 'low_quality') kaydı
   oluşturularak Moderatör > Şikayetler kuyruğuna "Olumsuz Geri Bildirim (👎)" olarak düşsün.
```

### P-5.3 – Sade Stil Asistanı, Çoklu Parça Kombinleme ve Açılır-Kapanır Sorular
```text
1. ColorHarmonyTab (Renk Uyumu): üstte Parçanı Seç yatay şeridi, altında tek satırlık yatay uyumlu
   renk filtresi, altında 2 sütunlu Yakışan Parçalar ızgarası (BoxFit.contain). Kullanıcı 1 ana
   parçaya karşılık 1 veya birden fazla yakışan parçayı işaretleyip alttaki sabit çubuktan tek
   tıkla "Kombin Yap" diyebilsin.
2. StyleRequestsTab (Danışmana Sor): kullanıcı soru sorarken dolabından 1–5 arası fotoğraf ekleyip
   hazır soru çiplerini kullanabilsin (StyleRequestModel.attachedItems). Liste kartları kapalıyken
   yalnızca küçük kıyafet görseli + soru başlığı + durum rozeti görünsün; dokununca ExpansionTile
   açılıp soru metnini, stilist yanıtını ve stilistin önerdiği parça fotoğraflarını (recommendedItems)
   göstersin.
```

### P-6.3 & P-7.4 – Özel Rol Çalışma Alanları (Stilist, Moderatör, Yönetici) ve Editoryal Profil
```text
1. AppRouter içinde özel roller giriş yaptığında tüketici sekmeleri yerine doğrudan kendi çalışma
   panellerine yönlendirilsin: stylist -> /stylist, moderator -> /moderator, admin -> /admin.
2. StylistStudioScreen tamamen Türkçe ve 3 sekmeli olsun: Sorular | Gardırop | Paylaşımlar + sağ
   üstte Çıkış Yap. Sorular sekmesinde "Parça Öner & Yanıtla" açılınca stilist hem kullanıcının
   gönderdiği parçalar arasından hem 8 kategorili StylistStudioCatalog'dan görsel parça seçip
   öneri gönderebilsin. Paylaşımlarım rozetleri Türkçe olsun (Yayında ✓ / Onay Bekliyor / Reddedildi).
3. ModeratorPanelScreen doğrudan açılış + sağ üstte Çıkış Yap + Onay Kuyruğu'nda "Reddet" deyince
   opsiyonel "Reddetme nedeni (opsiyonel)" giriş penceresi sunsun.
4. AdminPanelScreen 3 sekmeli olsun: Sistem Özeti (Hesap & Rol Dağılımı + ikonlu 6 metrik kartı) |
   Kullanıcılar (aramalı, Aktif/Askıda/Sen rozetli, SnackBar onaylı) | Kataloglar (Kategori/Renk/Ortam)
   + sağ üstte diğer panellere geçiş menüsü (⊞) ve Çıkış Yap.
5. ProfileNotificationsScreen (standart kullanıcı) 2 sekmeli (Hesabım | Bildirimler) editoryal
   tasarımda olsun: monogram avatar, ad/e-posta/rol, #stil etiketleri, 3'lü özet (Parça·Kombin·Beğeni),
   Profili Düzenle (alt çekmece + 81 il aramalı seçici) ve Çıkış Yap.
```

---

## Kabul Kriterleri
- [x] **AC-0.9** `TurkeyCities.all` 81 ili (Malatya dahil) içerir ve Türkçe karakter toleranslı arama `test/role_routing_and_cities_test.dart` ile doğrulanır.
- [x] **AC-2.3** `WardrobeProvider.filterItems` çoklu kategori/mevsim/ortam/renk seçimini destekler (`test/wardrobe_item_model_test.dart`).
- [x] **AC-6.3** `StylistStudioCatalog` 8 dolu kategori sunar, `StyleRequestModel` çoklu `attachedItems` + `recommendedItems` taşır, `ContentReportModel` `low_quality` (👎) etiketini Türkçe gösterir.
- [x] **AC-7.5** `flutter analyze` **0 hata / 0 uyarı**, `flutter test` **31/31 test geçti**.
