// [KOMBİN YÖNETİCİSİ] — Hava durumu ve gidilecek yere göre kombin öneri motoru.
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:vardrop/core/constants/turkey_cities.dart';
import 'package:vardrop/core/services/weather_service.dart';
import 'package:vardrop/core/utils/error_mapper.dart';
import 'package:vardrop/features/auth/models/user_model.dart';
import 'package:vardrop/features/outfits/data/outfit_repository.dart';
import 'package:vardrop/features/outfits/models/outfit_model.dart';
import 'package:vardrop/features/outfits/models/outfit_schedule_model.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';

/// Öneri motorunun ürettiği tekil kombin adayı.
class SuggestedOutfitCandidate {
  const SuggestedOutfitCandidate({
    required this.items,
    required this.score,
    required this.reasonLabel,
  });

  final List<WardrobeItemModel> items;
  final int score;
  final String reasonLabel;
}

/// Kombinleri, Takvim planlarını, Hava durumunu ve Akıllı Öneri Motorunu yöneten Provider.
class OutfitProvider extends ChangeNotifier {
  OutfitProvider({
    OutfitRepository? repository,
    WeatherService? weatherService,
    bool firebaseReady = true,
  })  : _firebaseReady = firebaseReady,
        _repository = firebaseReady ? (repository ?? OutfitRepository()) : null,
        _weatherService = weatherService ?? WeatherService();

  final bool _firebaseReady;
  final OutfitRepository? _repository;
  final WeatherService _weatherService;

  String? _activeUserId;
  String _cityName = TurkeyCities.defaultCity.name;
  double _cityLat = TurkeyCities.defaultCity.lat;
  double _cityLon = TurkeyCities.defaultCity.lon;

  bool _isLoading = false;
  bool _isWeatherLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<OutfitModel> _outfits = const [];
  List<OutfitScheduleModel> _schedules = const [];
  WeatherSnapshot _weather = WeatherSnapshot(
    cityName: TurkeyCities.defaultCity.name,
    temperatureC: 18,
    weatherCode: 2,
    isFallback: true,
  );

  bool get isLoading => _isLoading;
  bool get isWeatherLoading => _isWeatherLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<OutfitModel> get outfits => _outfits;
  List<OutfitScheduleModel> get schedules => _schedules;
  WeatherSnapshot get weather => _weather;

  static String dateKeyOf(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);

  List<OutfitScheduleModel> schedulesForDate(DateTime date) {
    final key = dateKeyOf(date);
    return _schedules.where((s) => s.dateKey == key).toList();
  }

  OutfitModel? findOutfitById(String id) {
    for (final o in _outfits) {
      if (o.id == id) return o;
    }
    return null;
  }

  void syncUser(UserModel? user) {
    final newUid = user?.uid;
    final cityChanged = user != null && user.cityName != _cityName;
    if (user != null) {
      _cityName = user.cityName;
      _cityLat = user.cityLat;
      _cityLon = user.cityLon;
    }

    if (_activeUserId != newUid) {
      _activeUserId = newUid;
      if (newUid == null) {
        clear();
      } else {
        loadAll();
        refreshWeather();
      }
    } else if (cityChanged) {
      refreshWeather();
    }
  }

  void clear() {
    _outfits = const [];
    _schedules = const [];
    _errorMessage = null;
    _isLoading = false;
    _isSubmitting = false;
    notifyListeners();
  }

  Future<void> refreshWeather({bool autoDetectLocation = true}) async {
    _isWeatherLoading = true;
    notifyListeners();
    try {
      if (autoDetectLocation) {
        _weather = await _weatherService.fetchAutoWeather(
          fallbackCityName: _cityName,
          fallbackLatitude: _cityLat,
          fallbackLongitude: _cityLon,
        );
      } else {
        _weather = await _weatherService.fetchCurrentWeather(
          cityName: _cityName,
          latitude: _cityLat,
          longitude: _cityLon,
        );
      }
    } finally {
      _isWeatherLoading = false;
      notifyListeners();
    }
  }

