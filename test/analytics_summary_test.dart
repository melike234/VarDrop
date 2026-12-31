// AC-7.2 (7. Modül: Analitik · 2. Kabul Kriteri · P-7.1) — Gardırop istatistik özeti (kullanım oranı, toplam değer, CPW) birim testleri.
import 'package:flutter_test/flutter_test.dart';
import 'package:vardrop/features/admin_analytics/models/analytics_summary.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';

void main() {
  group('WardrobeAnalyticsSummary', () {
    final activeItems = [
      const WardrobeItemModel(
        id: '1',
        userId: 'u1',
        title: 'Bej Trençkot',
        categoryId: 'cat_coat',
        slotType: SlotTypes.outerwear,
        colorId: 'col_beige',
        seasons: [AppSeasons.autumn],
        occasionIds: ['occ_office'],
        imageUrl: 'https://example.com/1.jpg',
        price: 2000,
        wearCount: 10, // CPW = 200
      ),
      const WardrobeItemModel(
        id: '2',
        userId: 'u1',
        title: 'Beyaz Tişört',
        categoryId: 'cat_tshirt',
        slotType: SlotTypes.top,
        colorId: 'col_white',
        seasons: [AppSeasons.summer],
        occasionIds: ['occ_daily'],
        imageUrl: 'https://example.com/2.jpg',
        price: 400,
        wearCount: 4, // CPW = 100
      ),
      const WardrobeItemModel(
        id: '3',
        userId: 'u1',
        title: 'Unutulan Gömlek',
        categoryId: 'cat_shirt',
        slotType: SlotTypes.top,
        colorId: 'col_blue',
        seasons: [AppSeasons.spring],
        occasionIds: ['occ_office'],
        imageUrl: 'https://example.com/3.jpg',
        wearCount: 0,
      ),
    ];

    test('computes usage rate, total value, average CPW, mostWorn and unwornItems', () {
      final summary = WardrobeAnalyticsSummary.compute(
        activeItems: activeItems,
        categories: DefaultCatalogs.categories,
      );

      expect(summary.totalActiveItems, 3);
      expect(summary.wornItemsCount, 2);
      expect(summary.totalWearCount, 14);
      expect(summary.totalValue, 2400);
      expect(summary.averageCostPerWear, 150); // (200 + 100) / 2
      expect(summary.usagePercentage, closeTo(66.67, 0.1));
      expect(summary.mostWorn.first.id, '1');
      expect(summary.unwornItems.map((e) => e.id), ['3']);
    });
  });
}
