// [YÖNETİCİ VE İSTATİSTİK SERVİSİ] — Rol atama, hesap yönetimi ve örnek veri yükleme.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/constants/firestore_paths.dart';
import 'package:vardrop/models/analytics_summary.dart';
import 'package:vardrop/models/notification_model.dart';
import 'package:vardrop/models/style_request_model.dart';
import 'package:vardrop/models/user_model.dart';
import 'package:vardrop/models/catalog_models.dart';

/// Bildirim Merkezi ve Admin Paneli için Firestore veri katmanı.
class AdminAnalyticsRepository {
  AdminAnalyticsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _notificationsCol =>
      _firestore.collection(FirestorePaths.notifications);

  CollectionReference<Map<String, dynamic>> get _usersCol =>
      _firestore.collection(FirestorePaths.users);

  // ---------------------------------------------------------------------------
  // Bildirim Merkezi (Tüm Roller)
  // ---------------------------------------------------------------------------
  Future<List<NotificationModel>> fetchUserNotifications(String userId) async {
    final snap =
        await _notificationsCol.where('userId', isEqualTo: userId).get();
    final list = snap.docs.map(NotificationModel.fromFirestore).toList()
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return list;
  }

  /// `firestore.rules` kuralına bire bir uygun: yalnızca `isRead` alanını günceller.
  Future<void> markNotificationRead(String notificationId) async {
    await _notificationsCol.doc(notificationId).update({'isRead': true});
  }

  Future<void> deleteNotification(String notificationId) async {
    await _notificationsCol.doc(notificationId).delete();
  }

