// [STİL SORUSU MODELİ] — Kullanıcının stil sorusu ve stil danışmanının yanıtı.
import 'package:cloud_firestore/cloud_firestore.dart';

/// `style_requests` koleksiyonunu temsil eden Stil Danışmanına Sor modeli (1 Soru + 1 Yanıt).
class StyleRequestModel {
  const StyleRequestModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.occasionId,
    required this.question,
    this.wardrobeItemId,
    this.itemImageUrl,
    this.status = 'open',
    this.stylistId,
    this.stylistName,
    this.answer,
    this.recommendedColorIds = const [],
    this.createdAt,
    this.answeredAt,
  });

  final String id;
  final String userId;
  final String userName;
  final String? wardrobeItemId;
  final String? itemImageUrl;
  final String occasionId;
  final String question;
  final String status; // open | answered
  final String? stylistId;
  final String? stylistName;
  final String? answer;
  final List<String> recommendedColorIds;
  final DateTime? createdAt;
  final DateTime? answeredAt;

  bool get isAnswered => status == 'answered' && (answer?.isNotEmpty ?? false);

  factory StyleRequestModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return StyleRequestModel(
      id: doc.id,
      userId: (data['userId'] as String?) ?? '',
      userName: (data['userName'] as String?) ?? 'Üye',
      wardrobeItemId: data['wardrobeItemId'] as String?,
      itemImageUrl: data['itemImageUrl'] as String?,
      occasionId: (data['occasionId'] as String?) ?? 'occ_daily',
      question: (data['question'] as String?) ?? '',
      status: (data['status'] as String?) ?? 'open',
      stylistId: data['stylistId'] as String?,
      stylistName: data['stylistName'] as String?,
      answer: data['answer'] as String?,
      recommendedColorIds: (data['recommendedColorIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      createdAt: _parseDate(data['createdAt']),
      answeredAt: _parseDate(data['answeredAt']),
    );
  }

  Map<String, dynamic> toCreateFirestoreMap() => {
        'userId': userId,
        'userName': userName,
        'wardrobeItemId': wardrobeItemId,
        'itemImageUrl': itemImageUrl,
        'occasionId': occasionId,
        'question': question.trim(),
        'status': 'open',
        'stylistId': null,
        'stylistName': null,
        'answer': null,
        'recommendedColorIds': const <String>[],
        'createdAt': FieldValue.serverTimestamp(),
        'answeredAt': null,
      };

  StyleRequestModel copyWith({
    String? id,
    String? status,
    String? stylistId,
    String? stylistName,
    String? answer,
    List<String>? recommendedColorIds,
    DateTime? answeredAt,
  }) {
    return StyleRequestModel(
      id: id ?? this.id,
      userId: userId,
      userName: userName,
      wardrobeItemId: wardrobeItemId,
      itemImageUrl: itemImageUrl,
      occasionId: occasionId,
      question: question,
      status: status ?? this.status,
      stylistId: stylistId ?? this.stylistId,
      stylistName: stylistName ?? this.stylistName,
      answer: answer ?? this.answer,
      recommendedColorIds: recommendedColorIds ?? this.recommendedColorIds,
      createdAt: createdAt,
      answeredAt: answeredAt ?? this.answeredAt,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
