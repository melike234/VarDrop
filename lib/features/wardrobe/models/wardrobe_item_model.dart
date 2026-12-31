// [KIYAFET MODELİ] — Kıyafet özellikleri, giyilme sayısı ve parça başı maliyet (CPW).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';

/// `wardrobe_items` koleksiyonunu temsil eden kıyafet modeli.
/// Gardırop parça özellikleri: `price` ile Giyim Başına Maliyet (CPW) ve `isArchived` ile Arşivlenenler.
class WardrobeItemModel {
  const WardrobeItemModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.categoryId,
    required this.slotType,
    required this.colorId,
    required this.seasons,
    required this.occasionIds,
    required this.imageUrl,
    this.imagePublicId,
    this.brand,
    this.price,
    this.notes,
    this.isFavorite = false,
    this.isArchived = false,
    this.wearCount = 0,
    this.lastWornAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String title;
  final String categoryId;
  final String slotType;
  final String colorId;
  final List<String> seasons;
  final List<String> occasionIds;
  final String imageUrl;
  final String? imagePublicId;
  final String? brand;
  final double? price;
  final String? notes;
  final bool isFavorite;
  final bool isArchived;
  final int wearCount;
  final DateTime? lastWornAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Giyim Başına Maliyet (Cost-Per-Wear): Fiyat varsa ve en az 1 kez giyildiyse `price / wearCount`.
  /// Henüz giyilmediyse satın alma fiyatını temel maliyet olarak döndürür.
  double? get costPerWear {
    if (price == null || price! <= 0) return null;
    if (wearCount <= 0) return price;
    return price! / wearCount;
  }

  String? get formattedCostPerWear {
    final cpw = costPerWear;
    if (cpw == null) return null;
    return '₺${cpw.toStringAsFixed(0)} / giyim';
  }

  factory WardrobeItemModel.fromMap(
    Map<String, dynamic> data, {
    required String id,
  }) {
    return WardrobeItemModel(
      id: id,
      userId: (data['userId'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      categoryId: (data['categoryId'] as String?) ?? 'cat_tshirt',
      slotType: (data['slotType'] as String?) ?? SlotTypes.top,
      colorId: (data['colorId'] as String?) ?? 'col_black',
      seasons: (data['seasons'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [AppSeasons.spring],
      occasionIds: (data['occasionIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['occ_daily'],
      imageUrl: (data['imageUrl'] as String?) ?? '',
      imagePublicId: data['imagePublicId'] as String?,
      brand: data['brand'] as String?,
      price: (data['price'] as num?)?.toDouble(),
      notes: data['notes'] as String?,
      isFavorite: (data['isFavorite'] as bool?) ?? false,
      isArchived: (data['isArchived'] as bool?) ?? false,
      wearCount: (data['wearCount'] as num?)?.toInt() ?? 0,
      lastWornAt: _parseDate(data['lastWornAt']),
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  factory WardrobeItemModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return WardrobeItemModel.fromMap(data, id: doc.id);
  }

  Map<String, dynamic> toCreateFirestoreMap() {
    return {
      'userId': userId,
      'title': title.trim(),
      'categoryId': categoryId,
      'slotType': slotType,
      'colorId': colorId,
      'seasons': seasons,
      'occasionIds': occasionIds,
      'imageUrl': imageUrl.trim(),
      'imagePublicId': imagePublicId,
      'brand': _nullIfBlank(brand),
      'price': price,
      'notes': _nullIfBlank(notes),
      'isFavorite': isFavorite,
      'isArchived': isArchived,
      'wearCount': wearCount,
      'lastWornAt': lastWornAt != null ? Timestamp.fromDate(lastWornAt!) : null,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Map<String, dynamic> toUpdateFirestoreMap() {
    return {
      'title': title.trim(),
      'categoryId': categoryId,
      'slotType': slotType,
      'colorId': colorId,
      'seasons': seasons,
      'occasionIds': occasionIds,
      'imageUrl': imageUrl.trim(),
      'imagePublicId': imagePublicId,
      'brand': _nullIfBlank(brand),
      'price': price,
      'notes': _nullIfBlank(notes),
      'isFavorite': isFavorite,
      'isArchived': isArchived,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  WardrobeItemModel copyWith({
    String? id,
    String? title,
    String? categoryId,
    String? slotType,
    String? colorId,
    List<String>? seasons,
    List<String>? occasionIds,
    String? imageUrl,
    String? imagePublicId,
    String? brand,
    double? price,
    bool clearPrice = false,
    String? notes,
    bool? isFavorite,
    bool? isArchived,
    int? wearCount,
    DateTime? lastWornAt,
    DateTime? updatedAt,
  }) {
    return WardrobeItemModel(
      id: id ?? this.id,
      userId: userId,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      slotType: slotType ?? this.slotType,
      colorId: colorId ?? this.colorId,
      seasons: seasons ?? this.seasons,
      occasionIds: occasionIds ?? this.occasionIds,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePublicId: imagePublicId ?? this.imagePublicId,
      brand: brand ?? this.brand,
      price: clearPrice ? null : (price ?? this.price),
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      isArchived: isArchived ?? this.isArchived,
      wearCount: wearCount ?? this.wearCount,
      lastWornAt: lastWornAt ?? this.lastWornAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
