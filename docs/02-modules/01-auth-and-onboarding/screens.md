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

- **Görsel Yapı (Gerçek Uygulama Yerleşimi):**
  - Saf beyaz (`#FFFFFF`) arka plan üzerinde ortalanmış **`VARDROP`** (`Fraunces`, `34sp`, `letterSpacing: 3.0`) marka başlığı ve hemen altında *"Dijital gardırobun ve günlük kombin rehberin"* alt başlığı (*"Tekrar hoş geldin"* başlığı kullanılmaz).
  - Ortada `SafeArea` + `SingleChildScrollView` içinde `1px #E5E5E5` ince kenarlıklı beyaz kart (`borderRadius: 16dp`, `padding: 20dp`): **`Giriş Yap`** başlığı, **`E-posta`** (`ornek@mail.com`, posta ikonu), şifre görünürlük ikonu (`Icons.visibility_off_outlined`) olan **`Şifre`** (`En az 6 karakter`, kilit ikonu), sağa yaslı **`Şifremi Unuttum`** bağlantısı (Firebase Auth `sendPasswordResetEmail` diyaloğu) ve tam genişlik **`#111111`** **`Giriş Yap`** butonu (beyaz yazı; yüklenirken `CircularProgressIndicator`).
  - Kartın hemen altında **`Test Hesabı Seç (11 Hazır Kullanıcı)`** yazılı tek bir çerçeveli `OutlinedButton.icon` butonu yer alır. Bu butona tıklandığında alttan **açılır-kapanır liste çekmecesi (`DraggableScrollableSheet`)** açılır; 11 test hesabı tek tek kaydırılabilir satır kartları halinde listelenir ve tek dokunuşla ilgili hesaba giriş yapılır (ekranda açık chip listesi gösterilmez).
  - En altta ortalanmış *"Hesabın yok mu? **Kayıt Ol**"* bağlantısı (`/register`).
- **Durumlar:** Hata durumunda form üstünde anlaşılır kırmızı hata kutusu; klavye açıldığında sıfır taşma (`RenderFlex overflow`).

---

## 3. Ekran 3 — Kayıt Ol (`/register`) ve İlk Stil Profili (`/onboarding`)

### 3.1. Kayıt Ol (`/register`)
- Ad Soyad, E-posta, Şifre ve Şifre Tekrar alanları + `#111111` tam genişlik **`Hesap Oluştur`** hap butonu.
- Başarılı kayıtta `role: 'user'` atanır ve kullanıcı otomatik `/onboarding` ekranına geçer.

### 3.2. İlk Stil Profili — Onboarding (`/onboarding`)
- **Adım 1 — Şehir Seçimi:** Open-Meteo hava durumu için **81 il aramalı `TurkeyCityPickerSheet`** (Türkçe karakter duyarsız arama + her ilin hazır enlem/boylam çifti).
- **Adım 2 — Stil Etiketleri (En az 1, en fazla 3):** Minimalist hap (*pill*) seçiciler (`MİNİMALİST`, `GÜNLÜK`, `ŞIK`, `SPOR`, `SOKAK MODASI`, `KLASİK`, `BOHEM`, `RAHAT`); seçilenler `#111111` koyu zemin + beyaz metin olur.
- Altta `#111111` **`Dolabıma Başla`** butonu -> `onboardingCompleted = true` kaydedilip `/wardrobe` (Dolabım) sekmesine geçilir.

---

## 4. Ekran — Pasif Hesap Bilgilendirmesi (`/account-disabled`)

- Admin tarafından `isActive == false` yapılmış kullanıcı oturum açarsa gösterilir.
- İkon + *"Hesabınız şu anda yönetici tarafından devre dışı bırakılmış. Yeniden aktifleştirme için talep gönderebilirsiniz."* + **`Aktiflik Talebi Gönder`** (not eklemeli talep diyaloğu) + **`Çıkış Yap`** butonu.

---

## 5. Ana Kabuk ve Alt Navigasyon (`StatefulShellRoute`)

`AppBottomNav` (4 ikonlu alt menü) standart kullanıcı (`user`) için aşağıdaki 4 sekmeyi sunar (aktif sekme `#111111` ikon + `#F2F2F2` hap vurgusu):
1. `/wardrobe` — **Dolabım** (Askı/Dolap ikonu)
2. `/studio` — **Kombinler** (Parıltı/Kombin ikonu)
3. `/discover` — **Keşfet** (Keşfet ikonu)
4. `/profile` — **Profil** (Profil ikonu)
