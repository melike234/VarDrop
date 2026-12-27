# 05 — UI/UX Tasarım Sistemi ve Ekran Standartları (Design System)

Bu doküman, **VarDrop** uygulamasının **Minimalist Editoryal** tasarım dilini, merkezi renk token'larını (`lib/core/theme/app_theme.dart`), tipografi hiyerarşisini, 4'lü alt navigasyonunu, zorunlu **Loading / Error / Empty** durumlarını ve responsive standartlarını tanımlar. Tüm ekranlar **%100 Türkçe** arayüzle bu tasarım sistemine uyar.

---

## 1. Tasarım Dili: Minimalist Editoryal Tasarım

Kıyafet fotoğraflarının tamamen ön plana çıkması için arayüz **saf beyaz zemin (`#FFFFFF`), stüdyo grisi ürün kutuları (`#F4F4F4`), keskin siyah tipografi ve butonlar (`#111111`)** ile ikonik **editoryal kırmızı vurgu (`#E50010`)** üzerine kurulur:
- **Ferah 3/2 Sütunlu Stüdyo Izgarası:** `Dolabım` ekranında insansız stüdyo ürün fotoğrafları `#F4F4F4` temiz kutular içinde, keskin `4–6dp` köşelerle sergilenir.
- **Sade Beyaz Zemin (`PastelBackdrop`):** Göz yorucu desen veya kalabalık arka plan kullanılmaz; saf beyaz (`#FFFFFF`) zemin ürünlere maksimum nefes alanı verir.
- **Sıfır Emoji, İnce Vektör İkonografi:** İnce çizgili Material Rounded/Outlined vektör ikonlar kullanılır.
- **4 İkonlu Alt Navigasyon (`WheringBottomNav`):** `Dolabım · Kombinler · Keşfet · Profil` — aktif sekme keskin siyah (`#111111`) ikon ve hafif gri hap (`#F2F2F2`) ile vurgulanır.

---

## 2. Renk Paleti (Minimalist Editoryal — Material 3 Light Theme)

| Token (`AppColors`) | Hex Kodu | Kullanım Yeri |
|---|---|---|
| `background` / `surfaceCard` | `#FFFFFF` | Ana sayfa zemini, kartlar, alt menü |
| `surfaceTile` | `#F4F4F4` | Gardırop kıyafet kutuları ve form alanları (stüdyo grisi) |
| `surfaceWarm` | `#F0F0F0` | Shimmer tabanı ve pasif yüzeyler |
| `inkPrimary` / `brandForest` | `#111111` | Ana metinler, başlıklar, birincil siyah butonlar (`İlk Parçanı Ekle`, `Giriş Yap`), `+` FAB |
| `inkSecondary` | `#6B6B6B` | Alt başlıklar, ipucu metinleri, pasif sekmeler |
| `brandSand` / `brandSandSoft` | `#D6D6D6` / `#F2F2F2` | Aktif üst sekme (`PARÇALAR`), alt menü aktif hapı ve nötr rozetler |
| `like` / `actionIndigo` | `#E50010` | Editoryal imza kırmızısı — beğeni/favori kalpleri ve kritik aksiyon linkleri |
| `borderHairline` | `#E5E5E5` | İnce 1px kart kenarlıkları ve ayırıcılar |
| `success` / `successSoft` | `#1B6E43` / `#EAF5EE` | Başarılı işlem & *"Dolabında benzeri var"* rozeti |
| `warning` | `#B86E14` | Onay bekleyen gönderi (`pending`) ve uyarılar |
| `error` / `errorSoft` | `#E50010` / `#FDECEC` | Hata mesajları, silme ve şikayet aksiyonları |
| `chartPalette` | `#111111`, `#E50010`, `#555555`, `#999999`, `#C8C8C8`, `#333333` | İstatistik grafikleri |

---

## 3. Tipografi ve Boşluk Ölçeği (`google_fonts`)

### Tipografi Hiyerarşisi
| Rol | Font | Boyut / Kalınlık | Kullanım |
|---|---|---|---|
| `displaySerif` | `Fraunces` | `22–34sp` / Regular–Medium | `VARDROP` marka başlığı, `Kombinler`/`Keşfet` üst başlıkları |
| `headlineMedium` | `Manrope` | `21sp` / Bold (700) | Ekran ana başlıkları |
| `titleMedium` | `Manrope` | `15.5sp` / SemiBold (600) | Bölüm başlıkları, Bottom Sheet ve boş durum başlıkları |
| `bodyLarge` | `Manrope` | `15sp` / Medium (500) | Kart başlıkları, buton metinleri |
| `bodyMedium` | `Manrope` | `14sp` / Regular (400) | Açıklamalar, form metinleri |
| `labelMedium` | `Manrope` | `12sp` / Medium (500) | Filtre çipleri, kategori/renk etiketleri |
| `telemetryMono` | `Space Mono` | `12.5–16sp` / Regular (400) | Giyilme sayısı (`44 kez`), `₺45 / giyim`, oranlar (`%65`), tarihler |

### Boşluk, Derinlik ve Köşe Yuvarlaklığı
- **Sayfa Kenar Boşluğu:** `16dp` · **Izgara Boşluğu:** `10–12dp`
- **Köşe Yuvarlaklıkları:** Kartlar ve Ürün Kutuları `4–6dp` (keskin editoryal), Buton ve Form Alanları `4–6dp`, FAB `16dp` (`#111111` siyah), Hap Butonlar/Çipler `999dp`, Bottom Sheet üst köşeleri `16–20dp`.
- **Sade Yüzey:** `PastelBackdrop` düz saf beyaz (`#FFFFFF`) zemin sunar; kartlar `1px #E5E5E5` ince kenarlıkla ayrılır.

