# Modül 1 — Roller ve Güvenlik Kuralları (`01-auth-and-onboarding/roles.md`)

## 1. Rol Bazlı Erişim Kuralları

Bu modül tüm kullanıcıların uygulamaya giriş kapısıdır ve `docs/01-core/04-auth-and-roles.md` dosyasındaki çift katmanlı güvenlik modelini uygular:

| Durum / Rol | Erişebildiği Rotalar | Yönlendirme / Kısıtlama |
|---|---|---|
| **Misafir (Oturum yok)** | `/splash`, `/login`, `/register` | Diğer tüm rotalar otomatik `/login` ekranına yönlendirilir |
| **Pasif Hesap (`isActive == false`)** | `/account-disabled` | Uygulama ekranlarına erişemez; bilgilendirme ve "Çıkış Yap" gösterilir |
| **İlk Kurulum Eksik (`onboardingCompleted == false`)** | `/onboarding` | Kurulum tamamlanmadan ana sekmelere geçilemez |
| **`user`** | 4 ana sekme (`/wardrobe`, `/studio`, `/discover`, `/profile`) + `/calendar`, `/assistant`, `/collections`, `/analytics` | `/stylist`, `/moderator`, `/admin` rotalarına erişemez |
| **`stylist`** | Özel çalışma alanı: `/stylist` | Girişte doğrudan `/stylist` açılır; kullanıcı sekmelerine, `/moderator` ve `/admin` rotalarına erişemez |
| **`moderator`** | Özel çalışma alanı: `/moderator` | Girişte doğrudan `/moderator` açılır; kullanıcı sekmelerine, `/stylist` ve `/admin` rotalarına erişemez |
| **`admin`** | Girişte `/admin` + üstteki `⊞` menüsüyle tüm rotalar | Tam erişim |

---

## 2. Backend Güvenliği (`firestore.rules`)

Modül 1 ile birlikte proje kökünde `firestore.rules` dosyası oluşturulur ve tüm **16 koleksiyon** için kurallar tanımlanır:

1. **Kayıt Koruması (`users/{uid}` create):**
   - Yalnızca `request.auth != null && request.auth.uid == uid`
   - `request.resource.data.role == 'user'` ve `request.resource.data.isActive == true` **zorunludur** (istemciden `admin`/`stylist`/`moderator` olarak kayıt olma engellenir).
2. **Profil Güncelleme Koruması (`users/{uid}` update):**
   - Kullanıcı yalnızca kendi belgesini güncelleyebilir ve `role` ile `isActive` alanlarını **değiştiremez** (`!request.resource.data.diff(resource.data).affectedKeys().hasAny(['role', 'isActive'])`).
   - Yalnızca `admin` başka kullanıcıların `role` ve `isActive` alanlarını güncelleyebilir.
3. **Diğer 15 Koleksiyon:** `04-auth-and-roles.md` matrisine uygun şekilde sahiplik (`isOwner`), aktiflik (`isActiveUser`), rol (`isStylistOrAdmin`, `isModeratorOrAdmin`, `isAdmin`) ve sayaç (±1) kuralları tek seferde tanımlanır.
