# Modül 5 — Uygulama Promptu (`05-style-assistant/prompt.md`)

## Görev

`pdd/00-master-prompt.md`, `pdd/01-core/*` ve bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md` dokümanlarına bire bir uyarak **Modül 5 (Stil Asistanı, Renk Uyumu Motoru ve Stil Danışmanına Sor)** modülünü uygula.

## Üretilecek Dosyalar

1. `lib/features/style_assistant/models/style_request_model.dart`
2. `lib/features/style_assistant/data/style_request_repository.dart`
3. `lib/features/style_assistant/providers/style_assistant_provider.dart`
4. `lib/features/style_assistant/presentation/screens/style_assistant_screen.dart`
5. `lib/features/style_assistant/presentation/widgets/color_harmony_tab.dart`
6. `lib/features/style_assistant/presentation/widgets/style_requests_tab.dart`
7. `test/color_harmony_test.dart`

## Kabul Kriterleri

- [ ] `flutter analyze` 0 hata ile geçer.
- [ ] Renk uyumu ve tamamlayıcı katman eşleştirme testleri `flutter test` ile geçer.
- [ ] `style_requests` oluşturma, listeleme ve açık talebi silme canlı Firestore ile çalışır.
