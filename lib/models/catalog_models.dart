// [KATALOG MODELLERİ] — Kategori, renk ve gidilecek ortam (occasion) veri modelleri.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Kıyafet katman (slot) sabitleri — Dress Me ve öneri motoru tarafından kullanılır.
class SlotTypes {
  const SlotTypes._();

  static const String top = 'top';
  static const String bottom = 'bottom';
  static const String outerwear = 'outerwear';
  static const String shoes = 'shoes';
  static const String fullbody = 'fullbody';
  static const String accessory = 'accessory';

  static String labelOf(String slotType) {
    switch (slotType) {
      case top:
        return 'Üst Giyim';
      case bottom:
        return 'Alt Giyim';
      case outerwear:
        return 'Dış Giyim';
      case shoes:
        return 'Ayakkabı';
      case fullbody:
        return 'Tek Parça / Elbise';
      case accessory:
        return 'Çanta & Aksesuar';
      default:
        return 'Diğer';
    }
  }
}

/// Mevsim sabitleri ve Türkçe etiketleri.
class AppSeasons {
  const AppSeasons._();

  static const String spring = 'spring';
  static const String summer = 'summer';
  static const String autumn = 'autumn';
  static const String winter = 'winter';

  static const List<String> all = [spring, summer, autumn, winter];

  static String labelOf(String season) {
    switch (season) {
      case spring:
        return 'İlkbahar';
      case summer:
        return 'Yaz';
      case autumn:
        return 'Sonbahar';
      case winter:
        return 'Kış';
      default:
        return '4 Mevsim';
    }
  }
}

