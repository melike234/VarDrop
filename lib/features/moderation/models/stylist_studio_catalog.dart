// [STİLİST STÜDYO KATALOĞU] — Stilistin danışanlara görsel öneri seçebileceği kategorize kıyafet arşivi.

/// Stilist Stüdyosu'ndaki tekil kategorize parça.
class StudioCatalogItem {
  const StudioCatalogItem({
    required this.title,
    required this.category,
    required this.imageUrl,
  });

  final String title;
  final String category;
  final String imageUrl;
}

/// Stilistin "Etek arıyorum", "Hangi ceket uyar?" gibi sorulara doğrudan görsel parça
/// seçip önerebilmesi için kategorilere ayrılmış yerel stüdyo gardırobu (0ms yükleme).
class StylistStudioCatalog {
  const StylistStudioCatalog._();

  static const List<String> categories = [
    'Ceket & Kaban',
    'Kazak & Triko',
    'Gömlek & Bluz',
    'Pantolon & Jean',
    'Etek',
    'Elbise & Takım',
    'Ayakkabı',
    'Çanta',
  ];

  static const List<StudioCatalogItem> all = [
    // Ceket & Kaban
    StudioCatalogItem(
      title: 'Kahverengi Kuşaklı Trençkot',
      category: 'Ceket & Kaban',
      imageUrl: 'assets/wardrobe/women/w_out_brown_trench_coat.jpg',
    ),
    StudioCatalogItem(
      title: 'Ekose Kruvaze Blazer',
      category: 'Ceket & Kaban',
      imageUrl: 'assets/wardrobe/women/w_out_plaid_blazer.jpg',
    ),
    StudioCatalogItem(
      title: 'Gri Yün Kruvaze Blazer',
      category: 'Ceket & Kaban',
      imageUrl: 'assets/wardrobe/women/w_out_grey_blazer.jpg',
    ),
    StudioCatalogItem(
      title: 'Siyah Kısa Ceket',
      category: 'Ceket & Kaban',
      imageUrl: 'assets/wardrobe/women/w_out_black_crop_jacket.jpg',
    ),
    StudioCatalogItem(
      title: 'Krem Pelüş Ceket',
      category: 'Ceket & Kaban',
      imageUrl: 'assets/wardrobe/women/w_out_cream_sherpa_jacket.jpg',
    ),
    StudioCatalogItem(
      title: 'Kahverengi Kemerli Ceket',
      category: 'Ceket & Kaban',
      imageUrl: 'assets/wardrobe/women/w_out_brown_belted_jacket.jpg',
    ),
    StudioCatalogItem(
      title: 'Taba Süet Ceket',
      category: 'Ceket & Kaban',
      imageUrl: 'assets/wardrobe/men/m_out_camel_suede_jacket.jpg',
    ),
    StudioCatalogItem(
      title: 'Siyah Deri Ceket',
      category: 'Ceket & Kaban',
      imageUrl: 'assets/wardrobe/men/m_out_black_leather_jacket.jpg',
    ),
    StudioCatalogItem(
      title: 'Haki Bomber Ceket',
      category: 'Ceket & Kaban',
      imageUrl: 'assets/wardrobe/men/m_out_khaki_bomber.jpg',
    ),
    StudioCatalogItem(
      title: 'Lacivert Klasik Blazer',
      category: 'Ceket & Kaban',
      imageUrl: 'assets/wardrobe/men/m_out_navy_blazer.jpg',
    ),

    // Kazak & Triko
    StudioCatalogItem(
      title: 'Vizon Tüylü Hırka',
      category: 'Kazak & Triko',
      imageUrl: 'assets/wardrobe/women/w_top_taupe_fluffy_cardigan.jpg',
    ),
    StudioCatalogItem(
      title: 'Tüvit Hırka',
      category: 'Kazak & Triko',
      imageUrl: 'assets/wardrobe/women/w_top_tweed_cardigan.jpg',
    ),
    StudioCatalogItem(
      title: 'Yeşil Triko Hırka',
      category: 'Kazak & Triko',
      imageUrl: 'assets/wardrobe/women/w_top_green_cardigan.jpg',
    ),
    StudioCatalogItem(
      title: 'Siyah İnce Triko',
      category: 'Kazak & Triko',
      imageUrl: 'assets/wardrobe/women/w_top_black_knit.jpg',
    ),
    StudioCatalogItem(
      title: 'Mavi Omuz Detaylı Triko',
      category: 'Kazak & Triko',
      imageUrl: 'assets/wardrobe/women/w_top_blue_offshoulder_knit.jpg',
    ),
    StudioCatalogItem(
      title: 'Bej Örgü Kazak',
      category: 'Kazak & Triko',
      imageUrl: 'assets/wardrobe/men/m_top_beige_knit.jpg',
    ),
    StudioCatalogItem(
      title: 'Kahverengi Boğazlı Kazak',
      category: 'Kazak & Triko',
      imageUrl: 'assets/wardrobe/men/m_top_brown_turtleneck.jpg',
    ),

    // Gömlek & Bluz
    StudioCatalogItem(
      title: 'Bordo Drapeli Bluz',
      category: 'Gömlek & Bluz',
      imageUrl: 'assets/wardrobe/women/w_top_burgundy_draped_blouse.jpg',
    ),
    StudioCatalogItem(
      title: 'Siyah Basic Tişört',
      category: 'Gömlek & Bluz',
      imageUrl: 'assets/wardrobe/women/w_top_black_tee.jpg',
    ),
    StudioCatalogItem(
      title: 'Lacivert Askılı Bluz',
      category: 'Gömlek & Bluz',
      imageUrl: 'assets/wardrobe/women/w_top_navy_tank.jpg',
    ),
    StudioCatalogItem(
      title: 'Kahverengi Çizgili Gömlek',
      category: 'Gömlek & Bluz',
      imageUrl: 'assets/wardrobe/men/m_top_brown_striped_shirt.jpg',
    ),

    // Pantolon & Jean
    StudioCatalogItem(
      title: 'Gri Geniş Paça Pantolon',
      category: 'Pantolon & Jean',
      imageUrl: 'assets/wardrobe/women/w_bot_grey_wide_pants.jpg',
    ),
    StudioCatalogItem(
      title: 'Açık Mavi Straight Jean',
      category: 'Pantolon & Jean',
      imageUrl: 'assets/wardrobe/women/w_bot_light_blue_jeans.jpg',
    ),
    StudioCatalogItem(
      title: 'Koyu Lacivert Jean',
      category: 'Pantolon & Jean',
      imageUrl: 'assets/wardrobe/women/w_bot_dark_navy_jeans.jpg',
    ),
    StudioCatalogItem(
      title: 'Beyaz Düz Kesim Jean',
      category: 'Pantolon & Jean',
      imageUrl: 'assets/wardrobe/women/w_bot_white_jeans.jpg',
    ),
    StudioCatalogItem(
      title: 'Siyah Klasik Kumaş Pantolon',
      category: 'Pantolon & Jean',
      imageUrl: 'assets/wardrobe/men/m_bot_black_trousers.jpg',
    ),
    StudioCatalogItem(
      title: 'Haki Kargo Pantolon',
      category: 'Pantolon & Jean',
      imageUrl: 'assets/wardrobe/men/m_bot_olive_cargo_pants.jpg',
    ),

    // Etek
    StudioCatalogItem(
      title: 'Krem Midi Etek',
      category: 'Etek',
      imageUrl: 'assets/wardrobe/women/w_bot_cream_midi_skirt.jpg',
    ),
    StudioCatalogItem(
      title: 'Siyah Pileli Etek',
      category: 'Etek',
      imageUrl: 'assets/wardrobe/women/w_bot_black_pleated_skirt.jpg',
    ),
    StudioCatalogItem(
      title: 'Bordo Midi Etek',
      category: 'Etek',
      imageUrl: 'assets/wardrobe/women/w_bot_burgundy_midi_skirt.jpg',
    ),
    StudioCatalogItem(
      title: 'Ekose Midi Etek',
      category: 'Etek',
      imageUrl: 'assets/wardrobe/women/w_bot_plaid_midi_skirt.jpg',
    ),

    // Elbise & Takım
    StudioCatalogItem(
      title: 'Siyah Triko Elbise',
      category: 'Elbise & Takım',
      imageUrl: 'assets/wardrobe/women/w_full_black_knit_dress.jpg',
    ),
    StudioCatalogItem(
      title: 'Krem Keten Midi Elbise',
      category: 'Elbise & Takım',
      imageUrl: 'assets/wardrobe/women/w_full_cream_linen_dress.jpg',
    ),
    StudioCatalogItem(
      title: 'Bordo Saten Elbise',
      category: 'Elbise & Takım',
      imageUrl: 'assets/wardrobe/women/w_full_burgundy_slip_dress.jpg',
    ),
    StudioCatalogItem(
      title: 'Acı Kahve İkili Takım',
      category: 'Elbise & Takım',
      imageUrl: 'assets/wardrobe/women/w_full_brown_co_ord_set.jpg',
    ),
    StudioCatalogItem(
      title: 'Lacivert İkili Takım',
      category: 'Elbise & Takım',
      imageUrl: 'assets/wardrobe/women/w_full_navy_co_ord_set.jpg',
    ),
    StudioCatalogItem(
      title: 'Gri Pileli Elbise',
      category: 'Elbise & Takım',
      imageUrl: 'assets/wardrobe/women/w_full_grey_pleated_dress.jpg',
    ),

    // Ayakkabı
    StudioCatalogItem(
      title: 'Krem Retro Sneaker',
      category: 'Ayakkabı',
      imageUrl: 'assets/wardrobe/women/w_shoe_cream_sneaker.jpg',
    ),
    StudioCatalogItem(
      title: 'Siyah Klasik Loafer',
      category: 'Ayakkabı',
      imageUrl: 'assets/wardrobe/women/w_shoe_black_loafer.jpg',
    ),
    StudioCatalogItem(
      title: 'Siyah Bilekte Bot',
      category: 'Ayakkabı',
      imageUrl: 'assets/wardrobe/women/w_shoe_black_ankle_boot.jpg',
    ),
    StudioCatalogItem(
      title: 'Süet Loafer',
      category: 'Ayakkabı',
      imageUrl: 'assets/wardrobe/women/w_shoe_suede_loafer.jpg',
    ),
    StudioCatalogItem(
      title: 'Kırmızı Topuklu Ayakkabı',
      category: 'Ayakkabı',
      imageUrl: 'assets/wardrobe/women/w_shoe_red_kitten_heel.jpg',
    ),
    StudioCatalogItem(
      title: 'Bordo Sneaker',
      category: 'Ayakkabı',
      imageUrl: 'assets/wardrobe/women/w_shoe_burgundy_sneaker.jpg',
    ),
    StudioCatalogItem(
      title: 'Kahverengi Süet Bot',
      category: 'Ayakkabı',
      imageUrl: 'assets/wardrobe/men/m_shoe_brown_suede_boot.jpg',
    ),

    // Çanta
    StudioCatalogItem(
      title: 'Vizon Süet Omuz Çantası',
      category: 'Çanta',
      imageUrl: 'assets/wardrobe/women/w_acc_taupe_suede_bag.jpg',
    ),
    StudioCatalogItem(
      title: 'Siyah Omuz Çantası',
      category: 'Çanta',
      imageUrl: 'assets/wardrobe/women/w_acc_black_shoulder_bag.jpg',
    ),
  ];

  static List<StudioCatalogItem> byCategory(String category) =>
      all.where((i) => i.category == category).toList();
}
