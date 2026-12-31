# VarDrop

**VarDrop**; kullanıcıların kendi dolaplarını dijital olarak yönetebildiği, hava durumu ve gidilecek yere göre akıllı kombin önerileri alabildiği, keşfet akışındaki kombinleri parçalarına ayırıp (*"Parçaları Gör"*) kendi dolabındaki benzer parçalarla eşleştirebildiği ve renk uyumu destekli stil asistanı sunan **Flutter & Firebase** tabanlı mobil uygulamadır.

Bu proje, **Prompt Driven Development (PDD)** yaklaşımıyla geliştirilmektedir: tüm mimari kararlar, veri modeli, güvenlik kuralları ve modül gereksinimleri kod yazılmadan önce [`docs/`](./docs/README.md) klasöründe hiyerarşik olarak dokümante edilir ve kod üretimi bu dokümanlar üzerinden yürütülür.

---

## Temel Özellikler

- **İnteraktif Dijital Gardırop (CRUD):** Kıyafetleri fotoğraf, kategori, renk, mevsim, gidilecek yer ve marka bilgileriyle ekleme, düzenleme, silme, arama ve filtreleme.
- **"Bugün Ne Giysem?" Akıllı Öneri:** Anlık **hava durumu** ve **gidilecek yer/ortam** (okul, ofis, davet, spor, günlük vb.) parametrelerine göre dolaptan kombin önerisi.
- **Kombin Stüdyosu (Swipe) & Takvim:** Üst, alt, dış giyim ve ayakkabı katmanlarını kaydırarak eşleştirme, kombin kaydetme ve favori/kayıtlı kombinleri tek tıkla günlük/haftalık takvime planlama.
- **Keşfet Akışı, "Parçaları Gör" & Beğendiklerim:** Asimetrik ızgara (masonry) tarzı kombin akışı, alttan açılan parça detay çekmecesi, **"Dolabımda Benzeri Var mı?"** kontrolü ve **Beğendiklerim** galerisi.
- **Stil Asistanı & Renk Uyumu Motoru:** Seçilen bir parçaya göre uyumlu renk paleti çipleri (*Color Swatches*) ve dolap eşleştirme önerileri.
- **Gardırop İstatistikleri & Raporlama:** En çok giyilen parçalar, renk dağılımı ve kullanılmayan kıyafet analizleri.
- **Çoklu Rol & Backend Güvenliği:** `User`, `Stylist`, `Moderator` ve `Admin` rolleri; hem uygulama içi erişim kontrolü hem de **Firebase Firestore Security Rules** ile sunucu tarafı yetkilendirme.

---

## Teknoloji Yığını

| Katman | Teknoloji |
|---|---|
| **Mobil İstemci** | Flutter & Dart (Android / iOS) |
| **Kimlik Doğrulama** | Firebase Authentication |
| **Veritabanı** | Cloud Firestore (16 koleksiyon) |
| **Yetkilendirme** | Çoklu Rol (RBAC) + Firestore Security Rules |
| **Görsel Depolama** | Cloudinary (Ücretsiz katman) + yerel galeri `base64` fallback |
| **Konum & Hava Durumu** | GeoJS (Otomatik IP konum) + Open-Meteo (Ücretsiz, API anahtarsız) |
| **Geliştirme Metodolojisi** | Prompt Driven Development (PDD) |

---

## Kullanıcı Rolleri

1. **User (Standart Kullanıcı):** Gardırop yönetimi, kombin oluşturma/planlama, keşfet akışı, kaydetme ve stil danışmanına soru sorma.
2. **Stylist (Stil Danışmanı / Creator):** Keşfet akışına onaylı "Parçaları Gör" kombinleri (Lookbook) ekleme ve stil taleplerini yanıtlama.
3. **Moderator (Moderatör):** Keşfet içeriklerini ve kullanıcı şikayetlerini inceleme, onaylama veya gizleme.
4. **Admin (Sistem Yöneticisi):** Kullanıcı/rol yönetimi, sistem katalogları (kategori, renk vb.) ve sistem raporları.

---

## PDD Dokümantasyon Yapısı

Projenin tüm analiz, tasarım, veri modeli ve modül promptları [`docs/`](./docs/README.md) dizininde tutulmaktadır:

```text
vardrop/
├── docs/
│   ├── README.md                     # PDD metodolojisi ve ilerleme indeksi
│   ├── 00-master-prompt.md           # Tüm projeyi yöneten ana orkestrasyon promptu
│   ├── traceability.md               # 29 Prompt -> Kod -> 31 Test izlenebilirlik matrisi
│   ├── 01-core/                      # Proje anayasası (7 çekirdek doküman: FR-01..24 ve Test Planı dâhil)
│   ├── 02-modules/                   # 7 modül × 5 hiyerarşik prompt (core, roles, logic, screens, prompt)
│   └── 03-changelog-prompts/         # Geliştirme sürecindeki revizyon prompt kayıtları (001–004)
├── assets/                           # 97 yerel görsel (branding/, wardrobe/ 62, discover/ 34)
├── lib/                              # 79 Dart dosyası: core/ (18) + features/ (58) + kök (3)
├── test/                             # 11 otomatik test dosyası (31/31 test geçti)
├── tool/                             # Canlı Firestore seed scriptleri (2 dosya)
├── firestore.rules                   # Backend (Firestore) 16 koleksiyon rol bazlı güvenlik kuralları
├── DOSYA_HARITASI.md                 # Tüm klasör ve dosyaların güncel Türkçe rehberi
└── DeveloperDocs.md                  # Ayrıntılı geliştirici dokümantasyonu
```

---

## Geliştirme Yol Haritası

- [x] **Faz 0:** Repo kurulumu ve PDD iskeleti
- [x] **Faz 1:** Çekirdek PDD dokümanları (`01-core/` — mimari, 16 Firestore koleksiyonu, 4 rol yetki matrisi, UI/UX rehberi)
- [x] **Faz 2:** Flutter iskeleti, Firebase bağlantısı (`vardrop-74854`), Auth & Çoklu Rol altyapısı + `firestore.rules`
- [x] **Faz 3:** Modül bazlı PDD & geliştirme (Gardırop, Kombin Stüdyosu & Hava/Gidilecek Yer, Keşfet & Parça Eşleştirme, Stil Asistanı, Stylist/Moderatör, Admin & Raporlar)
- [x] **Faz 4:** Güvenlik kuralları, `flutter analyze` / `flutter test` / Android APK doğrulaması ve son teslim hazırlığı
