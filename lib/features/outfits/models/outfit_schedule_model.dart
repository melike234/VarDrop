// [TAKVİM PLANI MODELİ] — Belirli bir güne planlanan kombin kaydı.
import 'package:cloud_firestore/cloud_firestore.dart';

/// `outfit_schedules` koleksiyonunu temsil eden takvim planı modeli.
class OutfitScheduleModel {
  const OutfitScheduleModel({
    required this.id,
    required this.userId,
    required this.dateKey,
    required this.outfitId,
    required this.outfitName,
    this.coverImageUrl,
    this.occasionId,
    this.note,
    this.isWorn = false,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String dateKey; // YYYY-MM-DD
  final String outfitId;
  final String outfitName;
  final String? coverImageUrl;
  final String? occasionId;
  final String? note;
  final bool isWorn;
  final DateTime? createdAt;

  factory OutfitScheduleModel.fromMap(
    Map<String, dynamic> data, {
    required String id,
  }) {
    return OutfitScheduleModel(
      id: id,
      userId: (data['userId'] as String?) ?? '',
      dateKey: (data['dateKey'] as String?) ?? '',
      outfitId: (data['outfitId'] as String?) ?? '',
      outfitName: (data['outfitName'] as String?) ?? 'Planlı Kombin',
      coverImageUrl: data['coverImageUrl'] as String?,
      occasionId: data['occasionId'] as String?,
      note: data['note'] as String?,
      isWorn: (data['isWorn'] as bool?) ?? false,
      createdAt: _parseDate(data['createdAt']),
    );
  }

  factory OutfitScheduleModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return OutfitScheduleModel.fromMap(data, id: doc.id);
  }

  Map<String, dynamic> toCreateFirestoreMap() {
    return {
      'userId': userId,
      'dateKey': dateKey,
      'outfitId': outfitId,
      'outfitName': outfitName,
      'coverImageUrl': coverImageUrl,
      'occasionId': occasionId,
      'note': (note?.trim().isEmpty ?? true) ? null : note!.trim(),
      'isWorn': isWorn,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  OutfitScheduleModel copyWith({
    String? id,
    bool? isWorn,
    String? note,
  }) {
    return OutfitScheduleModel(
      id: id ?? this.id,
      userId: userId,
      dateKey: dateKey,
      outfitId: outfitId,
      outfitName: outfitName,
      coverImageUrl: coverImageUrl,
      occasionId: occasionId,
      note: note ?? this.note,
      isWorn: isWorn ?? this.isWorn,
      createdAt: createdAt,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
