// [KULLANICI ROLLERİ] — 4 rolün (user, stylist, moderator, admin) Türkçe adları ve yetki kontrolleri.
/// VarDrop'un 4 kullanıcı rolü ve Türkçe etiketleri.
/// Referans: docs/01-core/04-auth-and-roles.md
class AppRoles {
  const AppRoles._();

  static const String user = 'user';
  static const String stylist = 'stylist';
  static const String moderator = 'moderator';
  static const String admin = 'admin';

  static const List<String> all = [user, stylist, moderator, admin];

  static String labelOf(String role) {
    switch (role) {
      case stylist:
        return 'Stil Danışmanı';
      case moderator:
        return 'Moderatör';
      case admin:
        return 'Yönetici';
      case user:
      default:
        return 'Üye';
    }
  }
}
