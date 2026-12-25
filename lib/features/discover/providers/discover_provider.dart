// [KEŞFET YÖNETİCİSİ] — Akış, beğenme ve 'Dolabımda Benzeri Var mı?' eşleştirme motoru.
import 'package:flutter/foundation.dart';
import 'package:vardrop/core/utils/error_mapper.dart';
import 'package:vardrop/features/discover/data/discover_repository.dart';
import 'package:vardrop/features/discover/models/discover_models.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';

/// Keşfet Akışı, "Parçaları Gör" Dolap Eşleştirmesi, Beğeniler ve Klasör/Valiz Provider'ı.
class DiscoverProvider extends ChangeNotifier {
  DiscoverProvider({
    DiscoverRepository? repository,
    bool firebaseReady = true,
  })  : _firebaseReady = firebaseReady,
        _repository = firebaseReady ? (repository ?? DiscoverRepository()) : null;

  final bool _firebaseReady;
  final DiscoverRepository? _repository;

  String? _activeUserId;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<DiscoverPostModel> _posts = const [];
  List<PostLikeModel> _likes = const [];
  List<SavedCollectionModel> _collections = const [];
  final Map<String, List<DiscoverPostItemModel>> _breakdownCache = {};
  final Map<String, List<String>> _collectionPreviewUrls = {};
  Set<String> _postsWithBreakdown = {};
  final Set<String> _dislikedPostIds = {};

  String? _selectedOccasionId;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<DiscoverPostModel> get posts => _posts;
  List<PostLikeModel> get likes => _likes;
  List<SavedCollectionModel> get collections => _collections;
  String? get selectedOccasionId => _selectedOccasionId;

  bool hasBreakdown(String postId) => _postsWithBreakdown.contains(postId);
  bool isDisliked(String postId) => _dislikedPostIds.contains(postId);

  List<String> previewUrlsForCollection(String collectionId) =>
      _collectionPreviewUrls[collectionId] ?? const [];

  List<DiscoverPostModel> get filteredPosts {
    if (_selectedOccasionId == null) return _posts;
    return _posts
        .where((p) => p.occasionId == _selectedOccasionId)
        .toList();
  }

  bool isLiked(String postId) => _likes.any((l) => l.postId == postId);

  void selectOccasion(String? occasionId) {
    _selectedOccasionId = occasionId;
    notifyListeners();
  }

  void syncUser(String? userId) {
    if (_activeUserId == userId) return;
    _activeUserId = userId;
    if (userId == null) {
      clear();
    } else {
      loadAll();
    }
  }

