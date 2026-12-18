# 01 — Proje Genel Bakış ve Kapsam (Project Overview)

Bu doküman, **VarDrop** mobil uygulamasının ürün vizyonunu, çözdüğü problemi, hedef kullanıcı rollerini, kapsam sınırlarını, ekran envanterini ve temel başarı kriterlerini tanımlar. Tüm modül dokümanları ve kod üretimi bu kapsam çerçevesine bağlıdır.

---

## 1. Proje Vizyonu ve Problem Tanımı

**Problem:** Kullanıcılar günlük hayatta dolaplarındaki parçaların büyük kısmını unutmakta, hava durumuna ve gidilecek yere uygun kombin seçmekte zaman kaybetmekte ve sosyal medyada beğendikleri kombinleri kendi dolaplarıyla ilişkilendirememektedir.

**Çözüm (VarDrop):**
VarDrop, kullanıcıların kendi kıyafetlerini dijitalleştirip yönetebildiği, **hava durumu ve gidilecek yer/ortam (occasion)** bilgisine göre dolaptan akıllı kombin önerileri alabildiği, swipe tabanlı kombin stüdyosuyla kombin planlayabildiği ve Pinterest tarzı keşfet akışındaki kombinleri parçalarına ayırıp (*"Parçaları Gör"*) kendi dolabındaki benzer parçalarla eşleştirebildiği **Flutter & Firebase** tabanlı mobil uygulamadır.

---

## 2. Hedef Kitle ve Kullanıcı Rolleri

Uygulama dört farklı rol etrafında kurgulanır (detaylı CRUD yetki matrisi ve güvenlik kuralları `04-auth-and-roles.md` dosyasındadır):

| Rol | Kimdir? | Temel Kullanım Amacı |
|---|---|---|
| **User** (`user`) | Standart son kullanıcı | Gardırobunu yönetir, kombin oluşturur/planlar, hava ve gidilecek yere göre öneri alır, keşfet akışında ilham bulur, dolap eşleştirmesi yapar ve stil danışmanına soru sorar. |
| **Stylist** (`stylist`) | Stil danışmanı / içerik üreticisi | Keşfet akışı için parçalarına ayrılmış profesyonel Lookbook kombinleri yayımlar ve kullanıcıların stil sorularını yanıtlar. |
| **Moderator** (`moderator`) | Topluluk moderatörü | Keşfet akışındaki gönderileri ve kullanıcı şikayetlerini inceler; içerikleri onaylar, gizler veya reddeder. |
| **Admin** (`admin`) | Sistem yöneticisi | Kullanıcı rollerini yönetir, sistem kataloglarını (kategori, renk, ortam vb.) düzenler ve uygulama genel istatistiklerini izler. |

---

## 3. Ürün Kapsamı (In-Scope Modüller)

1. **Modül 1 — Kimlik Doğrulama ve Onboarding (`01-auth-and-onboarding`):**
   Firebase Auth ile e-posta/şifre kayıt ve giriş, rol bazlı yönlendirme ve ilk girişte temel stil/şehir tercihlerinin alınması.
2. **Modül 2 — İnteraktif Dijital Gardırop (`02-wardrobe-management`):**
   Kıyafet ekleme, düzenleme, silme (CRUD), Cloudinary üzerinden fotoğraf yükleme, kategori/renk/mevsim/gidilecek yer filtreleme, arama, favorileme, **arşivleme (*Arşivlenenler* satırı)**, **opsiyonel fiyat (`₺`)** ve giyilme sayacı takibi.
3. **Modül 3 — Kombin Stüdyosu, Takvim ve "Bugün Ne Giysem?" (`03-outfit-studio-and-planner`):**
   - Open-Meteo anlık hava durumu + gidilecek yer/ortam (okul, ofis, davet, spor, günlük, akşam yemeği vb.) parametreleriyle kullanıcının dolabından kaydırılabilir kombin önerisi (*"Kaydet / 👍 / 👎"* geri bildirimli).
   - Üst, alt, dış giyim ve ayakkabı katmanlarını kaydırarak (*Dress Me* — **Sabitle/Pin** ve **Zarla Karıştır**) kombin oluşturma ve kaydetme.
   - **Haftalık hızlı plan şeridi (*P S Ç P C C P*)** ve aylık takvim üzerinde kayıtlı/favori kombinleri tek tıkla planlama ve giyildi olarak işaretleme.
