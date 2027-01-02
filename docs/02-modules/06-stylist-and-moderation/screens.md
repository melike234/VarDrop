# Modül 6 — Ekranlar ve Tasarım Düzeni (`06-stylist-and-moderation/screens.md`)

## 1. Ekran 14 — Stylist Stüdyosu (`/stylist`)

Sağ üstte **Yenile** ve **Çıkış Yap** ikonları ile 3 çizgili editoryal sekme:
1. **`Sorular (N)`:**
   - Kullanıcıların açık stil soruları (1–5 adet ekli parça fotoğrafı dahil) ve **`#111111` "Parça Öner & Yanıtla"** çekmecesi (`StylistStudioCatalog` 8 kategorili görsel parça seçimi + yanıt metni).
2. **`Gardırop`:**
   - 8 kategorili stüdyo kataloğu (`StylistStudioCatalog`) ve tek dokunuşla yeni kombin paylaşımı oluşturma.
3. **`Paylaşımlar (N)`:**
   - Stilistin kendi gönderileri, durum rozetleri (`Onay Bekliyor` / `Yayında` / `Reddedildi`) ve silme seçeneği.

---

## 2. Ekran 15 — Moderatör Paneli (`/moderator`)

2 çizgili editoryal sekme:
1. **`Onay Kuyruğu (Pending)`:**
   - İnce kenarlıklı beyaz kartlarda gönderi küçük görseli (`72×90`, tıklandığında tam görsel ve açıklama önizleme çekmecesi açılır), paylaşan yazar adı, açıklama ve yan yana **`#111111` "Onayla"** ile kırmızı **"Reddet"** butonları.
2. **`Şikayetler`:**
   - Açık `content_reports` listesi; her kartta şikayet edilen gönderinin küçük görseli (`72×90`, tıklandığında gönderi + şikayet önizleme çekmecesi açılır), paylaşan yazar adı, şikayet nedeni rozeti, açıklama metni + **"Sorun Yok"** ve **"Gönderiyi Gizle"** aksiyonları.
