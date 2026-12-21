# Modül 7 — Çekirdek Tanım ve Veri Modelleri (`07-admin-and-analytics/core.md`)

## 1. Modül Amacı

Bu modül, VarDrop'un 18 ekranlık mimarisinin son 3 ekranını tamamlar:
1. **Gardırop İstatistikleri ve Kullanım Raporları (`/analytics`):** Whering *My Stats* tasarımında giyilme oranı çubuğu, çok renkli kategori/renk dağılımı halka grafiği, **Toplam Gardırop Değeri & Ortalama Giyim Başına Maliyet (Cost-Per-Wear)**, en çok giyilen 3 parça ve hiç giyilmeyen (unutulan) kıyafetler analizi.
2. **Profil, Ayarlar ve Bildirim Merkezi (`/profile`):** Kullanıcı profil/şehir/stil etiketi güncelleme ve `notifications` koleksiyonundan gelen uygulama içi bildirimleri okuma/silme.
3. **Admin Paneli (`/admin` — yalnızca `admin`):** Kullanıcı rol (`user`, `stylist`, `moderator`, `admin`) ve hesap aktifliği (`isActive`) yönetimi, sistem katalogları (`categories`, `colors`, `occasions`) CRUD + tek tıkla başlangıç verisi yükleme ve canlı sistem özeti.

---

## 2. Kullanılan Cloud Firestore Koleksiyonları

- `notifications` (okuma, `isRead` güncelleme, silme, rol değişim bildirimi oluşturma)
- `users` (profil güncelleme + Admin kullanıcı/rol/aktiflik yönetimi)
- `categories`, `colors`, `occasions` (Admin katalog CRUD ve seed)
- `wardrobe_items`, `wear_logs`, `outfits`, `discover_posts`, `style_requests`, `content_reports` (istatistik ve sistem özeti)
