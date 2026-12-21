# Modül 6 — Uygulama Promptu (`06-stylist-and-moderation/prompt.md`)

## Görev

`pdd/00-master-prompt.md`, `pdd/01-core/*` ve bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md` dokümanlarına bire bir uyarak **Modül 6 (Stylist Stüdyosu ve Moderatör Paneli)** modülünü uygula.

## Üretilecek Dosyalar

1. `lib/features/moderation/models/content_report_model.dart`
2. `lib/features/moderation/data/moderation_repository.dart`
3. `lib/features/moderation/providers/moderation_provider.dart`
4. `lib/features/moderation/presentation/screens/stylist_studio_screen.dart`
5. `lib/features/moderation/presentation/widgets/create_lookbook_sheet.dart`
6. `lib/features/moderation/presentation/screens/moderator_panel_screen.dart`
7. `test/moderation_rules_contract_test.dart`

## Kabul Kriterleri

- [ ] `flutter analyze` 0 hata ile geçer.
- [ ] Stylist gönderilerinin `pending`, Admin gönderilerinin `approved` oluşması ve şikayet modeli testleri `flutter test` ile geçer.
- [ ] Moderatör güncellemesi `firestore.rules` üzerindeki `['status', 'moderationNote', 'updatedAt']` alan kısıtına bire bir uyar.
