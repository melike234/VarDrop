// [KOMBİN KOLAJ & DETAY GÖRÜNÜMÜ] — Kombindeki tüm parçaları editoryal flat-lay düzeninde gösterir.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/discover/presentation/widgets/save_to_collection_sheet.dart';
import 'package:vardrop/features/outfits/models/outfit_model.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Bir kombindeki tüm parçaları temiz stüdyo zemininde flat-lay kolaj olarak gösterir.
class OutfitCollagePreview extends StatelessWidget {
  const OutfitCollagePreview({
    super.key,
    required this.items,
    this.fallbackImageUrl,
    this.borderRadius = 14,
    this.padding = 6,
    this.showLabels = false,
  });

  final List<WardrobeItemModel> items;
  final String? fallbackImageUrl;
  final double borderRadius;
  final double padding;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final visible = items.take(6).toList();
    if (visible.isEmpty) {
      return AppNetworkImage(
        imageUrl: fallbackImageUrl ?? '',
        fit: BoxFit.contain,
        borderRadius: borderRadius,
        backgroundColor: AppColors.surfaceTile,
      );
    }

    if (visible.length == 1) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceTile,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        padding: EdgeInsets.all(padding),
        child: AppNetworkImage(
          imageUrl: visible.first.imageUrl,
          fit: BoxFit.contain,
          borderRadius: 8,
          backgroundColor: AppColors.surfaceTile,
        ),
      );
    }

    // 2 parça -> yan yana; 3-4 parça -> 2x2 editoryal kolaj; 5-6 parça -> 3x2 kolaj.
    final cols = visible.length >= 5 ? 3 : 2;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceTile,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.all(padding),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final rows = (visible.length / cols).ceil();
          final spacing = showLabels ? 8.0 : 4.0;
          final cellWidth =
              (constraints.maxWidth - spacing * (cols - 1)) / cols;
          final cellHeight =
              (constraints.maxHeight - spacing * (rows - 1)) / rows;

          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            alignment: WrapAlignment.center,
            runAlignment: WrapAlignment.center,
            children: visible.map((item) {
              return SizedBox(
                width: cellWidth,
                height: cellHeight,
                child: Column(
                  children: [
                    Expanded(
                      child: AppNetworkImage(
                        imageUrl: item.imageUrl,
                        fit: BoxFit.contain,
                        borderRadius: 8,
                        backgroundColor: AppColors.surfaceTile,
                      ),
                    ),
                    if (showLabels) ...[
                      const SizedBox(height: 3),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkPrimary,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

/// Kombine tıklandığında tüm parçaları editoryal flat-lay olarak gösteren tam detay penceresi.
class OutfitDetailSheet extends StatelessWidget {
  const OutfitDetailSheet({
    super.key,
    required this.outfit,
    this.onSchedule,
  });

  final OutfitModel outfit;
  final VoidCallback? onSchedule;

  static Future<void> show(
    BuildContext context, {
    required OutfitModel outfit,
    VoidCallback? onSchedule,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => OutfitDetailSheet(
        outfit: outfit,
        onSchedule: onSchedule,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final pieces = outfit.itemIds
        .map(wardrobe.findById)
        .whereType<WardrobeItemModel>()
        .toList();
    final maxHeight = MediaQuery.of(context).size.height * 0.88;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
              child: Column(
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
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              outfit.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${pieces.isNotEmpty ? pieces.length : outfit.itemIds.length} parça · ${outfit.wearCount} kez giyildi',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Editoryal Flat-Lay Kolaj Alanı (tüm parçalar bir arada)
                    AspectRatio(
                      aspectRatio: 0.88,
                      child: OutfitCollagePreview(
                        items: pieces,
                        fallbackImageUrl: outfit.coverImageUrl,
                        borderRadius: 18,
                        padding: 12,
                        showLabels: true,
                      ),
                    ),
                    if (pieces.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Kombindeki Parçalar (${pieces.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ...pieces.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(
                                color: AppColors.borderHairline,
                              ),
                            ),
                            tileColor: AppColors.surfaceCard,
                            leading: SizedBox(
                              width: 44,
                              height: 44,
                              child: AppNetworkImage(
                                imageUrl: item.imageUrl,
                                fit: BoxFit.contain,
                                borderRadius: 8,
                                backgroundColor: AppColors.surfaceTile,
                              ),
                            ),
                            title: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: item.brand?.isNotEmpty == true
                                ? Text(
                                    item.brand!,
                                    style: const TextStyle(fontSize: 12),
                                  )
                                : null,
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                            ),
                            onTap: () {
                              Navigator.of(context).pop();
                              context.push('/wardrobe/${item.id}');
                            },
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        SaveToCollectionSheet.show(
                          context,
                          targetType: 'outfit',
                          targetId: outfit.id,
                          previewTitle: outfit.name,
                          previewImageUrl: outfit.coverImageUrl ?? '',
                        );
                      },
                      icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                      label: const Text('Klasöre Kaydet'),
                    ),
                  ),
                  if (onSchedule != null) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onSchedule!();
                        },
                        icon: const Icon(Icons.calendar_today_outlined, size: 16),
                        label: const Text('Takvime Ekle'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