  // ---------------------------------------------------------------------------
  // Admin Paneli İşlemleri (Yalnızca `admin`)
  // ---------------------------------------------------------------------------
  Future<List<UserModel>> fetchAllUsers() async {
    final snap = await _usersCol.get();
    final users = snap.docs.map(UserModel.fromFirestore).toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));
    return users;
  }

  Future<List<StyleRequestModel>> fetchAllStyleRequests() async {
    final snap =
        await _firestore.collection(FirestorePaths.styleRequests).get();
    final list = snap.docs.map(StyleRequestModel.fromFirestore).toList()
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return list;
  }

  Future<void> updateUserRole({
    required String targetUid,
    required String newRole,
  }) async {
    final batch = _firestore.batch();
    batch.update(_usersCol.doc(targetUid), {
      'role': newRole,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(_notificationsCol.doc(), {
      'userId': targetUid,
      'type': 'role_changed',
      'title': 'Hesap Rolünüz Güncellendi',
      'body': 'Yeni rolünüz: ${AppRoles.labelOf(newRole)}.',
      'relatedId': targetUid,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Future<void> updateUserActiveStatus({
    required String targetUid,
    required bool isActive,
  }) async {
    await _usersCol.doc(targetUid).update({
      'isActive': isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addCategory({
    required String name,
    required String slotType,
    required int sortOrder,
  }) async {
    await _firestore.collection(FirestorePaths.categories).add({
      'name': name.trim(),
      'slotType': slotType,
      'iconName': 'tshirt',
      'sortOrder': sortOrder,
      'isActive': true,
    });
  }

  Future<void> addOccasion({
    required String name,
    required int sortOrder,
  }) async {
    await _firestore.collection(FirestorePaths.occasions).add({
      'name': name.trim(),
      'iconName': 'daily',
      'sortOrder': sortOrder,
      'isActive': true,
    });
  }

  Future<void> addColor({
    required String name,
    required String hexCode,
    required int sortOrder,
  }) async {
    await _firestore.collection(FirestorePaths.colors).add({
      'name': name.trim(),
      'hexCode': hexCode.trim(),
      'compatibleColorIds': const ['col_black', 'col_white', 'col_beige'],
      'sortOrder': sortOrder,
      'isActive': true,
    });
  }

  Future<void> deleteCatalogDoc(String collectionPath, String docId) async {
    await _firestore.collection(collectionPath).doc(docId).delete();
  }

  /// Admin tek tıkla varsayılan katalogları ve 2 onaylı örnek Keşfet Lookbook kombinini Firestore'a yükler.
  Future<void> seedCatalogsAndSampleDiscover(
    String adminUid,
    String adminName,
  ) async {
    final batch = _firestore.batch();

    for (final cat in DefaultCatalogs.categories) {
      batch.set(
        _firestore.collection(FirestorePaths.categories).doc(cat.id),
        cat.toFirestore(),
        SetOptions(merge: true),
      );
    }
    for (final col in DefaultCatalogs.colors) {
      batch.set(
        _firestore.collection(FirestorePaths.colors).doc(col.id),
        col.toFirestore(),
        SetOptions(merge: true),
      );
    }
    for (final occ in DefaultCatalogs.occasions) {
      batch.set(
        _firestore.collection(FirestorePaths.occasions).doc(occ.id),
        occ.toFirestore(),
        SetOptions(merge: true),
      );
    }

    // Örnek Onaylı Lookbook 1
    final post1 =
        _firestore.collection(FirestorePaths.discoverPosts).doc('seed_post_1');
    batch.set(post1, {
      'authorId': adminUid,
      'authorName': adminName.isEmpty ? 'Stylist Selin' : adminName,
      'authorRole': 'admin',
      'title': 'Minimalist Sonbahar Ofis Kombini',
      'description': 'Bej trençkot, beyaz gömlek ve straight jean uyumu.',
      'imageUrl': DefaultCatalogs.sampleGarmentPhotos[0]['url'],
      'imagePublicId': null,
      'occasionId': 'occ_office',
      'season': AppSeasons.autumn,
      'status': 'approved',
      'moderationNote': null,
      'likeCount': 12,
      'saveCount': 5,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      _firestore
          .collection(FirestorePaths.discoverPostItems)
          .doc('seed_post_1_item_1'),
      {
        'postId': 'seed_post_1',
        'authorId': adminUid,
        'title': 'Oversize Bej Trençkot',
        'categoryId': 'cat_coat',
        'slotType': SlotTypes.outerwear,
        'colorId': 'col_beige',
        'brand': 'Mango',
        'productUrl': 'https://shop.mango.com/tr',
        'sortOrder': 0,
      },
    );
    batch.set(
      _firestore
          .collection(FirestorePaths.discoverPostItems)
          .doc('seed_post_1_item_2'),
      {
        'postId': 'seed_post_1',
        'authorId': adminUid,
        'title': 'Straight Denim Jean',
        'categoryId': 'cat_jeans',
        'slotType': SlotTypes.bottom,
        'colorId': 'col_blue',
        'brand': 'Levi\'s',
        'productUrl': 'https://www.levis.com.tr',
        'sortOrder': 1,
      },
    );

    // Örnek Onaylı Lookbook 2
    final post2 =
        _firestore.collection(FirestorePaths.discoverPosts).doc('seed_post_2');
    batch.set(post2, {
      'authorId': adminUid,
      'authorName': adminName.isEmpty ? 'Stylist Mert' : adminName,
      'authorRole': 'admin',
      'title': 'Hafta Sonu Şehir Turu',
      'description': 'Siyah deri ceket ve beyaz sneaker ile zahmetsiz stil.',
      'imageUrl': DefaultCatalogs.sampleGarmentPhotos[4]['url'],
      'imagePublicId': null,
      'occasionId': 'occ_daily',
      'season': AppSeasons.spring,
      'status': 'approved',
      'moderationNote': null,
      'likeCount': 19,
      'saveCount': 8,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      _firestore
          .collection(FirestorePaths.discoverPostItems)
          .doc('seed_post_2_item_1'),
      {
        'postId': 'seed_post_2',
        'authorId': adminUid,
        'title': 'Siyah Ceket',
        'categoryId': 'cat_blazer',
        'slotType': SlotTypes.outerwear,
        'colorId': 'col_black',
        'brand': 'Zara',
        'productUrl': 'https://www.zara.com/tr',
        'sortOrder': 0,
      },
    );
    batch.set(
      _firestore
          .collection(FirestorePaths.discoverPostItems)
          .doc('seed_post_2_item_2'),
      {
        'postId': 'seed_post_2',
        'authorId': adminUid,
        'title': 'Beyaz Deri Sneaker',
        'categoryId': 'cat_sneaker',
        'slotType': SlotTypes.shoes,
        'colorId': 'col_white',
        'brand': 'Adidas',
        'productUrl': null,
        'sortOrder': 1,
      },
    );

    await batch.commit();
  }

  Future<AdminSystemStats> fetchSystemStats() async {
    final results = await Future.wait([
      _usersCol.get(),
      _firestore.collection(FirestorePaths.wardrobeItems).get(),
      _firestore.collection(FirestorePaths.outfits).get(),
      _firestore.collection(FirestorePaths.discoverPosts).get(),
      _firestore.collection(FirestorePaths.styleRequests).get(),
      _firestore
          .collection(FirestorePaths.contentReports)
          .where('status', isEqualTo: 'open')
          .get(),
    ]);

    return AdminSystemStats(
      userCount: results[0].size,
      wardrobeItemCount: results[1].size,
      outfitCount: results[2].size,
      discoverPostCount: results[3].size,
      styleRequestCount: results[4].size,
      openReportCount: results[5].size,
    );
  }
}