4. **Modül 4 — Keşfet Akışı, "Parçaları Gör" ve Klasörler / Valiz Listeleri (`04-discover-and-breakdown`):**
   Sosyal/Moodboard kombin akışı, beğeni (*Beğendiklerim* listesi), alttan açılan **"Parçaları Gör" (Outfit Breakdown)** bottom sheet'i (her parçanın kategori/renk/marka bilgisi ve varsa opsiyonel **harici ürün linki / "Ürüne Git"** aksiyonu), her parça için **"Dolabımda Benzeri Var mı?"** otomatik eşleştirme kontrolü, Instagram tarzı **isimlendirilebilir Kaydedilenler klasörleri ve Valiz / Seyahat listeleri** (örn. *"Ofis Kombinlerim"*, *"Antalya Valizi"* — içine hem kullanıcının kendi gardırop parçaları/kombinleri hem de Keşfet paylaşımları eklenebilir) ve içerik şikayet etme.
5. **Modül 5 — Stil Asistanı ve Renk Uyumu Motoru (`05-style-assistant`):**
   Seçilen bir kıyafete göre renk teorisine dayalı uyumlu renk paleti çipleri (*Color Swatches*) üretme, dolaptan uyumlu parça önerileri sunma ve stil danışmanına soru/talep oluşturma. *(Not: İleri AI stil önerisi tekniği Modül 5 aşamasında netleştirilecektir; temel sürüm kural tabanlı renk/dolap motoruyla çalışır.)*
6. **Modül 6 — Stylist ve Moderatör Panelleri (`06-stylist-and-moderation`):**
   Stylist kullanıcıların parçalı Lookbook gönderisi oluşturup yönetmesi ve stil taleplerini yanıtlaması; Moderatörlerin şikayet ve onay kuyruğunu yönetmesi.
7. **Modül 7 — Admin Paneli, Profil ve Gardırop Raporları (`07-admin-and-analytics`):**
   Kullanıcıya özel gardırop istatistikleri (en çok giyilenler, kullanılmayanlar, renk/kategori dağılımı, **Giyim Başına Maliyet / Cost-Per-Wear** ve toplam gardırop değeri), bildirim merkezi, profil/ayarlar ve Admin rolü için kullanıcı/rol, katalog yönetimi ve sistem özeti.

---

## 4. Kapsam Dışı (Out-of-Scope)

Aşağıdaki özellikler proje kapsamı dışındadır ve geliştirilmeyecektir:
- Özel (custom) backend sunucusu veya REST/GraphQL API yazımı (yalnızca Firebase + istemci tarafı ücretsiz servisler kullanılır).
- Uygulama içi ödeme sistemi, sepet veya gerçek e-ticaret satın alma akışı *(yalnızca "Parçaları Gör" çekmecesinde harici tarayıcıda açılan opsiyonel ürün linkleri desteklenir)*.
- 3D/AR sanal deneme odası veya otomatik arka plan silme (AI Cutout) için ücretli ML servisleri.
- Serbest döndür/büyüt kolaj canvas editörü (yerine daha sade ve mobil dostu *Dress Me* katmanlı kaydırma kullanılır) ve Chrome tarayıcı eklentisi.
- Gerçek zamanlı anlık mesajlaşma (WebSocket chat) veya sesli/görüntülü arama.

---

## 5. Planlanan Ekran Envanteri (18 Ekran)

Aşağıdaki 18 ekran proje kapsamını ve en az 15 ekran gereksinimini karşılar:

