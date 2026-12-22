// [RENK UYUMU SEKMESİ] — Seçilen parçaya uyumlu renkler ve dolaptaki eşleşmeler.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/outfits/providers/outfit_provider.dart';
import 'package:vardrop/features/style_assistant/providers/style_assistant_provider.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Ekran 12 — Renk Uyumu Motoru (*Color Swatches*) ve Dolap Eşleştirme.
class ColorHarmonyTab extends StatefulWidget {
  const ColorHarmonyTab({super.key});

  @override
  State<ColorHarmonyTab> createState() => _ColorHarmonyTabState();
}

class _ColorHarmonyTabState extends State<ColorHarmonyTab> {
  String? _anchorItemId;
  String? _selectedSwatchColorId;

  Future<void> _pairAsOutfit(
    WardrobeItemModel anchor,
    WardrobeItemModel match,
  ) async {
    final created = await context.read<OutfitProvider>().createOutfit(
          name: '${anchor.title} + ${match.title}',
          selectedItems: [anchor, match],
          source: 'manual',
        );
    if (!mounted || created == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Uyumlu ikili yeni kombin olarak kaydedildi!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final catalog = context.watch<CatalogProvider>();
    final items = wardrobe.activeItems;

    if (items.isEmpty) {
      return AppEmptyView(
        icon: Icons.palette_outlined,
        title: 'Renk uyumu için dolabına kıyafet ekle',
        subtitle:
            'Bir kıyafet seçtiğinde uyumlu renk paleti çipleri ve dolabındaki tamamlayıcı parçalar otomatik listelenir.',
        actionLabel: 'Kıyafet Ekle',
        onAction: () => context.push('/wardrobe/new'),
      );
    }

    final anchor = items.firstWhere(
      (i) => i.id == _anchorItemId,
      orElse: () => items.first,
    );
    final swatches = StyleAssistantProvider.compatibleColorsFor(
      anchor: anchor,
      allColors: catalog.colors,
    );
    final matches = StyleAssistantProvider.complementaryItemsFor(
      anchor: anchor,
      activeWardrobe: items,
      allColors: catalog.colors,
      filterColorId: _selectedSwatchColorId,
    );
    final anchorColor = catalog.colorById(anchor.colorId);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '1. Eşleştirmek İstediğin Parçayı Seç',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                final selected = item.id == anchor.id;
                return GestureDetector(
                  onTap: () => setState(() {
                    _anchorItemId = item.id;
                    _selectedSwatchColorId = null;
                  }),
                  child: Container(
                    width: 86,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceTile,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            selected ? AppColors.brandLime : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: SizedBox(
                            width: double.infinity,
                            child: AppNetworkImage(
                              imageUrl: item.imageUrl,
                              borderRadius: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.brandLavenderSoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${anchorColor.name} ile Uyumlu Renk Paleti',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Tüm Uyumlular'),
                      selected: _selectedSwatchColorId == null,
                      showCheckmark: false,
                      selectedColor: AppColors.inkPrimary,
                      backgroundColor: AppColors.background,
                      labelStyle: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _selectedSwatchColorId == null
                            ? AppColors.background
                            : AppColors.inkPrimary,
                      ),
                      shape: const StadiumBorder(side: BorderSide.none),
                      onSelected: (_) =>
                          setState(() => _selectedSwatchColorId = null),
                    ),
                    ...swatches.map((col) {
                      final sel = _selectedSwatchColorId == col.id;
                      return GestureDetector(
                        onTap: () => setState(
                          () => _selectedSwatchColorId = sel ? null : col.id,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: sel
                                ? AppColors.inkPrimary
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 13,
                                height: 13,
                                decoration: BoxDecoration(
                                  color: col.colorValue,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.borderHairline,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                col.name,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: sel
                                      ? AppColors.background
                                      : AppColors.inkPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '2. Dolabından Uyumlu Tamamlayıcılar (${matches.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          if (matches.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Seçili renkte farklı katmanda bir tamamlayıcı parça bulunamadı.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.inkSecondary, fontSize: 13),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: matches.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.76,
              ),
              itemBuilder: (context, index) {
                final match = matches[index];
                final matchColor = catalog.colorById(match.colorId);

                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTile,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: AppNetworkImage(
                          imageUrl: match.imageUrl,
                          borderRadius: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        match.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        matchColor.name,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 30,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(30),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: () => _pairAsOutfit(anchor, match),
                          child: const Text(
                            'İkiliyi Kombin Yap',
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
