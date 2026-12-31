// AC-2.2 (2. Modül: Dolabım · 2. Kabul Kriteri · P-2.1 / P-2.4) — WardrobeItemModel (CPW) ve çoklu filtreleme birim testleri.
import 'package:flutter_test/flutter_test.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

void main() {
  group('WardrobeItemModel (CPW & Archive)', () {
    test('calculates Cost-Per-Wear accurately when price and wearCount exist', () {
      const trench = WardrobeItemModel(
        id: 'i1',
        userId: 'u1',
        title: 'Bej Trençkot',
        categoryId: 'cat_coat',
        slotType: SlotTypes.outerwear,
        colorId: 'col_beige',
        seasons: [AppSeasons.autumn],
        occasionIds: ['occ_office'],
        imageUrl: 'https://example.com/trench.jpg',
        price: 1800,
        wearCount: 10,
      );

      expect(trench.costPerWear, 180);
      expect(trench.formattedCostPerWear, '₺180 / giyim');
    });

    test('returns base price when wearCount is 0 and null when price is absent', () {
      const unwornWithPrice = WardrobeItemModel(
        id: 'i2',
        userId: 'u1',
        title: 'Beyaz Gömlek',
        categoryId: 'cat_shirt',
        slotType: SlotTypes.top,
        colorId: 'col_white',
        seasons: [AppSeasons.spring],
        occasionIds: ['occ_office'],
        imageUrl: 'https://example.com/shirt.jpg',
        price: 900,
        wearCount: 0,
      );
      const noPrice = WardrobeItemModel(
        id: 'i3',
        userId: 'u1',
        title: 'Eski Tişört',
        categoryId: 'cat_tshirt',
        slotType: SlotTypes.top,
        colorId: 'col_black',
        seasons: [AppSeasons.summer],
        occasionIds: ['occ_daily'],
        imageUrl: 'https://example.com/tee.jpg',
      );

      expect(unwornWithPrice.costPerWear, 900);
      expect(noPrice.costPerWear, isNull);
      expect(noPrice.formattedCostPerWear, isNull);
    });
  });

  group('WardrobeProvider.filterItems', () {
    final sampleItems = [
      const WardrobeItemModel(
        id: '1',
        userId: 'u1',
        title: 'Bej Trençkot',
        brand: 'Mango',
        categoryId: 'cat_coat',
        slotType: SlotTypes.outerwear,
        colorId: 'col_beige',
        seasons: [AppSeasons.autumn],
        occasionIds: ['occ_office'],
        imageUrl: 'https://example.com/1.jpg',
        isFavorite: true,
      ),
      const WardrobeItemModel(
        id: '2',
        userId: 'u1',
        title: 'Mavi Straight Jean',
        brand: 'Levis',
        categoryId: 'cat_jeans',
        slotType: SlotTypes.bottom,
        colorId: 'col_blue',
        seasons: [AppSeasons.spring, AppSeasons.autumn],
        occasionIds: ['occ_daily', 'occ_school'],
        imageUrl: 'https://example.com/2.jpg',
        isFavorite: false,
      ),
    ];

    test('filters by search query across title and brand', () {
      final byBrand = WardrobeProvider.filterItems(
        items: sampleItems,
        searchQuery: 'mango',
      );
      expect(byBrand.length, 1);
      expect(byBrand.first.id, '1');
    });

    test('filters by category, season, occasion and favoritesOnly', () {
      final favOnly = WardrobeProvider.filterItems(
        items: sampleItems,
        favoritesOnly: true,
      );
      expect(favOnly.map((e) => e.id), ['1']);

      final schoolItems = WardrobeProvider.filterItems(
        items: sampleItems,
        occasionId: 'occ_school',
        season: AppSeasons.spring,
      );
      expect(schoolItems.map((e) => e.id), ['2']);
    });

    test('supports multi-select categories, seasons, occasions and colors', () {
      final bothCats = WardrobeProvider.filterItems(
        items: sampleItems,
        categoryIds: {'cat_coat', 'cat_jeans'},
      );
      expect(bothCats.map((e) => e.id), ['1', '2']);

      final multiColorAndSeason = WardrobeProvider.filterItems(
        items: sampleItems,
        colorIds: {'col_beige', 'col_black'},
        seasons: {AppSeasons.autumn, AppSeasons.winter},
      );
      expect(multiColorAndSeason.map((e) => e.id), ['1']);
    });
  });
}
