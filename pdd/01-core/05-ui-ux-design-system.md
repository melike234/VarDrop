# 05 — UI/UX Tasarım Sistemi ve Ekran Standartları (Design System)

Bu doküman, **VarDrop** uygulamasının **Pastel Rose & Creme Editoryal** tasarım dilini, merkezi renk token'larını (`lib/core/theme/app_theme.dart`), zarif pastel arka plan desenini (`PastelBackdrop`), tipografi hiyerarşisini, 4'lü alt navigasyonunu, zorunlu **Loading / Error / Empty** durumlarını ve responsive standartlarını tanımlar. Tüm ekranlar **%100 Türkçe** arayüzle bu tasarım sistemine uyar.

---

## 1. Tasarım Dili: Pastel Rose & Creme Editoryal Stüdyo

Kıyafet fotoğraflarının temiz ve ferah görünmesi için arayüz **inci krem zemin, saf beyaz kartlar, yumuşak erik-kakao tipografi, pastel gül vurgular** ve düz görünümü kıran **düşük kontrastlı butik arka plan deseni** üzerine kurulur:
- **Ferah 3/2 Sütunlu Gardırop Izgarası:** `Dolabım` ekranında kıyafet kartları varsayılan 3 sütunlu (tek dokunuşla 2 sütunlu) saf beyaz kartlar ve ince pastel gül-krem kenarlıklarla sergilenir.
- **Zarif Pastel Arka Plan Dokusu (`PastelBackdrop`):** Ana ekranlarda (`Dolabım`, `Kombinler`, `Keşfet`, `Profil`, `Giriş`) inci krem → pudra gül → şampanya geçişli zemin, yumuşak köşe suluboya haleleri (`#F7CBD6`, `#F6E2D6`, `#E9DEF4`) ve düşük opaklıklı (%10–16) art-deco kemer + inci nokta + 4 köşeli yıldız çizgi motifi yer alır.
- **Sıfır Emoji, İnce Vektör İkonografi:** Arayüzde emoji kullanılmaz; ince çizgili Material Rounded/Outlined vektör ikonlar kullanılır.
- **Esnek Merkezi Token Yapısı:** Tüm renkler `lib/core/theme/app_theme.dart` (`AppColors`) üzerinden tek merkezden yönetilir.
- **4 İkonlu Alt Navigasyon (`WheringBottomNav`):** `Dolabım · Kombinler · Keşfet · Profil` — aktif sekme ikonu animasyonlu yumuşak pudra pembe hap (`#FCE6EB`) içinde vurgulanır.

---

## 2. Renk Paleti (Pastel Rose & Creme — Material 3 Light Theme)

| Token (`AppColors`) | Hex Kodu | Kullanım Yeri |
|---|---|---|
| `background` | `#FFFBF8` | Ana sayfa inci krem taban rengi ve alt menü zemini |
| `surfaceCard` / `surfaceTile` | `#FFFFFF` | Kart içleri, kıyafet kutuları, form alanları, Bottom Sheet öğeleri |
| `surfaceWarm` | `#FDEFF2` | Yumuşak pudra-gül ikincil yüzey, shimmer tabanı ve devre dışı butonlar |
| `inkPrimary` | `#462E35` | Ana metinler, başlıklar, pastel gül buton üzeri yüksek kontrastlı metin/ikonlar |
| `inkSecondary` | `#8F727A` | Alt başlıklar, ipucu metinleri, pasif sekmeler ve ikincil açıklamalar |
| `brandForest` *(ana marka)* | `#F0AAB9` | Ana aksiyon butonları (`İlk Parçanı Ekle`, `Kaydet`), Dolabım `+` FAB, aktif sekme göstergesi |
| `brandSand` | `#F4CCD6` | İkincil pastel toz gül vurgular ve ince çerçeveler |
| `brandSandSoft` / `brandLime` | `#FCE6EB` | Aktif alt menü hapı, seçili `PARÇALAR` üst sekmesi, `X kez giyildi` rozetleri |
| `brandLavender` | `#DCC9EC` | Yumuşak lila sisi grafik/ikincil vurgular |
| `brandLavenderSoft` | `#F4ECFA` | Profil/Keşfet avatar ve yumuşak vurgu rozeti zemini |
| `actionIndigo` | `#D9879C` | Metin linkleri (`Kayıt Ol`) ve derinleştirilmiş gül ikincil aksiyonlar |
| `borderHairline` | `#F1E0E4` | İnce 1px kart kenarlıkları, ayırıcılar ve alt menü üst çizgisi |
| `like` | `#EB7D99` | Beğeni/favori kalp ikonu |
| `success` / `successSoft` | `#569E7E` / `#EAF6F0` | Başarılı işlem & **"Dolabında benzeri var"** rozeti |
| `warning` | `#D79B5E` | Onay bekleyen gönderi (`pending`) ve uyarılar |
| `error` / `errorSoft` | `#D86C78` / `#FCEEEF` | Hata mesajları, silme ve şikayet aksiyonları |
| `chartPalette` | `#F0AAB9`, `#DCC9EC`, `#F5C9AE`, `#B8DAC8`, `#D9879C`, `#E3CBD0` | Kullanım çubuğu ve gardırop dağılım grafikleri |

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
- **Köşe Yuvarlaklıkları:** Kartlar `14–16dp`, Buton ve Form Alanları `12–14dp`, FAB `16dp` (yarı saydam inci kenarlıklı), Hap Butonlar/Çipler `999dp`, Bottom Sheet üst köşeleri `20–24dp`.
- **Yumuşak Derinlik:** Boş durum simgesi pastel gradyan halka + yumuşak gül gölgesi (`alpha: 0.22`), ana CTA butonları hafif pastel gül gölgesi (`alpha: 0.34`) ile düz görünümden ayrılır.

