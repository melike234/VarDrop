# Modül 6 — Roller ve Güvenlik Kuralları (`06-stylist-and-moderation/roles.md`)

## 1. Rol Bazlı Erişim Matrisi

| İşlem | `user` | `stylist` | `moderator` | `admin` |
|---|---|---|---|---|
| `/stylist` ekranına erişim | Yasak | Evet | Yasak | Evet |
| `discover_posts` + `discover_post_items` oluşturma | Yasak | Evet (`status: 'pending'`) | Yasak | Evet (`approved` / `pending`) |
| Kendi gönderisini `approved` yapma | Yasak | **Yasak** (`firestore.rules` engeller) | Evet | Evet |
| `style_requests` açık talebi yanıtlama (`answered`) | Yasak | Evet | Yasak | Evet |
| `/moderator` ekranına erişim | Yasak | Yasak | Evet | Evet |
| `discover_posts` onaylama / gizleme / reddetme | Yasak | Yasak | Evet | Evet |
| `content_reports` şikayet inceleme / kapatma | Yasak | Yasak | Evet | Evet |
| `notifications` bildirim oluşturma | Yasak | Evet | Evet | Evet |

## 2. Çift Katmanlı Koruma

- `GoRouter.redirect` ve `RoleGuard` yetkisiz rolleri `/wardrobe` ekranına yönlendirir.
- `firestore.rules` üzerinde `stylist` rolü oluşturduğu `discover_posts` kaydında `status == 'pending'` göndermek zorundadır; kendi gönderisini onaylayamaz. `admin` ise doğrudan onaylı yayınlayabilir.
