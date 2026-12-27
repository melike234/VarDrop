# Modül 5 — Roller ve Güvenlik Kuralları (`05-style-assistant/roles.md`)

## 1. Rol Bazlı Erişim

| İşlem | `user` | `stylist` | `moderator` | `admin` |
|---|---|---|---|---|
| Renk Uyumu Motorunu kullanma | Evet | Evet | Evet | Evet |
| `style_requests` talep oluşturma (`status: 'open'`) | Kendi | Kendi | Kendi | Kendi |
| Kendi açık (`open`) talebini silme | Kendi | Kendi | Kendi | Tümü |
| Açık talepleri yanıtlama (`open` -> `answered`) | Hayır | Evet (Modül 6) | Hayır | Evet (Modül 6) |

## 2. Backend (`firestore.rules`) Garantisi

- `style_requests` oluştururken `request.resource.data.status == 'open'` ve `isOwner(request.resource.data.userId)` zorunludur.
- Standart `user` hiçbir talebe `answer` veya `stylistId` yazamaz; yalnızca `stylist` ve `admin` açık talebi yanıtlayabilir.
