# Modül 1 — Ekranlar, Bileşenler ve Navigasyon (`01-auth-and-onboarding/screens.md`)

Tüm ekranlar **`docs/01-core/05-ui-ux-design-system.md`** (Minimalist Editoryal tasarım dili) kurallarına ve **%100 Türkçe** arayüze uyar.

---

## 1. Ekran 1 — Splash ve Oturum Yönlendirme (`/splash`)

- **Görsel Yapı (Açılış & Marka Kimliği):**
  - Yumuşak sade gri (`#F4F4F4`) veya koyu kömür (`#111111`) tam ekran zemin.
  - Ortada kalın `#111111` **`VARDROP`** wordmark'ı ve altında `Fraunces` editoryal slogan (*"Dolabını yeniden keşfet"*).
  - Altta ince yükleme göstergesi (`isInitializing` bitince `GoRouter` otomatik yönlendirir).

---

## 2. Ekran 2 — Giriş Yap (`/login`)

- **Görsel Yapı:**
  - Üstte sade gri (`#F4F4F4`) yumuşak başlık alanı + `VARDROP` logosu + `Fraunces` *"Tekrar hoş geldin"* başlığı.
  - Ortada `SafeArea` + `SingleChildScrollView` içinde temiz beyaz form: E-posta alanı, şifre görünürlük ikonu (`Icons.visibility_off_outlined`) olan Şifre alanı.
  - Tam genişlik hap (**pill**) **`#111111`** **`Giriş Yap`** butonu (`#111111` kalın metin; yüklenirken `CircularProgressIndicator`).
  - Alt kısımda *"Hesabın yok mu? **Kayıt Ol**"* bağlantısı (`/register`).
- **Durumlar:** Hata durumunda form üstünde anlaşılır kırmızı hata kutusu; klavye açıldığında sıfır taşma (`RenderFlex overflow`).

---

## 3. Ekran 3 — Kayıt Ol (`/register`) ve İlk Stil Profili (`/onboarding`)

### 3.1. Kayıt Ol (`/register`)
- Ad Soyad, E-posta, Şifre ve Şifre Tekrar alanları + `#111111` tam genişlik **`Hesap Oluştur`** hap butonu.
- Başarılı kayıtta `role: 'user'` atanır ve kullanıcı otomatik `/onboarding` ekranına geçer.

### 3.2. İlk Stil Profili — Onboarding (`/onboarding`)
- **Adım 1 — Şehir Seçimi:** Open-Meteo hava durumu için hazır Türkiye şehirleri listesi (İstanbul, Ankara, İzmir, Bursa, Antalya, Adana, Konya, Eskişehir vb. — her şehrin hazır enlem/boylam çiftiyle).
- **Adım 2 — Stil Etiketleri (En az 1, en fazla 3):** Minimalist hap (*pill*) seçiciler (`MİNİMALİST`, `GÜNLÜK`, `ŞIK`, `SPOR`, `SOKAK MODASI`, `KLASİK`, `BOHEM`, `RAHAT`); seçilenler `#111111` koyu zemin + beyaz metin olur.
- Altta `#111111` **`Dolabıma Başla`** butonu -> `onboardingCompleted = true` kaydedilip `/wardrobe` (Dolabım) sekmesine geçilir.

---

## 4. Ekran — Pasif Hesap Bilgilendirmesi (`/account-disabled`)

- Admin tarafından `isActive == false` yapılmış kullanıcı oturum açarsa gösterilir.
- İkon + *"Hesabınız şu anda pasif durumda. Destek için sistem yöneticisiyle iletişime geçin."* + **`Çıkış Yap`** butonu.

---

## 5. Ana Kabuk ve Alt Navigasyon (`StatefulShellRoute`)

Faz 2 kapsamında `WheringBottomNav` (4 ikonlu alt menü) ve her sekmenin temiz başlangıç ekranı hazırlanır:
1. `/discover` — **Keşfet** (Dünya ikonu)
2. `/calendar` — **Takvim** (Takvim ikonu)
3. `/assistant` — **Stil** (Elmas ikonu)
4. `/studio` — **Stüdyo** (Parıltı ikonu)
5. `/wardrobe` — **Dolabım** (Askı/Dolap ikonu — aktifken `#111111` mavi)
