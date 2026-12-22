// [BİLDİRİM MODELİ] — Uygulama içi bildirim kaydı.
import 'package:cloud_firestore/cloud_firestore.dart';

/// `notifications` koleksiyonunu temsil eden uygulama içi bildirim modeli.
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.relatedId,
    this.isRead = false,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String type; // style_answered | post_approved | post_hidden | role_changed | system
  final String title;
  final String body;
  final String? relatedId;
  final bool isRead;
  final DateTime? createdAt;

  factory NotificationModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return NotificationModel(
      id: doc.id,
      userId: (data['userId'] as String?) ?? '',
      type: (data['type'] as String?) ?? 'system',
      title: (data['title'] as String?) ?? '',
      body: (data['body'] as String?) ?? '',
      relatedId: data['relatedId'] as String?,
      isRead: (data['isRead'] as bool?) ?? false,
      createdAt: _parseDate(data['createdAt']),
    );
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      userId: userId,
      type: type,
      title: title,
      body: body,
      relatedId: relatedId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
