# 05 — UI/UX Tasarım Sistemi ve Ekran Standartları (Design System)

Bu doküman, **VarDrop** uygulamasının **`whering.co`** ve **Google Play (`com.whering.app`)** resmi mobil ekranlarından çıkarılan **Whering bire bir tasarım dilini**, renk token'larını, tipografi hiyerarşisini, 5'li alt navigasyonunu, bileşen kurallarını, zorunlu **Loading / Error / Empty** durumlarını ve responsive standartlarını tanımlar. Tüm ekranlar **%100 Türkçe** arayüzle bu tasarım sistemine uyar.

---

## 1. Tasarım Dili: Whering Bire Bir Dijital Gardırop & Stil Stüdyosu

Kıyafet fotoğraflarının ön plana çıkması için arayüz **saf beyaz zemin, çerçevesiz `#F5F5F5` stüdyo kutuları, keskin kömür siyahı tipografi** ve Whering'in imzası olan **canlı Lime + Lavanta + Mavi** işlevsel vurguları üzerine kurulur:
- **Çerçevesiz 2 Sütunlu Stüdyo Kutuları:** Dolabım ekranında kıyafet kartları kalın kenarlıklar yerine `#F5F5F5` geniş 2 sütunlu kare kutular içinde sergilenir.
- **Sıfır Emoji, Net İkonografi:** Arayüzde emoji kullanılmaz; ince çizgili vektör ikonlar (Material Symbols / Lucide tarzı) kullanılır.
- **Esnek Merkezi Token Yapısı:** Tüm renkler `lib/core/theme/app_theme.dart` üzerinden tek merkezden yönetilir; istenirse tek yerden kolayca güncellenebilir.
- **5 İkonlu Alt Navigasyon:** `Keşfet · Takvim · Stil · Stüdyo · Dolabım` (Dolabım aktifken `#00AEFF` mavi).

---

## 2. Renk Paleti (Whering Bire Bir — Material 3 Light Theme)

| Token | Hex Kodu | Kullanım Yeri |
|---|---|---|
| `background` | `#FFFFFF` | Ana sayfa arka planı, kart içleri, Bottom Sheet'ler |
| `surfaceTile` | `#F5F5F5` | Gardırop kıyafet kutuları ve görsel alanları (çerçevesiz stüdyo grisi) |
| `inkPrimary` | `#242424` | Ana metinler, koyu filtre butonları, zar (`Karıştır`) butonu, koyu açılış kartları |
| `inkSecondary` | `#6E6E77` | Alt başlıklar, `@kullaniciadi`, tarih ve ikincil açıklamalar |
| `brandLime` | `#C8FF00` | Ana aksiyon butonları (`Kaydet`, `Takvime Ekle`, `Takip Et`), aktif takvim günü, `X kez giyildi` rozetleri |
| `brandLavender` | `#A891EA` | Splash, Profil ve `İstatistiklerim` üst başlık şeritleri (açık ton `#E3D8FF`), vurgu kartları |
| `actionBlue` | `#00AEFF` | Dolabım `+` yuvarlak FAB, aktif Dolabım sekmesi, istatistik açılır başlığı |
| `actionIndigo` | `#5E548E` | İkincil butonlar (`Klasöre Ekle`, `Başka Öner`) |
| `borderHairline` | `#EAEAEA` | İnce 1px ayırıcılar ve alt menü çizgisi |
| `like` | `#E11D48` | Beğeni/favori kalp ikonu |
| `success` | `#15803D` | Başarılı işlem & **"Dolabında benzeri var"** rozeti (`#DCFCE7` zemin) |
| `warning` | `#D97706` | Onay bekleyen gönderi (`pending`) ve uyarılar |
| `error` | `#DC2626` | Hata mesajları, silme ve şikayet aksiyonları |
| `chartColors` | `#F28C38`, `#C8FF00`, `#F46AC2`, `#00B4F0`, `#A891EA` | Kullanım çubuğu ve gardırop dağılım grafikleri |

---

## 3. Tipografi ve Boşluk Ölçeği (`google_fonts`)

### Tipografi Hiyerarşisi
| Rol | Font | Boyut / Kalınlık | Kullanım |
|---|---|---|---|
| `displaySerif` | `Fraunces` | `28–36sp` / Regular (400) | Açılış/Giriş ekranı ve editoryal başlık vurguları *(Whering Recoleta karşılığı)* |
| `headlineMedium` | `Manrope` | `22sp` / Bold (700) | Ekran ana başlıkları (*Dolabım*, *Keşfet*, *Stüdyo*) |
| `titleMedium` | `Manrope` | `16sp` / SemiBold (600) | Bölüm başlıkları, Bottom Sheet başlıkları |
| `bodyLarge` | `Manrope` | `15sp` / Medium (500) | Kart başlıkları, buton metinleri |
| `bodyMedium` | `Manrope` | `14sp` / Regular (400) | Açıklamalar, form metinleri |
| `labelMedium` | `Manrope` | `12sp` / Medium (500) | Filtre çipleri, kategori/renk etiketleri |
| `telemetryMono` | `Space Mono` | `12–16sp` / Regular (400) | Giyilme sayısı (`44 kez`), `₺45 / giyim`, oranlar (`%65`), tarihler (`20/03/26`) |

### Boşluk ve Köşe Yuvarlaklığı (8px Sistemi)
- **Sayfa Kenar Boşluğu:** `16dp`
- **Bölümler Arası Boşluk:** `20dp` — **Izgara Boşluğu:** `12dp`
- **Köşe Yuvarlaklıkları:** Stüdyo kutuları `16dp`, Buton ve Form Alanları `14dp`, Hap Butonlar/Çipler `999dp` (pill), Bottom Sheet üst köşeleri `24dp`.

