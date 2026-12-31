// [GARDIROP İSTATİSTİK ÖZETİ] — Toplam değer, CPW, renk dağılımı ve kullanım oranı.
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';

/// Kategori halka grafiği segmenti.
class ChartSegment {
  const ChartSegment({
    required this.label,
    required this.count,
  });

  final String label;
  final int count;
}

/// Gardırop İstatistikleri ve Giyim Başına Maliyet (Cost-Per-Wear) özeti.
class WardrobeAnalyticsSummary {
  const WardrobeAnalyticsSummary({
    required this.totalActiveItems,
    required this.wornItemsCount,
    required this.totalWearCount,
    required this.totalValue,
    required this.averageCostPerWear,
    required this.categorySegments,
    required this.mostWorn,
    required this.unwornItems,
  });

  final int totalActiveItems;
  final int wornItemsCount;
  final int totalWearCount;
  final double totalValue;
  final double? averageCostPerWear;
  final List<ChartSegment> categorySegments;
  final List<WardrobeItemModel> mostWorn;
  final List<WardrobeItemModel> unwornItems;

  double get usagePercentage =>
      totalActiveItems == 0 ? 0 : (wornItemsCount / totalActiveItems) * 100;

  factory WardrobeAnalyticsSummary.compute({
    required List<WardrobeItemModel> activeItems,
    required List<CategoryModel> categories,
  }) {
    final worn = activeItems.where((i) => i.wearCount > 0).toList()
      ..sort((a, b) => b.wearCount.compareTo(a.wearCount));
    final unworn = activeItems.where((i) => i.wearCount == 0).toList();

    var totalWears = 0;
    var totalVal = 0.0;
    final cpwList = <double>[];

    for (final item in activeItems) {
      totalWears += item.wearCount;
      if (item.price != null && item.price! > 0) {
        totalVal += item.price!;
        if (item.costPerWear != null) {
          cpwList.add(item.costPerWear!);
        }
      }
    }

    final avgCpw = cpwList.isEmpty
        ? null
        : cpwList.reduce((a, b) => a + b) / cpwList.length;

    final catMap = {for (final c in categories) c.id: c.name};
    final countsByCat = <String, int>{};
    for (final item in activeItems) {
      final name = catMap[item.categoryId] ?? 'Diğer';
      countsByCat[name] = (countsByCat[name] ?? 0) + 1;
    }

    final segments = countsByCat.entries
        .map((e) => ChartSegment(label: e.key, count: e.value))
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    return WardrobeAnalyticsSummary(
      totalActiveItems: activeItems.length,
      wornItemsCount: worn.length,
      totalWearCount: totalWears,
      totalValue: totalVal,
      averageCostPerWear: avgCpw,
      categorySegments: segments,
      mostWorn: worn.take(3).toList(),
      unwornItems: unworn,
    );
  }
}

/// Admin Sistem Özeti sayaçları.
class AdminSystemStats {
  const AdminSystemStats({
    this.userCount = 0,
    this.wardrobeItemCount = 0,
    this.outfitCount = 0,
    this.discoverPostCount = 0,
    this.styleRequestCount = 0,
    this.openReportCount = 0,
  });

  final int userCount;
  final int wardrobeItemCount;
  final int outfitCount;
  final int discoverPostCount;
  final int styleRequestCount;
  final int openReportCount;
}
