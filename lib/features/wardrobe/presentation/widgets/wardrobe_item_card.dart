// [KIYAFET KARTI] — Indyx tarzı saf beyaz, ince çerçeveli sade kıyafet kutusu.
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';

/// Indyx esintili saf beyaz, göz yormayan sade kıyafet kartı.
class WardrobeItemCard extends StatelessWidget {
  const WardrobeItemCard({
    super.key,
    required this.item,
    required this.colorModel,
    required this.categoryName,
    required this.onTap,
    required this.onToggleFavorite,
    this.compact = true,
  });

  final WardrobeItemModel item;
  final ColorModel colorModel;
  final String categoryName;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final subtitle = (item.brand?.trim().isNotEmpty ?? false)
        ? item.brand!.trim()
        : item.title;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderHairline, width: 0.9),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AppNetworkImage(
                      imageUrl: item.imageUrl,
                      fit: BoxFit.contain,
                      borderRadius: 0,
                      backgroundColor: AppColors.surfaceTile,
                    ),
                  ),
                  Positioned(
                    top: 5,
                    right: 5,
                    child: GestureDetector(
                      onTap: onToggleFavorite,
                      child: Container(
                        padding: const EdgeInsets.all(4.5),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard.withValues(alpha: 0.88),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          item.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: compact ? 14 : 16,
                          color: item.isFavorite
                              ? AppColors.like
                              : AppColors.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 7 : 10,
                vertical: compact ? 6 : 8,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surfaceCard,
                border: Border(
                  top: BorderSide(color: AppColors.borderHairline, width: 0.8),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    compact ? subtitle : item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: compact ? 11.5 : 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.inkPrimary,
                        ),
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.brand?.isNotEmpty == true
                          ? item.brand!
                          : categoryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontSize: 11,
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
