// AC-5.2 (5. Modül: Stil Asistanı · 2. Kabul Kriteri · P-5.1) — Renk uyumu çipleri ve farklı katman eşleştirme birim testleri.
import 'package:flutter_test/flutter_test.dart';
import 'package:vardrop/features/style_assistant/providers/style_assistant_provider.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';

void main() {
  group('StyleAssistantProvider Color Harmony Engine', () {
    const anchorNavyTop = WardrobeItemModel(
      id: 'a1',
      userId: 'u1',
      title: 'Lacivert Kazak',
      categoryId: 'cat_knit',
      slotType: SlotTypes.top,
      colorId: 'col_navy',
      seasons: [AppSeasons.winter],
      occasionIds: ['occ_office'],
      imageUrl: 'https://example.com/navy.jpg',
    );

    final wardrobe = [
      anchorNavyTop,
      const WardrobeItemModel(
        id: 'm1',
        userId: 'u1',
        title: 'Bej Pantolon',
        categoryId: 'cat_trousers',
        slotType: SlotTypes.bottom,
        colorId: 'col_beige', // compatible with navy
        seasons: [AppSeasons.winter],
        occasionIds: ['occ_office'],
        imageUrl: 'https://example.com/beige.jpg',
      ),
      const WardrobeItemModel(
        id: 'm2',
        userId: 'u1',
        title: 'Beyaz Gömlek',
        categoryId: 'cat_shirt',
        slotType: SlotTypes.top, // same slotType -> should be excluded
        colorId: 'col_white',
        seasons: [AppSeasons.winter],
        occasionIds: ['occ_office'],
        imageUrl: 'https://example.com/white.jpg',
      ),
    ];

    test('returns compatible color swatches for anchor item', () {
      final swatches = StyleAssistantProvider.compatibleColorsFor(
        anchor: anchorNavyTop,
        allColors: DefaultCatalogs.colors,
      );
      expect(swatches.any((c) => c.id == 'col_beige'), isTrue);
      expect(swatches.any((c) => c.id == 'col_white'), isTrue);
    });

    test('filters complementary items to different slotType and harmonious colors', () {
      final matches = StyleAssistantProvider.complementaryItemsFor(
        anchor: anchorNavyTop,
        activeWardrobe: wardrobe,
        allColors: DefaultCatalogs.colors,
      );
      expect(matches.map((e) => e.id), ['m1']);
    });
  });
}
