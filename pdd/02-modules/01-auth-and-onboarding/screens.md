# Modül 1 — Ekranlar, Bileşenler ve Navigasyon (`01-auth-and-onboarding/screens.md`)

Tüm ekranlar **`pdd/01-core/05-ui-ux-design-system.md`** (Whering bire bir tasarım dili) kurallarına ve **%100 Türkçe** arayüze uyar.

---

## 1. Ekran 1 — Splash ve Oturum Yönlendirme (`/splash`)

- **Görsel Yapı (Whering Play Store Screen 1 Referanslı):**
  - Yumuşak lavanta (`#A891EA`) veya koyu kömür (`#242424`) tam ekran zemin.
  - Ortada kalın `#C8FF00` **`VARDROP`** wordmark'ı ve altında `Fraunces` editoryal slogan (*"Dolabını yeniden keşfet"*).
  - Altta ince yükleme göstergesi (`isInitializing` bitince `GoRouter` otomatik yönlendirir).

---

## 2. Ekran 2 — Giriş Yap (`/login`)

- **Görsel Yapı:**
  - Üstte lavanta (`#E3D8FF`) yumuşak başlık alanı + `VARDROP` logosu + `Fraunces` *"Tekrar hoş geldin"* başlığı.
  - Ortada `SafeArea` + `SingleChildScrollView` içinde temiz beyaz form: E-posta alanı, şifre görünürlük ikonu (`Icons.visibility_off_outlined`) olan Şifre alanı.
  - Tam genişlik hap (**pill**) **`#C8FF00`** **`Giriş Yap`** butonu (`#242424` kalın metin; yüklenirken `CircularProgressIndicator`).
  - Alt kısımda *"Hesabın yok mu? **Kayıt Ol**"* bağlantısı (`/register`).
- **Durumlar:** Hata durumunda form üstünde anlaşılır kırmızı hata kutusu; klavye açıldığında sıfır taşma (`RenderFlex overflow`).

---

## 3. Ekran 3 — Kayıt Ol (`/register`) ve İlk Stil Profili (`/onboarding`)

### 3.1. Kayıt Ol (`/register`)
- Ad Soyad, E-posta, Şifre ve Şifre Tekrar alanları + `#C8FF00` tam genişlik **`Hesap Oluştur`** hap butonu.
- Başarılı kayıtta `role: 'user'` atanır ve kullanıcı otomatik `/onboarding` ekranına geçer.

### 3.2. İlk Stil Profili — Onboarding (`/onboarding`)
- **Adım 1 — Şehir Seçimi:** Open-Meteo hava durumu için hazır Türkiye şehirleri listesi (İstanbul, Ankara, İzmir, Bursa, Antalya, Adana, Konya, Eskişehir vb. — her şehrin hazır enlem/boylam çiftiyle).
- **Adım 2 — Stil Etiketleri (En az 1, en fazla 3):** Whering tarzı hap (*pill*) seçiciler (`MİNİMALİST`, `GÜNLÜK`, `ŞIK`, `SPOR`, `SOKAK MODASI`, `KLASİK`, `BOHEM`, `RAHAT`); seçilenler `#242424` koyu zemin + beyaz metin olur.
- Altta `#C8FF00` **`Dolabıma Başla`** butonu -> `onboardingCompleted = true` kaydedilip `/wardrobe` (Dolabım) sekmesine geçilir.

---

## 4. Ekran — Pasif Hesap Bilgilendirmesi (`/account-disabled`)

- Admin tarafından `isActive == false` yapılmış kullanıcı oturum açarsa gösterilir.
- İkon + *"Hesabınız şu anda pasif durumda. Destek için sistem yöneticisiyle iletişime geçin."* + **`Çıkış Yap`** butonu.

---

## 5. Ana Kabuk ve 5 İkonlu Whering Alt Menü (`StatefulShellRoute`)

Faz 2 kapsamında `WheringBottomNav` (5 ikonlu alt menü) ve her sekmenin temiz başlangıç ekranı hazırlanır:
1. `/discover` — **Keşfet** (Dünya ikonu)
2. `/calendar` — **Takvim** (Takvim ikonu)
3. `/assistant` — **Stil** (Elmas ikonu)
4. `/studio` — **Stüdyo** (Parıltı ikonu)
5. `/wardrobe` — **Dolabım** (Askı/Dolap ikonu — aktifken `#00AEFF` mavi)
