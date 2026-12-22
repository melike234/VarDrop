// [KATALOG YÖNETİCİSİ] — Uygulama genelindeki kategori, renk ve ortam listelerini tutar.
import 'package:flutter/foundation.dart';
import 'package:vardrop/features/wardrobe/data/catalog_repository.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';

/// Kök seviyede kategori, renk ve gidilecek yer kataloglarını sunan Provider.
class CatalogProvider extends ChangeNotifier {
  CatalogProvider({
    CatalogRepository? repository,
    bool firebaseReady = true,
  })  : _firebaseReady = firebaseReady,
        _repository = firebaseReady ? (repository ?? CatalogRepository()) : null;

  final bool _firebaseReady;
  final CatalogRepository? _repository;

  List<CategoryModel> _categories = DefaultCatalogs.categories;
  List<ColorModel> _colors = DefaultCatalogs.colors;
  List<OccasionModel> _occasions = DefaultCatalogs.occasions;
  bool _isLoaded = false;

  List<CategoryModel> get categories => _categories;
  List<ColorModel> get colors => _colors;
  List<OccasionModel> get occasions => _occasions;
  bool get isLoaded => _isLoaded;

  Future<void> loadCatalogs({bool force = false}) async {
    if ((_isLoaded && !force) || !_firebaseReady || _repository == null) {
      _isLoaded = true;
      return;
    }

    try {
      final results = await Future.wait([
        _repository.fetchCategories(),
        _repository.fetchColors(),
        _repository.fetchOccasions(),
      ]);
      _categories = results[0] as List<CategoryModel>;
      _colors = results[1] as List<ColorModel>;
      _occasions = results[2] as List<OccasionModel>;
      _isLoaded = true;
      notifyListeners();
    } catch (_) {
      // Çevrimdışı veya yetki öncesi durumda varsayılan kataloglar kesintisiz çalışmaya devam eder.
      _isLoaded = true;
    }
  }

  CategoryModel categoryById(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return _categories.first;
  }

  ColorModel colorById(String id) {
    for (final c in _colors) {
      if (c.id == id) return c;
    }
    return _colors.first;
  }

  OccasionModel? occasionById(String id) {
    for (final o in _occasions) {
      if (o.id == id) return o;
    }
    return null;
  }
}
