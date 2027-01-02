# VarDrop — PDD İzlenebilirlik Matrisi (Prompt → Kod → Test)

Bu doküman, **VarDrop** projesinde **Prompt Driven Development (PDD)** kapsamında yazılan tüm prompt kimliklerinin (`P-0.1` – `P-7.4`), kaynak dokümanların (`docs/`), üretilen Flutter/Firebase kodlarının (`lib/`, `firestore.rules`) ve doğrulayan otomatik testlerin (`test/`, `AC-x.y`) birebir eşleşmesini tek tabloda sunar.

> **Kodlama Anahtarı:** `P-x.y` = **x. modülün y. promptu** (ör. `P-1.3` = *1. Modül: Giriş · 3. Prompt*) · `AC-x.y` = **x. modülün y. kabul kriteri** (*Acceptance Criteria*).  
> **Doğrulama Özeti:** `flutter analyze` (**0 hata / 0 uyarı**) · `flutter test` (**31/31 test geçti**, 11 test dosyası) · **16/16** canlı Cloud Firestore koleksiyonu & `firestore.rules`.  
> **İlişkili Çekirdek Belgeler:** Gereksinim listesi (`FR-01` – `FR-24`, `NFR-01` – `NFR-07`) → `docs/01-core/06-functional-requirements.md` · Test ve QA planı → `docs/01-core/07-test-plan.md`.

---

## 1. Çekirdek Tasarım, Altyapı ve Revizyon Promptları (`P-0.x`)

| Prompt ID | Başlık | Kaynak Prompt Dosyası | Üretilen Ana Kod / Varlıklar | Doğrulayan Test & Kabul Kriteri | Durum |
|---|---|---|---|---|---|
| **P-0.1** | Tema Token'ları ve 4'lü Alt Navigasyon | `docs/03-changelog-prompts/002-pastel-rose-creme-design.md` | `lib/core/theme/app_theme.dart`, `lib/widgets/app_bottom_nav.dart` | `test/pastel_theme_test.dart` (`AC-0.1`) | ✅ Tamamlandı |
| **P-0.2** | Sade Zemin (`PastelBackdrop`) ve Boş Durum Bileşeni | `docs/03-changelog-prompts/002-pastel-rose-creme-design.md` | `lib/widgets/pastel_backdrop.dart`, `lib/widgets/app_empty_view.dart` | `test/pastel_theme_test.dart` (`AC-0.2`) | ✅ Tamamlandı |
| **P-0.3** | Minimalist Editoryal Tema ve 62 Yerel Stüdyo Görseli | `docs/03-changelog-prompts/003-minimalist-editorial-and-studio-assets.md` | `lib/core/theme/app_theme.dart`, `lib/widgets/app_network_image.dart`, `assets/wardrobe/` | `test/pastel_theme_test.dart` (`AC-0.5`, `AC-0.6`) | ✅ Tamamlandı |
| **P-0.4** | Türkçe Yerelleştirme (`tr_TR`), Firebase Başlatma & Klavye UX | `docs/03-changelog-prompts/003-minimalist-editorial-and-studio-assets.md` | `lib/app.dart`, `lib/main.dart`, `lib/core/utils/error_mapper.dart`, `pubspec.yaml` | `test/widget_test.dart` (`AC-0.7`, `AC-0.8`) | ✅ Tamamlandı |
| **P-0.5** | 81 İl Aramalı Şehir Seçici, Oto Konum/Hava & Galeri Fallback | `docs/03-changelog-prompts/004-ux-simplification-and-dedicated-role-workspaces.md` | `lib/core/constants/turkey_cities.dart`, `lib/widgets/turkey_city_picker_sheet.dart`, `lib/services/weather_service.dart` | `test/role_routing_and_cities_test.dart` (`AC-0.9`) | ✅ Tamamlandı |

---

## 2. Modül Bazlı Uygulama Promptları (`P-1.x` – `P-7.x`)

