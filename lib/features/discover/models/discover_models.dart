// [KEŞFET VE KLASÖR MODELLERİ] — Gönderi, parça listesi, beğeni ve klasör/bavul modelleri.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';

/// `discover_posts` koleksiyon modeli.
class DiscoverPostModel {
  const DiscoverPostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorRole,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.occasionId,
    this.imagePublicId,
    this.season = AppSeasons.spring,
    this.status = 'pending',
    this.moderationNote,
    this.likeCount = 0,
    this.saveCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String authorRole;
  final String title;
  final String description;
  final String imageUrl;
  final String? imagePublicId;
  final String occasionId;
  final String season;
  final String status; // pending | approved | hidden | rejected
  final String? moderationNote;
  final int likeCount;
  final int saveCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get authorHandle {
    final cleaned =
        authorName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return '@${cleaned.isEmpty ? 'stylist' : cleaned}';
  }

  factory DiscoverPostModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return DiscoverPostModel(
      id: doc.id,
      authorId: (data['authorId'] as String?) ?? '',
      authorName: (data['authorName'] as String?) ?? 'Stylist',
      authorRole: (data['authorRole'] as String?) ?? 'stylist',
      title: (data['title'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      imageUrl: (data['imageUrl'] as String?) ?? '',
      imagePublicId: data['imagePublicId'] as String?,
      occasionId: (data['occasionId'] as String?) ?? 'occ_daily',
      season: (data['season'] as String?) ?? AppSeasons.spring,
      status: (data['status'] as String?) ?? 'pending',
      moderationNote: data['moderationNote'] as String?,
      likeCount: (data['likeCount'] as num?)?.toInt() ?? 0,
      saveCount: (data['saveCount'] as num?)?.toInt() ?? 0,
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  Map<String, dynamic> toCreateFirestoreMap() => {
        'authorId': authorId,
        'authorName': authorName,
        'authorRole': authorRole,
        'title': title.trim(),
        'description': description.trim(),
        'imageUrl': imageUrl.trim(),
        'imagePublicId': imagePublicId,
        'occasionId': occasionId,
        'season': season,
        'status': status,
        'moderationNote': moderationNote,
        'likeCount': likeCount,
        'saveCount': saveCount,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  DiscoverPostModel copyWith({
    String? id,
    String? status,
    String? moderationNote,
    int? likeCount,
    int? saveCount,
  }) {
    return DiscoverPostModel(
      id: id ?? this.id,
      authorId: authorId,
      authorName: authorName,
      authorRole: authorRole,
      title: title,
      description: description,
      imageUrl: imageUrl,
      imagePublicId: imagePublicId,
      occasionId: occasionId,
      season: season,
      status: status ?? this.status,
      moderationNote: moderationNote ?? this.moderationNote,
      likeCount: likeCount ?? this.likeCount,
      saveCount: saveCount ?? this.saveCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// `discover_post_items` ("Parçaları Gör") alt parça modeli.
class DiscoverPostItemModel {
  const DiscoverPostItemModel({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.title,
    required this.categoryId,
    required this.slotType,
    required this.colorId,
    this.brand,
    this.productUrl,
    this.sortOrder = 0,
  });

  final String id;
  final String postId;
  final String authorId;
  final String title;
  final String categoryId;
  final String slotType;
  final String colorId;
  final String? brand;
  final String? productUrl;
  final int sortOrder;

  bool get hasProductLink =>
      productUrl != null && productUrl!.trim().startsWith('http');

  factory DiscoverPostItemModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return DiscoverPostItemModel(
      id: doc.id,
      postId: (data['postId'] as String?) ?? '',
      authorId: (data['authorId'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      categoryId: (data['categoryId'] as String?) ?? 'cat_tshirt',
      slotType: (data['slotType'] as String?) ?? SlotTypes.top,
      colorId: (data['colorId'] as String?) ?? 'col_black',
      brand: data['brand'] as String?,
      productUrl: data['productUrl'] as String?,
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toCreateFirestoreMap() => {
        'postId': postId,
        'authorId': authorId,
        'title': title.trim(),
        'categoryId': categoryId,
        'slotType': slotType,
        'colorId': colorId,
        'brand': (brand?.trim().isEmpty ?? true) ? null : brand!.trim(),
        'productUrl':
            (productUrl?.trim().isEmpty ?? true) ? null : productUrl!.trim(),
        'sortOrder': sortOrder,
      };
}

/// `post_likes` koleksiyon modeli (`{userId}_{postId}`).
class PostLikeModel {
  const PostLikeModel({
    required this.id,
    required this.userId,
    required this.postId,
    required this.postTitle,
    required this.postImageUrl,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String postId;
  final String postTitle;
  final String postImageUrl;
  final DateTime? createdAt;

  factory PostLikeModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return PostLikeModel(
      id: doc.id,
      userId: (data['userId'] as String?) ?? '',
      postId: (data['postId'] as String?) ?? '',
      postTitle: (data['postTitle'] as String?) ?? '',
      postImageUrl: (data['postImageUrl'] as String?) ?? '',
      createdAt: _parseDate(data['createdAt']),
    );
  }
}

/// `saved_collections` koleksiyon modeli (`lookbook` veya `packing_list` Valiz modu).
class SavedCollectionModel {
  const SavedCollectionModel({
    required this.id,
    required this.userId,
    required this.name,
    this.collectionType = 'lookbook',
    this.coverImageUrl,
    this.itemCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String name;
  final String collectionType; // lookbook | packing_list
  final String? coverImageUrl;
  final int itemCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isPackingList => collectionType == 'packing_list';

  factory SavedCollectionModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return SavedCollectionModel(
      id: doc.id,
      userId: (data['userId'] as String?) ?? '',
      name: (data['name'] as String?) ?? 'Klasörüm',
      collectionType: (data['collectionType'] as String?) ?? 'lookbook',
      coverImageUrl: data['coverImageUrl'] as String?,
      itemCount: (data['itemCount'] as num?)?.toInt() ?? 0,
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  SavedCollectionModel copyWith({
    String? id,
    String? coverImageUrl,
    int? itemCount,
  }) {
    return SavedCollectionModel(
      id: id ?? this.id,
      userId: userId,
      name: name,
      collectionType: collectionType,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      itemCount: itemCount ?? this.itemCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

/// `saved_collection_items` koleksiyon modeli (karma öğe: kendi parçan, kombinin veya Keşfet).
class SavedCollectionItemModel {
  const SavedCollectionItemModel({
    required this.id,
    required this.collectionId,
    required this.userId,
    required this.targetType,
    required this.targetId,
    required this.previewTitle,
    this.previewImageUrl = '',
    this.createdAt,
  });

  final String id;
  final String collectionId;
  final String userId;
  final String targetType; // wardrobe_item | outfit | discover_post
  final String targetId;
  final String previewTitle;
  final String previewImageUrl;
  final DateTime? createdAt;

  String get targetTypeLabel {
    switch (targetType) {
      case 'wardrobe_item':
        return 'Dolap Parçası';
      case 'outfit':
        return 'Kombinim';
      case 'discover_post':
      default:
        return 'Keşfet';
    }
  }

  factory SavedCollectionItemModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return SavedCollectionItemModel(
      id: doc.id,
      collectionId: (data['collectionId'] as String?) ?? '',
      userId: (data['userId'] as String?) ?? '',
      targetType: (data['targetType'] as String?) ?? 'discover_post',
      targetId: (data['targetId'] as String?) ?? '',
      previewTitle: (data['previewTitle'] as String?) ?? '',
      previewImageUrl: (data['previewImageUrl'] as String?) ?? '',
      createdAt: _parseDate(data['createdAt']),
    );
  }
}

/// "Dolabımda Benzeri Var mı?" eşleştirme sonucu.
enum WardrobeMatchTier { exact, similar, none }

class WardrobeMatchResult {
  const WardrobeMatchResult({
    required this.tier,
    this.matchedItem,
  });

  final WardrobeMatchTier tier;
  final WardrobeItemModel? matchedItem;

  String get badgeText {
    switch (tier) {
      case WardrobeMatchTier.exact:
        return 'Dolabında benzeri var ✓ (${matchedItem?.title ?? ''})';
      case WardrobeMatchTier.similar:
        return 'Yakın alternatifin var (${matchedItem?.title ?? ''})';
      case WardrobeMatchTier.none:
        return 'Dolabında benzeri yok';
    }
  }
}

DateTime? _parseDate(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return null;
}
