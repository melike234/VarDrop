# Modül 1 — Uygulama Promptu (`01-auth-and-onboarding/prompt.md`)

**Amaç:** Kimlik doğrulama, ilk kurulum (onboarding), rol korumalı yönlendirme, Minimalist Editoryal tema sistemi, 4'lü alt navigasyon ve 16 koleksiyonluk `firestore.rules` çekirdeğini oluşturmak.

**Bağlam:** `docs/00-master-prompt.md`, `docs/01-core/*` (özellikle `04-auth-and-roles.md` ve `05-ui-ux-design-system.md`) ile bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md`.

## Promptlar

### P-1.1 – Güvenlik Kuralları, İndeksler ve Çekirdek Tema/Altyapı
```text
`firestore.rules` (16 koleksiyon, 4 rol RBAC), `firestore.indexes.json`, sabitler (`app_config.dart`, `app_roles.dart`, `firestore_paths.dart`, `turkey_cities.dart`), `AppTheme` (Minimalist Editoryal token'ları + `Manrope`/`Fraunces`/`Space Mono`), `Validators`, `ErrorMapper`, ortak durum bileşenleri (`AppLoadingView`, `AppErrorView`, `AppEmptyView`, `PastelBackdrop`, `RoleGuard`, `AppBottomNav`) ve 4 sekmeli rol korumalı `AppRouter` (`StatefulShellRoute`) altyapısını üret.
```

### P-1.2 – Auth Veri Katmanı ve Durum Yönetimi
```text
`UserModel` (`fromFirestore`, `toCreateFirestoreMap` ile rol yükseltme engeli), `AuthRepository` (Firebase Auth + `users/{uid}`) ve `AuthProvider` sınıflarını oluştur.
```

### P-1.3 – Auth & Onboarding Ekranları ve Uygulama Giriş Noktası
```text
`SplashScreen`, `LoginScreen` (11 hazır çoklu-rol test hesabı seçicisi dâhil), `RegisterScreen`, `OnboardingScreen`, `AccountDisabledScreen`, `lib/main.dart` ve `lib/app.dart` dosyalarını %100 Türkçe arayüz ve taşmasız responsive yapıyla geliştir.
```

## Kabul Kriterleri

- [x] **AC-1.1** `flutter analyze` 0 hata ile geçer.
- [x] **AC-1.2** `Validators` ve `UserModel` birim testleri (`test/validators_test.dart`, `test/user_model_test.dart`, `test/widget_test.dart`) `flutter test` ile geçer.
- [x] **AC-1.3** Yeni kayıt olan her kullanıcı `users/{uid}` koleksiyonunda `role: "user"`, `isActive: true` olarak oluşur; istemci tarafında rol yükseltme engellenir.
- [x] **AC-1.4** Onboarding tamamlanmadan ana sekmelere geçilemez; tamamlanınca 4 ikonlu alt menü (`Dolabım · Kombinler · Keşfet · Profil`) ve `Dolabım` sekmesi açılır.
- [x] **AC-1.5** Tüm formlar `SafeArea` + `SingleChildScrollView` ile taşmasız çalışır ve hata mesajları %100 Türkçedir.

## Kapsam Dışı
- Sosyal medya OAuth (Google/Apple ile giriş) ve SMS doğrulama.

## Çıktılar
`firestore.rules`, `firestore.indexes.json`, `lib/main.dart`, `lib/app.dart`, `lib/core/constants/*`, `lib/core/theme/app_theme.dart`, `lib/core/utils/*`, `lib/widgets/*`, `lib/core/router/app_router.dart`, `lib/models/user_model.dart`, `lib/repositories/auth_repository.dart`, `lib/providers/auth_provider.dart`, `lib/screens/{splash,login,register,onboarding,account_disabled}_screen.dart`, `test/user_model_test.dart`, `test/validators_test.dart`, `test/widget_test.dart`