  void applyWeatherPreset(WeatherPreset preset) {
    _weather = WeatherSnapshot(
      cityName: _cityName,
      temperatureC: preset.temperatureC,
      weatherCode: preset.weatherCode,
      isFallback: true,
      presetKey: preset.key,
    );
    notifyListeners();
  }

  Future<void> loadAll() async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.fetchUserOutfits(uid),
        _repository.fetchUserSchedules(uid),
      ]);
      _outfits = results[0] as List<OutfitModel>;
      _schedules = results[1] as List<OutfitScheduleModel>;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<OutfitModel?> createOutfit({
    required String name,
    required List<WardrobeItemModel> selectedItems,
    String? occasionId,
    String? season,
    String source = 'swipe',
  }) async {
    final uid = _activeUserId;
    if (uid == null ||
        selectedItems.length < 2 ||
        !_firebaseReady ||
        _repository == null) {
      return null;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final draft = OutfitModel(
        id: '',
        userId: uid,
        name: name.trim().isEmpty ? 'Yeni Kombin' : name.trim(),
        itemIds: selectedItems.map((e) => e.id).toList(),
        occasionId: occasionId,
        season: season ?? _weather.recommendedSeason,
        source: source,
        coverImageUrl: selectedItems.first.imageUrl,
      );
      final created = await _repository.createOutfit(draft);
      _outfits = [created, ..._outfits];
      return created;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(OutfitModel outfit) async {
    if (!_firebaseReady || _repository == null) return;
    final next = !outfit.isFavorite;
    _outfits = _outfits
        .map((o) => o.id == outfit.id ? o.copyWith(isFavorite: next) : o)
        .toList();
    notifyListeners();

    try {
      await _repository.toggleFavoriteOutfit(outfit.id, next);
    } catch (e) {
      _outfits = _outfits.map((o) => o.id == outfit.id ? outfit : o).toList();
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
    }
  }

  Future<bool> deleteOutfit(String outfitId) async {
    if (!_firebaseReady || _repository == null) return false;
    try {
      await _repository.deleteOutfit(outfitId);
      _outfits = _outfits.where((o) => o.id != outfitId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<OutfitScheduleModel?> scheduleOutfitForDate({
    required OutfitModel outfit,
    required DateTime date,
    String? note,
  }) async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return null;

    _isSubmitting = true;
    notifyListeners();

    try {
      final draft = OutfitScheduleModel(
        id: '',
        userId: uid,
        dateKey: dateKeyOf(date),
        outfitId: outfit.id,
        outfitName: outfit.name,
        coverImageUrl: outfit.coverImageUrl,
        occasionId: outfit.occasionId,
        note: note,
      );
      final created = await _repository.scheduleOutfit(draft);
      _schedules = [..._schedules, created]
        ..sort((a, b) => a.dateKey.compareTo(b.dateKey));
      return created;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteSchedule(String scheduleId) async {
    if (!_firebaseReady || _repository == null) return false;
    try {
      await _repository.deleteSchedule(scheduleId);
      _schedules = _schedules.where((s) => s.id != scheduleId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> markScheduleWorn(OutfitScheduleModel schedule) async {
    if (!_firebaseReady || _repository == null || schedule.isWorn) return false;
    final outfit = findOutfitById(schedule.outfitId);
    final itemIds = outfit?.itemIds ?? const <String>[];

    _schedules = _schedules
        .map((s) => s.id == schedule.id ? s.copyWith(isWorn: true) : s)
        .toList();
    if (outfit != null) {
      _outfits = _outfits
          .map(
            (o) => o.id == outfit.id
                ? o.copyWith(wearCount: o.wearCount + 1)
                : o,
          )
          .toList();
    }
    notifyListeners();

    try {
      await _repository.markScheduleWorn(schedule: schedule, itemIds: itemIds);
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      await loadAll();
      return false;
    }
  }

  /// "Bugün Ne Giysem?": Hava durumu + Gidilecek Yer + Renk Uyumu puanlamasıyla sıralı kombin adayları üretir.
  static List<SuggestedOutfitCandidate> generateSuggestions({
    required List<WardrobeItemModel> activeItems,
    required WeatherSnapshot weather,
    required String occasionId,
    required List<ColorModel> colors,
  }) {
    final tops =
        activeItems.where((i) => i.slotType == SlotTypes.top).toList();
    final bottoms =
        activeItems.where((i) => i.slotType == SlotTypes.bottom).toList();
    final fullbodies =
        activeItems.where((i) => i.slotType == SlotTypes.fullbody).toList();
    final outerwears =
        activeItems.where((i) => i.slotType == SlotTypes.outerwear).toList();
    final shoes =
        activeItems.where((i) => i.slotType == SlotTypes.shoes).toList();

    final colorMap = {for (final c in colors) c.id: c};
    final season = weather.recommendedSeason;

    int scoreItem(WardrobeItemModel item) {
      var s = 0;
      if (item.occasionIds.contains(occasionId)) s += 3;
      if (item.seasons.contains(season)) s += 2;
      if (item.wearCount == 0) s += 1;
      return s;
    }

    bool colorsHarmonize(String c1, String c2) {
      if (c1 == c2) return true;
      final m1 = colorMap[c1];
      if (m1 == null) return false;
      return m1.compatibleColorIds.contains(c2);
    }

    WardrobeItemModel? bestMatch(
      List<WardrobeItemModel> pool,
      String anchorColorId,
    ) {
      if (pool.isEmpty) return null;
      final sorted = [...pool]
        ..sort((a, b) {
          final sa =
              scoreItem(a) + (colorsHarmonize(anchorColorId, a.colorId) ? 2 : 0);
          final sb =
              scoreItem(b) + (colorsHarmonize(anchorColorId, b.colorId) ? 2 : 0);
          return sb.compareTo(sa);
        });
      return sorted.first;
    }

    final candidates = <SuggestedOutfitCandidate>[];

    // 1. Üst + Alt (+ serin havada Dış Giyim + varsa Ayakkabı) kombinasyonları
    for (final top in tops) {
      for (final bottom in bottoms) {
        final harmony = colorsHarmonize(top.colorId, bottom.colorId);
        var total = scoreItem(top) + scoreItem(bottom) + (harmony ? 3 : 0);
        final chosen = <WardrobeItemModel>[top, bottom];

        if (weather.needsOuterwear && outerwears.isNotEmpty) {
          final coat = bestMatch(outerwears, top.colorId);
          if (coat != null) {
            chosen.insert(0, coat);
            total += scoreItem(coat);
          }
        }
        if (shoes.isNotEmpty) {
          final shoe = bestMatch(shoes, bottom.colorId);
          if (shoe != null) {
            chosen.add(shoe);
            total += scoreItem(shoe);
          }
        }

        final reasonParts = <String>[
          '${weather.temperatureC.round()}°C ${AppSeasons.labelOf(season)} uyumlu',
          if (harmony) 'Renk uyumlu palet',
        ];
        candidates.add(
          SuggestedOutfitCandidate(
            items: chosen,
            score: total,
            reasonLabel: reasonParts.join(' · '),
          ),
        );
      }
    }

    // 2. Elbise / Tek Parça kombinasyonları
    for (final dress in fullbodies) {
      final chosen = <WardrobeItemModel>[dress];
      var total = scoreItem(dress) * 2;
      if (weather.needsOuterwear && outerwears.isNotEmpty) {
        final coat = bestMatch(outerwears, dress.colorId);
        if (coat != null) {
          chosen.insert(0, coat);
          total += scoreItem(coat);
        }
      }
      if (shoes.isNotEmpty) {
        final shoe = bestMatch(shoes, dress.colorId);
        if (shoe != null) {
          chosen.add(shoe);
          total += scoreItem(shoe);
        }
      }
      if (chosen.length >= 2) {
        candidates.add(
          SuggestedOutfitCandidate(
            items: chosen,
            score: total,
            reasonLabel:
                '${weather.temperatureC.round()}°C tek parça şık kombin',
          ),
        );
      }
    }

    candidates.sort((a, b) => b.score.compareTo(a.score));
    return candidates.take(12).toList();
  }
}
