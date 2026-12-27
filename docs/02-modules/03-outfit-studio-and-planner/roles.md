# Modül 3 — Roller ve Güvenlik Kuralları (`03-outfit-studio-and-planner/roles.md`)

## 1. Rol Bazlı Erişim

| Rol | `outfits` & `outfit_schedules` Yetkisi | Open-Meteo Hava Durumu |
|---|---|---|
| **`user`** | Yalnızca kendi kayıtlarında Tam CRUD (`userId == auth.uid`) | Okuma |
| **`stylist`** | Yalnızca kendi kayıtlarında Tam CRUD | Okuma |
| **`moderator`** | Yalnızca kendi kayıtlarında Tam CRUD | Okuma |
| **`admin`** | Kendi kayıtlarında CRUD + sistem özeti için tüm kayıtları Okuma | Okuma |

## 2. Backend (`firestore.rules`) Koruması

- `outfits/{outfitId}` ve `outfit_schedules/{scheduleId}` koleksiyonlarında `isOwner(resource.data.userId)` ve `request.resource.data.userId == resource.data.userId` zorunludur.
- Bir kullanıcı başka bir kullanıcının kombinlerini veya takvim planlarını okuyamaz, değiştiremez veya silemez.
