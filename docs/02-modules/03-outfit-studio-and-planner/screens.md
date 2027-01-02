# Modül 3 — Ekranlar ve Tasarım Düzeni (`03-outfit-studio-and-planner/screens.md`)

Tüm ekranlar `docs/01-core/05-ui-ux-design-system.md` (Minimalist Editoryal tasarım dili) ile %100 Türkçe arayüz kurallarına uyar.

---

## 1. Kombinler Ana Kabuğu (`/studio` — 4 Alt Sekme)

Üstte `Kombinler` başlığı ve `Stil Asistanı` kısayolu altında 4 editoryal sekme yer alır:
1. **`Kayıtlılar`** (Flat-lay kolaj kombin kartları, `+ Kombin Oluştur` dolaptan doğrudan parça seçici ve tam detay görünümü)
2. **`Öneri`** (Otomatik konum/hava durumuna ve gidilecek yere göre kombin önerisi — Ekran 7)
3. **`Beni Giydir`** (*Dress Me* 3/4 katmanlı swipe kombin stüdyosu — Ekran 8)
4. **`Takvim`** (Gömülü haftalık/aylık kombin planlayıcı — Ekran 9)

### 1.1. Ekran 8 — *Dress Me* Swipe Kombin Stüdyosu
- Üst aksiyon satırı: Solda koyu `#111111` dış giyim katman / mevsim filtre butonu, sağda **`#111111` `Kaydet`** hap butonu.
- Ortada yatay kaydırılabilir (`PageView`) `#F4F4F4` katman şeritleri (Üst, Alt, opsiyonel Dış Giyim, Ayakkabı); her katmanın sağ üstünde **Sabitle (Pin)** butonu.
- Altta katman sayısı göstergesi (3 katman / 4 katman) ve siyah yuvarlak-kare **Zar (`Karıştır`)** butonu.
- Dolapta yeterli parça yoksa `AppEmptyView` (*"Kombin oluşturmak için dolabına en az 2 parça ekle"* -> **"Dolabıma Git"**).

### 1.2. Ekran 7 — "Bugün Ne Giysem?" (Hava Durumlu Öneri)
- Üstte sol köşede Open-Meteo hava durumu hap rozeti (**`17°C | İstanbul · Parçalı Bulutlu`**; ağ hatasında manuel hava seçici çipi), sağda takvim kısayolu.
- Altında yatay **Gidilecek Yer** hap çipleri (`Günlük`, `Ofis`, `Okul`, `Davet`, `Spor`, `Akşam Yemeği`).
- Ortada yuvarlatılmış beyaz kombin öneri kartı (parça fotoğrafları, renk uyum etiketi ve kombin adı).
- Kart altında **`#111111` `Kaydet & Takvime Ekle`** butonu ve yuvarlak **Beğendim (`👍`) / Başka Öner (`👎`)** butonları.

---

## 2. Ekran 9 — Haftalık Şerit & Aylık Kombin Takvimi (`/calendar`)

- **Üst Bar:** Solda sıcaklık + seçili tarih (`1°C · 2 Ocak` — dokunulduğunda üstten açılan ortak **Günün Giyim Notu** penceresini gösterir), sağda **Aylık Takvim Aç/Kapat** ikonu.
- **Haftalık Hızlı Plan Şeridi:** `Pzt · Sal · Çar · Per · Cum · Cmt · Paz` 7 günlük yatay şerit; seçili gün **`#111111` yuvarlatılmış kare** ile vurgulanır, planlı günlerde nokta işareti görünür.
- **Açılır Aylık 7 Sütunlu Takvim:** `< Aralık 2026 >` ay geçişli tam takvim ızgarası.
- **Seçili Gün Kartı:**
  - Planlı kombin varsa: Kombin görseli/parçaları, notu, **`#111111` "Giyildi İşaretle"** rozeti/butonu ve planı kaldırma seçeneği.
  - Plan yoksa: `AppEmptyView` + **`#111111` "Bu Güne Kombin Planla"** Bottom Sheet'i (kayıtlı/favori kombinlerden tek tıkla seçim).
