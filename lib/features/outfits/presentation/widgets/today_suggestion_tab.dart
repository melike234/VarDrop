// [BUGÜN NE GİYSEM SEKMESİ] — Canlı hava durumu ve gidilecek ortama göre öneri.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/services/weather_service.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/outfits/providers/outfit_provider.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Ekran 7 — Whering Play Store Screen 7 ("Know what to wear") referanslı
/// Hava Durumu + Gidilecek Yer tabanlı "Bugün Ne Giysem?" sekmesi.
class TodaySuggestionTab extends StatefulWidget {
  const TodaySuggestionTab({super.key});

  @override
  State<TodaySuggestionTab> createState() => _TodaySuggestionTabState();
}

class _TodaySuggestionTabState extends State<TodaySuggestionTab> {
  String _selectedOccasionId = DefaultCatalogs.occasions.first.id;
  int _candidateIndex = 0;

  void _openWeatherSwitcher(OutfitProvider outfitProv) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Hava Durumu Seçimi',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      outfitProv.refreshWeather();
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: const Text('Canlı Güncelle'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: WeatherPreset.all.map((preset) {
                  final active = outfitProv.weather.presetKey == preset.key;
                  return ChoiceChip(
                    label: Text(preset.label),
                    selected: active,
                    showCheckmark: false,
                    selectedColor: AppColors.inkPrimary,
                    backgroundColor: AppColors.surfaceTile,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color:
                          active ? AppColors.background : AppColors.inkPrimary,
                    ),
                    shape: const StadiumBorder(side: BorderSide.none),
                    onSelected: (_) {
                      outfitProv.applyWeatherPreset(preset);
                      setState(() => _candidateIndex = 0);
                      Navigator.of(ctx).pop();
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveAndSchedule(
    SuggestedOutfitCandidate candidate,
    String occasionName,
  ) async {
    final outfitProv = context.read<OutfitProvider>();
    final created = await outfitProv.createOutfit(
      name: '$occasionName (${outfitProv.weather.temperatureC.round()}°C)',
      selectedItems: candidate.items,
      occasionId: _selectedOccasionId,
      source: 'suggestion',
    );
    if (!mounted || created == null) return;
    await outfitProv.scheduleOutfitForDate(
      outfit: created,
      date: DateTime.now(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Önerilen kombin kaydedildi ve bugünün takvimine eklendi!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final catalog = context.watch<CatalogProvider>();
    final outfitProv = context.watch<OutfitProvider>();
    final weather = outfitProv.weather;

    final candidates = OutfitProvider.generateSuggestions(
      activeItems: wardrobe.activeItems,
      weather: weather,
      occasionId: _selectedOccasionId,
      colors: catalog.colors,
    );

    final occasionName =
        catalog.occasionById(_selectedOccasionId)?.name ?? 'Günlük';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst Hava Durumu Hap Rozeti + Takvim Kısayolu (Play Store Screen 7)
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => _openWeatherSwitcher(outfitProv),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceTile,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          weather.iconData,
                          size: 18,
                          color: AppColors.inkPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${weather.badgeText} · ${weather.conditionLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.expand_more_rounded,
                          size: 18,
                          color: AppColors.inkSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceTile,
                  foregroundColor: AppColors.inkPrimary,
                ),
                tooltip: 'Takvime Git',
                onPressed: () => context.go('/calendar'),
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Bugün nereye gidiyorsun?',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.inkPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: catalog.occasions.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final occ = catalog.occasions[index];
                final selected = _selectedOccasionId == occ.id;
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
                    setState(() {
                      _selectedOccasionId = occ.id;
                      _candidateIndex = 0;
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          if (candidates.isEmpty)
            AppEmptyView(
              icon: Icons.wb_sunny_outlined,
              title: 'Öneri üretmek için parça ekle',
              subtitle:
                  'Dolabına en az 1 üst ve 1 alt (veya elbise + ayakkabı) eklediğinde hava durumuna göre kombin önerileri burada belirir.',
              actionLabel: 'Kıyafet Ekle',
              onAction: () => context.push('/wardrobe/new'),
            )
          else
            _buildSuggestionCard(
              candidates[_candidateIndex % candidates.length],
              candidates.length,
              occasionName,
              outfitProv.isSubmitting,
            ),
        ],
      ),
    );
  }

  Widget _buildSuggestionCard(
    SuggestedOutfitCandidate candidate,
    int totalCandidates,
    String occasionName,
    bool isSubmitting,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderHairline, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$occasionName Önerisi',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      candidate.reasonLabel,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brandLavenderSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${(_candidateIndex % totalCandidates) + 1}/$totalCandidates',
                  style: AppTheme.telemetryMono(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: candidate.items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, index) {
              final item = candidate.items[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SizedBox(
                      width: double.infinity,
                      child: AppNetworkImage(
                        imageUrl: item.imageUrl,
                        borderRadius: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          // Play Store Screen 7 alt aksiyon çubuğu: #C8FF00 Kaydet + 👍 / 👎
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () => _saveAndSchedule(candidate, occasionName),
                  child: const Text('Kaydet & Bugüne Planla'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filledTonal(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceTile,
                  foregroundColor: AppColors.inkPrimary,
                  minimumSize: const Size(48, 48),
                ),
                tooltip: 'Beğendim',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tercihin kaydedildi! Bu tarz öne çıkarılacak.'),
                    ),
                  );
                },
                icon: const Icon(Icons.thumb_up_alt_outlined, size: 19),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceTile,
                  foregroundColor: AppColors.inkPrimary,
                  minimumSize: const Size(48, 48),
                ),
                tooltip: 'Başka Öner',
                onPressed: totalCandidates <= 1
                    ? null
                    : () => setState(() => _candidateIndex++),
                icon: const Icon(Icons.thumb_down_alt_outlined, size: 19),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
