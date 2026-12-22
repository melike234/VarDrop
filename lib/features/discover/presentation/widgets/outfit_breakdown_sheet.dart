// [PARÇALARI GÖR ÇEKMECESİ] — Kombindeki parçalar, dolap benzeri ve 'Ürüne Git' linki.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/features/discover/models/discover_models.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// "Parçaları Gör" (Outfit Breakdown) + "Dolabımda Benzeri Var mı?" + Opsiyonel Ürün Linki çekmecesi.
class OutfitBreakdownSheet extends StatefulWidget {
  const OutfitBreakdownSheet({
    super.key,
    required this.post,
  });

  final DiscoverPostModel post;

  @override
  State<OutfitBreakdownSheet> createState() => _OutfitBreakdownSheetState();
}

class _OutfitBreakdownSheetState extends State<OutfitBreakdownSheet> {
  late Future<List<DiscoverPostItemModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<DiscoverProvider>().fetchBreakdown(widget.post.id);
  }

  Future<void> _openProductUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bağlantı açılamadı.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final catalog = context.watch<CatalogProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderHairline,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kombindeki Parçalar',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        widget.post.title,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FutureBuilder<List<DiscoverPostItemModel>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox(
                    height: 150,
                    child: AppLoadingView(
                      message: 'Parçalar dolabınla eşleştiriliyor...',
                    ),
                  );
                }

                final pieces = snapshot.data ?? const [];
                if (pieces.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Bu gönderi için parça kırılımı eklenmemiş.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.inkSecondary,
                          ),
                    ),
                  );
                }

                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: pieces.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final piece = pieces[index];
                      final color = catalog.colorById(piece.colorId);
                      final category = catalog.categoryById(piece.categoryId);
                      final match = DiscoverProvider.matchWithWardrobe(
                        piece: piece,
                        activeWardrobe: wardrobe.activeItems,
                        colors: catalog.colors,
                      );

                      final Color badgeBg;
                      final Color badgeFg;
                      switch (match.tier) {
                        case WardrobeMatchTier.exact:
                          badgeBg = AppColors.successSoft;
                          badgeFg = AppColors.success;
                        case WardrobeMatchTier.similar:
                          badgeBg = AppColors.brandLavenderSoft;
                          badgeFg = AppColors.inkPrimary;
                        case WardrobeMatchTier.none:
                          badgeBg = AppColors.background;
                          badgeFg = AppColors.inkSecondary;
                      }

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceTile,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: color.colorValue,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.borderHairline,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    piece.title,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    [
                                      if (piece.brand?.isNotEmpty == true)
                                        piece.brand!,
                                      category.name,
                                      color.name,
                                    ].join(' · '),
                                    style:
                                        Theme.of(context).textTheme.labelMedium,
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: badgeBg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      match.badgeText,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: badgeFg,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (piece.hasProductLink) ...[
                              const SizedBox(width: 8),
                              TextButton.icon(
                                onPressed: () =>
                                    _openProductUrl(piece.productUrl!),
                                icon: const Icon(
                                  Icons.open_in_new_rounded,
                                  size: 15,
                                ),
                                label: const Text(
                                  'Ürüne Git',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
