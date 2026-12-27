# Changelog Prompt 002 — Pastel Rose & Creme Tasarım Sistemi, Desenli Arka Plan, 4'lü Alt Menü ve P-x.y / AC-x.y İzlenebilirlik

> **[TARİHSEL REVİZYON / SUPERSEDED]:** Bu dosya ara tasarım aşamasını belgeler. Renk paleti ve sade beyaz zemin `003-minimalist-editorial-and-studio-assets.md`, güncel ekran akışları ise `004-ux-simplification-and-dedicated-role-workspaces.md` ile güncellenmiştir.

- **Tarih:** 2026-12-25
- **Kapsam:** `docs/00-master-prompt.md`, `docs/README.md`, `docs/01-core/02-architecture-rules.md`, `docs/01-core/05-ui-ux-design-system.md`, `docs/02-modules/*/prompt.md`, `lib/core/theme/app_theme.dart`, `lib/core/widgets/pastel_backdrop.dart`, `lib/core/widgets/app_empty_view.dart`, `lib/core/widgets/whering_bottom_nav.dart`, `DeveloperDocs.md`

## Promptlar

### P-0.1 – Pastel Rose & Creme Tema Token'ları ve 4'lü Alt Navigasyon
```text
lib/core/theme/app_theme.dart içindeki AppColors ve AppTheme tanımlarını Pastel Rose & Creme
editoryal tasarım diline geçir:
- background: #FFFBF8 (inci krem), surfaceCard/surfaceTile: #FFFFFF, surfaceWarm: #FDEFF2
- inkPrimary: #462E35 (yumuşak erik-kakao), inkSecondary: #8F727A
- brandForest / actionBlue: #F0AAB9 (pastel gül), brandSand: #F4CCD6, brandSandSoft/brandLime: #FCE6EB
- brandLavender: #DCC9EC, brandLavenderSoft: #F4ECFA, actionIndigo: #D9879C, borderHairline: #F1E0E4
- Pastel gül butonlar ve FAB üzerinde okunabilirlik için ön plan rengi AppColors.inkPrimary olsun.
- Alt menü (WheringBottomNav) 4 sekme (Dolabım, Kombinler, Keşfet, Profil) ve aktif sekme
  ikonunda animasyonlu yumuşak pudra pembe hap (#FCE6EB) göstersin.
```

### P-0.2 – Zarif Pastel Arka Plan Deseni (`PastelBackdrop`) ve Boş Durum Derinliği
```text
lib/core/widgets/pastel_backdrop.dart dosyasında RepaintBoundary + CustomPaint kullanan
PastelBackdrop bileşenini oluştur:
- İnci krem -> pudra gül -> şampanya geçişli zemin
- Köşelerde yumuşak pastel suluboya haleleri (#F7CBD6, #F6E2D6, #E9DEF4, #F9D5DF)
- Düşük opaklıklı (%10–16) art-deco kemer/yelpaze, inci nokta ve 4 köşeli yıldız çizgi motifi
PastelBackdrop'u Dolabım, Kombinler, Keşfet, Profil ve Giriş ekranlarına uygula.
AppEmptyView ikonuna yumuşak pastel halka ve CTA butonuna hafif gül gölgesi ekle.
```

## Kabul Kriterleri
- **AC-0.1** Uygulama tüm ana ekranlarda Pastel Rose & Creme renk token'larıyla tutarlı görünür ve buton metinleri yüksek kontrastlıdır.
- **AC-0.2** `Dolabım`, `Kombinler`, `Keşfet`, `Profil` ve `Giriş` ekranlarında `PastelBackdrop` ince deseni taşma olmadan çizilir.
- **AC-0.3** `docs/` dokümanları, `DeveloperDocs.md` ve Flutter kodu arasında renk/navigasyon tutarsızlığı kalmaz.
- **AC-0.4** `flutter analyze` sıfır uyarı, `flutter test` %100 geçer.

## Kapsam Dışı
- Koyu tema (Dark Mode) varyantı ve animasyonlu arka plan parçacıkları.

## Çıktılar
`lib/core/theme/app_theme.dart`, `lib/core/widgets/pastel_backdrop.dart`, `lib/core/widgets/app_empty_view.dart`, `lib/core/widgets/whering_bottom_nav.dart`, `lib/core/widgets/app_network_image.dart`, `lib/features/wardrobe/presentation/screens/wardrobe_screen.dart`, `lib/features/outfits/presentation/screens/studio_screen.dart`, `lib/features/discover/presentation/screens/discover_screen.dart`, `lib/features/admin_analytics/presentation/screens/profile_notifications_screen.dart`, `lib/features/auth/presentation/screens/login_screen.dart`
