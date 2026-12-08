# 05 — UI/UX Tasarım Sistemi ve Ekran Standartları (Design System)

Bu doküman, **VarDrop** uygulamasının görsel kimliğini, renk paletini, tipografi hiyerarşisini, bileşen kurallarını, zorunlu **Loading / Error / Empty** durumlarını ve responsive tasarım standartlarını tanımlar. Tüm ekranlar **%100 Türkçe** arayüzle bu tasarım sistemine uyar.

---

## 1. Tasarım Dili: Sıcak Minimalist Moda (Editorial Lookbook)

Kıyafet fotoğraflarının ön plana çıkması için arayüz sade, ferah ve dikkat dağıtmayan nötr tonlar üzerine kurulur:
- **Fotoğraf Odaklılık:** Kartlarda bol nefes alanı, ince kenarlıklar ve net görsel kırpmaları (`BoxFit.cover`).
- **Sade Gezinme:** Alt menüde en fazla 4 ana sekme (*Gardırop, Kombinler, Keşfet, Stil*); profil, istatistikler, bildirimler ve rol panelleri üst çubuk/profil üzerinden erişilir.
- **Tek El Kullanımı:** Sık kullanılan aksiyonlar (*"Parçaları Gör"*, *"Klasöre Kaydet"*, *"Takvime Ekle"*) ekranın altından açılan Bottom Sheet'lerle sunulur.

---

## 2. Renk Paleti (Material 3 Light Theme)

| Token | Hex Kodu | Kullanım Yeri |
|---|---|---|
| `background` | `#FAF8F5` | Ana sayfa arka planı (sıcak kırık beyaz) |
| `surface` | `#FFFFFF` | Kartlar, Bottom Sheet'ler, form alanları |
| `surfaceVariant` | `#F1EBE3` | Pasif filtre çipleri, hafif vurgu alanları (yumuşak kum) |
| `border` | `#E7E0D8` | İnce 1px kart ve girdi çerçeveleri |
| `primary` | `#1C1917` | Ana butonlar, seçili sekmeler, güçlü başlıklar (kömür siyahı) |
| `accent` | `#C26D4A` | Sıcak vurgu, favori/beğeni vurgusu, özel etiketler (terracotta) |
| `textPrimary` | `#1C1917` | Ana metinler |
| `textSecondary` | `#6B6560` | Alt başlıklar, tarih, açıklama metinleri |
| `success` | `#2E7D5B` | Başarılı işlem & **"Dolabında Benzeri Var"** rozeti |
| `warning` | `#D97706` | Onay bekleyen gönderi (`pending`) ve uyarılar |
| `error` | `#C63D3D` | Hata mesajları, silme ve şikayet aksiyonları |

---

## 3. Tipografi ve Boşluk Ölçeği

### Tipografi Hiyerarşisi
| Rol | Boyut | Kalınlık | Kullanım |
|---|---|---|---|
| `headlineMedium` | `22sp` | Bold (700) | Ekran ana başlıkları |
| `titleMedium` | `16sp` | SemiBold (600) | Bölüm başlıkları, Bottom Sheet başlıkları |
| `bodyLarge` | `15sp` | Medium (500) | Kart başlıkları, buton metinleri |
| `bodyMedium` | `14sp` | Regular (400) | Açıklamalar, form metinleri |
| `labelMedium` | `12sp` | Medium (500) | Filtre çipleri, kategori/renk etiketleri, tarih |

### Boşluk ve Köşe Yuvarlaklığı (8px Sistemi)
- **Sayfa Kenar Boşluğu:** `16dp`
- **Bölümler Arası Boşluk:** `20dp` — **Kartlar Arası Boşluk:** `12dp`
- **Köşe Yuvarlaklıkları:** Kartlar `16dp`, Buton ve Form Alanları `12dp`, Çip/Rozetler `24dp` (pill), Bottom Sheet üst köşeleri `24dp`.

---

## 4. Zorunlu Durum Yönetimi (Loading / Error / Empty / Feedback)

Her veri çeken ekran aşağıdaki 3 ortak widget'ı (`lib/core/widgets/`) kullanmak zorundadır:

