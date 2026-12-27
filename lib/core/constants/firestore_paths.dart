// [VERİTABANI KOLEKSİYON ADLARI] — 16 Cloud Firestore koleksiyonunun merkezi isim listesi.
/// 16 Cloud Firestore koleksiyon adının tek merkezi sabiti.
/// Referans: docs/01-core/03-database-schema.md
class FirestorePaths {
  const FirestorePaths._();

  // Hesap & Kataloglar (4)
  static const String users = 'users';
  static const String categories = 'categories';
  static const String colors = 'colors';
  static const String occasions = 'occasions';

  // Gardırop & Kombinler (4)
  static const String wardrobeItems = 'wardrobe_items';
  static const String wearLogs = 'wear_logs';
  static const String outfits = 'outfits';
  static const String outfitSchedules = 'outfit_schedules';

  // Keşfet, Beğeni & Klasörler (5)
  static const String discoverPosts = 'discover_posts';
  static const String discoverPostItems = 'discover_post_items';
  static const String postLikes = 'post_likes';
  static const String savedCollections = 'saved_collections';
  static const String savedCollectionItems = 'saved_collection_items';

  // Stil, Moderasyon & Bildirim (3)
  static const String styleRequests = 'style_requests';
  static const String contentReports = 'content_reports';
  static const String notifications = 'notifications';
}
