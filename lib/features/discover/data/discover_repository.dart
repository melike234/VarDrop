// [KEŞFET VERİTABANI SERVİSİ] — Keşfet akışı, beğeni ve klasör Firestore işlemleri.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vardrop/core/constants/firestore_paths.dart';
import 'package:vardrop/features/discover/models/discover_models.dart';

/// Keşfet, Parçaları Gör, Beğeniler, Klasörler/Valizler ve Şikayet Firestore işlemleri.
class DiscoverRepository {
  DiscoverRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _postsCol =>
      _firestore.collection(FirestorePaths.discoverPosts);

  CollectionReference<Map<String, dynamic>> get _postItemsCol =>
      _firestore.collection(FirestorePaths.discoverPostItems);

  CollectionReference<Map<String, dynamic>> get _likesCol =>
      _firestore.collection(FirestorePaths.postLikes);

  CollectionReference<Map<String, dynamic>> get _collectionsCol =>
      _firestore.collection(FirestorePaths.savedCollections);

  CollectionReference<Map<String, dynamic>> get _collectionItemsCol =>
      _firestore.collection(FirestorePaths.savedCollectionItems);

  CollectionReference<Map<String, dynamic>> get _reportsCol =>
      _firestore.collection(FirestorePaths.contentReports);

  Future<List<DiscoverPostModel>> fetchApprovedPosts() async {
    final snap = await _postsCol.where('status', isEqualTo: 'approved').get();
    final posts = snap.docs.map(DiscoverPostModel.fromFirestore).toList()
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return posts;
  }

  Future<List<DiscoverPostItemModel>> fetchPostBreakdown(String postId) async {
    final snap = await _postItemsCol.where('postId', isEqualTo: postId).get();
    final items = snap.docs.map(DiscoverPostItemModel.fromFirestore).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return items;
  }

  /// Gerçek parça kırılımı (discover_post_items) bulunan gönderi kimliklerini döndürür.
  Future<Set<String>> fetchPostIdsWithBreakdown() async {
    final snap = await _postItemsCol.get();
    return snap.docs
        .map((d) => (d.data()['postId'] as String?) ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();
  }

  Future<List<PostLikeModel>> fetchUserLikes(String userId) async {
    final snap = await _likesCol.where('userId', isEqualTo: userId).get();
    final likes = snap.docs.map(PostLikeModel.fromFirestore).toList()
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return likes;
  }

  Future<void> toggleLike({
    required String userId,
    required DiscoverPostModel post,
    required bool currentlyLiked,
  }) async {
    final likeDocId = '${userId}_${post.id}';
    final batch = _firestore.batch();

    if (currentlyLiked) {
      batch.delete(_likesCol.doc(likeDocId));
      batch.update(_postsCol.doc(post.id), {
        'likeCount': post.likeCount > 0 ? post.likeCount - 1 : 0,
      });
    } else {
      batch.set(_likesCol.doc(likeDocId), {
        'userId': userId,
        'postId': post.id,
        'postTitle': post.title,
        'postImageUrl': post.imageUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });
      batch.update(_postsCol.doc(post.id), {
        'likeCount': post.likeCount + 1,
      });
    }

    await batch.commit();
  }

  Future<List<SavedCollectionModel>> fetchUserCollections(String userId) async {
    final snap = await _collectionsCol.where('userId', isEqualTo: userId).get();
    final list = snap.docs.map(SavedCollectionModel.fromFirestore).toList()
      ..sort((a, b) {
        final aDate = a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return list;
  }

  Future<SavedCollectionModel> createCollection({
    required String userId,
    required String name,
    required String collectionType,
  }) async {
    final docRef = _collectionsCol.doc();
    await docRef.set({
      'userId': userId,
      'name': name.trim(),
      'collectionType': collectionType,
      'coverImageUrl': null,
      'itemCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return SavedCollectionModel(
      id: docRef.id,
      userId: userId,
      name: name.trim(),
      collectionType: collectionType,
    );
  }

  Future<void> deleteCollection(String collectionId, String userId) async {
    final itemsSnap = await _collectionItemsCol
        .where('collectionId', isEqualTo: collectionId)
        .where('userId', isEqualTo: userId)
        .get();
    final batch = _firestore.batch();
    for (final doc in itemsSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_collectionsCol.doc(collectionId));
    await batch.commit();
  }

  Future<List<SavedCollectionItemModel>> fetchCollectionItems({
    required String collectionId,
    required String userId,
  }) async {
    final snap = await _collectionItemsCol
        .where('collectionId', isEqualTo: collectionId)
        .where('userId', isEqualTo: userId)
        .get();
    return snap.docs.map(SavedCollectionItemModel.fromFirestore).toList();
  }

  Future<SavedCollectionItemModel> addItemToCollection({
    required SavedCollectionModel collection,
    required String userId,
    required String targetType,
    required String targetId,
    required String previewTitle,
    required String previewImageUrl,
    int? currentPostSaveCount,
  }) async {
    final batch = _firestore.batch();
    final itemRef = _collectionItemsCol.doc();

    batch.set(itemRef, {
      'collectionId': collection.id,
      'userId': userId,
      'targetType': targetType,
      'targetId': targetId,
      'previewTitle': previewTitle,
      'previewImageUrl': previewImageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });

    batch.update(_collectionsCol.doc(collection.id), {
      'itemCount': collection.itemCount + 1,
      'coverImageUrl': previewImageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (targetType == 'discover_post' && currentPostSaveCount != null) {
      batch.update(_postsCol.doc(targetId), {
        'saveCount': currentPostSaveCount + 1,
      });
    }

    await batch.commit();

    return SavedCollectionItemModel(
      id: itemRef.id,
      collectionId: collection.id,
      userId: userId,
      targetType: targetType,
      targetId: targetId,
      previewTitle: previewTitle,
      previewImageUrl: previewImageUrl,
    );
  }

  Future<void> removeItemFromCollection({
    required SavedCollectionModel collection,
    required SavedCollectionItemModel item,
  }) async {
    final batch = _firestore.batch();
    batch.delete(_collectionItemsCol.doc(item.id));
    batch.update(_collectionsCol.doc(collection.id), {
      'itemCount': collection.itemCount > 0 ? collection.itemCount - 1 : 0,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Future<void> submitContentReport({
    required String postId,
    required String postTitle,
    required String reporterId,
    required String reason,
    String? details,
  }) async {
    await _reportsCol.add({
      'postId': postId,
      'postTitle': postTitle,
      'reporterId': reporterId,
      'reason': reason,
      'details': (details?.trim().isEmpty ?? true) ? null : details!.trim(),
      'status': 'open',
      'reviewedBy': null,
      'actionTaken': null,
      'createdAt': FieldValue.serverTimestamp(),
      'reviewedAt': null,
    });
  }
}
