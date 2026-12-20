# Modül 2 — Uygulama Promptu (`02-wardrobe-management/prompt.md`)

## Görev

`pdd/00-master-prompt.md`, `pdd/01-core/*` ve bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md` dokümanlarına bire bir uyarak **Modül 2 (İnteraktif Dijital Gardırop CRUD, Whering 2 Sütunlu Dolabım, Arşivlenenler ve Giyim Başına Maliyet)** modülünü uygula.

## Üretilecek Dosyalar

1. `lib/core/services/cloudinary_service.dart`
2. `lib/core/widgets/app_network_image.dart`
3. `lib/features/wardrobe/models/catalog_models.dart`
4. `lib/features/wardrobe/models/wardrobe_item_model.dart`
5. `lib/features/wardrobe/data/catalog_repository.dart`
6. `lib/features/wardrobe/data/wardrobe_repository.dart`
7. `lib/features/wardrobe/providers/catalog_provider.dart`
8. `lib/features/wardrobe/providers/wardrobe_provider.dart`
9. `lib/features/wardrobe/presentation/screens/wardrobe_screen.dart`
10. `lib/features/wardrobe/presentation/screens/wardrobe_item_form_screen.dart`
11. `lib/features/wardrobe/presentation/screens/wardrobe_item_detail_screen.dart`
12. `lib/core/router/app_router.dart` ve `lib/main.dart` bağlantıları
13. `test/wardrobe_item_model_test.dart`

## Kabul Kriterleri

- [ ] `flutter analyze` 0 hata ile geçer.
- [ ] `WardrobeItemModel` (Cost-Per-Wear dâhil) ve filtreleme testleri `flutter test` ile geçer.
- [ ] Kıyafet ekleme, düzenleme, silme, favorileme, arşivleme ve *"Bugün Giydim"* (`wear_logs` + `wearCount`) canlı Cloud Firestore ile çalışır.
- [ ] Loading / Error (Tekrar Dene) / Empty durumları ve taşmasız responsive düzen tüm 3 ekranda eksiksizdir.
