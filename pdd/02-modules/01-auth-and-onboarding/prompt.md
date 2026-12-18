# Modül 1 — Uygulama Promptu (`01-auth-and-onboarding/prompt.md`)

## Görev

`pdd/00-master-prompt.md`, `pdd/01-core/*` (özellikle Whering tasarım sistemi `05-ui-ux-design-system.md` ve `04-auth-and-roles.md`) ile bu klasördeki `core.md`, `roles.md`, `logic.md` ve `screens.md` dosyalarına bire bir uyarak **Modül 1 (Kimlik Doğrulama, Onboarding, Whering Teması, 5'li Alt Menü ve `firestore.rules`)** altyapısını uygula.

## Üretilecek Dosyalar

1. **Proje Kökü:**
   - `firestore.rules` (16 koleksiyonun tamamı için 4 rollü güvenlik kuralları)
   - `firestore.indexes.json` (`03-database-schema.md` Bölüm 5'teki bileşik indeksler)
2. **Çekirdek Altyapı (`lib/core/`):**
   - `constants/app_config.dart`, `constants/app_roles.dart`, `constants/firestore_paths.dart`, `constants/turkey_cities.dart`
   - `theme/app_theme.dart` (Whering renk token'ları, `Manrope` / `Fraunces` / `Space Mono` via `google_fonts`)
   - `utils/validators.dart`, `utils/error_mapper.dart`
   - `widgets/app_loading_view.dart`, `widgets/app_error_view.dart`, `widgets/app_empty_view.dart`, `widgets/role_guard.dart`, `widgets/whering_bottom_nav.dart`
   - `router/app_router.dart` (oturum, pasif hesap, onboarding ve rol korumalı 5 sekmeli `StatefulShellRoute`)
3. **Auth Modülü (`lib/features/auth/`):**
   - `models/user_model.dart`
   - `data/auth_repository.dart`
   - `providers/auth_provider.dart`
   - `presentation/screens/splash_screen.dart`
   - `presentation/screens/login_screen.dart`
   - `presentation/screens/register_screen.dart`
   - `presentation/screens/onboarding_screen.dart`
   - `presentation/screens/account_disabled_screen.dart`
4. **Uygulama Giriş Noktası:**
   - `lib/main.dart`, `lib/app.dart`

## Kabul Kriterleri

- [ ] `flutter analyze` 0 hata ile geçer.
- [ ] `Validators` ve `UserModel` için birim testleri (`test/`) yazılır ve `flutter test` geçer.
- [ ] Yeni kayıt olan her kullanıcı `users/{uid}` koleksiyonunda `role: "user"`, `isActive: true` olarak oluşur.
- [ ] Onboarding tamamlanmadan ana sekmelere geçilemez; tamamlanınca 5 ikonlu Whering alt menüsü ve Dolabım sekmesi açılır.
- [ ] Tüm formlar `SafeArea` + `SingleChildScrollView` ile taşmasız çalışır ve hata mesajları %100 Türkçedir.
