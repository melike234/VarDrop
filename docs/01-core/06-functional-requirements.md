# 06 — Fonksiyonel ve Fonksiyonel Olmayan Gereksinimler (Functional & Non-Functional Requirements)

Bu doküman, **VarDrop** mobil uygulamasının tüm **fonksiyonel (`FR-01` – `FR-24`)** ve **fonksiyonel olmayan (`NFR-01` – `NFR-07`)** gereksinimlerini tek merkezde listeler ve her gereksinimi ilgili kullanıcı rolü, **PDD prompt kimliği (`P-x.y`)** ve **kabul kriteriyle (`AC-x.y`)** eşleştirir.

> **İlişkili Belgeler:** `docs/00-master-prompt.md` · `docs/01-core/03-database-schema.md` · `docs/01-core/04-auth-and-roles.md` · `docs/01-core/07-test-plan.md` · `docs/traceability.md`

---

## 1. Fonksiyonel Gereksinimler (`FR-01` – `FR-24`)

### 1.1. Modül 1 — Kimlik Doğrulama, Roller ve İlk Kurulum (`01-auth-and-onboarding`)

| ID | Modül | Gereksinim Tanımı | Rol | İlgili Prompt & Test |
|---|---|---|---|---|
| **FR-01** | Auth | Kullanıcı e-posta ve şifre ile kayıt olabilir; yeni kayıtlar sunucu ve istemci katmanında zorunlu olarak `role: 'user'` ve `isActive: true` değerleriyle oluşturulur, rol yükseltme engellenir. | Misafir | `P-1.1`, `P-1.2` / `AC-1.2`, `AC-1.3` |
| **FR-02** | Auth | Kullanıcı e-posta/şifre ile giriş yapabilir; `LoginScreen` üzerinde `Test Hesabı Seç (11 Hazır Kullanıcı)` butonuyla açılır liste çekmecesinden (`DraggableScrollableSheet`) 11 hazır çoklu-rol test hesabına (`VarDrop123!`) tek dokunuşla giriş yapılabilir. | Misafir | `P-1.3` / `AC-1.5` |
| **FR-03** | Onboarding | `onboardingCompleted == false` olan standart kullanıcılar ilk girişte 81 il aramalı şehir seçici ve 1–3 stil etiketi seçimini tamamlamadan ana sekmelere geçemez. | `user` | `P-0.5`, `P-1.3` / `AC-1.4` |
| **FR-04** | Auth | Yönetici tarafından pasife alınmış (`isActive == false`) hesaplar uygulama ekranlarına erişemez ve otomatik olarak `/account-disabled` bilgilendirme ekranına yönlendirilir. | Askıda Hesap | `P-1.3` / `AC-1.3` |
| **FR-05** | Routing | Giriş sonrasında her rol kendi ana çalışma alanına yönlendirilir: `user → /wardrobe`, `stylist → /stylist`, `moderator → /moderator`, `admin → /admin`. Yetkisiz erişimler kendi ana rotasına geri yönlendirilir. | Tüm Roller | `P-6.3`, `P-7.4` / `AC-1.4` |

### 1.2. Modül 2 — İnteraktif Dijital Gardırop (`02-wardrobe-management`)