---

## 4. Zorunlu Durum Yönetimi (Loading / Error / Empty / Feedback)

Her veri çeken ekran aşağıdaki 3 ortak widget'ı (`lib/core/widgets/`) kullanmak zorundadır:

1. **Yükleniyor (`AppLoadingView`):** Veri Firestore veya Open-Meteo'dan gelirken ortalanmış yükleme göstergesi ve kısa Türkçe metin (*"Dolabın yükleniyor..."*). Boş ekran gösterilmez.
2. **Hata (`AppErrorView`):** Bağlantı veya yetki hatasında anlaşılır Türkçe açıklama + **"Tekrar Dene"** butonu.
3. **Boş Durum (`AppEmptyView`):** Pastel halka ikon, kısa yönlendirici mesaj ve doğrudan aksiyon butonu (CTA):
   - Boş gardırop → *"Dolabın henüz boş"* + **"İlk Parçanı Ekle"**
   - Boş klasör/valiz → *"Bu listede henüz kayıt yok"* + **"Parça veya Keşfet Ekle"**
   - Boş takvim günü → *"Bu gün için kombin planlanmadı"* + **"Kombin Planla"**
4. **İşlem Geri Bildirimi:** Ekleme, düzenleme, silme, beğenme ve klasöre kaydetme işlemlerinde kısa `SnackBar` bildirimi gösterilir; gönderim sürerken buton devre dışı bırakılarak çift kayıt önlenir.

---

## 5. Özellik Bazlı Bileşen Desenleri

- **Dolabım (`WardrobeScreen` — `/wardrobe`):** `PastelBackdrop` üzerinde üstte `VARDROP` serif başlık + küçük hava durumu hapı + 3 yuvarlak kısayol (**İstatistiklerim**, **Stil Asistanı**, **Takvim**); altında 3'lü üst sekme (`PARÇALAR | KOMBİNLER | KLASÖRLER`); arama + 3/2 sütun değiştirici + filtre butonu; katlanabilir `Arşivlenenler (N)` satırı ve sağ altta `#F0AAB9` pastel gül `+` FAB.
- **Kombinler (`StudioScreen` — `/studio`):** `PastelBackdrop` üzerinde üstte `Kombinler` başlığı + `Stil Asistanı` kısayolu ve 3 sekme: **Gidilecek Yere Göre** (Open-Meteo hava durumu + ortam çipleri + kombin önerisi), **Beni Giydir** (*Dress Me* 3/4 katmanlı kaydırma + Sabitle/Pin + Karıştır), **Takvim** (haftalık 7 günlük şerit + aylık takvim + valiz kısayolu).
- **Keşfet (`DiscoverScreen` — `/discover`):** `PastelBackdrop` üzerinde ortam filtre çipleri, üstte `Klasörlerim` kısayolu, onaylı sosyal kombin kartları, **`Parçaları Gör`** çekmecesi (*"Dolabımda Benzeri Var mı?"* + opsiyonel **`Ürüne Git ↗`**), beğeni, klasöre/valize kaydetme ve şikayet akışı.
- **Profil & Bildirimler (`ProfileNotificationsScreen` — `/profile`):** `PastelBackdrop` üzerinde 2 sekme (`Bildirimler` | `Profil & Ayarlar`), şehir/stil etiketi düzenleme, rol bazlı panel kısayolları ve güvenli çıkış.
- **İstatistiklerim (`AnalyticsScreen` — `/analytics`):** `Space Mono` metrikler, kullanım oranı çubuğu, kategori halka grafiği (`fl_chart`), en çok giyilenler (`X kez giyildi` + `₺ / giyim` Cost-Per-Wear) ve hiç giyilmeyenler.

---

## 6. Responsive Tasarım ve Taşma (Overflow) Kuralları

Uygulama hem küçük (`360×640`) hem büyük (`430×932+`) ekranlarda **sıfır `RenderFlex overflow`** verecek şekilde kodlanır:

1. Tüm form ekranları `SafeArea` + `SingleChildScrollView` ile sarılır (klavye açıldığında taşma olmaz).
2. Kart başlıkları ve satır metinleri her zaman `Expanded` / `Flexible` içinde `maxLines` ve `TextOverflow.ellipsis` kullanır.
3. Filtre çipleri ve kategori çemberleri yatay `ListView` veya `Wrap` bileşeniyle yerleştirilir.
4. Görseller sabit oranlı (`AspectRatio`) ve `AppNetworkImage` (`CachedNetworkImage` + pastel shimmer) ile yüklenir; kırık link veya yavaş ağda zarif bir placeholder/hata ikonu gösterilir.
