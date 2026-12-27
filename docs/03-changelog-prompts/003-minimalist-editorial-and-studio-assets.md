# Changelog Prompt 003 — Minimalist Editoryal Tasarım, 62 Yerel Stüdyo Görseli, Türkçe Yerelleştirme ve Başlatma Düzeltmeleri

- **Tarih:** 2026-12-25
- **Kapsam:** `docs/01-core/05-ui-ux-design-system.md`, `docs/README.md`, `DeveloperDocs.md`, `pubspec.yaml`, `assets/wardrobe/women/*`, `assets/wardrobe/men/*`, `lib/app.dart`, `lib/main.dart`, `lib/core/theme/app_theme.dart`, `lib/core/utils/error_mapper.dart`, `lib/core/widgets/*`, `lib/features/auth/presentation/screens/login_screen.dart`, `lib/features/wardrobe/presentation/*`, `tool/seed_demo_data.mjs`, `test/pastel_theme_test.dart`

## Promptlar

### P-0.3 – Minimalist Editoryal Tema ve 62 Yerel Stüdyo Ürün Görseli
```text
AppColors ve AppTheme tanımlarını Minimalist Editoryal diline geçir:
- background / surfaceCard: #FFFFFF (saf beyaz), surfaceTile: #F4F4F4 (stüdyo grisi)
- inkPrimary / brandForest: #111111 (keskin siyah butonlar, FAB, ana metin), inkSecondary: #6B6B6B
- like / actionIndigo / error: #E50010 (editoryal imza kırmızısı), borderHairline: #E5E5E5
- Keskin 4–6dp köşe yuvarlaklıkları ve düz beyaz PastelBackdrop zemini.
- 39 kadın + 23 erkek kategorize edilmiş stüdyo ürün görselini assets/wardrobe/women/ ve
  assets/wardrobe/men/ altına paketle; AppNetworkImage içinde assets/ yollarını 0ms Image.asset
  ile, harici URL'leri CachedNetworkImage ile göster; tool/seed_demo_data.mjs ile 11 test
  kullanıcısını (kadın/erkek ayrı + boş dolap Melike hesabı) ve Keşfet gönderilerini canlı Firestore'a güncelle.
```

### P-0.4 – Türkçe Yerelleştirme, Firebase Başlatma Koruması ve Klavye/SSL UX Düzeltmeleri
```text
- pubspec.yaml içine flutter_localizations ekle ve lib/app.dart içinde Locale('tr', 'TR') ile
  GlobalMaterialLocalizations / GlobalWidgetsLocalizations / GlobalCupertinoLocalizations bağla.
- lib/main.dart içinde Firebase.initializeApp() için yapay timeout olmadan Firebase.apps.isEmpty
  koruması uygula (hot restart ve soğuk başlatmada firebaseReady=false düşmesini önle).
- lib/core/utils/error_mapper.dart içinde CertPathValidatorException / Trust anchor hatalarına
  açıklayıcı Türkçe SSL mesajı ekle.
- LoginScreen giriş aksiyonlarında ve WheringBottomNav sekme geçişlerinde açık sanal klavyeyi
  FocusManager.instance.primaryFocus?.unfocus() ile otomatik kapat.
```

## Kabul Kriterleri
- [x] **AC-0.5** Minimalist Editoryal token'ları ve 4 sekmeli alt menü `test/pastel_theme_test.dart` ile doğrulanır.
- [x] **AC-0.6** 62 yerel stüdyo görseli (1.4 MB) `AppNetworkImage` ile gecikmesiz (`0ms`) yüklenir ve 11 test kullanıcısı canlı Firestore'da güncel görsellerle çalışır.
- [x] **AC-0.7** Türkçe yerelleştirme (`Locale('tr', 'TR')`), giriş/sekme geçişinde klavye kapatma ve `Firebase.apps.isEmpty` koruması aktif çalışır.
- [x] **AC-0.8** `flutter analyze` sıfır uyarı, `flutter test` **25/25** geçer.

## Çıktılar
`assets/wardrobe/women/*`, `assets/wardrobe/men/*`, `pubspec.yaml`, `lib/app.dart`, `lib/main.dart`, `lib/core/theme/app_theme.dart`, `lib/core/utils/error_mapper.dart`, `lib/core/widgets/app_network_image.dart`, `lib/core/widgets/pastel_backdrop.dart`, `lib/core/widgets/app_empty_view.dart`, `lib/core/widgets/whering_bottom_nav.dart`, `lib/features/auth/presentation/screens/login_screen.dart`, `lib/features/wardrobe/presentation/screens/wardrobe_screen.dart`, `tool/seed_demo_data.mjs`, `test/pastel_theme_test.dart`
