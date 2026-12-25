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
  final Set<String> _selectedMatchIds = {};

  Future<void> _saveSelectedAsOutfit(
    WardrobeItemModel anchor,
    List<WardrobeItemModel> selectedMatches,
  ) async {
    if (selectedMatches.isEmpty) return;
    final pieces = [anchor, ...selectedMatches];
    final outfitName = selectedMatches.length == 1
        ? '${anchor.title} + ${selectedMatches.first.title}'
        : '${anchor.title} Kombini (${pieces.length} parça)';

    final created = await context.read<OutfitProvider>().createOutfit(
          name: outfitName,
          selectedItems: pieces,
          source: 'manual',
        );
    if (!mounted) return;
    if (created != null) {
      setState(() => _selectedMatchIds.clear());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '"$outfitName" kombin olarak kaydedildi!',
          ),
        ),
      );
    } else {
      final err = context.read<OutfitProvider>().errorMessage;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err)),
        );
      }
    }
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
    final selectedMatches = items
        .where((i) => i.id != anchor.id && _selectedMatchIds.contains(i.id))
        .toList();
    final isSubmitting = context.watch<OutfitProvider>().isSubmitting;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTile,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_outlined,
                        size: 18,
                        color: AppColors.inkPrimary,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '1 ana parça seç; aşağıdan yakışan 1 veya daha fazla parçayı işaretleyip tek tıkla kombin yap.',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: AppColors.inkPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '1. Hangi parçayı kombinlemek istiyorsun?',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 112,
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
                          _selectedMatchIds.clear();
                        }),
                        child: Container(
                          width: 88,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.inkPrimary
                                : AppColors.surfaceTile,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? AppColors.inkPrimary
                                  : AppColors.borderHairline,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  width: double.infinity,
                                  child: AppNetworkImage(
                                    imageUrl: item.imageUrl,
                                    borderRadius: 10,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? AppColors.background
                                      : AppColors.inkPrimary,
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
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${anchor.title} (${anchorColor.name}) ile yakışan renkler',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'İstersen bir renge dokunarak aşağıdaki önerileri filtrele',
                        style: Theme.of(context).textTheme.labelMedium,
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
                                () => _selectedSwatchColorId =
                                    sel ? null : col.id,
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
                  '2. Dolabından yakışan parçaları seç (${matches.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                if (matches.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Seçili renkte farklı katmanda bir tamamlayıcı parça bulunamadı.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.inkSecondary,
                        fontSize: 13,
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: matches.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.76,
                    ),
                    itemBuilder: (context, index) {
                      final match = matches[index];
                      final matchColor = catalog.colorById(match.colorId);
                      final isPicked = _selectedMatchIds.contains(match.id);

                      return GestureDetector(
                        onTap: () => setState(() {
                          if (isPicked) {
                            _selectedMatchIds.remove(match.id);
                          } else {
                            _selectedMatchIds.add(match.id);
                          }
                        }),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceTile,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isPicked
                                  ? AppColors.inkPrimary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: AppNetworkImage(
                                        imageUrl: match.imageUrl,
                                        borderRadius: 12,
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          color: isPicked
                                              ? AppColors.inkPrimary
                                              : AppColors.background
                                                  .withValues(alpha: 0.9),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isPicked
                                                ? AppColors.inkPrimary
                                                : AppColors.borderHairline,
                                          ),
                                        ),
                                        child: Icon(
                                          isPicked
                                              ? Icons.check_rounded
                                              : Icons.add_rounded,
                                          size: 15,
                                          color: isPicked
                                              ? AppColors.background
                                              : AppColors.inkPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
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
                              Container(
                                height: 30,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isPicked
                                      ? AppColors.inkPrimary
                                      : AppColors.background,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.inkPrimary,
                                  ),
                                ),
                                child: Text(
                                  isPicked ? 'Seçildi ✓' : 'Kombine Ekle',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isPicked
                                        ? AppColors.background
                                        : AppColors.inkPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
        if (selectedMatches.isNotEmpty)
          Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(
                top: BorderSide(color: AppColors.borderHairline),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${1 + selectedMatches.length} parça seçildi',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${anchor.title} + ${selectedMatches.length} parça',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _selectedMatchIds.clear()),
                      child: const Text('Temizle'),
                    ),
                    const SizedBox(width: 6),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(124, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: isSubmitting
                          ? null
                          : () =>
                              _saveSelectedAsOutfit(anchor, selectedMatches),
                      child: isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.background,
                              ),
                            )
                          : const Text(
                              'Kombin Yap',
                              style: TextStyle(fontSize: 13),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
