# 07 — Test Planı ve Doğrulama Stratejisi (Test Plan & QA)

Bu doküman, **VarDrop** mobil uygulamasının **otomatik test envanterini (11 dosya, 31 test)**, **8 `firestore.rules` güvenlik doğrulama senaryosunu**, **5 aşamalı çoklu-rol manuel QA kontrol listesini** ve **çapraz yapay zeka PDD tekrarlanabilirlik testini** tanımlar.

> **Kalite Kapısı Sonucu:** `flutter analyze` → **0 hata / 0 uyarı** · `flutter test` → **31/31 geçti** · Canlı Cloud Firestore (`vardrop-74854`) → **16/16 koleksiyon** doğrulandı.

---

## 1. Test Stratejisi ve Kalite Kapısı

Projede üç katmanlı doğrulama uygulanır:

1. **Statik Analiz:** `flutter analyze` her modül ve revizyon sonrası **uyarısız** (`No issues found!`) geçmelidir.
2. **Otomatik Birim & Widget Testleri:** `flutter test` ile tüm iş kuralları, modeller, validatörler, tema token'ları, 81 il Türkçe arama ve oturumsuz giriş yönlendirmesi doğrulanır.
3. **Güvenlik, Canlı Veri ve Çoklu-Rol QA:** `firestore.rules` 16 koleksiyon kuralları, 5 aşamalı manuel rol testi ve kör `docs/` PDD üretim testi uygulanır.

```bash
flutter analyze
flutter test
```

---

## 2. Otomatik Test Envanteri (`test/` — 11 Dosya, 31 Test)

| # | Test Dosyası | Test Sayısı | İlgili Kriter & Gereksinim | Kapsam | Durum |
|---|---|---:|---|---|---|
| 1 | `test/analytics_summary_test.dart` | 1 | `AC-7.2` / `FR-22` | Kullanım oranı, toplam gardırop değeri, ort. CPW, en çok giyilenler ve hiç giyilmeyenler hesabı | ✅ Geçti |
| 2 | `test/color_harmony_test.dart` | 2 | `AC-5.2` / `FR-18` | Ana parçaya göre uyumlu renk çipleri ve farklı katmandan tamamlayıcı eşleştirme | ✅ Geçti |
| 3 | `test/moderation_rules_contract_test.dart` | 1 | `AC-6.2` / `FR-20`, `FR-21` | `stylist` gönderilerinin `pending`, `admin` gönderilerinin `approved` başlaması (RBAC kontratı) | ✅ Geçti |
| 4 | `test/outfit_suggestion_test.dart` | 2 | `AC-3.2` / `FR-11` | Soğuk/yağışlı havada (`<17°C`) otomatik dış giyim ekleme; sıcak havada (`≥23°C`) dış giyimi çıkarma | ✅ Geçti |
| 5 | `test/pastel_theme_test.dart` | 3 | `AC-0.1`, `AC-0.5` / `NFR-04` | Minimalist Editoryal token'ları (`#FFFFFF`, `#F4F4F4`, `#111111`, `#E50010`), `PastelBackdrop` ve 4 sekmeli `WheringBottomNav` | ✅ Geçti |
| 6 | `test/role_routing_and_cities_test.dart` | 5 | `AC-0.9`, `AC-6.3` / `FR-03`, `FR-17`, `FR-20` | 81 il (Malatya dâhil) & Türkçe karakter duyarsız arama, 8 kategorili `StylistStudioCatalog`, çoklu fotoğraflı `StyleRequestModel` ve `low_quality` (`👎`) şikayet etiketi | ✅ Geçti |
| 7 | `test/user_model_test.dart` | 3 | `AC-1.2`, `AC-1.3` / `FR-01` | Varsayılan `user` rolü, kayıtta rol yükseltme engeli (`toCreateFirestoreMap`) ve `fromMap` ayrıştırması | ✅ Geçti |
| 8 | `test/validators_test.dart` | 5 | `AC-1.2`, `AC-1.5` / `FR-01`, `FR-02` | Ad soyad, e-posta, şifre, şifre tekrar ve opsiyonel fiyat doğrulamaları | ✅ Geçti |
| 9 | `test/wardrobe_item_model_test.dart` | 5 | `AC-2.2` / `FR-07`, `FR-09` | Giyim Başına Maliyet (`costPerWear`), çoklu seçimli kategori/mevsim/ortam/renk ve favori filtreleme | ✅ Geçti |
| 10 | `test/wardrobe_match_test.dart` | 3 | `AC-4.2` / `FR-15` | *"Dolabımda Benzeri Var mı?"* (`exact` / `similar` / `none`) eşleştirmesi ve ürün linki kontrolü | ✅ Geçti |
| 11 | `test/widget_test.dart` | 1 | `AC-1.2`, `AC-1.5` / `FR-02` | Oturumsuz kullanıcının Türkçe `LoginScreen` ekranına yönlendirilmesi ve `Test Hesabı Seç (11 Hazır Kullanıcı)` butonu | ✅ Geçti |
| | **Toplam** | **31** | | **11 test dosyasının tamamı** | **✅ 31/31 Geçti** |

