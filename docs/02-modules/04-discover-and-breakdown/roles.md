# Modül 4 — Roller ve Güvenlik Kuralları (`04-discover-and-breakdown/roles.md`)

## 1. Rol Bazlı Erişim

| İşlem | `user` | `stylist` | `moderator` | `admin` |
|---|---|---|---|---|
| `discover_posts` (`approved`) okuma | Evet | Evet (+ kendi `pending`) | Evet (tümü) | Evet (tümü) |
| `discover_post_items` okuma | Evet | Evet | Evet | Evet |
| `post_likes` ekleme/silme (`{uid}_{postId}`) | Kendi | Kendi | Kendi | Kendi + silme |
| `discover_posts` `likeCount`/`saveCount` ±1 | Evet | Evet | Evet | Evet |
| `saved_collections` & `saved_collection_items` CRUD | Kendi | Kendi | Kendi | Kendi + okuma |
| `content_reports` şikayet oluşturma (`open`) | Kendi | Kendi | Kendi | Kendi |

## 2. Backend (`firestore.rules`) Garantileri

- Standart `user` Keşfet'te yalnızca `status == 'approved'` olan gönderileri okuyabilir ve gönderi üzerinde yalnızca `likeCount` / `saveCount` alanlarını `±1` güncelleyebilir.
- `post_likes` doküman ID'si `{request.auth.uid}_{postId}` olmak zorundadır; mükerrer beğeni sunucu seviyesinde reddedilir.
