// [KAYITLI KOMBİNLER SEKMESİ] — Kaydedilen kombinleri takvime veya klasöre ekleme.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/features/discover/presentation/widgets/save_to_collection_sheet.dart';
import 'package:vardrop/features/outfits/models/outfit_model.dart';
import 'package:vardrop/features/outfits/presentation/widgets/manual_outfit_picker_sheet.dart';
import 'package:vardrop/features/outfits/presentation/widgets/outfit_collage_preview.dart';
import 'package:vardrop/features/outfits/providers/outfit_provider.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Stüdyo > Kombinlerim sekmesi (Kayıtlı/Favori kombinleri listeleme ve tek tıkla takvime bağlama).
class SavedOutfitsTab extends StatelessWidget {
  const SavedOutfitsTab({
    super.key,
    required this.onSwitchToDressMe,
  });

  final VoidCallback onSwitchToDressMe;

  Future<void> _pickDateAndSchedule(
    BuildContext context,
    OutfitModel outfit,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !context.mounted) return;

    final created = await context.read<OutfitProvider>().scheduleOutfitForDate(
          outfit: outfit,
          date: picked,
        );
    if (!context.mounted || created == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${outfit.name}" seçilen tarihe planlandı!'),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    OutfitProvider outfitProv,
    OutfitModel outfit,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kombini Sil'),
        content: Text('"${outfit.name}" kalıcı olarak silinsin mi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Sil',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await outfitProv.deleteOutfit(outfit.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final outfitProv = context.watch<OutfitProvider>();
    final wardrobe = context.watch<WardrobeProvider>();
    final catalog = context.watch<CatalogProvider>();
    final outfits = outfitProv.outfits;

    if (outfits.isEmpty) {
      return AppEmptyView(
        icon: Icons.style_outlined,
        title: 'Henüz kayıtlı kombinin yok',
        subtitle:
            'Dolabından istediğin parçaları seçerek hemen kendi kombinini oluşturabilirsin.',
        actionLabel: '+ Dolabımdan Kombin Oluştur',
        onAction: () => ManualOutfitPickerSheet.show(context),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: OutlinedButton.icon(
            onPressed: () => ManualOutfitPickerSheet.show(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Dolabımdan Yeni Kombin Oluştur'),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 88),
            itemCount: outfits.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (context, index) {
              final outfit = outfits[index];
              final occName = outfit.occasionId != null
                  ? (catalog.occasionById(outfit.occasionId!)?.name ?? '')
                  : AppSeasons.labelOf(outfit.season);
              final pieces = outfit.itemIds
                  .map(wardrobe.findById)
                  .whereType<WardrobeItemModel>()
                  .toList();

              return GestureDetector(
                onTap: () => OutfitDetailSheet.show(
                  context,
                  outfit: outfit,
                  onSchedule: () => _pickDateAndSchedule(context, outfit),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderHairline),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: OutfitCollagePreview(
                                items: pieces,
                                fallbackImageUrl: outfit.coverImageUrl,
                                borderRadius: 10,
                                padding: 5,
                              ),
                            ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Material(
                              color:
                                  AppColors.background.withValues(alpha: 0.9),
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => outfitProv.toggleFavorite(outfit),
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Icon(
                                    outfit.isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    size: 16,
                                    color: outfit.isFavorite
                                        ? AppColors.like
                                        : AppColors.inkPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 6,
                            left: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brandLime,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${outfit.itemIds.length} parça · ${outfit.wearCount}x',
                                style: AppTheme.telemetryMono(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      outfit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      occName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 32,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.inkPrimary,
                                foregroundColor: AppColors.background,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              onPressed: () =>
                                  _pickDateAndSchedule(context, outfit),
                              child: const Text(
                                'Takvime Ekle',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => SaveToCollectionSheet.show(
                            context,
                            targetType: 'outfit',
                            targetId: outfit.id,
                            previewTitle: outfit.name,
                            previewImageUrl: outfit.coverImageUrl ?? '',
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(5),
                            child: Icon(
                              Icons.bookmark_add_outlined,
                              size: 17,
                              color: AppColors.inkPrimary,
                            ),
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () =>
                              _confirmDelete(context, outfitProv, outfit),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 17,
                              color: AppColors.inkSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              );
            },
          ),
        ),
      ],
    );
  }
}