---

## 3. Güvenlik & `firestore.rules` Doğrulama Senaryoları (`SEC-01` – `SEC-08`)

`docs/01-core/04-auth-and-roles.md` ile birebir hizalı sunucu tarafı güvenlik kontrolleri:

| ID | Senaryo | Beklenen Sonuç |
|---|---|---|
| **SEC-01** | Anonim / giriş yapmamış erişim | Hiçbir koleksiyon okunamaz veya yazılamaz (`permission-denied`). |
| **SEC-02** | `user` rolünün `users/{uid}` belgesinde rol yükseltme (`role: 'admin'`) denemesi | `firestore.rules` tarafından sunucu tarafında reddedilir. |
| **SEC-03** | Kişisel veri izolasyonu (A kullanıcısı → B kullanıcısının dolap/kombin/bildirimleri) | Okuma ve silme işlemleri reddedilir. |
| **SEC-04** | `user`, `stylist` veya `moderator` rolünün katalog (`categories`/`colors`/`occasions`) yazma denemesi | Reddedilir; yalnızca `admin` yazabilir. |
| **SEC-05** | `stylist` rolünün `discover_posts` belgesini doğrudan `approved` yayınlama denemesi | Reddedilir; yalnızca `pending` oluşturabilir, onayı `moderator`/`admin` verir. |
| **SEC-06** | `user` rolünün `discover_posts` başlık veya durum değiştirme denemesi | Reddedilir; yalnızca `likeCount` / `saveCount` sayaçları `±1` güncellenebilir. |
| **SEC-07** | `user` rolünün başkasının `style_requests` talebine yanıt yazma denemesi | Reddedilir; yalnızca `stylist`/`admin` yanıtlayıp `answered` yapabilir. |
| **SEC-08** | `user` veya `stylist` rolünün `content_reports` durumunu `resolved` yapma denemesi | Reddedilir; yalnızca `moderator`/`admin` inceleyip kapatabilir. |

---

## 4. Çoklu-Rol Manuel QA Kontrol Listesi (5 Aşama)

### Aşama 1 — Standart Kullanıcı (`user1@vardrop.app` & boş dolap `melike@vardrop.app`)
- [ ] `LoginScreen` → `Test Hesabı Seç (11 Hazır Kullanıcı)` çekmecesi açılır ve tek dokunuşla giriş yapılır.
- [ ] `Dolabım` (`/wardrobe`): Üst barda solda `VARDROP` + canlı hava durumu, sağda `İstatistiklerim · Stil · Takvim`; alt sekmesiz 3/2 sütun ızgara, çoklu filtre (`Set<String>`), galeri ekleme ve katlanabilir `Arşivlenenler (N)` çalışır.
- [ ] `Kombinler` (`/studio`): `Kayıtlılar` (2×2 flat-lay kolaj + `+ Kombin Oluştur`), `Öneri` (GeoJS oto konum + Open-Meteo hava durumu), `Beni Giydir` (Pin + Karıştır) ve `Takvim` sorunsuz çalışır.
- [ ] `Keşfet` (`/discover`): 40 onaylı kombin, ortam filtreleri, `Parçaları Gör` (yalnızca kırılımlı gönderilerde), `Beğendiklerim`, `👎` ve `⚠️` şikayet çalışır.
- [ ] `Stil Asistanı` (`/assistant`): Çoklu parça kombinleme ve 1–5 fotoğraflı danışman sorusu açılır-kapanır kartlarla çalışır.
- [ ] `Profil` (`/profile`): `Hesabım | Bildirimler`, tek baş harfli siyah monogram avatar, `Profili Düzenle` çekmecesinde 81 il araması (`Malatya`) ve güvenli `Çıkış Yap` çalışır.