  void clear() {
    _posts = const [];
    _likes = const [];
    _collections = const [];
    _breakdownCache.clear();
    _collectionPreviewUrls.clear();
    _postsWithBreakdown = {};
    _dislikedPostIds.clear();
    _errorMessage = null;
    _selectedOccasionId = null;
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
        _repository.fetchApprovedPosts(),
        _repository.fetchUserLikes(uid),
        _repository.fetchUserCollections(uid),
        _repository.fetchPostIdsWithBreakdown(),
      ]);
      _posts = results[0] as List<DiscoverPostModel>;
      _likes = results[1] as List<PostLikeModel>;
      _collections = results[2] as List<SavedCollectionModel>;
      _postsWithBreakdown = results[3] as Set<String>;
      _errorMessage = null;
      _prefetchCollectionPreviews(uid);
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<DiscoverPostItemModel>> fetchBreakdown(String postId) async {
    if (_breakdownCache.containsKey(postId)) {
      return _breakdownCache[postId]!;
    }
    if (!_firebaseReady || _repository == null) return const [];
    final items = await _repository.fetchPostBreakdown(postId);
    _breakdownCache[postId] = items;
    return items;
  }

  void invalidateBreakdownCache(String postId) {
    _breakdownCache.remove(postId);
  }

  /// Kullanıcı gönderiyi beğenmediğinde (👎) olumsuz geri bildirimi kaydeder
  /// ve moderatör incelemesi için `content_reports` kuyruğuna düşürür.
  Future<bool> dislikePost(DiscoverPostModel post) async {
    if (_dislikedPostIds.contains(post.id)) return true;
    final ok = await reportPost(
      post: post,
      reason: 'low_quality',
      details: 'Kullanıcı gönderiyi beğenmedi (👎) — moderatör incelemesi.',
    );
    if (ok) {
      _dislikedPostIds.add(post.id);
      notifyListeners();
    }
    return ok;
  }

  Future<void> toggleLike(DiscoverPostModel post) async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return;

    final liked = isLiked(post.id);
    try {
      await _repository.toggleLike(
        userId: uid,
        post: post,
        currentlyLiked: liked,
      );
      if (liked) {
        _likes = _likes.where((l) => l.postId != post.id).toList();
        _posts = _posts
            .map(
              (p) => p.id == post.id
                  ? p.copyWith(
                      likeCount: p.likeCount > 0 ? p.likeCount - 1 : 0,
                    )
                  : p,
            )
            .toList();
      } else {
        _likes = [
          PostLikeModel(
            id: '${uid}_${post.id}',
            userId: uid,
            postId: post.id,
            postTitle: post.title,
            postImageUrl: post.imageUrl,
            createdAt: DateTime.now(),
          ),
          ..._likes,
        ];
        _posts = _posts
            .map(
              (p) => p.id == post.id
                  ? p.copyWith(likeCount: p.likeCount + 1)
                  : p,
            )
            .toList();
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
    }
  }

  Future<SavedCollectionModel?> createCollection({
    required String name,
    required String collectionType,
  }) async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return null;

    _isSubmitting = true;
    notifyListeners();
    try {
      final created = await _repository.createCollection(
        userId: uid,
        name: name,
        collectionType: collectionType,
      );
      _collections = [created, ..._collections];
      return created;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCollection(String collectionId) async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return false;

    try {
      await _repository.deleteCollection(collectionId, uid);
      _collections = _collections.where((c) => c.id != collectionId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<void> _prefetchCollectionPreviews(String uid) async {
    if (!_firebaseReady || _repository == null) return;
    final nonEmpty = _collections.where((c) => c.itemCount > 0).toList();
    if (nonEmpty.isEmpty) return;

    await Future.wait(
      nonEmpty.map((col) async {
        try {
          final items = await _repository.fetchCollectionItems(
            collectionId: col.id,
            userId: uid,
          );
          _collectionPreviewUrls[col.id] = items
              .map((i) => i.previewImageUrl)
              .where((u) => u.trim().isNotEmpty)
              .take(4)
              .toList();
        } catch (_) {}
      }),
    );
    notifyListeners();
  }

  Future<List<SavedCollectionItemModel>> fetchCollectionItems(
    String collectionId,
  ) async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return const [];
    final items = await _repository.fetchCollectionItems(
      collectionId: collectionId,
      userId: uid,
    );
    _collectionPreviewUrls[collectionId] = items
        .map((i) => i.previewImageUrl)
        .where((u) => u.trim().isNotEmpty)
        .take(4)
        .toList();
    notifyListeners();
    return items;
  }

  Future<bool> saveToCollection({
    required SavedCollectionModel collection,
    required String targetType,
    required String targetId,
    required String previewTitle,
    required String previewImageUrl,
    int? currentPostSaveCount,
  }) async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return false;

    try {
      await _repository.addItemToCollection(
        collection: collection,
        userId: uid,
        targetType: targetType,
        targetId: targetId,
        previewTitle: previewTitle,
        previewImageUrl: previewImageUrl,
        currentPostSaveCount: currentPostSaveCount,
      );

      _collections = _collections
          .map(
            (c) => c.id == collection.id
                ? c.copyWith(
                    itemCount: c.itemCount + 1,
                    coverImageUrl: previewImageUrl,
                  )
                : c,
          )
          .toList();

      if (previewImageUrl.trim().isNotEmpty) {
        final prev = List<String>.from(
          _collectionPreviewUrls[collection.id] ?? const [],
        );
        prev.insert(0, previewImageUrl);
        _collectionPreviewUrls[collection.id] = prev.take(4).toList();
      }

      if (targetType == 'discover_post') {
        _posts = _posts
            .map(
              (p) => p.id == targetId
                  ? p.copyWith(saveCount: p.saveCount + 1)
                  : p,
            )
            .toList();
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeFromCollection({
    required SavedCollectionModel collection,
    required SavedCollectionItemModel item,
  }) async {
    if (!_firebaseReady || _repository == null) return false;
    try {
      await _repository.removeItemFromCollection(
        collection: collection,
        item: item,
      );
      _collections = _collections
          .map(
            (c) => c.id == collection.id
                ? c.copyWith(
                    itemCount: c.itemCount > 0 ? c.itemCount - 1 : 0,
                  )
                : c,
          )
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> reportPost({
    required DiscoverPostModel post,
    required String reason,
    String? details,
  }) async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return false;

    try {
      await _repository.submitContentReport(
        postId: post.id,
        postTitle: post.title,
        reporterId: uid,
        reason: reason,
        details: details,
      );
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  /// "Dolabımda Benzeri Var mı?" eşleştirme motoru (Birim testiyle doğrulanabilir saf fonksiyon).
  static WardrobeMatchResult matchWithWardrobe({
    required DiscoverPostItemModel piece,
    required List<WardrobeItemModel> activeWardrobe,
    required List<ColorModel> colors,
  }) {
    // 1. Tam Benzer: Aynı kategori + aynı renk
    for (final item in activeWardrobe) {
      if (item.categoryId == piece.categoryId &&
          item.colorId == piece.colorId) {
        return WardrobeMatchResult(
          tier: WardrobeMatchTier.exact,
          matchedItem: item,
        );
      }
    }

    // 2. Yakın Alternatif: Aynı kategori (veya aynı katman) + aynı renk grubu
    final colorMap = {for (final c in colors) c.id: c};
    final targetGroup = colorMap[piece.colorId]?.colorGroup;

    for (final item in activeWardrobe) {
      final itemGroup = colorMap[item.colorId]?.colorGroup;
      final sameCatOrSlot =
          item.categoryId == piece.categoryId ||
          item.slotType == piece.slotType;
      if (sameCatOrSlot &&
          targetGroup != null &&
          targetGroup == itemGroup) {
        return WardrobeMatchResult(
          tier: WardrobeMatchTier.similar,
          matchedItem: item,
        );
      }
    }

    return const WardrobeMatchResult(tier: WardrobeMatchTier.none);
  }
}
