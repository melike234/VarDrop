# 04 — Kimlik Doğrulama, Roller ve Güvenlik Kuralları (Auth & RBAC)

Bu doküman, **VarDrop** uygulamasının kimlik doğrulama akışını, 4 kullanıcı rolünü (`user`, `stylist`, `moderator`, `admin`), 16 Cloud Firestore koleksiyonunun tamamı için CRUD yetki matrisini ve **Firestore Security Rules (`firestore.rules`)** tasarım kurallarını tanımlar.

---

## 1. Çift Katmanlı Güvenlik Prensibi

VarDrop'ta yetkilendirme **iki bağımsız katmanda** birden uygulanır:

1. **İstemci Katmanı (UI & GoRouter):** `RoleGuard` bileşeni yetkisiz aksiyonları gizler; `GoRouter.redirect` rol gerektiren sayfalara (`/stylist`, `/moderator`, `/admin`) yetkisiz erişimi engeller.
2. **Sunucu Katmanı (`firestore.rules`):** İstemci atlatılsa dahi Cloud Firestore sunucusu her okuma ve yazma isteğinde oturum, aktiflik, sahiplik ve rol kontrolü yapar.

---

## 2. Rol Tanımları ve Atama Kuralları

| Rol | Kod | Nasıl Atanır? | Temel Yetki Sınırı |
|---|---|---|---|
| **Standart Kullanıcı** | `user` | Kayıt olan her kullanıcının zorunlu başlangıç rolü | Kendi gardırobu, kombinleri, takvimi, beğenileri, klasörleri, stil sorusu sorma ve şikayet etme |
| **Stil Danışmanı** | `stylist` | Yalnızca `admin` tarafından atanır | `user` yetkileri + Keşfet Lookbook (`discover_posts` & `discover_post_items`) oluşturma/düzenleme + stil taleplerini (`style_requests`) yanıtlama |
| **Moderatör** | `moderator` | Yalnızca `admin` tarafından atanır | `user` yetkileri + Keşfet gönderilerini onaylama/gizleme/reddetme + kullanıcı şikayetlerini (`content_reports`) inceleyip sonuçlandırma |
| **Sistem Yöneticisi** | `admin` | Başlangıç kurulumunda (seed/console) veya mevcut `admin` tarafından | Kullanıcı rol/aktiflik yönetimi, sistem katalogları CRUD (`categories`, `colors`, `occasions`), tüm moderasyon/içerik/rapor yetkileri |

### Kritik Güvenlik Kuralları
- **Rol Yükseltme Koruması (Privilege Escalation Prevention):** Kayıt sırasında `users/{uid}` belgesi yalnızca `role == "user"` ve `isActive == true` değerleriyle oluşturulabilir. Kullanıcı kendi `role` veya `isActive` alanını güncelleyemez.
- **Pasif Hesap Koruması:** `isActive == false` olarak işaretlenmiş hesaplar yazma işlemi yapamaz ve oturum açtığında bilgilendirme ekranına yönlendirilir.
- **Kendi Gönderisini Onaylama Yasağı:** `stylist` oluşturduğu Keşfet gönderisini `status: "pending"` olarak açar; kendi gönderisini `approved` durumuna çekemez (onay `moderator` veya `admin` yetkisindedir).

---

## 3. 16 Koleksiyon CRUD Yetki Matrisi

> Kısaltmalar: **C** = Create, **R** = Read, **U** = Update, **D** = Delete, **Kendi** = yalnızca `userId`/`authorId == auth.uid` kayıtları.