1. **Yükleniyor (`AppLoadingView`):** Veri Firestore veya Open-Meteo'dan gelirken ortalanmış yükleme göstergesi ve kısa Türkçe metin (*"Gardırobun yükleniyor..."*). Boş beyaz ekran asla gösterilmez.
2. **Hata (`AppErrorView`):** Bağlantı veya yetki hatasında anlaşılır Türkçe açıklama + **"Tekrar Dene"** butonu.
3. **Boş Durum (`AppEmptyView`):** Liste boşsa ilgili ikon, kısa yönlendirici mesaj ve doğrudan aksiyon butonu (CTA):
   - Boş gardırop → *"Dolabın henüz boş"* + **"İlk Kıyafetini Ekle"**
   - Boş klasör → *"Bu klasörde henüz kayıt yok"* + **"Keşfet'e Göz At"**
   - Boş takvim günü → *"Bu gün için kombin planlanmadı"* + **"Kombin Planla"**
4. **İşlem Geri Bildirimi:** Ekleme, düzenleme, silme, beğenme ve klasöre kaydetme işlemlerinde kısa `SnackBar` bildirimi gösterilir; gönderim sürerken buton devre dışı bırakılarak çift kayıt önlenir.

---

## 5. Özellik Bazlı Önemli Bileşen Desenleri

- **Keşfet Izgarası (Pinterest Tarzı):** 2 sütunlu `MasonryGridView` (`flutter_staggered_grid_view`). Kartın sağ üst köşesinde **Beğen (Kalp)** ve **Klasöre Kaydet (Yer İmi)** butonları, alt şeridinde başlık ve **"Parçaları Gör"** etiketi bulunur.
- **"Parçaları Gör" Bottom Sheet:** Alttan açılan kaydırılabilir çekmecede her parça için:
  - Parça adı, marka/kod (varsa) ve renk dairesi
  - Otomatik dolap eşleştirme rozeti: **"Dolabında benzeri var ✓"** (yeşil) veya **"Dolabında benzeri yok"** (nötr)
  - `productUrl` doluysa harici tarayıcıda açan **"Ürüne Git ↗"** butonu
- **Klasöre Kaydet Bottom Sheet (Instagram Tarzı):** Mevcut klasörlerin küçük kapak önizlemeleri + üstte **"+ Yeni Klasör Oluştur"** satırı. Hem gardırop/kombin kartlarından hem Keşfet gönderilerinden aynı bileşen açılır.
- **Swipe Kombin Stüdyosu:** Üst, Alt, Dış Giyim ve Ayakkabı katmanları için yatay kaydırılabilir (`PageView`) kart şeritleri + altta **"Kombini Kaydet"** ve **"Takvime Ekle"** aksiyonları.
- **Renk Uyumu Çipleri (*Color Swatches*):** Seçilen kıyafetin yanında dairesel renk paleti çipleri; bir renge dokunulduğunda kullanıcının dolabındaki o renge ait uyumlu parçalar aşağıda listelenir.

---

## 6. Responsive Tasarım ve Taşma (Overflow) Kuralları

Uygulama hem küçük (360×640) hem büyük (430×932+) ekranlarda **sıfır `RenderFlex overflow`** verecek şekilde kodlanır:

1. Tüm form ekranları `SafeArea` + `SingleChildScrollView` ile sarılır (klavye açıldığında taşma olmaz).
2. Kart başlıkları ve satır metinleri her zaman `Expanded` / `Flexible` içinde `maxLines` ve `TextOverflow.ellipsis` kullanır.
3. Filtre çipleri yatay `ListView` veya `Wrap` bileşeniyle yerleştirilir; sabit genişlikli (`width: 400` gibi) kırılgan düzenler kullanılmaz.
4. Görseller sabit oranlı (`AspectRatio`) ve `CachedNetworkImage` ile yüklenir; kırık link veya yavaş ağda zarif bir placeholder/hata ikonu gösterilir.
5. `RoleGuard` ile korunan rol panelleri Profil ekranında aktif rol rozetiyle (*Üye / Stil Danışmanı / Moderatör / Yönetici*) temizce ayrılır.
