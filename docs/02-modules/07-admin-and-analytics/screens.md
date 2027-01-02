# Modül 7 — Ekranlar ve Tasarım Düzeni (`07-admin-and-analytics/screens.md`)

## 1. Ekran 16 — Gardırop İstatistikleri (`/analytics`)

Gardırop İstatistikleri görünümü:
- Sade beyaz üst özet başlığı (`Space Mono` ile `X / Y parça giyildi`).
- **Kart 1 — Gardırop Kullanımı:** Monokrom `#111111` yatay ilerleme çubuğu (`%X`) + `%X aktif` rozeti.
- **Kart 2 — Değer & Giyim Başına Maliyet:** Toplam gardırop değeri (`₺`), ortalama `₺ / giyim` ve toplam giyilme kaydı.
- **Kart 3 — `#111111` "Dolabımda Neler Var?":** Monokrom + `#E50010` vurgulu halka grafik (`AppColors.chartPalette`) + kategori dağılım listesi (`%X (N tane)` yüzde ve adet birlikte).
- **Kart 4 — En Çok Giyilenler:** 3 sütunlu mini kartlar (`#111111` `X kez` rozeti + `₺/giyim`).
- **Kart 5 — Dolapta Unutulanlar (`Hiç Giyilmeyenler`):** Hızlı inceleme listesi.

---

## 2. Ekran 17 — Profil ve Bildirim Merkezi (`/profile`)

2 çizgili editoryal sekme (`AppBar` altında `TabBar`):
1. **`Hesabım`:**
   - Başlık satırı (`Row`): Solda **`#111111` yuvarlak `CircleAvatar`** (`radius: 28`) içinde kullanıcının adının **tek baş harfi** (`displayName[0].toUpperCase()`), sağında ad soyad (`Fraunces`), e-posta ve rol etiketi.
   - Altında `#stil` etiketleri ve 3'lü özet şeridi (`Parça · Kombin · Beğeni`).
   - Altında **`Profili Düzenle`** butonu — tıklandığında alttan **açılır Bottom Sheet** açılır: `Ad Soyad` metin alanı, `Şehir` seçici satırı (tıklandığında **81 il aramalı `TurkeyCityPickerSheet`** açılır), en fazla 3 seçilebilir `Stil Etiketi` çipleri ve tam genişlik **`Kaydet`** butonu (doğrudan sayfa içinde değil, açılır pencerede düzenlenir).
   - En altta güvenli **`Çıkış Yap`** aksiyonu.
2. **`Bildirimler (N)`:** Okunmamış nokta işaretli bildirim kartları, dokununca okundu işaretleme ve silme.

---

## 3. Ekran 18 — Yönetici Paneli (`/admin`)

Sağ üstte diğer panellere geçiş menüsü (**`⊞`**) ve **`Çıkış Yap`** aksiyonu ile 3 çizgili editoryal sekme:
1. **`Sistem Özeti`:** Tıklanabilir Hesap & Rol Dağılımı + ikonlu 6 `Space Mono` sayaç kartı (`Toplam Kullanıcı` → `Kullanıcılar` sekmesine, `Keşfet Gönderisi` → yayındaki Keşfet gönderileri çekmecesine, `Stil Sorusu` → tüm stil soruları ve yanıtları çekmecesine, `Açık Şikayet` → `/moderator?tab=1` doğrudan Şikayetler sekmesine yönlendirir; `Dolap Parçası` ve `Kayıtlı Kombin` salt bilgi sayaçlarıdır).
2. **`Kullanıcılar`:** Aramalı kullanıcı listesi, `Aktif` / `Askıda` / `Sen` rozetleri, rol çip seçicisi (`user / stylist / moderator / admin`) ve aktif/pasif anahtarı.
3. **`Kataloglar`:** Kategori, Renk (görsel renk tonu seçici ile) ve Gidilecek Yer için canlı **Yeni Ekle** ve onaylı **Sil (`×`)** CRUD işlemleri.
