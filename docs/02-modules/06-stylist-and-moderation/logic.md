# Modül 6 — İş Mantığı ve Bildirim Akışı (`06-stylist-and-moderation/logic.md`)

## 1. Lookbook Oluşturma (Stylist & Admin)

- Lookbook formu: Başlık, açıklama, görsel (Cloudinary yükleme veya görsel URL'si / örnek moda görseli), gidilecek yer, mevsim ve **en az 1 alt parça** (*Parça adı, kategori, renk, opsiyonel marka ve opsiyonel `https://...` ürün linki*).
- `authorRole == 'admin'` ise gönderi doğrudan `status: 'approved'` olarak, `stylist` ise `status: 'pending'` (Moderatör onay kuyruğuna) olarak tek `WriteBatch` ile (`discover_posts` + `discover_post_items`) kaydedilir.

## 2. Stil Talebi Yanıtlama

- Açık (`status == 'open'`) talep yanıtlandığında tek `WriteBatch` ile:
  1. `style_requests/{id}` -> `status: 'answered'`, `stylistId`, `stylistName`, `answer`, `recommendedColorIds`, `answeredAt`.
  2. `notifications` -> Soruyu soran `userId` için `type: 'style_answered'` bildirimi oluşturulur.

## 3. Moderasyon ve Şikayet Çözümleme

- **Gönderi Onay / Red:** `discover_posts/{id}` üzerinde yalnızca `status`, `moderationNote`, `updatedAt` güncellenir (`firestore.rules` alan kısıtına bire bir uygun!) ve yazara `post_approved` / `post_hidden` bildirimi gönderilir.
- **Şikayet İnceleme:**
  - *Gönderiyi Gizle & Çöz:* `discover_posts/{postId}.status = 'hidden'` + `content_reports/{id}.status = 'resolved', actionTaken = 'post_hidden'`.
  - *Sorun Yok (Kapat):* `content_reports/{id}.status = 'dismissed', actionTaken = 'no_action'`.
