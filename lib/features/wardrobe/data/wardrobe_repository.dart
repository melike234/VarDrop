// [GARDIROP SERVİSİ] — Kıyafet CRUD ve 'Bugün Giydim' (wear_logs) veritabanı işlemleri.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:vardrop/core/constants/firestore_paths.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';

/// `wardrobe_items` ve `wear_logs` Cloud Firestore işlemlerini yöneten veri katmanı.
class WardrobeRepository {
  WardrobeRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _itemsCol =>
      _firestore.collection(FirestorePaths.wardrobeItems);

  CollectionReference<Map<String, dynamic>> get _wearLogsCol =>
      _firestore.collection(FirestorePaths.wearLogs);

  Future<List<WardrobeItemModel>> fetchUserItems(String userId) async {
    final snap = await _itemsCol.where('userId', isEqualTo: userId).get();
    final items = snap.docs.map(WardrobeItemModel.fromFirestore).toList()
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return items;
  }

  Future<WardrobeItemModel> createItem(WardrobeItemModel draft) async {
    final docRef = _itemsCol.doc();
    final now = DateTime.now();
    await docRef.set(draft.toCreateFirestoreMap());
    return draft.copyWith(
      id: docRef.id,
      updatedAt: now,
    );
  }

  Future<WardrobeItemModel> updateItem(WardrobeItemModel item) async {
    await _itemsCol.doc(item.id).update(item.toUpdateFirestoreMap());
    return item.copyWith(updatedAt: DateTime.now());
  }

  Future<void> toggleFavorite(String itemId, bool isFavorite) async {
    await _itemsCol.doc(itemId).update({
      'isFavorite': isFavorite,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleArchive(String itemId, bool isArchived) async {
    await _itemsCol.doc(itemId).update({
      'isArchived': isArchived,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Atomik "Bugün Giydim": hem parçanın `wearCount` sayacını artırır, hem `wear_logs` kaydı açar.
  Future<void> markWornToday({
    required String userId,
    required String itemId,
    String? occasionId,
  }) async {
    final batch = _firestore.batch();
    final itemRef = _itemsCol.doc(itemId);
    final logRef = _wearLogsCol.doc();
    final wornDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    batch.update(itemRef, {
      'wearCount': FieldValue.increment(1),
      'lastWornAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    batch.set(logRef, {
      'userId': userId,
      'wardrobeItemIds': [itemId],
      'outfitId': null,
      'wornDate': wornDate,
      'occasionId': occasionId,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Future<void> deleteItem(String itemId) async {
    await _itemsCol.doc(itemId).delete();
  }
}