| Prompt ID | Modül & Kapsam | Kaynak Prompt Dosyası | Üretilen Ana Kod Dosyaları | Doğrulayan Test & Kabul Kriteri | Durum |
|---|---|---|---|---|---|
| **P-1.1** | 16 Koleksiyonluk `firestore.rules`, İndeksler ve Router Altyapısı | `docs/02-modules/01-auth-and-onboarding/prompt.md` | `firestore.rules`, `firestore.indexes.json`, `lib/core/router/app_router.dart`, `lib/core/constants/*` | `test/validators_test.dart` (`AC-1.1`, `AC-1.2`) | ✅ Tamamlandı |
| **P-1.2** | Auth Veri Katmanı (`UserModel`, `AuthRepository`, `AuthProvider`) | `docs/02-modules/01-auth-and-onboarding/prompt.md` | `lib/models/user_model.dart`, `lib/repositories/auth_repository.dart`, `lib/providers/auth_provider.dart` | `test/user_model_test.dart` (`AC-1.2`, `AC-1.3`) | ✅ Tamamlandı |
| **P-1.3** | Giriş (11 Test Hesabı), Kayıt, Onboarding ve Pasif Hesap Ekranları | `docs/02-modules/01-auth-and-onboarding/prompt.md` | `lib/screens/login_screen.dart`, `register_screen.dart`, `onboarding_screen.dart`, `splash_screen.dart`, `account_disabled_screen.dart`, `lib/main.dart`, `lib/app.dart` | `test/widget_test.dart` (`AC-1.4`, `AC-1.5`) | ✅ Tamamlandı |
| **P-2.1** | Görsel Servisi, Katalog ve Gardırop Veri Modelleri | `docs/02-modules/02-wardrobe-management/prompt.md` | `lib/services/cloudinary_service.dart`, `lib/models/catalog_models.dart`, `lib/models/wardrobe_item_model.dart` | `test/wardrobe_item_model_test.dart` (`AC-2.1`, `AC-2.2`) | ✅ Tamamlandı |
| **P-2.2** | Gardırop Repository ve Provider (CRUD + Giyim Kaydı) | `docs/02-modules/02-wardrobe-management/prompt.md` | `lib/repositories/wardrobe_repository.dart`, `lib/providers/wardrobe_provider.dart` | `test/wardrobe_item_model_test.dart` (`AC-2.2`) | ✅ Tamamlandı |
| **P-2.3** | Dolabım, Ekleme/Düzenleme ve Detay Ekranları | `docs/02-modules/02-wardrobe-management/prompt.md` | `lib/screens/wardrobe_screen.dart`, `wardrobe_item_form_screen.dart`, `wardrobe_item_detail_screen.dart` | `flutter analyze` + manuel QA (`AC-2.3` – `AC-2.5`) | ✅ Tamamlandı |
| **P-2.4** | Sade Dolabım Izgarası, Çoklu Filtre (`Set<String>`) & Katlanabilir Arşiv | `docs/03-changelog-prompts/004-ux-simplification-and-dedicated-role-workspaces.md` | `lib/screens/wardrobe_screen.dart`, `lib/widgets/wardrobe_filter_sheet.dart` | `test/wardrobe_item_model_test.dart` (`AC-2.2`) | ✅ Tamamlandı |
| **P-3.1** | Open-Meteo Hava Durumu Servisi ve Kombin/Takvim Modelleri | `docs/02-modules/03-outfit-studio-and-planner/prompt.md` | `lib/services/weather_service.dart`, `lib/models/outfit_model.dart`, `lib/models/outfit_schedule_model.dart` | `test/outfit_suggestion_test.dart` (`AC-3.1`, `AC-3.2`) | ✅ Tamamlandı |
| **P-3.2** | Kombin Deposu ve Akıllı Hava Durumlu Öneri Provider'ı | `docs/02-modules/03-outfit-studio-and-planner/prompt.md` | `lib/repositories/outfit_repository.dart`, `lib/providers/outfit_provider.dart` | `test/outfit_suggestion_test.dart` (`AC-3.2`) | ✅ Tamamlandı |
| **P-3.3** | Kombinler Stüdyosu (*Dress Me*, Öneri) ve Takvim Ekranları | `docs/02-modules/03-outfit-studio-and-planner/prompt.md` | `lib/screens/studio_screen.dart`, `lib/screens/calendar_screen.dart`, `lib/widgets/dress_me_tab.dart`, `lib/widgets/today_suggestion_tab.dart` | `flutter analyze` + manuel QA (`AC-3.3`, `AC-3.4`) | ✅ Tamamlandı |
| **P-3.4** | Tek Merkezde Kombinler, Doğrudan Parça Seçici & Flat-Lay Kolajlar | `docs/03-changelog-prompts/004-ux-simplification-and-dedicated-role-workspaces.md` | `lib/widgets/manual_outfit_picker_sheet.dart`, `lib/widgets/outfit_collage_preview.dart` | `flutter analyze` + manuel QA (`AC-0.10`) | ✅ Tamamlandı |
| **P-4.1** | Keşfet & Koleksiyon Modelleri ve Firestore Deposu | `docs/02-modules/04-discover-and-breakdown/prompt.md` | `lib/models/discover_models.dart`, `lib/repositories/discover_repository.dart` | `test/wardrobe_match_test.dart` (`AC-4.1`) | ✅ Tamamlandı |
| **P-4.2** | *"Dolabımda Benzeri Var mı?"* Eşleştirme Motoru ve Provider | `docs/02-modules/04-discover-and-breakdown/prompt.md` | `lib/providers/discover_provider.dart` | `test/wardrobe_match_test.dart` (`AC-4.2`) | ✅ Tamamlandı |
| **P-4.3** | Keşfet Akışı, *"Parçaları Gör"* Çekmecesi ve Beğendiklerim | `docs/02-modules/04-discover-and-breakdown/prompt.md` | `lib/screens/discover_screen.dart`, `lib/screens/collections_screen.dart`, `lib/widgets/outfit_breakdown_sheet.dart` | `test/wardrobe_match_test.dart` (`AC-4.3`, `AC-4.4`) | ✅ Tamamlandı |
| **P-4.4** | 40 Kombinlik Keşfet (34 Yerel Görsel), Sade Beğendiklerim & `👎` Şikayet | `docs/03-changelog-prompts/004-ux-simplification-and-dedicated-role-workspaces.md` | `assets/discover/look_01..34.jpg`, `tool/seed_discover_gallery.mjs`, `lib/screens/discover_screen.dart`, `lib/screens/collections_screen.dart` | `test/role_routing_and_cities_test.dart` (`AC-4.4`) | ✅ Tamamlandı |
| **P-5.1** | Stil Talebi Modeli, Deposu ve Kural Tabanlı Renk Uyumu Motoru | `docs/02-modules/05-style-assistant/prompt.md` | `lib/models/style_request_model.dart`, `lib/repositories/style_request_repository.dart`, `lib/providers/style_assistant_provider.dart` | `test/color_harmony_test.dart` (`AC-5.1`, `AC-5.2`) | ✅ Tamamlandı |
| **P-5.2** | Stil Asistanı Ekranı (Renk Uyumu + Stil Danışmanına Sor) | `docs/02-modules/05-style-assistant/prompt.md` | `lib/screens/style_assistant_screen.dart`, `lib/widgets/color_harmony_tab.dart`, `lib/widgets/style_requests_tab.dart` | `test/color_harmony_test.dart` (`AC-5.3`) | ✅ Tamamlandı |
| **P-5.3** | Çoklu Parça Kombinleme, Çoklu Fotoğraflı Soru & Açılır-Kapanır Kartlar | `docs/03-changelog-prompts/004-ux-simplification-and-dedicated-role-workspaces.md` | `lib/widgets/color_harmony_tab.dart`, `lib/widgets/style_requests_tab.dart` | `test/role_routing_and_cities_test.dart` (`AC-5.3`) | ✅ Tamamlandı |
| **P-6.1** | Moderasyon Modeli, Deposu ve RBAC Kontratı (`pending`/`approved`) | `docs/02-modules/06-stylist-and-moderation/prompt.md` | `lib/models/content_report_model.dart`, `lib/repositories/moderation_repository.dart`, `lib/providers/moderation_provider.dart` | `test/moderation_rules_contract_test.dart` (`AC-6.1`, `AC-6.2`) | ✅ Tamamlandı |
| **P-6.2** | Stilist Stüdyosu ve Moderatör Paneli Ekranları | `docs/02-modules/06-stylist-and-moderation/prompt.md` | `lib/screens/stylist_studio_screen.dart`, `lib/screens/moderator_panel_screen.dart` | `test/moderation_rules_contract_test.dart` (`AC-6.3`) | ✅ Tamamlandı |
| **P-6.3** | Özel Stilist/Moderatör Çalışma Alanları, 8 Kategorili Katalog & Opsiyonel Red Notu | `docs/03-changelog-prompts/004-ux-simplification-and-dedicated-role-workspaces.md` | `lib/models/stylist_studio_catalog.dart`, `lib/screens/stylist_studio_screen.dart`, `lib/screens/moderator_panel_screen.dart` | `test/role_routing_and_cities_test.dart` (`AC-6.3`) | ✅ Tamamlandı |
| **P-7.1** | Bildirim, Analitik Özet (`CPW`) Modelleri ve Admin Deposu | `docs/02-modules/07-admin-and-analytics/prompt.md` | `lib/models/analytics_summary.dart`, `lib/models/notification_model.dart`, `lib/repositories/admin_analytics_repository.dart`, `lib/providers/admin_analytics_provider.dart` | `test/analytics_summary_test.dart` (`AC-7.1`, `AC-7.2`) | ✅ Tamamlandı |
| **P-7.2** | Gardırop İstatistikleri ve Profil/Bildirim Ekranları | `docs/02-modules/07-admin-and-analytics/prompt.md` | `lib/screens/analytics_screen.dart`, `lib/screens/profile_notifications_screen.dart` | `test/analytics_summary_test.dart` (`AC-7.2`, `AC-7.3`) | ✅ Tamamlandı |
| **P-7.3** | Yönetici Paneli (Kullanıcı/Rol/Katalog CRUD & Sistem Özeti) | `docs/02-modules/07-admin-and-analytics/prompt.md` | `lib/screens/admin_panel_screen.dart` | `test/analytics_summary_test.dart` (`AC-7.4`) | ✅ Tamamlandı |
| **P-7.4** | Özel Yönetici Çalışma Alanı, Arama/Rozetler & Sade Editoryal Profil | `docs/03-changelog-prompts/004-ux-simplification-and-dedicated-role-workspaces.md` | `lib/core/router/app_router.dart`, `lib/screens/admin_panel_screen.dart`, `lib/screens/profile_notifications_screen.dart` | `flutter analyze` + `flutter test` (**31/31**) | ✅ Tamamlandı |

---

## 3. Veritabanı & Güvenlik İzlenebilirliği (16/16 Koleksiyon)

Tüm 16 koleksiyon `docs/01-core/03-database-schema.md` şemasına, `docs/01-core/04-auth-and-roles.md` yetki matrisine ve canlı `firestore.rules` kurallarına birebir bağlıdır:

| Grup | Koleksiyonlar | İlgili Modül |
|---|---|---|
| **Hesap & Kataloglar (4)** | `users`, `categories`, `colors`, `occasions` | Modül 1, Modül 2, Modül 7 |
| **Gardırop & Kombinler (4)** | `wardrobe_items`, `wear_logs`, `outfits`, `outfit_schedules` | Modül 2, Modül 3 |
| **Keşfet, Beğeni & Koleksiyon (5)** | `discover_posts`, `discover_post_items`, `post_likes`, `saved_collections`, `saved_collection_items` | Modül 4, Modül 6 |
| **Stil, Moderasyon & Bildirim (3)** | `style_requests`, `content_reports`, `notifications` | Modül 5, Modül 6, Modül 7 |
