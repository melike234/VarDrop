// [RENK UYUMU MOTORU] — Renk uyumu skoru ve dolaptan tamamlayıcı parça önerisi.
import 'package:flutter/foundation.dart';
import 'package:vardrop/core/utils/error_mapper.dart';
import 'package:vardrop/features/style_assistant/data/style_request_repository.dart';
import 'package:vardrop/features/style_assistant/models/style_request_model.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';

/// Renk Uyumu Motoru ve Stil Danışmanına Sor taleplerini yöneten Provider.
class StyleAssistantProvider extends ChangeNotifier {
  StyleAssistantProvider({
    StyleRequestRepository? repository,
    bool firebaseReady = true,
  })  : _firebaseReady = firebaseReady,
        _repository =
            firebaseReady ? (repository ?? StyleRequestRepository()) : null;

  final bool _firebaseReady;
  final StyleRequestRepository? _repository;

  String? _activeUserId;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  List<StyleRequestModel> _myRequests = const [];

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<StyleRequestModel> get myRequests => _myRequests;

  void syncUser(String? userId) {
    if (_activeUserId == userId) return;
    _activeUserId = userId;
    if (userId == null) {
      _myRequests = const [];
      _errorMessage = null;
      notifyListeners();
    } else {
      loadMyRequests();
    }
  }

  Future<void> loadMyRequests() async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _myRequests = await _repository.fetchUserRequests(uid);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitQuestion({
    required String userName,
    required String occasionId,
    required String question,
    WardrobeItemModel? linkedItem,
    List<WardrobeItemModel> attachedItems = const [],
  }) async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return false;

    final effectiveItems = attachedItems.isNotEmpty
        ? attachedItems
        : (linkedItem != null ? [linkedItem] : const <WardrobeItemModel>[]);
    final first = effectiveItems.isNotEmpty ? effectiveItems.first : null;

    _isSubmitting = true;
    notifyListeners();
    try {
      final draft = StyleRequestModel(
        id: '',
        userId: uid,
        userName: userName,
        wardrobeItemId: first?.id,
        itemImageUrl: first?.imageUrl,
        attachedItems: effectiveItems
            .map(
              (i) => StyleAttachment(title: i.title, imageUrl: i.imageUrl),
            )
            .toList(),
        occasionId: occasionId,
        question: question.trim(),
      );
      final created = await _repository.createRequest(draft);
      _myRequests = [created, ..._myRequests];
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteOpenRequest(String requestId) async {
    if (!_firebaseReady || _repository == null) return false;
    try {
      await _repository.deleteOpenRequest(requestId);
      _myRequests = _myRequests.where((r) => r.id != requestId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  /// Seçilen ana parçanın rengine göre uyumlu renk modellerini döndürür.
  static List<ColorModel> compatibleColorsFor({
    required WardrobeItemModel anchor,
    required List<ColorModel> allColors,
  }) {
    final colorMap = {for (final c in allColors) c.id: c};
    final anchorColor = colorMap[anchor.colorId];
    if (anchorColor == null) return allColors;

    final ids = <String>{
      anchor.colorId,
      ...anchorColor.compatibleColorIds,
    };
    return ids.map((id) => colorMap[id]).whereType<ColorModel>().toList();
  }

  /// Ana parçadan farklı katmanda olup uyumlu renge sahip dolap parçalarını döndürür.
  static List<WardrobeItemModel> complementaryItemsFor({
    required WardrobeItemModel anchor,
    required List<WardrobeItemModel> activeWardrobe,
    required List<ColorModel> allColors,
    String? filterColorId,
  }) {
    final validColorIds = filterColorId != null
        ? {filterColorId}
        : compatibleColorsFor(anchor: anchor, allColors: allColors)
            .map((c) => c.id)
            .toSet();

    return activeWardrobe.where((candidate) {
      if (candidate.id == anchor.id) return false;
      if (candidate.slotType == anchor.slotType) return false;
      return validColorIds.contains(candidate.colorId);
    }).toList();
  }
}
