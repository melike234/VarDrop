// [KOMBİN VE TAKVİM SERVİSİ] — outfits ve outfit_schedules Firestore işlemleri.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vardrop/core/constants/firestore_paths.dart';
import 'package:vardrop/features/outfits/models/outfit_model.dart';
import 'package:vardrop/features/outfits/models/outfit_schedule_model.dart';

/// `outfits`, `outfit_schedules` ve kombin giyilme kayıtlarını yöneten Firestore veri katmanı.
class OutfitRepository {
  OutfitRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _outfitsCol =>
      _firestore.collection(FirestorePaths.outfits);

  CollectionReference<Map<String, dynamic>> get _schedulesCol =>
      _firestore.collection(FirestorePaths.outfitSchedules);

  CollectionReference<Map<String, dynamic>> get _wardrobeCol =>
      _firestore.collection(FirestorePaths.wardrobeItems);

  CollectionReference<Map<String, dynamic>> get _wearLogsCol =>
      _firestore.collection(FirestorePaths.wearLogs);

  Future<List<OutfitModel>> fetchUserOutfits(String userId) async {
    final snap = await _outfitsCol.where('userId', isEqualTo: userId).get();
    final items = snap.docs.map(OutfitModel.fromFirestore).toList()
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return items;
  }

  Future<List<OutfitScheduleModel>> fetchUserSchedules(String userId) async {
    final snap = await _schedulesCol.where('userId', isEqualTo: userId).get();
    final items = snap.docs.map(OutfitScheduleModel.fromFirestore).toList()
      ..sort((a, b) => a.dateKey.compareTo(b.dateKey));
    return items;
  }

  Future<OutfitModel> createOutfit(OutfitModel draft) async {
    final docRef = _outfitsCol.doc();
    await docRef.set(draft.toCreateFirestoreMap());
    return draft.copyWith(id: docRef.id, updatedAt: DateTime.now());
  }

  Future<void> toggleFavoriteOutfit(String outfitId, bool isFavorite) async {
    await _outfitsCol.doc(outfitId).update({
      'isFavorite': isFavorite,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteOutfit(String outfitId) async {
    await _outfitsCol.doc(outfitId).delete();
  }

  Future<OutfitScheduleModel> scheduleOutfit(OutfitScheduleModel draft) async {
    final docRef = _schedulesCol.doc();
    await docRef.set(draft.toCreateFirestoreMap());
    return draft.copyWith(id: docRef.id);
  }

  Future<void> deleteSchedule(String scheduleId) async {
    await _schedulesCol.doc(scheduleId).delete();
  }

  /// Takvimde planlanan kombini giyildi işaretler:
  /// `outfit_schedules.isWorn = true`, `outfits.wearCount + 1`, tüm parçaların `wearCount + 1` ve `wear_logs` ekleme.
  Future<void> markScheduleWorn({
    required OutfitScheduleModel schedule,
    required List<String> itemIds,
  }) async {
    final batch = _firestore.batch();

    batch.update(_schedulesCol.doc(schedule.id), {'isWorn': true});
    batch.update(_outfitsCol.doc(schedule.outfitId), {
      'wearCount': FieldValue.increment(1),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    for (final itemId in itemIds) {
      batch.update(_wardrobeCol.doc(itemId), {
        'wearCount': FieldValue.increment(1),
        'lastWornAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    batch.set(_wearLogsCol.doc(), {
      'userId': schedule.userId,
      'wardrobeItemIds': itemIds,
      'outfitId': schedule.outfitId,
      'wornDate': schedule.dateKey,
      'occasionId': schedule.occasionId,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }
}