| ID | Modül | Gereksinim Tanımı | Rol | İlgili Prompt & Test |
|---|---|---|---|---|
| **FR-06** | Dolabım | Kullanıcı kıyafet ekleyebilir, düzenleyebilir ve silebilir (CRUD). Görseller Cloudinary yüklemesi, cihaz galerisinden yerel sıkıştırılmış `data:image/jpeg;base64,...` fallback veya doğrudan görsel URL'si ile kaydedilir. | `user`, `admin` | `P-2.1`–`P-2.3`, `P-0.5` / `AC-2.1`–`AC-2.5` |
| **FR-07** | Dolabım | Kullanıcı `Dolabım` ekranında marka/kategori/parça adına göre anlık arama yapabilir ve kategori, mevsim, ortam ve renk boyutlarında **çoklu seçimli (`Set<String>`)** filtreleme + *Yalnızca Favoriler* filtresini uygulayabilir. | `user`, `admin` | `P-2.4` / `AC-2.2` |
| **FR-08** | Dolabım | `Dolabım` ekranı alt sekme çubuğu olmadan doğrudan arama/filtre ve 3/2 sütun geçişli stüdyo ızgarasını açar; arşivlenen parçalar katlanabilir `Arşivlenenler (N)` bölümünde yönetilir. | `user`, `admin` | `P-2.4` / `AC-2.3` |
| **FR-09** | Dolabım | Kıyafet detay ekranında atomik *"Bugün Giydim"* aksiyonu `wearCount` sayacını artırıp `wear_logs` kaydı ekler; opsiyonel fiyat (`price`) girildiyse Giyim Başına Maliyet (`₺ / giyim` — *Cost-Per-Wear*) otomatik hesaplanır. | `user`, `admin` | `P-2.1`, `P-2.2` / `AC-2.2` |

### 1.3. Modül 3 — Kombin Stüdyosu ve Planlama (`03-outfit-studio-and-planner`)

| ID | Modül | Gereksinim Tanımı | Rol | İlgili Prompt & Test |
|---|---|---|---|---|
| **FR-10** | Kombinler | *Beni Giydir* (*Dress Me*) sekmesinde kullanıcı 3/4 katmanı (Üst, Alt, opsiyonel Dış Giyim, Ayakkabı) yatay kaydırıp `< >` oklarla gezebilir, beğendiği parçayı **Sabitleyebilir (Pin)** ve **Karıştır** butonuyla yeni kombinler türetip kaydedebilir. | `user`, `admin` | `P-3.3` / `AC-3.3` |
| **FR-11** | Kombinler | *Öneri* sekmesi GeoJS IP konum servisi ile kullanıcının şehrini ve Open-Meteo API ile canlı hava durumunu otomatik alır (ağ hatasında profil şehrine veya manuel seçime düşer); soğuk/yağışlı havada dış giyim ekleyip sıcak havada çıkararak gidilecek yere göre kombin önerir. | `user`, `admin` | `P-3.1`, `P-3.2`, `P-0.5` / `AC-3.1`, `AC-3.2` |
| **FR-12** | Kombinler | *Kayıtlılar* sekmesi kombinleri 2×2 flat-lay kolaj önizleme kartları halinde sergiler; `+ Kombin Oluştur` aksiyonu tek adımda dolaptan çoklu parça seçiciyi açarak kombini doğrudan kaydeder. | `user`, `admin` | `P-3.4` / `AC-0.10` |
| **FR-13** | Takvim | *Takvim* sekmesi ve `/calendar` rotası haftalık 7 günlük hızlı şerit ve açılır aylık takvim üzerinden kombin planlamayı, planı kaldırmayı ve *"Giyildi İşaretle"* aksiyonunu destekler. | `user`, `admin` | `P-3.3`, `P-3.4` / `AC-3.4` |

### 1.4. Modül 4 — Keşfet Akışı, Parça Kırılımı ve Beğendiklerim (`04-discover-and-breakdown`)