### Aşama 2 — Stil Danışmanı (`stylist1@vardrop.app`)
- [ ] Giriş doğrudan `/stylist` çalışma alanını açar (tüketici alt sekmeleri gösterilmez).
- [ ] `Sorular | Gardırop | Paylaşımlar` sekmeleri ve 8 kategorili `StylistStudioCatalog` çalışır.
- [ ] `Parça Öner & Yanıtla` atomik olarak yanıtı kaydedip kullanıcıya `style_answered` bildirimi gönderir; yeni paylaşımlar `pending` durumunda oluşur.

### Aşama 3 — Moderatör (`mod1@vardrop.app`)
- [ ] Giriş doğrudan `/moderator` çalışma alanını açar.
- [ ] `Onay Kuyruğu` üzerinde onaylama ve opsiyonel red notu diyaloğu ile reddetme çalışır.
- [ ] `Şikayetler` sekmesinde `low_quality` şikayetleri `Olumsuz Geri Bildirim (👎)` etiketiyle görünür; gönderi gizlenebilir veya şikayet kapatılabilir.

### Aşama 4 — Yönetici (`admin@vardrop.app`)
- [ ] Giriş doğrudan `/admin` çalışma alanını açar.
- [ ] `Sistem Özeti` (rol dağılımı + 6 ikonlu sayaç kartı), `Kullanıcılar` (arama, `Aktif`/`Askıda`/`Sen` rozeti, rol ve aktiflik geçişi) ve `Kataloglar` CRUD çalışır.
- [ ] Sağ üstteki `⊞` menüsüyle diğer panellere geçiş sorunsuz çalışır.

### Aşama 5 — Güvenlik & Yeni Kayıt Akışı
- [ ] `user5@vardrop.app` (`isActive: false`) giriş yaptığında `/account-disabled` ekranına kilitlenir.
- [ ] Yeni kayıt olan kullanıcı `role: 'user'` atanarak `/onboarding` ekranına yönlendirilir ve 81 il + stil etiketi seçiminden sonra `/wardrobe` açılır.

---

## 5. Çapraz Yapay Zeka (PDD Tekrarlanabilirlik) Doğrulaması

`docs/` klasörü, kaynak koda (`lib/`, `test/`, `firestore.rules`) **hiç bakılmadan** bağımsız yapay zeka modelleri üzerinde kör olarak test edilmiştir:

| Model / Ajan | Kapsam | Doğrulanan Çıktı | Sonuç |
|---|---|---|---|
| **Gemini Flash (Kör Test)** | `AppColors`, `LoginScreen`, `WardrobeScreen`, alt navigasyon, rol yönlendirmesi, 16 koleksiyon | `#FFFFFF/#F4F4F4/#111111/#E50010`, 11 test hesabı (`VarDrop123!`), sekmesiz `Dolabım` + `Arşivlenenler (N)`, 4 alt sekme, 16 koleksiyon | ✅ Birebir uyumlu |
| **Gemini Pro (Kör Test)** | `StudioScreen`, `StylistStudioScreen`, `ModeratorPanelScreen`, `AdminPanelScreen`, `ProfileNotificationsScreen`, şema ekleri | 4/3/2/3/2 sekme yapıları, 81 il seçici, `attachedItems`/`recommendedItems`, `low_quality` (`👎`), özel rol rotaları | ✅ Birebir uyumlu |
| **Claude (Kör Test + Görsel UI Önizleme)** | `docs/` okuma + tıklanabilir HTML ekran önizlemesi | Eski modül belgelerinde yakalanan son 5 tutarsızlık ve `LoginScreen`/`WardrobeScreen`/`ProfileNotificationsScreen` kesin yerleşim detayları `docs/` içine işlenerek senkronlandı | ✅ Uyumlandı & Kilitlendi |
