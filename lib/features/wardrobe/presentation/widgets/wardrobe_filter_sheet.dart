// [GARDIROP FİLTRE ÇEKMECESİ] — Çoklu seçimli kategori, renk, mevsim, ortam ve favori filtreleme penceresi.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Çoklu seçim destekli Kategori, Mevsim, Gidilecek Yer, Renk ve Favori filtreleme Bottom Sheet bileşeni.
class WardrobeFilterSheet extends StatefulWidget {
  const WardrobeFilterSheet({super.key});

  @override
  State<WardrobeFilterSheet> createState() => _WardrobeFilterSheetState();
}

class _WardrobeFilterSheetState extends State<WardrobeFilterSheet> {
  late Set<String> _categoryIds;
  late Set<String> _seasons;
  late Set<String> _occasionIds;
  late Set<String> _colorIds;
  late bool _favoritesOnly;

  @override
  void initState() {
    super.initState();
    final provider = context.read<WardrobeProvider>();
    _categoryIds = Set<String>.from(provider.selectedCategoryIds);
    _seasons = Set<String>.from(provider.selectedSeasons);
    _occasionIds = Set<String>.from(provider.selectedOccasionIds);
    _colorIds = Set<String>.from(provider.selectedColorIds);
    _favoritesOnly = provider.favoritesOnly;
  }

  void _toggle(Set<String> target, String value) {
    setState(() {
      if (target.contains(value)) {
        target.remove(value);
      } else {
        target.add(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final maxHeight = MediaQuery.of(context).size.height * 0.84;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Dolabı Filtrele',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _categoryIds.clear();
                            _seasons.clear();
                            _occasionIds.clear();
                            _colorIds.clear();
                            _favoritesOnly = false;
                          });
                        },
                        child: const Text('Temizle'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Yalnızca Favoriler',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      value: _favoritesOnly,
                      activeThumbColor: AppColors.inkPrimary,
                      onChanged: (v) => setState(() => _favoritesOnly = v),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kategori',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: catalog.categories.map((cat) {
                        final selected = _categoryIds.contains(cat.id);
                        return FilterChip(
                          label: Text(cat.name),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: AppColors.inkPrimary,
                          backgroundColor: AppColors.surfaceTile,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? AppColors.background
                                : AppColors.inkPrimary,
                          ),
                          shape: const StadiumBorder(side: BorderSide.none),
                          onSelected: (_) => _toggle(_categoryIds, cat.id),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Mevsim',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppSeasons.all.map((s) {
                        final selected = _seasons.contains(s);
                        return FilterChip(
                          label: Text(AppSeasons.labelOf(s)),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: AppColors.inkPrimary,
                          backgroundColor: AppColors.surfaceTile,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? AppColors.background
                                : AppColors.inkPrimary,
                          ),
                          shape: const StadiumBorder(side: BorderSide.none),
                          onSelected: (_) => _toggle(_seasons, s),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Gidilecek Yer',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: catalog.occasions.map((occ) {
                        final selected = _occasionIds.contains(occ.id);
                        return FilterChip(
                          label: Text(occ.name),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: AppColors.inkPrimary,
                          backgroundColor: AppColors.surfaceTile,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? AppColors.background
                                : AppColors.inkPrimary,
                          ),
                          shape: const StadiumBorder(side: BorderSide.none),
                          onSelected: (_) => _toggle(_occasionIds, occ.id),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Renk',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: catalog.colors.map((col) {
                        final selected = _colorIds.contains(col.id);
                        return GestureDetector(
                          onTap: () => _toggle(_colorIds, col.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.inkPrimary
                                  : AppColors.surfaceTile,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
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
                                    fontSize: 12,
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
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: ElevatedButton(
                onPressed: () {
                  context.read<WardrobeProvider>().setFilters(
                        categoryIds: _categoryIds,
                        seasons: _seasons,
                        occasionIds: _occasionIds,
                        colorIds: _colorIds,
                        favoritesOnly: _favoritesOnly,
                      );
                  Navigator.of(context).pop();
                },
                child: const Text('Filtreleri Uygula'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
