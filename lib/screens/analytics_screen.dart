// [GARDIROP İSTATİSTİKLERİ EKRANI] — Halka grafik, kullanım oranı ve parça başı maliyet.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/widgets/app_empty_view.dart';
import 'package:vardrop/widgets/app_network_image.dart';
import 'package:vardrop/models/analytics_summary.dart';
import 'package:vardrop/providers/catalog_provider.dart';
import 'package:vardrop/providers/wardrobe_provider.dart';

/// Ekran 16 — Gardırop İstatistikleri ve Giyim Başına Maliyet (CPW) ekranı.
/// Gardırop İstatistikleri, Halka Grafik ve Giyim Başına Maliyet (Cost-Per-Wear).
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _compositionExpanded = true;

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final catalog = context.watch<CatalogProvider>();
    final active = wardrobe.activeItems;

    if (active.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('İstatistiklerim')),
        body: AppEmptyView(
          icon: Icons.bar_chart_rounded,
          title: 'İstatistikler için kıyafet ekle',
          subtitle:
              'Dolabına parçalar ve fiyat bilgileri eklediğinde giyim başına maliyet ve renk/kategori analizleri burada oluşur.',
          actionLabel: 'Kıyafet Ekle',
          onAction: () => context.push('/wardrobe/new'),
        ),
      );
    }

    final summary = WardrobeAnalyticsSummary.compute(
      activeItems: active,
      categories: catalog.categories,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.brandLavenderSoft,
        title: const Text('İstatistiklerim'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                decoration: const BoxDecoration(
                  color: AppColors.brandLavenderSoft,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(22),
                  ),
                ),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${summary.wornItemsCount}/${summary.totalActiveItems} parça giyildi · ${summary.totalWearCount} toplam giyim',
                      style: AppTheme.telemetryMono(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Kart 1 — Gardırop Kullanım Çubuğu
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceTile,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Gardırop Kullanımı',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandLime,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '%${summary.usagePercentage.round()} aktif',
                            style: AppTheme.telemetryMono(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 14,
                        value: (summary.usagePercentage / 100).clamp(0.0, 1.0),
                        backgroundColor: AppColors.background,
                        color: AppColors.chartPalette.first,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('0%', style: AppTheme.telemetryMono(fontSize: 10)),
                        Text(
                          '%${summary.usagePercentage.round()}',
                          style: AppTheme.telemetryMono(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '100%',
                          style: AppTheme.telemetryMono(fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Kart 2 — Toplam Gardırop Değeri & Ortalama Giyim Başına Maliyet
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceTile,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dolap Değeri',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₺${summary.totalValue.toStringAsFixed(0)}',
                            style: AppTheme.telemetryMono(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceTile,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ort. Maliyet (CPW)',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            summary.averageCostPerWear != null
                                ? '₺${summary.averageCostPerWear!.toStringAsFixed(0)}/giyim'
                                : 'Fiyat girilmedi',
                            style: AppTheme.telemetryMono(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Kart 3 — #00AEFF "Dolabımda Neler Var?" + Çok Renkli Halka Grafik
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceTile,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(
                        () => _compositionExpanded = !_compositionExpanded,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.actionBlue,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Dolabımda Neler Var?',
                              style: TextStyle(
                                color: AppColors.background,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            Icon(
                              _compositionExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: AppColors.background,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_compositionExpanded)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: summary.categorySegments
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                      final color = AppColors.chartPalette[
                                          entry.key %
                                              AppColors.chartPalette.length];
                                      final pct = ((entry.value.count /
                                                  summary.totalActiveItems) *
                                              100)
                                          .round();
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 6),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                color: color,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 7),
                                            Expanded(
                                              child: Text(
                                                entry.value.label,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '%$pct (${entry.value.count} tane)',
                                              style: AppTheme.telemetryMono(
                                                fontSize: 10.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    })
                                    .toList(),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 108,
                              height: 108,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CustomPaint(
                                    size: const Size(108, 108),
                                    painter: _WardrobeDonutPainter(
                                      segments: summary.categorySegments,
                                      total: summary.totalActiveItems,
                                    ),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${summary.totalActiveItems}',
                                        style: AppTheme.telemetryMono(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        'parça',
                                        style: AppTheme.telemetryMono(
                                          fontSize: 10,
                                          color: AppColors.inkSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (summary.mostWorn.isNotEmpty) ...[
                Text(
                  'En Çok Giyilenler',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Row(
                  children: summary.mostWorn.map((item) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => context.push('/wardrobe/${item.id}'),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceTile,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AspectRatio(
                                  aspectRatio: 1,
                                  child: AppNetworkImage(
                                    imageUrl: item.imageUrl,
                                    borderRadius: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.brandLime,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${item.wearCount}x',
                                    style: AppTheme.telemetryMono(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (item.formattedCostPerWear != null)
                                  Text(
                                    item.formattedCostPerWear!,
                                    style: AppTheme.telemetryMono(
                                      fontSize: 10,
                                      color: AppColors.inkSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
              ],
              if (summary.unwornItems.isNotEmpty) ...[
                Text(
                  'Dolapta Unutulanlar (${summary.unwornItems.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...summary.unwornItems.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      tileColor: AppColors.surfaceTile,
                      leading: SizedBox(
                        width: 44,
                        height: 44,
                        child: AppNetworkImage(
                          imageUrl: item.imageUrl,
                          borderRadius: 10,
                        ),
                      ),
                      title: Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: const Text(
                        'Henüz hiç giyilmedi',
                        style: TextStyle(fontSize: 11.5),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push('/wardrobe/${item.id}'),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WardrobeDonutPainter extends CustomPainter {
  _WardrobeDonutPainter({
    required this.segments,
    required this.total,
  });

  final List<ChartSegment> segments;
  final int total;

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;
    final rect = Offset.zero & size;
    const strokeWidth = 14.0;
    final arcRect = rect.deflate(strokeWidth / 2);
    var startAngle = -math.pi / 2;

    for (var i = 0; i < segments.length; i++) {
      final sweep = (segments[i].count / total) * 2 * math.pi;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = AppColors.chartPalette[i % AppColors.chartPalette.length];
      canvas.drawArc(arcRect, startAngle, sweep - 0.04, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _WardrobeDonutPainter oldDelegate) =>
      oldDelegate.total != total || oldDelegate.segments != segments;
}
