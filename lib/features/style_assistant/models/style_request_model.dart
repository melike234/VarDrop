// [STİL SORUSU MODELİ] — Kullanıcının stil sorusu ve stil danışmanının yanıtı.
import 'package:cloud_firestore/cloud_firestore.dart';

/// Stil sorusuna eklenen veya stilistin önerdiği görsel parça.
class StyleAttachment {
  const StyleAttachment({
    required this.title,
    required this.imageUrl,
  });

  final String title;
  final String imageUrl;

  factory StyleAttachment.fromMap(Map<String, dynamic> map) => StyleAttachment(
        title: (map['title'] as String?) ?? '',
        imageUrl: (map['imageUrl'] as String?) ?? '',
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'imageUrl': imageUrl,
      };
}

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
    this.attachedItems = const [],
    this.status = 'open',
    this.stylistId,
    this.stylistName,
    this.answer,
    this.recommendedColorIds = const [],
    this.recommendedItems = const [],
    this.createdAt,
    this.answeredAt,
  });

  final String id;
  final String userId;
  final String userName;
  final String? wardrobeItemId;
  final String? itemImageUrl;
  final List<StyleAttachment> attachedItems;
  final String occasionId;
  final String question;
  final String status; // open | answered
  final String? stylistId;
  final String? stylistName;
  final String? answer;
  final List<String> recommendedColorIds;
  final List<StyleAttachment> recommendedItems;
  final DateTime? createdAt;
  final DateTime? answeredAt;

  /// Eski tekil `itemImageUrl` kayıtlarıyla uyumlu şekilde tüm ekli parçaları döndürür.
  List<StyleAttachment> get effectiveAttachedItems {
    if (attachedItems.isNotEmpty) return attachedItems;
    if (itemImageUrl != null && itemImageUrl!.trim().isNotEmpty) {
      return [StyleAttachment(title: 'Seçili Parça', imageUrl: itemImageUrl!)];
    }
    return const [];
  }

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
      attachedItems: (data['attachedItems'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(StyleAttachment.fromMap)
              .toList() ??
          const [],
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
      recommendedItems: (data['recommendedItems'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(StyleAttachment.fromMap)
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
        'attachedItems': attachedItems.map((e) => e.toMap()).toList(),
        'occasionId': occasionId,
        'question': question.trim(),
        'status': 'open',
        'stylistId': null,
        'stylistName': null,
        'answer': null,
        'recommendedColorIds': const <String>[],
        'recommendedItems': const <Map<String, dynamic>>[],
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
    List<StyleAttachment>? recommendedItems,
    DateTime? answeredAt,
  }) {
    return StyleRequestModel(
      id: id ?? this.id,
      userId: userId,
      userName: userName,
      wardrobeItemId: wardrobeItemId,
      itemImageUrl: itemImageUrl,
      attachedItems: attachedItems,
      occasionId: occasionId,
      question: question,
      status: status ?? this.status,
      stylistId: stylistId ?? this.stylistId,
      stylistName: stylistName ?? this.stylistName,
      answer: answer ?? this.answer,
      recommendedColorIds: recommendedColorIds ?? this.recommendedColorIds,
      recommendedItems: recommendedItems ?? this.recommendedItems,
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
