# Modül 5 — Uygulama Promptu (`05-style-assistant/prompt.md`)

**Amaç:** Renk teorisine dayalı Renk Uyumu Motoru (*Color Swatches*), dolaptan tamamlayıcı katman eşleştirme ve Stil Danışmanına Sor (`style_requests`) akışını geliştirmek.

**Bağlam:** `docs/00-master-prompt.md`, `docs/01-core/*` ile bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md`.

## Promptlar

### P-5.1 – Stil Talebi Modeli, Deposu ve Renk Uyumu Motoru
```text
`StyleRequestModel`, `StyleRequestRepository` ve `StyleAssistantProvider` (`colors.compatibleColorIds` matrisine göre uyumlu renk paleti çipleri ve farklı katman dolap eşleştirme) sınıflarını oluştur.
```

### P-5.2 – Stil Asistanı Ekranı ve Sekmeleri
```text
`StyleAssistantScreen`, `ColorHarmonyTab` (tek dokunuşla *"İkiliyi Kombin Yap"*), `StyleRequestsTab` (1 soru + 1 stylist yanıtı) ve `test/color_harmony_test.dart` testlerini uygula.
```

## Kabul Kriterleri

- [x] **AC-5.1** `flutter analyze` 0 hata ile geçer.
- [x] **AC-5.2** Renk uyumu çipleri ve farklı katman tamamlayıcı eşleştirme testleri (`test/color_harmony_test.dart`) `flutter test` ile geçer.
- [x] **AC-5.3** `style_requests` oluşturma, listeleme ve açık talebi silme canlı Firestore ile çalışır.

## Kapsam Dışı
- Çok mesajlı canlı sohbet (chat) oturumu.

## Çıktılar
`lib/models/style_request_model.dart`, `lib/repositories/style_request_repository.dart`, `lib/providers/style_assistant_provider.dart`, `lib/screens/style_assistant_screen.dart`, `lib/widgets/{color_harmony_tab,style_requests_tab}.dart`, `test/color_harmony_test.dart`
