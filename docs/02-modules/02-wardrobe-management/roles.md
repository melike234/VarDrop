# Modül 2 — Roller ve Güvenlik Kuralları (`02-wardrobe-management/roles.md`)

## 1. Rol Bazlı Erişim

| Rol | `wardrobe_items` & `wear_logs` Yetkisi | Katalog (`categories`, `colors`, `occasions`) |
|---|---|---|
| **`user`** | Yalnızca kendi kayıtlarında Tam CRUD (`userId == auth.uid`) | Sadece Okuma |
| **`stylist`** | Yalnızca kendi kayıtlarında Tam CRUD | Sadece Okuma |
| **`moderator`** | Yalnızca kendi kayıtlarında Tam CRUD | Sadece Okuma |
| **`admin`** | Kendi kayıtlarında CRUD + istatistik amaçlı tüm kayıtları Okuma | Tam CRUD (Modül 7 Admin Paneli) |

## 2. Backend (`firestore.rules`) ve UI Güvenliği

- Tüm sorgular zorunlu `.where('userId', isEqualTo: currentUid)` filtresiyle çalışır.
- `firestore.rules` üzerinde `isOwner(resource.data.userId)` ve `request.resource.data.userId == resource.data.userId` kontrolleri aktiftir; bir kullanıcı başka bir kullanıcının dolabını okuyamaz, güncelleyemez veya silemez.
- Özel roller (`stylist`, `moderator`, `admin`) girişte doğrudan kendi panellerine (`/stylist`, `/moderator`, `/admin`) yönlendirilir; diğer panellere geçiş menüsü (`⊞`) yalnızca `/admin` ekranında `admin` rolüne gösterilir.
