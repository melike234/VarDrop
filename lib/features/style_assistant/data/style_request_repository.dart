// [STİL SORUSU SERVİSİ] — style_requests Firestore işlemleri.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vardrop/core/constants/firestore_paths.dart';
import 'package:vardrop/features/style_assistant/models/style_request_model.dart';

/// `style_requests` Firestore CRUD veri katmanı.
class StyleRequestRepository {
  StyleRequestRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _requestsCol =>
      _firestore.collection(FirestorePaths.styleRequests);

  Future<List<StyleRequestModel>> fetchUserRequests(String userId) async {
    final snap = await _requestsCol.where('userId', isEqualTo: userId).get();
    final items = snap.docs.map(StyleRequestModel.fromFirestore).toList()
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
    return items;
  }

  Future<StyleRequestModel> createRequest(StyleRequestModel draft) async {
    final docRef = _requestsCol.doc();
    await docRef.set(draft.toCreateFirestoreMap());
    return draft.copyWith(id: docRef.id);
  }

  Future<void> deleteOpenRequest(String requestId) async {
    await _requestsCol.doc(requestId).delete();
  }
}