| # | Koleksiyon | `user` | `stylist` | `moderator` | `admin` |
|---|---|---|---|---|---|
| 1 | `users` | R/U *(Kendi; rol hariç)*, C *(sadece `role:'user'`)* | R/U *(Kendi; rol hariç)* | R/U *(Kendi; rol hariç)* | R *(Tümü)*, U *(Rol & aktiflik)* |
| 2 | `categories` | R | R | R | C / R / U / D |
| 3 | `colors` | R | R | R | C / R / U / D |
| 4 | `occasions` | R | R | R | C / R / U / D |
| 5 | `wardrobe_items` | C / R / U / D *(Kendi)* | C / R / U / D *(Kendi)* | C / R / U / D *(Kendi)* | R *(Tümü)*, C/U/D *(Kendi)* |
| 6 | `wear_logs` | C / R / U / D *(Kendi)* | C / R / U / D *(Kendi)* | C / R / U / D *(Kendi)* | R *(Tümü)*, C/U/D *(Kendi)* |
| 7 | `outfits` | C / R / U / D *(Kendi)* | C / R / U / D *(Kendi)* | C / R / U / D *(Kendi)* | R *(Tümü)*, C/U/D *(Kendi)* |
| 8 | `outfit_schedules` | C / R / U / D *(Kendi)* | C / R / U / D *(Kendi)* | C / R / U / D *(Kendi)* | R *(Tümü)*, C/U/D *(Kendi)* |
| 9 | `discover_posts` | R *(sadece `approved`)*, U *(sadece `likeCount`/`saveCount` ±1)* | R *(`approved` + Kendi)*, C *(`pending`)*, U/D *(Kendi; `status` hariç)* | R *(Tümü)*, U *(sadece `status`, `moderationNote`, `updatedAt`)* | C / R / U / D *(Tümü)* |
| 10 | `discover_post_items` | R | R, C / U / D *(Kendi)* | R | C / R / U / D *(Tümü)* |
| 11 | `post_likes` | C / R / D *(Kendi; ID=`{uid}_{postId}`)* | C / R / D *(Kendi)* | C / R / D *(Kendi)* | R / D *(Tümü)* |
| 12 | `saved_collections` | C / R / U / D *(Kendi)* | C / R / U / D *(Kendi)* | C / R / U / D *(Kendi)* | R *(Tümü)*, C/U/D *(Kendi)* |
| 13 | `saved_collection_items` | C / R / U / D *(Kendi)* | C / R / U / D *(Kendi)* | C / R / U / D *(Kendi)* | R *(Tümü)*, C/U/D *(Kendi)* |
| 14 | `style_requests` | C / R / U / D *(Kendi; `open` iken)* | R *(Tümü)*, U *(yanıt yazma: `open`→`answered`)* | C / R / U / D *(Kendi)* | C / R / U / D *(Tümü)* |
| 15 | `content_reports` | C *(Kendi)*, R *(Kendi)* | C / R *(Kendi)* | R *(Tümü)*, U *(inceleme/kapatma)* | R / U / D *(Tümü)* |
| 16 | `notifications` | R / D *(Kendi)*, U *(sadece `isRead`)* | R / U / D *(Kendi)*, C *(yanıt bildirimi)* | R / U / D *(Kendi)*, C *(moderasyon bildirimi)* | C / R / U / D *(Tümü)* |

---

## 4. `firestore.rules` Temel Yardımcı Fonksiyon Tasarımı

