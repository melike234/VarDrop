# Modül 6 — Ekranlar ve Whering Tasarım Düzeni (`06-stylist-and-moderation/screens.md`)

## 1. Ekran 14 — Stylist Stüdyosu (`/stylist`)

2 çizgili Whering sekmesi:
1. **`Lookbook Gönderilerim`:**
   - Sağ altta **`#C8FF00` "+ Yeni Lookbook"** butonu -> Tam ekran/çekmece form (kombin görseli + dinamik **"+ Parça Ekle"** listesi: ad, kategori, renk, marka, opsiyonel `productUrl`).
   - Gönderi kartlarında durum rozeti (`Onay Bekliyor` turuncu / `Yayında` yeşil / `Gizlendi` kırmızı) ve silme seçeneği.
2. **`Açık Stil Talepleri`:**
   - Kullanıcıların açık soruları, varsa parça fotoğrafı ve **`#C8FF00` "Yanıtla"** çekmecesi (yanıt metni + önerilen renk çipleri seçimi).

---

## 2. Ekran 15 — Moderatör Paneli (`/moderator`)

2 çizgili Whering sekmesi:
1. **`Onay Kuyruğu (Pending)`:**
   - Onay bekleyen Lookbook kartları, yazar bilgisi, açıklama ve yan yana **`#C8FF00` "Onayla"** ile kırmızı **"Reddet / Gizle"** butonları.
2. **`Kullanıcı Şikayetleri`:**
   - Açık `content_reports` listesi (şikayet nedeni etiketi, detay metni, ilgili gönderi başlığı) + **"Gönderiyi Gizle & Çöz"** ve **"Şikayeti Reddet"** aksiyonları.