| ID | Modül | Gereksinim Tanımı | Rol | İlgili Prompt & Test |
|---|---|---|---|---|
| **FR-14** | Keşfet | Ortam filtreli Keşfet akışı onaylı (`status: 'approved'`) 40 kombini (34 yerel stüdyo görseli + 6 parça kırılımlı gönderi) responsive ızgarada listeler; `Parçaları Gör` butonu yalnızca gerçek parça kırılımı olan gönderilerde görünür. | `user`, `admin` | `P-4.3`, `P-4.4` / `AC-4.1`, `AC-4.3` |
| **FR-15** | Keşfet | *"Parçaları Gör"* çekmecesi kombindeki her parçayı listeler, kullanıcının dolabıyla otomatik eşleştirerek (`exact` / `similar` / `none`) *"Dolabımda Benzeri Var mı?"* durumunu gösterir ve varsa harici ürün linkini (`Ürüne Git`) açar. | `user`, `admin` | `P-4.2`, `P-4.3` / `AC-4.2` |
| **FR-16** | Keşfet | Kullanıcı gönderileri beğenebilir/beğeniyi kaldırabilir (`post_likes/{userId}_{postId}`); beğenilen gönderiler sade `Beğendiklerim` galerisinde (`/collections`) üstte kalp ikonu ve altta *Parçayı Ara* aksiyonuyla görüntülenir. | `user`, `admin` | `P-4.3`, `P-4.4` / `AC-4.4` |
| **FR-17** | Keşfet | Kullanıcı kalitesiz/alakasız gönderilere **`👎` olumsuz geri bildirim (`reason: 'low_quality'`)** veya **`⚠️` şikayet ikonu** ile içerik şikayeti (`content_reports`) oluşturabilir. | `user`, `admin` | `P-4.4` / `AC-4.4` |

### 1.5. Modül 5 — Stil Asistanı ve Renk Uyumu (`05-style-assistant`)

| ID | Modül | Gereksinim Tanımı | Rol | İlgili Prompt & Test |
|---|---|---|---|---|
| **FR-18** | Stil Asistanı | Kural tabanlı renk uyumu motoru (*Color Swatches*) seçilen ana parça için uyumlu renk paletini ve dolaptaki farklı katmanlardan tamamlayıcı parçaları önerir; kullanıcı birden fazla parça seçip doğrudan kombin oluşturabilir. | `user`, `admin` | `P-5.1`–`P-5.3` / `AC-5.1`, `AC-5.2` |
| **FR-19** | Stil Asistanı | Kullanıcı *"Stil Danışmanına Sor"* sekmesinden dolabından 1–5 kıyafet fotoğrafı (`attachedItems`) ekleyip soru gönderebilir; yanıtlanan sorular açılır-kapanır kompakt `ExpansionTile` kartlarında önerilen görsellerle gösterilir. | `user`, `admin` | `P-5.3` / `AC-5.3` |

### 1.6. Modül 6 — Stil Danışmanı ve Moderatör Çalışma Alanları (`06-stylist-and-moderation`)

| ID | Modül | Gereksinim Tanımı | Rol | İlgili Prompt & Test |
|---|---|---|---|---|
| **FR-20** | Stilist | Özel Stilist Stüdyosu (`/stylist`: `Sorular | Gardırop | Paylaşımlar`) 8 kategorili `StylistStudioCatalog` sunar. Stilist, `Parça Öner & Yanıtla` üzerinden kullanıcının eklediği parçalardan veya stüdyo kataloğundan görsel öneriler (`recommendedItems`) seçip atomik `WriteBatch` ile yanıtlar (`style_answered` bildirimi) ve `pending` durumunda yeni lookbook paylaşabilir. | `stylist`, `admin` | `P-6.1`–`P-6.3` / `AC-6.1`–`AC-6.3` |
| **FR-21** | Moderatör | Özel Moderatör Paneli (`/moderator`: `Onay Kuyruğu | Şikayetler`) onay bekleyen gönderileri yayınlar (`approved`) veya opsiyonel red notu diyaloğu ile reddeder; kullanıcı şikayetlerini (`low_quality` / *Olumsuz Geri Bildirim (👎)* dâhil) inceleyip gönderiyi gizleyebilir (`hidden`) veya şikayeti kapatabilir. | `moderator`, `admin` | `P-6.1`–`P-6.3` / `AC-6.2`, `AC-6.3` |

### 1.7. Modül 7 — Yönetici Paneli, Analitik ve Profil (`07-admin-and-analytics`)

