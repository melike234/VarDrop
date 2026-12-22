// [GARDIROP FİLTRE ÇEKMECESİ] — Kategori, renk, mevsim ve arşiv filtreleme alt penceresi.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Mevsim, Gidilecek Yer ve Renk filtreleme Bottom Sheet bileşeni.
class WardrobeFilterSheet extends StatefulWidget {
  const WardrobeFilterSheet({super.key});

  @override
  State<WardrobeFilterSheet> createState() => _WardrobeFilterSheetState();
}

class _WardrobeFilterSheetState extends State<WardrobeFilterSheet> {
  String? _season;
  String? _occasionId;
  String? _colorId;

  @override
  void initState() {
    super.initState();
    final provider = context.read<WardrobeProvider>();
    _season = provider.selectedSeason;
    _occasionId = provider.selectedOccasionId;
    _colorId = provider.selectedColorId;
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();

    return SafeArea(
      child: SingleChildScrollView(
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
                Text(
                  'Dolabı Filtrele',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _season = null;
                      _occasionId = null;
                      _colorId = null;
                    });
                  },
                  child: const Text('Temizle'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Mevsim', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppSeasons.all.map((s) {
                final selected = _season == s;
                return ChoiceChip(
                  label: Text(AppSeasons.labelOf(s)),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.inkPrimary,
                  backgroundColor: AppColors.surfaceTile,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:
                        selected ? AppColors.background : AppColors.inkPrimary,
                  ),
                  shape: const StadiumBorder(side: BorderSide.none),
                  onSelected: (_) {
                    setState(() => _season = selected ? null : s);
                  },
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
                final selected = _occasionId == occ.id;
                return ChoiceChip(
                  label: Text(occ.name),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.inkPrimary,
                  backgroundColor: AppColors.surfaceTile,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:
                        selected ? AppColors.background : AppColors.inkPrimary,
                  ),
                  shape: const StadiumBorder(side: BorderSide.none),
                  onSelected: (_) {
                    setState(() => _occasionId = selected ? null : occ.id);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Text('Renk', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: catalog.colors.map((col) {
                final selected = _colorId == col.id;
                return GestureDetector(
                  onTap: () {
                    setState(() => _colorId = selected ? null : col.id);
                  },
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
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                context.read<WardrobeProvider>().setAdvancedFilters(
                      season: _season,
                      occasionId: _occasionId,
                      colorId: _colorId,
                    );
                Navigator.of(context).pop();
              },
              child: const Text('Filtreleri Uygula'),
            ),
          ],
        ),
      ),
    );
  }
}
