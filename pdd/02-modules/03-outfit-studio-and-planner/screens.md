# Modül 3 — Ekranlar ve Whering Tasarım Düzeni (`03-outfit-studio-and-planner/screens.md`)

Tüm ekranlar `pdd/01-core/05-ui-ux-design-system.md` (Whering Play Store Screen 4, 7, 8 ve Web Takvim Modalı) ile %100 Türkçe arayüz kurallarına uyar.

---

## 1. Stüdyo Ana Kabuğu (`/studio` — 3 Alt Sekme)

Üstte `Stüdyo` başlığı altında 3 çizgili Whering sekmesi yer alır:
1. **`Dress Me`** (Ekran 8)
2. **`Bugün Ne Giysem?`** (Ekran 7)
3. **`Kombinlerim`** (Kayıtlı/Favori kombin listesi ve tek tıkla takvime bağlama)

### 1.1. Ekran 8 — *Dress Me* Swipe Kombin Stüdyosu
- Üst aksiyon satırı: Solda koyu `#242424` dış giyim katman / mevsim filtre butonu, sağda **`#C8FF00` `Kaydet`** hap butonu.
- Ortada yatay kaydırılabilir (`PageView`) `#F5F5F5` katman şeritleri (Üst, Alt, opsiyonel Dış Giyim, Ayakkabı); her katmanın sağ üstünde **Sabitle (Pin)** butonu.
- Altta katman sayısı göstergesi (3 katman / 4 katman) ve siyah yuvarlak-kare **Zar (`Karıştır`)** butonu.
- Dolapta yeterli parça yoksa `AppEmptyView` (*"Kombin oluşturmak için dolabına en az 2 parça ekle"* -> **"Dolabıma Git"**).

### 1.2. Ekran 7 — "Bugün Ne Giysem?" (Play Store Screen 7 Referanslı)
- Üstte sol köşede Open-Meteo hava durumu hap rozeti (**`17°C | İstanbul · Parçalı Bulutlu`**; ağ hatasında manuel hava seçici çipi), sağda takvim kısayolu.
- Altında yatay **Gidilecek Yer** hap çipleri (`Günlük`, `Ofis`, `Okul`, `Davet`, `Spor`, `Akşam Yemeği`).
- Ortada yuvarlatılmış beyaz kombin öneri kartı (parça fotoğrafları, renk uyum etiketi ve kombin adı).
- Kart altında **`#C8FF00` `Kaydet & Takvime Ekle`** butonu ve yuvarlak **Beğendim (`👍`) / Başka Öner (`👎`)** butonları.

---

## 2. Ekran 9 — Haftalık Şerit & Aylık Kombin Takvimi (`/calendar`)

- **Üst Bar (Play Store Screen 8 Referanslı):** Solda sıcaklık + seçili tarih (`17°C · 21 Ara 2026`), sağda **Valiz / Seyahat Listeleri** (bavul ikonu -> `/discover`) ve **Aylık Takvim Aç/Kapat** ikonu.
- **Haftalık Hızlı Plan Şeridi:** `Pzt · Sal · Çar · Per · Cum · Cmt · Paz` 7 günlük yatay şerit; seçili gün **`#C8FF00` yuvarlatılmış kare** ile vurgulanır, planlı günlerde nokta işareti görünür.
- **Açılır Aylık 7 Sütunlu Takvim:** `< Aralık 2026 >` ay geçişli tam takvim ızgarası.
- **Seçili Gün Kartı:**
  - Planlı kombin varsa: Kombin görseli/parçaları, notu, **`#C8FF00` "Giyildi İşaretle"** rozeti/butonu ve planı kaldırma seçeneği.
  - Plan yoksa: `AppEmptyView` + **`#C8FF00` "Bu Güne Kombin Planla"** Bottom Sheet'i (kayıtlı/favori kombinlerden tek tıkla seçim).
