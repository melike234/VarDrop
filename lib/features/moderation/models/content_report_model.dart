// [İÇERİK ŞİKAYET MODELİ] — Moderatöre bildirilen uygunsuz içerik kaydı.
import 'package:cloud_firestore/cloud_firestore.dart';

/// `content_reports` koleksiyonunu temsil eden içerik şikayeti modeli.
class ContentReportModel {
  const ContentReportModel({
    required this.id,
    required this.postId,
    required this.postTitle,
    required this.reporterId,
    required this.reason,
    this.details,
    this.status = 'open',
    this.reviewedBy,
    this.actionTaken,
    this.createdAt,
    this.reviewedAt,
  });

  final String id;
  final String postId;
  final String postTitle;
  final String reporterId;
  final String reason; // inappropriate | spam | broken_link | other
  final String? details;
  final String status; // open | resolved | dismissed
  final String? reviewedBy;
  final String? actionTaken; // post_hidden | no_action
  final DateTime? createdAt;
  final DateTime? reviewedAt;

  String get reasonLabel {
    switch (reason) {
      case 'low_quality':
        return 'Olumsuz Geri Bildirim (👎)';
      case 'inappropriate':
        return 'Uygunsuz İçerik';
      case 'spam':
        return 'Spam / Yanıltıcı';
      case 'broken_link':
        return 'Bozuk Ürün Linki';
      case 'other':
      default:
        return 'Diğer';
    }
  }

  factory ContentReportModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return ContentReportModel(
      id: doc.id,
      postId: (data['postId'] as String?) ?? '',
      postTitle: (data['postTitle'] as String?) ?? '',
      reporterId: (data['reporterId'] as String?) ?? '',
      reason: (data['reason'] as String?) ?? 'other',
      details: data['details'] as String?,
      status: (data['status'] as String?) ?? 'open',
      reviewedBy: data['reviewedBy'] as String?,
      actionTaken: data['actionTaken'] as String?,
      createdAt: _parseDate(data['createdAt']),
      reviewedAt: _parseDate(data['reviewedAt']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
