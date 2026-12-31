// AC-4.2 (4. Modül: Keşfet · 2. Kabul Kriteri · P-4.2) — "Dolabımda Benzeri Var mı?" eşleştirme algoritması testleri.
import 'package:flutter_test/flutter_test.dart';
import 'package:vardrop/features/discover/models/discover_models.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';

void main() {
  group('DiscoverProvider.matchWithWardrobe ("Dolabımda Benzeri Var mı?")', () {
    final wardrobe = [
      const WardrobeItemModel(
        id: 'w1',
        userId: 'u1',
        title: 'Bej Trençkotum',
        categoryId: 'cat_coat',
        slotType: SlotTypes.outerwear,
        colorId: 'col_beige',
        seasons: [AppSeasons.autumn],
        occasionIds: ['occ_office'],
        imageUrl: 'https://example.com/1.jpg',
      ),
      const WardrobeItemModel(
        id: 'w2',
        userId: 'u1',
        title: 'Beyaz Tişörtüm',
        categoryId: 'cat_tshirt',
        slotType: SlotTypes.top,
        colorId: 'col_white',
        seasons: [AppSeasons.summer],
        occasionIds: ['occ_daily'],
        imageUrl: 'https://example.com/2.jpg',
      ),
    ];

    test('returns exact match when categoryId and colorId both match', () {
      const piece = DiscoverPostItemModel(
        id: 'p1',
        postId: 'post1',
        authorId: 's1',
        title: 'Mango Bej Trençkot',
        categoryId: 'cat_coat',
        slotType: SlotTypes.outerwear,
        colorId: 'col_beige',
      );

      final result = DiscoverProvider.matchWithWardrobe(
        piece: piece,
        activeWardrobe: wardrobe,
        colors: DefaultCatalogs.colors,
      );

      expect(result.tier, WardrobeMatchTier.exact);
      expect(result.matchedItem?.id, 'w1');
      expect(result.badgeText, contains('Dolabında benzeri var'));
    });

    test('returns similar match when category matches and colorGroup matches', () {
      // col_ecru and col_white are both in 'neutral' group
      const piece = DiscoverPostItemModel(
        id: 'p2',
        postId: 'post1',
        authorId: 's1',
        title: 'Zara Ekru Tişört',
        categoryId: 'cat_tshirt',
        slotType: SlotTypes.top,
        colorId: 'col_ecru',
      );

      final result = DiscoverProvider.matchWithWardrobe(
        piece: piece,
        activeWardrobe: wardrobe,
        colors: DefaultCatalogs.colors,
      );

      expect(result.tier, WardrobeMatchTier.similar);
      expect(result.matchedItem?.id, 'w2');
    });

    test('returns none when neither category/slot nor color group matches', () {
      const piece = DiscoverPostItemModel(
        id: 'p3',
        postId: 'post1',
        authorId: 's1',
        title: 'Bordo Bot',
        categoryId: 'cat_boots',
        slotType: SlotTypes.shoes,
        colorId: 'col_burgundy',
        productUrl: 'https://example.com/boots',
      );

      final result = DiscoverProvider.matchWithWardrobe(
        piece: piece,
        activeWardrobe: wardrobe,
        colors: DefaultCatalogs.colors,
      );

      expect(result.tier, WardrobeMatchTier.none);
      expect(piece.hasProductLink, isTrue);
    });
  });
}