---

## 4. Zorunlu Durum Yönetimi (Loading / Error / Empty / Feedback)

Her veri çeken ekran aşağıdaki 3 ortak widget'ı (`lib/core/widgets/`) kullanmak zorundadır:

1. **Yükleniyor (`AppLoadingView`):** Veri Firestore veya Open-Meteo'dan gelirken ortalanmış yükleme göstergesi ve kısa Türkçe metin (*"Dolabın yükleniyor..."*). Boş beyaz ekran asla gösterilmez.
2. **Hata (`AppErrorView`):** Bağlantı veya yetki hatasında anlaşılır Türkçe açıklama + **"Tekrar Dene"** butonu.
3. **Boş Durum (`AppEmptyView`):** Liste boşsa temiz vektör ikon, kısa yönlendirici mesaj ve doğrudan aksiyon butonu (CTA):
   - Boş gardırop → *"Dolabın henüz boş"* + **"İlk Kıyafetini Ekle"**
   - Boş klasör/valiz → *"Bu listede henüz kayıt yok"* + **"Parça veya Keşfet Ekle"**
   - Boş takvim günü → *"Bu gün için kombin planlanmadı"* + **"Kombin Planla"**
4. **İşlem Geri Bildirimi:** Ekleme, düzenleme, silme, beğenme ve klasöre kaydetme işlemlerinde kısa `SnackBar` bildirimi gösterilir; gönderim sürerken buton devre dışı bırakılarak çift kayıt önlenir.

---

## 5. Özellik Bazlı Bileşen Desenleri (Whering Referanslı)

- **Dolabım & Profil (`Dolabım`):** Lavanta üst profil bandı, yuvarlak avatar, sağ üstte 3 kısayol (**Klasörlerim/Valizler**, **İstatistiklerim**, **Bildirimler**) + `⋮` menü; 4'lü metrik sekmeleri (`Parçalar | Kombinler | Klasörler | Beğeniler`); yatay yuvarlak kategori çemberleri; katlanabilir **`Arşivlenenler (N)`** satırı; `Ara` + Favori + Filtre satırı; **2 sütunlu** `#F5F5F5` kıyafet ızgarası ve sağ altta `#00AEFF` yuvarlak `+` FAB.
- **"Bugün Ne Giysem?" (`Stüdyo`):** Üstte Open-Meteo sıcaklık rozeti (`17°C | İstanbul`) + gidilecek yer hap çipleri (`Ofis`, `Okul`, `Davet`, `Spor`, `Günlük`); ortada kaydırılabilir kombin öneri kartları; altta `#C8FF00` **`Kaydet / Takvime Ekle`** + yuvarlak **`👍 / 👎`** geri bildirim butonları.
- **Dress Me Kombin Stüdyosu (`Stüdyo`):** Solda `#242424` filtre butonu, sağda `#C8FF00` **`Kaydet`**; 3 yatay kaydırılabilir katman şeridi (Üst/Dış Giyim, Alt, Ayakkabı) + sağ üst **Sabitle (Pin)** ikonu; altta katman düzeni seçici ve siyah **Zar (`Karıştır`)** butonu.
- **Haftalık & Aylık Takvim (`Takvim`):** Üstte hava durumu/tarih + bavul (Valiz) ve takvim görünümü kısayolları; yatay 7 günlük hızlı şerit (aktif gün `#C8FF00` yuvarlatılmış kare) + gidilecek yer etiketi; aylık 7 sütunlu modal ve yan yana `#5E548E` **`Klasöre Ekle`** + `#C8FF00` **`Takvime Ekle`** butonları.
- **Keşfet, "Parçaları Gör" & Klasörler / Valizler (`Keşfet`):** Whering sosyal kombin kartı, köşede **`Parçaları Gör`** hap butonu (Bottom Sheet'te her parça için **`Dolabında benzeri var`** rozeti + opsiyonel **`Ürüne Git ↗`** linki); **`Kombin Klasörü`** veya **`Valiz / Seyahat`** türünde isimlendirilebilir 2 sütunlu koleksiyonlar.
- **İstatistiklerim (`İstatistiklerim`):** Lavanta üst şerit altında `Space Mono` metrikler: turuncu kullanım çubuğu, açılır `#00AEFF` **`Dolabımda Neler Var?`** halka grafiği (`fl_chart`), 3'lü **`En Çok Giyilenler`** (`#C8FF00` `X kez giyildi` + **`₺ / giyim` Cost-Per-Wear**) ve *Hiç Giyilmeyenler*.

---

## 6. Responsive Tasarım ve Taşma (Overflow) Kuralları

Uygulama hem küçük (360×640) hem büyük (430×932+) ekranlarda **sıfır `RenderFlex overflow`** verecek şekilde kodlanır:

1. Tüm form ekranları `SafeArea` + `SingleChildScrollView` ile sarılır (klavye açıldığında taşma olmaz).
2. Kart başlıkları ve satır metinleri her zaman `Expanded` / `Flexible` içinde `maxLines` ve `TextOverflow.ellipsis` kullanır.
3. Filtre çipleri ve kategori çemberleri yatay `ListView` veya `Wrap` bileşeniyle yerleştirilir; sabit genişlikli kırılgan düzenler kullanılmaz.
4. Görseller sabit oranlı (`AspectRatio`) ve `CachedNetworkImage` ile yüklenir; kırık link veya yavaş ağda zarif bir placeholder/hata ikonu gösterilir.
5. `RoleGuard` ile korunan rol panelleri Profil `⋮` menüsünde aktif rol rozetiyle (*Üye / Stil Danışmanı / Moderatör / Yönetici*) temizce ayrılır.