/// `categories` koleksiyon modeli.
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.slotType,
    required this.iconName,
    required this.sortOrder,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String slotType;
  final String iconName;
  final int sortOrder;
  final bool isActive;

  IconData get iconData {
    switch (iconName) {
      case 'tshirt':
      case 'shirt':
        return Icons.checkroom_rounded;
      case 'knit':
        return Icons.dry_cleaning_outlined;
      case 'pants':
      case 'skirt':
        return Icons.straighten_rounded;
      case 'jacket':
      case 'coat':
        return Icons.layers_outlined;
      case 'dress':
        return Icons.woman_2_outlined;
      case 'shoes':
      case 'boots':
        return Icons.directions_walk_rounded;
      case 'bag':
        return Icons.shopping_bag_outlined;
      default:
        return Icons.style_outlined;
    }
  }

  factory CategoryModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return CategoryModel(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      slotType: (data['slotType'] as String?) ?? SlotTypes.top,
      iconName: (data['iconName'] as String?) ?? 'tshirt',
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
      isActive: (data['isActive'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'slotType': slotType,
        'iconName': iconName,
        'sortOrder': sortOrder,
        'isActive': isActive,
      };
}

/// `colors` koleksiyon modeli (Modül 5 Renk Uyumu Motoru için `compatibleColorIds` içerir).
class ColorModel {
  const ColorModel({
    required this.id,
    required this.name,
    required this.hexCode,
    required this.colorGroup,
    required this.compatibleColorIds,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String hexCode;
  final String colorGroup; // neutral | warm | cool | earth | pastel
  final List<String> compatibleColorIds;
  final bool isActive;

  Color get colorValue {
    final clean = hexCode.replaceAll('#', '').trim();
    if (clean.length == 6) {
      final parsed = int.tryParse('FF$clean', radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return const Color(0xFF9E9E9E);
  }

  factory ColorModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return ColorModel(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      hexCode: (data['hexCode'] as String?) ?? '#111111',
      colorGroup: (data['colorGroup'] as String?) ?? 'neutral',
      compatibleColorIds: (data['compatibleColorIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      isActive: (data['isActive'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'hexCode': hexCode,
        'colorGroup': colorGroup,
        'compatibleColorIds': compatibleColorIds,
        'isActive': isActive,
      };
}

/// `occasions` (Gidilecek Yer / Ortam) koleksiyon modeli.
class OccasionModel {
  const OccasionModel({
    required this.id,
    required this.name,
    required this.iconName,
    required this.sortOrder,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String iconName;
  final int sortOrder;
  final bool isActive;

  factory OccasionModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return OccasionModel(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      iconName: (data['iconName'] as String?) ?? 'daily',
      sortOrder: (data['sortOrder'] as num?)?.toInt() ?? 0,
      isActive: (data['isActive'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'iconName': iconName,
        'sortOrder': sortOrder,
        'isActive': isActive,
      };
}

/// Firestore katalogları henüz Admin tarafından doldurulmadan önce devreye giren
/// zengin Türkçe varsayılan kataloglar (ve Admin tek tıkla seed kaynağı).
class DefaultCatalogs {
  const DefaultCatalogs._();

  static const List<CategoryModel> categories = [
    CategoryModel(
      id: 'cat_tshirt',
      name: 'Tişört',
      slotType: SlotTypes.top,
      iconName: 'tshirt',
      sortOrder: 1,
    ),
    CategoryModel(
      id: 'cat_shirt',
      name: 'Gömlek & Bluz',
      slotType: SlotTypes.top,
      iconName: 'shirt',
      sortOrder: 2,
    ),
    CategoryModel(
      id: 'cat_knit',
      name: 'Kazak & Triko',
      slotType: SlotTypes.top,
      iconName: 'knit',
      sortOrder: 3,
    ),
    CategoryModel(
      id: 'cat_jeans',
      name: 'Jean',
      slotType: SlotTypes.bottom,
      iconName: 'pants',
      sortOrder: 4,
    ),
    CategoryModel(
      id: 'cat_trousers',
      name: 'Pantolon',
      slotType: SlotTypes.bottom,
      iconName: 'pants',
      sortOrder: 5,
    ),
    CategoryModel(
      id: 'cat_skirt',
      name: 'Etek & Şort',
      slotType: SlotTypes.bottom,
      iconName: 'skirt',
      sortOrder: 6,
    ),
    CategoryModel(
      id: 'cat_blazer',
      name: 'Ceket & Blazer',
      slotType: SlotTypes.outerwear,
      iconName: 'jacket',
      sortOrder: 7,
    ),
    CategoryModel(
      id: 'cat_coat',
      name: 'Trençkot & Mont',
      slotType: SlotTypes.outerwear,
      iconName: 'coat',
      sortOrder: 8,
    ),
    CategoryModel(
      id: 'cat_dress',
      name: 'Elbise & Tulum',
      slotType: SlotTypes.fullbody,
      iconName: 'dress',
      sortOrder: 9,
    ),
    CategoryModel(
      id: 'cat_sneaker',
      name: 'Sneaker',
      slotType: SlotTypes.shoes,
      iconName: 'shoes',
      sortOrder: 10,
    ),
    CategoryModel(
      id: 'cat_boots',
      name: 'Bot & Loafer',
      slotType: SlotTypes.shoes,
      iconName: 'boots',
      sortOrder: 11,
    ),
    CategoryModel(
      id: 'cat_bag',
      name: 'Çanta & Aksesuar',
      slotType: SlotTypes.accessory,
      iconName: 'bag',
      sortOrder: 12,
    ),
  ];

  static const List<ColorModel> colors = [
    ColorModel(
      id: 'col_black',
      name: 'Siyah',
      hexCode: '#1C1C1E',
      colorGroup: 'neutral',
      compatibleColorIds: [
        'col_white',
        'col_ecru',
        'col_beige',
        'col_grey',
        'col_blue',
        'col_burgundy',
        'col_lilac',
      ],
    ),
    ColorModel(
      id: 'col_white',
      name: 'Beyaz',
      hexCode: '#FFFFFF',
      colorGroup: 'neutral',
      compatibleColorIds: [
        'col_black',
        'col_navy',
        'col_blue',
        'col_beige',
        'col_olive',
        'col_brown',
        'col_lilac',
      ],
    ),
    ColorModel(
      id: 'col_ecru',
      name: 'Ekru',
      hexCode: '#F3EFE6',
      colorGroup: 'neutral',
      compatibleColorIds: [
        'col_brown',
        'col_beige',
        'col_olive',
        'col_navy',
        'col_black',
        'col_burgundy',
      ],
    ),
    ColorModel(
      id: 'col_beige',
      name: 'Bej',
      hexCode: '#D8C3A5',
      colorGroup: 'earth',
      compatibleColorIds: [
        'col_white',
        'col_ecru',
        'col_brown',
        'col_black',
        'col_navy',
        'col_olive',
      ],
    ),
    ColorModel(
      id: 'col_grey',
      name: 'Gri',
      hexCode: '#8E8E93',
      colorGroup: 'neutral',
      compatibleColorIds: [
        'col_black',
        'col_white',
        'col_navy',
        'col_pink',
        'col_lilac',
        'col_burgundy',
      ],
    ),
    ColorModel(
      id: 'col_navy',
      name: 'Lacivert',
      hexCode: '#1D3557',
      colorGroup: 'cool',
      compatibleColorIds: [
        'col_white',
        'col_ecru',
        'col_beige',
        'col_grey',
        'col_brown',
      ],
    ),
    ColorModel(
      id: 'col_blue',
      name: 'Denim Mavi',
      hexCode: '#5B7FA6',
      colorGroup: 'cool',
      compatibleColorIds: [
        'col_white',
        'col_ecru',
        'col_black',
        'col_beige',
        'col_brown',
      ],
    ),
    ColorModel(
      id: 'col_brown',
      name: 'Kahverengi',
      hexCode: '#6F4E37',
      colorGroup: 'earth',
      compatibleColorIds: [
        'col_ecru',
        'col_beige',
        'col_white',
        'col_blue',
        'col_olive',
      ],
    ),
    ColorModel(
      id: 'col_burgundy',
      name: 'Bordo',
      hexCode: '#722F37',
      colorGroup: 'warm',
      compatibleColorIds: [
        'col_black',
        'col_ecru',
        'col_beige',
        'col_grey',
        'col_navy',
      ],
    ),
    ColorModel(
      id: 'col_olive',
      name: 'Haki',
      hexCode: '#556B2F',
      colorGroup: 'earth',
      compatibleColorIds: [
        'col_white',
        'col_ecru',
        'col_beige',
        'col_black',
        'col_brown',
      ],
    ),
    ColorModel(
      id: 'col_pink',
      name: 'Pudra Pembe',
      hexCode: '#F2B5C4',
      colorGroup: 'pastel',
      compatibleColorIds: ['col_white', 'col_grey', 'col_ecru', 'col_blue'],
    ),
    ColorModel(
      id: 'col_lilac',
      name: 'Lavanta',
      hexCode: '#A891EA',
      colorGroup: 'pastel',
      compatibleColorIds: ['col_white', 'col_black', 'col_grey', 'col_ecru'],
    ),
  ];

  static const List<OccasionModel> occasions = [
    OccasionModel(
      id: 'occ_daily',
      name: 'Günlük',
      iconName: 'daily',
      sortOrder: 1,
    ),
    OccasionModel(
      id: 'occ_office',
      name: 'Ofis',
      iconName: 'office',
      sortOrder: 2,
    ),
    OccasionModel(
      id: 'occ_school',
      name: 'Okul',
      iconName: 'school',
      sortOrder: 3,
    ),
    OccasionModel(
      id: 'occ_event',
      name: 'Davet',
      iconName: 'event',
      sortOrder: 4,
    ),
    OccasionModel(
      id: 'occ_sport',
      name: 'Spor',
      iconName: 'sport',
      sortOrder: 5,
    ),
    OccasionModel(
      id: 'occ_dinner',
      name: 'Akşam Yemeği',
      iconName: 'dinner',
      sortOrder: 6,
    ),
  ];

  /// Cloudinary kurulmadan hızlı test etmek isteyen kullanıcılar için temiz moda görselleri.
  static const List<Map<String, String>> sampleGarmentPhotos = [
    {
      'label': 'Bej Trençkot',
      'url':
          'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=1200&q=90',
    },
    {
      'label': 'Beyaz Tişört',
      'url':
          'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=1200&q=90',
    },
    {
      'label': 'Triko Kazak',
      'url':
          'https://images.unsplash.com/photo-1576566588028-4147f3842f27?auto=format&fit=crop&w=1200&q=90',
    },
    {
      'label': 'Mavi Jean',
      'url':
          'https://images.unsplash.com/photo-1542272604-787c3835535d?auto=format&fit=crop&w=1200&q=90',
    },
    {
      'label': 'Siyah Ceket',
      'url':
          'https://images.unsplash.com/photo-1551028719-00167b16eac5?auto=format&fit=crop&w=1200&q=90',
    },
    {
      'label': 'Beyaz Sneaker',
      'url':
          'https://images.unsplash.com/photo-1549298916-b41d501d3772?auto=format&fit=crop&w=1200&q=90',
    },
  ];
}
