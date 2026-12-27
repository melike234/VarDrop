# Modül 1 — Çekirdek Tanım ve Veri Modelleri (`01-auth-and-onboarding/core.md`)

## 1. Modül Amacı

Bu modül, **VarDrop** uygulamasının kimlik doğrulama (kayıt, giriş, çıkış), oturum yönetimi, ilk kurulum (*Onboarding* — şehir/hava durumu konumu ve 3 stil etiketi seçimi), 4 kullanıcı rolünün yüklenmesi ve rol bazlı `GoRouter` yönlendirme altyapısını sağlar. Ayrıca proje kökündeki 16 koleksiyonluk `firestore.rules` güvenlik kurallarının temelini oluşturur.

---

## 2. Kullanılan Koleksiyonlar ve Servisler

- **Firebase Authentication:** E-posta ve şifre ile kayıt (`createUserWithEmailAndPassword`), giriş (`signInWithEmailAndPassword`) ve oturum dinleme (`authStateChanges`).
- **Cloud Firestore — `users/{uid}`:** Aktif kullanıcının profil, rol (`user` | `stylist` | `moderator` | `admin`), şehir koordinatları (`cityName`, `cityLat`, `cityLon`), `favoriteStyleTags`, `onboardingCompleted` ve `isActive` alanlarını tutar.

---

## 3. Dart Veri Modeli (`lib/features/auth/models/user_model.dart`)

```dart
class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String role; // 'user' | 'stylist' | 'moderator' | 'admin'
  final String cityName;
  final double cityLat;
  final double cityLon;
  final List<String> favoriteStyleTags;
  final bool onboardingCompleted;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
```

- `fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc)`
- `toFirestore()` *(kayıtta `createdAt` ve `updatedAt` için `FieldValue.serverTimestamp()` kullanılır)*
- `copyWith(...)`

---

## 4. Veri Katmanı Kontratı (`lib/features/auth/data/auth_repository.dart`)

| Metot | Sorumluluk |
|---|---|
| `Stream<User?> authStateChanges()` | Firebase Auth oturum durumunu canlı dinler |
| `Future<UserModel> signIn(String email, String password)` | Giriş yapar ve `users/{uid}` profilini çeker |
| `Future<UserModel> register({required String email, required String password, required String displayName})` | Firebase Auth hesabı açar ve `users/{uid}` belgesini **zorunlu `role: 'user'`, `isActive: true`, `onboardingCompleted: false`** değerleriyle oluşturur |
| `Future<UserModel?> fetchUserProfile(String uid)` | Mevcut oturum için `users/{uid}` belgesini getirir |
| `Future<UserModel> completeOnboarding({required String uid, required String cityName, required double cityLat, required double cityLon, required List<String> styleTags})` | Şehir koordinatlarını ve 3 stil etiketini kaydeder, `onboardingCompleted: true` yapar |
| `Future<void> signOut()` | Firebase Auth oturumunu kapatır |