| ID | Modül | Gereksinim Tanımı | Rol | İlgili Prompt & Test |
|---|---|---|---|---|
| **FR-22** | Analitik | Gardırop İstatistikleri (`/analytics`) kullanım oranını, toplam gardırop değerini, ortalama Giyim Başına Maliyeti (`CPW`), `fl_chart` kategori dağılım halka grafiğini, en çok giyilen 3 parçayı ve hiç giyilmeyenleri gösterir. | `user`, `admin` | `P-7.1`, `P-7.2` / `AC-7.1`, `AC-7.2` |
| **FR-23** | Profil | Profil ekranı (`/profile`: `Hesabım | Bildirimler`) tek baş harfli siyah monogram avatar, 3 metrik şeridi (`Parça · Kombin · Beğeni`), `Profili Düzenle` alt çekmecesi (81 il aramalı `TurkeyCityPickerSheet` + 1–3 stil etiketi), bildirim yönetimi ve güvenli `Çıkış Yap` aksiyonu sunar. | `user`, `admin` | `P-0.5`, `P-7.2`, `P-7.4` / `AC-7.3` |
| **FR-24** | Yönetici | Özel Yönetici Paneli (`/admin`: `Sistem Özeti | Kullanıcılar | Kataloglar` + üstte `⊞` panel geçiş menüsü) hesap/rol dağılımını, 6 ikonlu sistem özet kartını, aramalı kullanıcı rol/aktiflik yönetimini ve `categories` / `colors` / `occasions` katalog CRUD işlemlerini sağlar. | `admin` | `P-7.3`, `P-7.4` / `AC-7.4` |

---

## 2. Fonksiyonel Olmayan Gereksinimler (`NFR-01` – `NFR-07`)

| ID | Kategori | Gereksinim ve Ölçülebilir Hedef |
|---|---|---|
| **NFR-01** | **Güvenlik & Çift Katmanlı RBAC** | Yetkilendirme yalnızca arayüzde buton gizlemekle sınırlı değildir; 16 Cloud Firestore koleksiyonunun tamamı `firestore.rules` içinde sahiplik, aktiflik, rol yükseltme engeli ve sayaç (`±1`) korumasıyla doğrulanır. İstemcide hiçbir `api_secret` tutulmaz. |
| **NFR-02** | **Performans & Fallback** | 62 yerel gardırop görseli (`assets/wardrobe/`) ve 34 yerel Keşfet görseli (`assets/discover/`) `0ms` gecikmeyle `Image.asset` üzerinden yüklenir. GeoJS / Open-Meteo istekleri **8 sn** zaman aşımı ile korunur ve hata durumunda profil şehri / manuel seçime düşer. |
| **NFR-03** | **Yerelleştirme & Dil** | Tüm arayüz, hata mesajları (`ErrorMapper`), tarih formatları ve bildirimler **%100 Türkçe** (`Locale('tr', 'TR')`) sunulur; sınıf/dosya/alan adları İngilizce standartta tutulur. |
| **NFR-04** | **Responsive Tasarım** | Ekranlar `360×640` – `430×932+` telefon boyutlarında ve klavye açıkken `SafeArea` + `SingleChildScrollView` + `Expanded`/`Flexible` ile **0 `RenderFlex overflow`** verir. |
| **NFR-05** | **Durum Yönetimi (UI States)** | Veri çeken her ekran ortak `AppLoadingView`, `AppErrorView` (*Tekrar Dene* aksiyonlu) ve `AppEmptyView` (CTA aksiyonlu) bileşenlerini kullanır; çift gönderimi engellemek için işlem süresince butonlar pasifleştirilir. |
| **NFR-06** | **Kod Kalitesi & Test** | Her modül ve revizyon sonrasında `flutter analyze` **0 hata / 0 uyarı** vermeli ve `flutter test` (**31/31 test**, 11 test dosyası) eksiksiz geçmelidir. |
| **NFR-07** | **PDD İzlenebilirliği** | Her gereksinim (`FR-01`–`FR-24`) ilgili PDD promptuna (`P-0.1`–`P-7.4`), kaynak dosyalarına (`lib/` `// P-x.y` etiketleri) ve otomatik kabul kriterlerine (`AC-x.y`) `docs/traceability.md` üzerinden bağlanır. |