---

## 4. Zorunlu Durum Yönetimi (Loading / Error / Empty / Feedback)

Her veri çeken ekran aşağıdaki 3 ortak widget'ı (`lib/core/widgets/`) kullanmak zorundadır:

1. **Yükleniyor (`AppLoadingView`):** Veri Firestore veya Open-Meteo'dan gelirken ortalanmış yükleme göstergesi ve kısa Türkçe metin (*"Dolabın yükleniyor..."*). Boş ekran gösterilmez.
2. **Hata (`AppErrorView`):** Bağlantı veya yetki hatasında anlaşılır Türkçe açıklama + **"Tekrar Dene"** butonu.
3. **Boş Durum (`AppEmptyView`):** Sade `#F4F4F4` ikon halkası, kısa yönlendirici mesaj ve siyah `#111111` aksiyon butonu (CTA):
   - Boş gardırop → *"Dolabın henüz boş"* + **"İlk Parçanı Ekle"**
   - Boş klasör/valiz → *"Bu listede henüz kayıt yok"* + **"Parça veya Keşfet Ekle"**
   - Boş takvim günü → *"Bu gün için kombin planlanmadı"* + **"Kombin Planla"**
4. **İşlem Geri Bildirimi:** Ekleme, düzenleme, silme, beğenme ve klasöre kaydetme işlemlerinde kısa `SnackBar` bildirimi gösterilir; gönderim sürerken buton devre dışı bırakılarak çift kayıt önlenir.

---

## 5. Özellik Bazlı Bileşen Desenleri

- **Dolabım (`WardrobeScreen` — `/wardrobe`):** Saf beyaz zeminde **tek satırlık üst bar** (`Row`): **sola yaslı** `VARDROP` serif başlık + küçük hava durumu hapı, ardından `Spacer()`, **sağa yaslı** 3 kısayol — **İstatistiklerim** (yuvarlak bar chart ikonu), **`Stil`** (hap buton, `Icons.auto_fix_high_outlined` + `"Stil"` metni), **Takvim** (yuvarlak takvim ikonu). İnce `Divider(height: 1)` altında sekmesiz doğrudan arama çubuğu (`Marka, kategori veya parça ara...`) + 3/2 sütun değiştirici + çoklu seçimli filtre butonu; katlanabilir `Arşivlenenler (N)` satırı ve sağ altta `#111111` keskin siyah `+` FAB.
- **Kombinler (`StudioScreen` — `/studio`):** Üstte `Kombinler` başlığı + `Stil Asistanı` kısayolu ve 4 sekme: **Kayıtlılar** (flat-lay kolaj kartları + `+ Kombin Oluştur`), **Öneri** (GeoJS otomatik konum + Open-Meteo hava durumu + ortam çipleri), **Beni Giydir** (*Dress Me* 3/4 katmanlı kaydırma + `< >` oklar + Sabitle/Pin + Karıştır), **Takvim** (haftalık 7 günlük şerit + aylık takvim + doğrudan dolaptan kombin atama).
- **Keşfet (`DiscoverScreen` — `/discover`):** Ortam filtre çipleri, üstte `Beğendiklerim (N)` butonu, 40 onaylı kombin kartı, **`Parçaları Gör`** çekmecesi (yalnızca gerçek parça kırılımı olan gönderilerde — *"Dolabımda Benzeri Var mı?"* + opsiyonel **`Ürüne Git ↗`**), kalp beğeni, `👎` olumsuz geri bildirim ve `⚠️` şikayet akışı.
- **Profil & Bildirimler (`ProfileNotificationsScreen` — `/profile`):** 2 sekme (`Hesabım` | `Bildirimler`), monogram avatar, 3 metrik şeridi, `Profili Düzenle` (81 il aramalı seçici + stil etiketleri) ve güvenli `Çıkış Yap`.
- **İstatistiklerim (`AnalyticsScreen` — `/analytics`):** `Space Mono` metrikler, kullanım oranı çubuğu, kategori halka grafiği (`fl_chart`), en çok giyilenler (`X kez giyildi` + `₺ / giyim` Cost-Per-Wear) ve hiç giyilmeyenler.

---

## 6. Responsive Tasarım ve Taşma (Overflow) Kuralları

Uygulama hem küçük (`360×640`) hem büyük (`430×932+`) ekranlarda **sıfır `RenderFlex overflow`** verecek şekilde kodlanır:

1. Tüm form ekranları `SafeArea` + `SingleChildScrollView` ile sarılır (klavye açıldığında taşma olmaz).
2. Kart başlıkları ve satır metinleri her zaman `Expanded` / `Flexible` içinde `maxLines` ve `TextOverflow.ellipsis` kullanır.
3. Filtre çipleri ve kategori çemberleri yatay `ListView` veya `Wrap` bileşeniyle yerleştirilir.
4. Görseller sabit oranlı (`AspectRatio`) ve `AppNetworkImage` (`Image.asset` + `Image.memory` + `CachedNetworkImage` + `#F0F0F0` gri shimmer) ile yüklenir; kırık link veya yavaş ağda zarif bir placeholder/hata ikonu gösterilir.
