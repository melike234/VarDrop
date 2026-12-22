// [GARDIROP YÖNETİCİSİ] — Kıyafet listesi, arama, filtreleme ve arşiv durumunu yönetir.
import 'package:flutter/foundation.dart';
import 'package:vardrop/core/utils/error_mapper.dart';
import 'package:vardrop/features/wardrobe/data/wardrobe_repository.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';

/// Kullanıcının Dijital Gardırobunu, arama/filtrelerini ve Arşivlenenler durumunu yöneten Provider.
class WardrobeProvider extends ChangeNotifier {
  WardrobeProvider({
    WardrobeRepository? repository,
    bool firebaseReady = true,
  })  : _firebaseReady = firebaseReady,
        _repository = firebaseReady ? (repository ?? WardrobeRepository()) : null;

  final bool _firebaseReady;
  final WardrobeRepository? _repository;

  String? _activeUserId;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  List<WardrobeItemModel> _allItems = const [];

  // Filtre durumları
  String _searchQuery = '';
  String? _selectedCategoryId;
  String? _selectedSeason;
  String? _selectedOccasionId;
  String? _selectedColorId;
  bool _favoritesOnly = false;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<WardrobeItemModel> get allItems => _allItems;

  String get searchQuery => _searchQuery;
  String? get selectedCategoryId => _selectedCategoryId;
  String? get selectedSeason => _selectedSeason;
  String? get selectedOccasionId => _selectedOccasionId;
  String? get selectedColorId => _selectedColorId;
  bool get favoritesOnly => _favoritesOnly;

  bool get hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedCategoryId != null ||
      _selectedSeason != null ||
      _selectedOccasionId != null ||
      _selectedColorId != null ||
      _favoritesOnly;

  List<WardrobeItemModel> get activeItems =>
      _allItems.where((i) => !i.isArchived).toList();

  List<WardrobeItemModel> get archivedItems =>
      _allItems.where((i) => i.isArchived).toList();

  int get favoriteCount => activeItems.where((i) => i.isFavorite).length;

  List<WardrobeItemModel> get filteredActiveItems {
    return filterItems(
      items: activeItems,
      searchQuery: _searchQuery,
      categoryId: _selectedCategoryId,
      season: _selectedSeason,
      occasionId: _selectedOccasionId,
      colorId: _selectedColorId,
      favoritesOnly: _favoritesOnly,
    );
  }

  /// Birim testleriyle doğrulanabilen saf filtreleme fonksiyonu.
  static List<WardrobeItemModel> filterItems({
    required List<WardrobeItemModel> items,
    String searchQuery = '',
    String? categoryId,
    String? season,
    String? occasionId,
    String? colorId,
    bool favoritesOnly = false,
  }) {
    final q = searchQuery.trim().toLowerCase();
    return items.where((item) {
      if (favoritesOnly && !item.isFavorite) return false;
      if (categoryId != null && item.categoryId != categoryId) return false;
      if (season != null && !item.seasons.contains(season)) return false;
      if (occasionId != null && !item.occasionIds.contains(occasionId)) {
        return false;
      }
      if (colorId != null && item.colorId != colorId) return false;
      if (q.isNotEmpty) {
        final inTitle = item.title.toLowerCase().contains(q);
        final inBrand = (item.brand ?? '').toLowerCase().contains(q);
        if (!inTitle && !inBrand) return false;
      }
      return true;
    }).toList();
  }

  WardrobeItemModel? findById(String id) {
    for (final item in _allItems) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Aktif oturum kullanıcısı değiştiğinde `ChangeNotifierProxyProvider` tarafından çağrılır.
  void syncUser(String? userId) {
    if (_activeUserId == userId) return;
    _activeUserId = userId;
    if (userId == null) {
      clear();
    } else {
      loadItems();
    }
  }

  void clear() {
    _allItems = const [];
    _errorMessage = null;
    _isLoading = false;
    _isSubmitting = false;
    resetFilters(notify: false);
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void selectCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void setAdvancedFilters({
    String? season,
    String? occasionId,
    String? colorId,
  }) {
    _selectedSeason = season;
    _selectedOccasionId = occasionId;
    _selectedColorId = colorId;
    notifyListeners();
  }

  void resetFilters({bool notify = true}) {
    _searchQuery = '';
    _selectedCategoryId = null;
    _selectedSeason = null;
    _selectedOccasionId = null;
    _selectedColorId = null;
    _favoritesOnly = false;
    if (notify) notifyListeners();
  }

  Future<void> loadItems() async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allItems = await _repository.fetchUserItems(uid);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<WardrobeItemModel?> addItem(WardrobeItemModel draft) async {
    if (!_firebaseReady || _repository == null) return null;

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _repository.createItem(draft);
      _allItems = [created, ..._allItems];
      return created;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> updateItem(WardrobeItemModel item) async {
    if (!_firebaseReady || _repository == null) return false;

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _repository.updateItem(item);
      _allItems = _allItems
          .map((existing) => existing.id == updated.id ? updated : existing)
          .toList();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(WardrobeItemModel item) async {
    if (!_firebaseReady || _repository == null) return;
    final next = !item.isFavorite;
    _replaceLocal(item.copyWith(isFavorite: next));
    try {
      await _repository.toggleFavorite(item.id, next);
    } catch (e) {
      _replaceLocal(item);
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
    }
  }

  Future<bool> toggleArchive(WardrobeItemModel item) async {
    if (!_firebaseReady || _repository == null) return false;
    final next = !item.isArchived;
    _replaceLocal(item.copyWith(isArchived: next));
    try {
      await _repository.toggleArchive(item.id, next);
      return true;
    } catch (e) {
      _replaceLocal(item);
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> markWornToday(
    WardrobeItemModel item, {
    String? occasionId,
  }) async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return false;

    final now = DateTime.now();
    _replaceLocal(
      item.copyWith(
        wearCount: item.wearCount + 1,
        lastWornAt: now,
      ),
    );
    try {
      await _repository.markWornToday(
        userId: uid,
        itemId: item.id,
        occasionId: occasionId,
      );
      return true;
    } catch (e) {
      _replaceLocal(item);
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteItem(String itemId) async {
    if (!_firebaseReady || _repository == null) return false;
    _isSubmitting = true;
    notifyListeners();

    try {
      await _repository.deleteItem(itemId);
      _allItems = _allItems.where((i) => i.id != itemId).toList();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void _replaceLocal(WardrobeItemModel updated) {
    _allItems = _allItems
        .map((existing) => existing.id == updated.id ? updated : existing)
        .toList();
    notifyListeners();
  }
}
