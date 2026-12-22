// [KOMBİN MODELİ] — Üst, alt, dış giyim ve ayakkabıdan oluşan kombin kaydı.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';

/// `outfits` koleksiyonunu temsil eden kombin modeli.
class OutfitModel {
  const OutfitModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.itemIds,
    this.occasionId,
    this.season = AppSeasons.spring,
    this.source = 'swipe',
    this.coverImageUrl,
    this.isFavorite = false,
    this.wearCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String name;
  final List<String> itemIds;
  final String? occasionId;
  final String season;
  final String source; // swipe | suggestion | manual
  final String? coverImageUrl;
  final bool isFavorite;
  final int wearCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory OutfitModel.fromMap(
    Map<String, dynamic> data, {
    required String id,
  }) {
    return OutfitModel(
      id: id,
      userId: (data['userId'] as String?) ?? '',
      name: (data['name'] as String?) ?? 'Kombinim',
      itemIds: (data['itemIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      occasionId: data['occasionId'] as String?,
      season: (data['season'] as String?) ?? AppSeasons.spring,
      source: (data['source'] as String?) ?? 'swipe',
      coverImageUrl: data['coverImageUrl'] as String?,
      isFavorite: (data['isFavorite'] as bool?) ?? false,
      wearCount: (data['wearCount'] as num?)?.toInt() ?? 0,
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  factory OutfitModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return OutfitModel.fromMap(data, id: doc.id);
  }

  Map<String, dynamic> toCreateFirestoreMap() {
    return {
      'userId': userId,
      'name': name.trim(),
      'itemIds': itemIds,
      'occasionId': occasionId,
      'season': season,
      'source': source,
      'coverImageUrl': coverImageUrl,
      'isFavorite': isFavorite,
      'wearCount': wearCount,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  OutfitModel copyWith({
    String? id,
    String? name,
    List<String>? itemIds,
    String? occasionId,
    String? season,
    String? coverImageUrl,
    bool? isFavorite,
    int? wearCount,
    DateTime? updatedAt,
  }) {
    return OutfitModel(
      id: id ?? this.id,
      userId: userId,
      name: name ?? this.name,
      itemIds: itemIds ?? this.itemIds,
      occasionId: occasionId ?? this.occasionId,
      season: season ?? this.season,
      source: source,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      wearCount: wearCount ?? this.wearCount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
