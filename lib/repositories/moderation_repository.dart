// [MODERASYON SERVİSİ] — Lookbook onayı, reddi ve şikayet yönetimi Firestore işlemleri.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vardrop/core/constants/firestore_paths.dart';
import 'package:vardrop/models/discover_models.dart';
import 'package:vardrop/models/content_report_model.dart';
import 'package:vardrop/models/style_request_model.dart';

/// Stylist Stüdyosu ve Moderatör Paneli için Firestore veri katmanı.
class ModerationRepository {
  ModerationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _postsCol =>
      _firestore.collection(FirestorePaths.discoverPosts);

  CollectionReference<Map<String, dynamic>> get _postItemsCol =>
      _firestore.collection(FirestorePaths.discoverPostItems);

  CollectionReference<Map<String, dynamic>> get _requestsCol =>
      _firestore.collection(FirestorePaths.styleRequests);

  CollectionReference<Map<String, dynamic>> get _reportsCol =>
      _firestore.collection(FirestorePaths.contentReports);

  CollectionReference<Map<String, dynamic>> get _notificationsCol =>
      _firestore.collection(FirestorePaths.notifications);

  // ---------------------------------------------------------------------------
  // Stylist İşlemleri
  // ---------------------------------------------------------------------------
  Future<List<DiscoverPostModel>> fetchAuthorPosts(String authorId) async {
    final snap = await _postsCol.where('authorId', isEqualTo: authorId).get();
    final list = snap.docs.map(DiscoverPostModel.fromFirestore).toList()
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return list;
  }

  Future<DiscoverPostModel> createLookbookWithPieces({
    required DiscoverPostModel postDraft,
    required List<DiscoverPostItemModel> pieces,
  }) async {
    final batch = _firestore.batch();
    final postRef = _postsCol.doc();

    batch.set(postRef, postDraft.toCreateFirestoreMap());
    for (var i = 0; i < pieces.length; i++) {
      final p = pieces[i];
      final itemRef = _postItemsCol.doc();
      batch.set(itemRef, {
        'postId': postRef.id,
        'authorId': postDraft.authorId,
        'title': p.title.trim(),
        'categoryId': p.categoryId,
        'slotType': p.slotType,
        'colorId': p.colorId,
        'brand': (p.brand?.trim().isEmpty ?? true) ? null : p.brand!.trim(),
        'productUrl': (p.productUrl?.trim().isEmpty ?? true)
            ? null
            : p.productUrl!.trim(),
        'sortOrder': i,
      });
    }

    await batch.commit();
    return postDraft.copyWith(id: postRef.id);
  }

  Future<void> deleteLookbook(String postId, String authorId) async {
    final itemsSnap = await _postItemsCol
        .where('postId', isEqualTo: postId)
        .where('authorId', isEqualTo: authorId)
        .get();
    final batch = _firestore.batch();
    for (final doc in itemsSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_postsCol.doc(postId));
    await batch.commit();
  }

  Future<List<StyleRequestModel>> fetchOpenStyleRequests() async {
    final snap = await _requestsCol.where('status', isEqualTo: 'open').get();
    final list = snap.docs.map(StyleRequestModel.fromFirestore).toList()
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return list;
  }

  Future<void> answerStyleRequest({
    required StyleRequestModel request,
    required String stylistId,
    required String stylistName,
    required String answer,
    required List<String> recommendedColorIds,
    List<StyleAttachment> recommendedItems = const [],
  }) async {
    final batch = _firestore.batch();
    batch.update(_requestsCol.doc(request.id), {
      'status': 'answered',
      'stylistId': stylistId,
      'stylistName': stylistName,
      'answer': answer.trim(),
      'recommendedColorIds': recommendedColorIds,
      'recommendedItems': recommendedItems.map((e) => e.toMap()).toList(),
      'answeredAt': FieldValue.serverTimestamp(),
    });

    batch.set(_notificationsCol.doc(), {
      'userId': request.userId,
      'type': 'style_answered',
      'title': 'Stil Talebin Yanıtlandı!',
      'body': '$stylistName soruna kombin tavsiyesi bıraktı.',
      'relatedId': request.id,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  // ---------------------------------------------------------------------------
  // Moderatör İşlemleri (`firestore.rules` alan kısıtına bire bir uyumlu)
  // ---------------------------------------------------------------------------
  Future<List<DiscoverPostModel>> fetchPendingPosts() async {
    final snap = await _postsCol.where('status', isEqualTo: 'pending').get();
    return snap.docs.map(DiscoverPostModel.fromFirestore).toList();
  }

  Future<void> moderatePostStatus({
    required DiscoverPostModel post,
    required String newStatus, // approved | hidden | rejected
    String? moderationNote,
  }) async {
    final batch = _firestore.batch();
    batch.update(_postsCol.doc(post.id), {
      'status': newStatus,
      'moderationNote': moderationNote,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    batch.set(_notificationsCol.doc(), {
      'userId': post.authorId,
      'type': newStatus == 'approved' ? 'post_approved' : 'post_hidden',
      'title': newStatus == 'approved'
          ? 'Lookbook Gönderin Onaylandı!'
          : 'Lookbook Durumu Güncellendi',
      'body': '"${post.title}" gönderisi $newStatus durumuna alındı.',
      'relatedId': post.id,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<List<ContentReportModel>> fetchOpenReports() async {
    final snap = await _reportsCol.where('status', isEqualTo: 'open').get();
    return snap.docs.map(ContentReportModel.fromFirestore).toList();
  }

  /// Şikayet edilen gönderilerin görsel, yazar ve açıklama detaylarını topluca çeker.
  Future<Map<String, DiscoverPostModel>> fetchPostsByIds(
    Iterable<String> postIds,
  ) async {
    final uniqueIds =
        postIds.map((id) => id.trim()).where((id) => id.isNotEmpty).toSet();
    if (uniqueIds.isEmpty) return const {};

    final docs = await Future.wait(
      uniqueIds.map((id) => _postsCol.doc(id).get()),
    );
    final result = <String, DiscoverPostModel>{};
    for (final doc in docs) {
      if (doc.exists && doc.data() != null) {
        result[doc.id] = DiscoverPostModel.fromFirestore(doc);
      }
    }
    return result;
  }

  Future<void> resolveReport({
    required ContentReportModel report,
    required String reviewerUid,
    required bool hidePost,
  }) async {
    final batch = _firestore.batch();

    if (hidePost) {
      batch.update(_postsCol.doc(report.postId), {
        'status': 'hidden',
        'moderationNote': 'Kullanıcı şikayeti üzerine gizlendi.',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    batch.update(_reportsCol.doc(report.id), {
      'status': hidePost ? 'resolved' : 'dismissed',
      'reviewedBy': reviewerUid,
      'actionTaken': hidePost ? 'post_hidden' : 'no_action',
      'reviewedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}