| # | Modül | Ekran Adı | Erişebilen Roller |
|---|---|---|---|
| 1 | Modül 1 | Splash ve Oturum Yönlendirme | Tümü |
| 2 | Modül 1 | Giriş Yap (Login) | Misafir |
| 3 | Modül 1 | Kayıt Ol ve İlk Stil Profili (Register & Onboarding) | Misafir |
| 4 | Modül 2 | Dijital Gardırop (Ana Liste, Arama & Filtre) | Tümü |
| 5 | Modül 2 | Kıyafet Ekle / Düzenle (Form & Fotoğraf Yükleme) | Tümü |
| 6 | Modül 2 | Kıyafet Detay (Giyilme Geçmişi & Hızlı Aksiyonlar) | Tümü |
| 7 | Modül 3 | "Bugün Ne Giysem?" (Hava Durumu + Gidilecek Yer) | Tümü |
| 8 | Modül 3 | Swipe Kombin Stüdyosu (Katmanlı Kombin Oluşturucu) | Tümü |
| 9 | Modül 3 | Kombin Takvimi ve Kayıtlı Kombinlerim | Tümü |
| 10 | Modül 4 | Keşfet Akışı (+ "Parçaları Gör" Bottom Sheet & Dolap Eşleştirme) | Tümü |
| 11 | Modül 4 | Kaydedilenler Klasörleri ve Beğendiklerim (Kendi Parçaların + Keşfet) | Tümü |
| 12 | Modül 5 | Stil Asistanı ve Renk Uyumu Motoru | Tümü |
| 13 | Modül 5 | Stil Danışmanına Sor / Stil Taleplerim | `user`, `stylist`, `admin` |
| 14 | Modül 6 | Stylist Stüdyosu (Lookbook Oluştur/Yönet & Talepleri Yanıtla) | `stylist`, `admin` |
| 15 | Modül 6 | Moderatör Paneli (İçerik Onay & Şikayet İnceleme) | `moderator`, `admin` |
| 16 | Modül 7 | Gardırop İstatistikleri ve Kullanım Raporları | Tümü |
| 17 | Modül 7 | Profil, Ayarlar ve Bildirim Merkezi | Tümü |
| 18 | Modül 7 | Admin Paneli (Kullanıcı/Rol, Katalog Yönetimi & Sistem Özeti) | `admin` |

---

## 6. Temel Uçtan Uca Kullanıcı Senaryoları

1. **Gardırop Oluşturma:** Kullanıcı kayıt olur, fotoğraf yükleyerek dolabına üst/alt/ayakkabı ekler; kıyafetler Firestore'a kaydedilir ve anında filtrelenebilir hale gelir.
2. **Günlük Akıllı Kombin:** Kullanıcı "Bugün Ne Giysem?" ekranına girer; Open-Meteo'dan gelen anlık hava durumuna ek olarak gidilecek yeri (*Ofis*, *Okul*, *Davet*, *Günlük* vb.) seçer; dolabındaki parçalardan uygun kombin önerilir ve takvime kaydedilir.
3. **Keşfet, Dolap Eşleştirme ve Klasörleme:** Kullanıcı Keşfet akışında bir kombini beğenir, *"Parçaları Gör"* çekmecesinde her parçanın yanında kendi dolabında eşleşen kıyafeti (*"Dolabında benzeri var"*) görür ve hem kendi dolabından parçaları hem de bu Keşfet gönderisini *"Ofis Kombinlerim"* gibi özel bir klasöre kaydeder.
4. **Stil Danışmanlığı Akışı:** Standart kullanıcı bir parçası için stil talebi açar; `stylist` rolündeki danışman panelinden talebi yanıtlar ve yeni bir Lookbook gönderisi oluşturur.
5. **Moderasyon ve Yönetim Akışı:** Kullanıcı uygunsuz bir keşfet gönderisini şikayet eder; `moderator` panelinden şikayeti inceleyip gönderiyi gizler; `admin` ise kullanıcı rollerini ve sistem kataloglarını yönetir.

---

## 7. Proje Başarı ve Değerlendirme Kriterleri

- [x] **Teknoloji:** Flutter + Dart, Android/iOS uyumlu, özel backend olmadan tamamen Firebase (Auth + Cloud Firestore + Security Rules).
- [x] **Veri Modeli:** En az 15 anlamlı Cloud Firestore koleksiyonu (hedef: 16 koleksiyon — `03-database-schema.md`).
- [x] **Ekran Kapsamı:** En az 15 fonksiyonel ekran (hedef: 18 ekran).
- [x] **Yetkilendirme:** 4 rol (`user`, `stylist`, `moderator`, `admin`) hem UI hem `firestore.rules` seviyesinde korumalı.
- [x] **Kullanıcı Deneyimi:** Tüm veri ekranlarında Loading, Error (tekrar dene) ve Empty durumları; taşmasız responsive düzen.
- [x] **Süreç Disiplini:** Hiyerarşik PDD dokümantasyonu (`pdd/`) ve düzenli, atomik GitHub commit geçmişi.
