# Modül 4 — Uygulama Promptu (`04-discover-and-breakdown/prompt.md`)

## Görev

`pdd/00-master-prompt.md`, `pdd/01-core/*` ve bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md` dokümanlarına bire bir uyarak **Modül 4 (Keşfet Akışı, "Parçaları Gör" + Opsiyonel Ürün Linki, "Dolabımda Benzeri Var mı?", Beğendiklerim ve Klasörler / Valiz Listeleri)** modülünü uygula.

## Üretilecek Dosyalar

1. `lib/features/discover/models/discover_models.dart`
2. `lib/features/discover/data/discover_repository.dart`
3. `lib/features/discover/providers/discover_provider.dart`
4. `lib/features/discover/presentation/widgets/outfit_breakdown_sheet.dart`
5. `lib/features/discover/presentation/widgets/save_to_collection_sheet.dart`
6. `lib/features/discover/presentation/screens/discover_screen.dart`
7. `lib/features/discover/presentation/screens/collections_screen.dart`
8. `lib/features/wardrobe/presentation/screens/wardrobe_item_detail_screen.dart` & `saved_outfits_tab.dart` ("Klasöre / Valize Ekle" entegrasyonu)
9. `test/wardrobe_match_test.dart`

## Kabul Kriterleri

- [ ] `flutter analyze` 0 hata ile geçer.
- [ ] "Dolabımda Benzeri Var mı?" eşleştirme algoritması birim testleri `flutter test` ile geçer.
- [ ] Beğeni (`post_likes`), şikayet (`content_reports`), klasör/valiz oluşturma (`saved_collections`) ve karma öğe ekleme (`saved_collection_items`) canlı Firestore ile çalışır.
