# Modül 1 — İş Mantığı, Validasyon ve Hata Yönetimi (`01-auth-and-onboarding/logic.md`)

## 1. `AuthProvider` Durum Yönetimi (`lib/features/auth/providers/auth_provider.dart`)

`AuthProvider` uygulama kökünde (`MultiProvider`) yaşar ve `GoRouter.refreshListenable` olarak bağlanır:

- **Alanlar:**
  - `bool isInitializing` *(uygulama ilk açılışta oturum + profil kontrolü yaparken `true`)*
  - `bool isLoading` *(giriş, kayıt, onboarding gönderimi sırasında `true`)*
  - `UserModel? currentUser`
  - `String? errorMessage`
- **Yardımcı Getter'lar:**
  - `bool get isAuthenticated => currentUser != null`
  - `bool get isActiveAccount => currentUser?.isActive ?? false`
  - `bool get needsOnboarding => isAuthenticated && !(currentUser?.onboardingCompleted ?? false)`
  - `String get role => currentUser?.role ?? AppRoles.user`
  - `bool hasAnyRole(List<String> allowedRoles)`

---

## 2. Form Validasyon Kuralları (`lib/core/utils/validators.dart`)

| Alan | Kural | Türkçe Hata Mesajı |
|---|---|---|
| **Ad Soyad** | Boş olamaz, min 2 karakter | *"Lütfen adınızı ve soyadınızı girin."* |
| **E-posta** | Boş olamaz, geçerli e-posta formatı (`@` ve `.`) | *"Geçerli bir e-posta adresi girin."* |
| **Şifre** | En az 6 karakter | *"Şifre en az 6 karakter olmalıdır."* |
| **Şifre Tekrar** | Şifre ile bire bir eşleşmeli | *"Şifreler birbiriyle eşleşmiyor."* |
| **Onboarding Şehir** | Hazır Türkiye şehir listesinden 1 şehir seçili olmalı *(varsayılan: İstanbul)* | *"Lütfen yaşadığınız şehri seçin."* |
| **Onboarding Stil Etiketleri** | En az 1, en fazla 3 stil etiketi seçilebilir | *"En az 1 stil etiketi seçin."* |

---

## 3. Hata Eşleme (`lib/core/utils/error_mapper.dart`)

Ham Firebase Auth hata kodları kullanıcıya asla İngilizce gösterilmez:

| Firebase Kodu | Türkçe Mesaj |
|---|---|
| `invalid-credential` / `wrong-password` / `user-not-found` | *"E-posta veya şifre hatalı. Lütfen kontrol edip tekrar deneyin."* |
| `email-already-in-use` | *"Bu e-posta adresiyle kayıtlı bir hesap zaten var."* |
| `weak-password` | *"Şifre çok zayıf. En az 6 karakterli daha güçlü bir şifre seçin."* |
| `invalid-email` | *"E-posta formatı geçersiz."* |
| `network-request-failed` | *"İnternet bağlantısı kurulamadı. Bağlantınızı kontrol edin."* |
| `too-many-requests` | *"Çok fazla deneme yaptınız. Lütfen biraz bekleyip tekrar deneyin."* |
| Diğer hatalar | *"Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin."* |

---

## 4. Çıkış ve Oturum Temizliği

- `signOut()` çağrıldığında `FirebaseAuth.instance.signOut()` çalıştırılır, `currentUser = null`, `errorMessage = null` yapılır ve `GoRouter` otomatik olarak `/login` ekranına döner.
- Gönderim sürerken (`isLoading == true`) butonlar devre dışı bırakılır; çift istek gönderimi engellenir.
