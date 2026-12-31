// AC-3.2 (3. Modül: Kombinler · 2. Kabul Kriteri · P-3.2) — Hava durumu tabanlı kombin öneri motoru birim testleri.
import 'package:flutter_test/flutter_test.dart';
import 'package:vardrop/core/services/weather_service.dart';
import 'package:vardrop/features/outfits/providers/outfit_provider.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';

void main() {
  group('WeatherSnapshot & OutfitProvider.generateSuggestions', () {
    final items = [
      const WardrobeItemModel(
        id: 'top_office',
        userId: 'u1',
        title: 'Beyaz Gömlek',
        categoryId: 'cat_shirt',
        slotType: SlotTypes.top,
        colorId: 'col_white',
        seasons: [AppSeasons.spring, AppSeasons.autumn],
        occasionIds: ['occ_office'],
        imageUrl: 'https://example.com/shirt.jpg',
      ),
      const WardrobeItemModel(
        id: 'bot_office',
        userId: 'u1',
        title: 'Lacivert Pantolon',
        categoryId: 'cat_trousers',
        slotType: SlotTypes.bottom,
        colorId: 'col_navy',
        seasons: [AppSeasons.spring, AppSeasons.autumn],
        occasionIds: ['occ_office'],
        imageUrl: 'https://example.com/pants.jpg',
      ),
      const WardrobeItemModel(
        id: 'coat_cold',
        userId: 'u1',
        title: 'Bej Trençkot',
        categoryId: 'cat_coat',
        slotType: SlotTypes.outerwear,
        colorId: 'col_beige',
        seasons: [AppSeasons.autumn, AppSeasons.winter],
        occasionIds: ['occ_office', 'occ_daily'],
        imageUrl: 'https://example.com/coat.jpg',
      ),
      const WardrobeItemModel(
        id: 'shoe_1',
        userId: 'u1',
        title: 'Siyah Loafer',
        categoryId: 'cat_boots',
        slotType: SlotTypes.shoes,
        colorId: 'col_black',
        seasons: [AppSeasons.autumn, AppSeasons.spring],
        occasionIds: ['occ_office'],
        imageUrl: 'https://example.com/shoe.jpg',
      ),
    ];

    test('includes outerwear automatically on cold/rainy weather (<17C)', () {
      const coolWeather = WeatherSnapshot(
        cityName: 'İstanbul',
        temperatureC: 11,
        weatherCode: 61,
      );
      expect(coolWeather.needsOuterwear, isTrue);
      expect(coolWeather.recommendedSeason, AppSeasons.autumn);

      final suggestions = OutfitProvider.generateSuggestions(
        activeItems: items,
        weather: coolWeather,
        occasionId: 'occ_office',
        colors: DefaultCatalogs.colors,
      );

      expect(suggestions, isNotEmpty);
      expect(
        suggestions.first.items.any((i) => i.slotType == SlotTypes.outerwear),
        isTrue,
      );
    });

    test('omits outerwear on warm summer weather (>=23C)', () {
      const warmWeather = WeatherSnapshot(
        cityName: 'Antalya',
        temperatureC: 27,
        weatherCode: 0,
      );
      expect(warmWeather.needsOuterwear, isFalse);
      expect(warmWeather.recommendedSeason, AppSeasons.summer);

      final suggestions = OutfitProvider.generateSuggestions(
        activeItems: items,
        weather: warmWeather,
        occasionId: 'occ_office',
        colors: DefaultCatalogs.colors,
      );

      expect(suggestions, isNotEmpty);
      expect(
        suggestions.first.items.any((i) => i.slotType == SlotTypes.outerwear),
        isFalse,
      );
    });
  });
}