Faz 2'de proje kökündeki `firestore.rules` dosyası aşağıdaki yardımcı desen üzerine kurulur:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isSignedIn() {
      return request.auth != null;
    }

    function userDoc() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid));
    }

    function isActiveUser() {
      return isSignedIn() && userDoc().data.isActive == true;
    }

    function hasRole(role) {
      return isActiveUser() && userDoc().data.role == role;
    }

    function isAdmin() {
      return hasRole('admin');
    }

    function isModeratorOrAdmin() {
      return hasRole('moderator') || isAdmin();
    }

    function isStylistOrAdmin() {
      return hasRole('stylist') || isAdmin();
    }

    function isOwner(userId) {
      return isActiveUser() && request.auth.uid == userId;
    }

    function isCounterOnlyUpdate(field) {
      return request.resource.data.diff(resource.data).affectedKeys().hasOnly([field])
        && (request.resource.data[field] == resource.data[field] + 1
            || request.resource.data[field] == resource.data[field] - 1);
    }
  }
}
```

> **Not:** `users/{uid}` ilk oluşturma (`create`) kuralında doküman henüz veritabanında olmadığı için `isActiveUser()` yerine doğrudan `isSignedIn() && request.auth.uid == uid && request.resource.data.role == 'user' && request.resource.data.isActive == true` kontrolü kullanılır.

---

## 5. Ekran ve Rota Bazlı Erişim Koruması (`GoRouter`)

| Rota | İzin Verilen Roller | Yetkisiz Durumda Davranış |
|---|---|---|
| `/login`, `/register` | Yalnızca misafir | Oturum varsa rolün ana ekranına yönlendir (`user→/wardrobe`, `stylist→/stylist`, `moderator→/moderator`, `admin→/admin`) |
| `/onboarding` | `user` & `onboardingCompleted == false` | Tamamlandıysa `/wardrobe`'a yönlendir |
| `/wardrobe`, `/studio`, `/calendar`, `/discover`, `/collections`, `/assistant`, `/analytics`, `/profile` | `user`, `admin` | `stylist→/stylist`, `moderator→/moderator`, misafir→`/login` |
| `/stylist` | `stylist`, `admin` | Yetkisizse kendi ana ekranına yönlendir |
| `/moderator` | `moderator`, `admin` | Yetkisizse kendi ana ekranına yönlendir |
| `/admin` | Yalnızca `admin` | Yetkisizse kendi ana ekranına yönlendir |

### Hazır Çoklu-Rol Test Hesapları (`LoginScreen` Seçici — 11 Kullanıcı, Şifre: `VarDrop123!`)
- **Kullanıcı (Boş Dolap):** `melike@vardrop.app` (Melike Yetmen — Malatya)
- **Kullanıcılar (Dolu Dolap):** `user1@vardrop.app` (Elif Kaya), `user2@vardrop.app` (Selin Demir), `user3@vardrop.app` (Mert Yılmaz), `user4@vardrop.app` (Can Arslan)
- **Askıda Hesap (`isActive: false`):** `user5@vardrop.app` (Deniz Aydın → `/account-disabled`)
- **Stil Danışmanları (`stylist` → `/stylist`):** `stylist1@vardrop.app`, `stylist2@vardrop.app`
- **Moderatörler (`moderator` → `/moderator`):** `mod1@vardrop.app`, `mod2@vardrop.app`
- **Yönetici (`admin` → `/admin`):** `admin@vardrop.app`

---

## 6. Güvenlik Doğrulama Test Senaryoları

Faz 2 ve Faz 4'te aşağıdaki senaryoların her biri doğrulanacaktır:

1. **Anonim Erişim Engeli:** Giriş yapmamış istemci hiçbir koleksiyonu okuyamaz veya yazamaz.
2. **Rol Yükseltme Engeli:** `user` rolündeki kullanıcı kendi `users/{uid}` belgesinde `role: "admin"` yazmayı denerse **reddedilir**.
3. **Kişisel Veri İzolasyonu:** A kullanıcısı, B kullanıcısının `wardrobe_items`, `outfits`, `saved_collections` veya `notifications` kayıtlarını okuyamaz/silemez.
4. **Katalog Koruması:** `user`, `stylist` veya `moderator` `categories`/`colors`/`occasions` koleksiyonlarına yazamaz; yalnızca `admin` yazabilir.
5. **Keşfet Yayın & Onay Ayrımı:** `user` `discover_posts` oluşturamaz; `stylist` yalnızca `status: "pending"` oluşturabilir ve kendi gönderisini `approved` yapamaz; `moderator` onaylayabilir/gizleyebilir.
6. **Beğeni/Kaydetme Sayaç Koruması:** `user` bir `discover_posts` kaydının başlığını veya durumunu değiştiremez; yalnızca `likeCount`/`saveCount` ±1 güncelleyebilir.
7. **Stil Talebi Yetkisi:** `user` başkasının `style_requests` talebine yanıt yazamaz; `stylist` açık talebi yanıtlayıp `answered` yapabilir.
8. **Şikayet İnceleme Yetkisi:** `user` veya `stylist` `content_reports` durumunu `resolved` yapamaz; yalnızca `moderator` ve `admin` yapabilir.
