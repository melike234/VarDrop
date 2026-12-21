# Modül 7 — Roller ve Güvenlik Kuralları (`07-admin-and-analytics/roles.md`)

## 1. Rol Bazlı Erişim Matrisi

| İşlem | `user` | `stylist` | `moderator` | `admin` |
|---|---|---|---|---|
| Kendi gardırop istatistiklerini (`/analytics`) görme | Kendi | Kendi | Kendi | Kendi |
| Kendi profilini ve şehir ayarını güncelleme *(rol hariç)* | Kendi | Kendi | Kendi | Kendi |
| Kendi bildirimlerini (`notifications`) okuma / `isRead` / silme | Kendi | Kendi | Kendi | Tümü |
| `/admin` paneline erişim | Yasak | Yasak | Yasak | **Evet** |
| Kullanıcı rolü (`role`) ve aktifliği (`isActive`) değiştirme | Yasak | Yasak | Yasak | **Evet** |
| Kataloglar (`categories`, `colors`, `occasions`) CRUD | Yasak | Yasak | Yasak | **Evet** |

## 2. Backend (`firestore.rules`) Garantisi

- Standart kullanıcı `notifications/{id}` üzerinde yalnızca `isRead` alanını güncelleyebilir (`affectedKeys().hasOnly(['isRead'])`).
- Kullanıcı kendi `users/{uid}` belgesinde `role` veya `isActive` değiştiremez; yalnızca `admin` rolü tüm kullanıcıları listeleyip rol/aktiflik atayabilir ve kataloglara yazabilir.
