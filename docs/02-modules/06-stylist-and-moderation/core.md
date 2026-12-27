# Modül 6 — Çekirdek Tanım ve Veri Modelleri (`06-stylist-and-moderation/core.md`)

## 1. Modül Amacı

Bu modül, VarDrop'un çoklu rol mimarisindeki iki profesyonel operasyon panelini sağlar:
1. **Stylist Stüdyosu (`/stylist` — `stylist` & `admin`):**
   - Keşfet akışı için **"Parçaları Gör" alt parçaları** ve opsiyonel harici ürün linkleri (`productUrl`) içeren yeni **Lookbook kombin gönderileri** oluşturma ve kendi gönderilerini yönetme.
   - Kullanıcıların oluşturduğu açık stil taleplerini (`style_requests`) yanıtlayıp önerilen uyumlu renk çiplerini ekleme ve kullanıcıya otomatik bildirim (`notifications`) gönderme.
2. **Moderatör Paneli (`/moderator` — `moderator` & `admin`):**
   - Onay bekleyen (`status == 'pending'`) Keşfet gönderilerini inceleyip **Onaylama (`approved`)**, **Reddetme (`rejected`)** veya **Gizleme (`hidden`)** + yazara bildirim oluşturma.
   - Kullanıcı şikayetlerini (`content_reports`) inceleyip gönderiyi gizleyerek çözme (`resolved` + `post_hidden`) veya şikayeti reddetme (`dismissed` + `no_action`).

---

## 2. Kullanılan Cloud Firestore Koleksiyonları (5 Koleksiyon)

- `discover_posts` & `discover_post_items`
- `style_requests`
- `content_reports`
- `notifications`
