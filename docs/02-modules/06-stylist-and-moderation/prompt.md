# Modül 6 — Uygulama Promptu (`06-stylist-and-moderation/prompt.md`)

**Amaç:** `stylist` rolü için parçalı Lookbook yayınlama ve stil talebi yanıtlama stüdyosu ile `moderator` rolü için onay kuyruğu ve şikayet inceleme panelini geliştirmek.

**Bağlam:** `docs/00-master-prompt.md`, `docs/01-core/*` (özellikle `04-auth-and-roles.md`) ile bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md`.

## Promptlar

### P-6.1 – Moderasyon Modeli, Deposu ve RBAC Kontratı
```text
`ContentReportModel`, `ModerationRepository` ve `ModerationProvider` sınıflarını oluştur; Stylist gönderileri `status: 'pending'`, Admin gönderileri `status: 'approved'` başlasın ve moderatör güncellemeleri `firestore.rules` alan kısıtına (`['status', 'moderationNote', 'updatedAt']`) tam uysun.
```

### P-6.2 – Stylist Stüdyosu ve Moderatör Paneli Ekranları
```text
`StylistStudioScreen`, `CreateLookbookSheet`, `ModeratorPanelScreen` ve `test/moderation_rules_contract_test.dart` testlerini uygula.
```

## Kabul Kriterleri

- [x] **AC-6.1** `flutter analyze` 0 hata ile geçer.
- [x] **AC-6.2** Stylist gönderilerinin `pending`, Admin gönderilerinin `approved` oluşması kontrat testi (`test/moderation_rules_contract_test.dart`) `flutter test` ile geçer.
- [x] **AC-6.3** Moderatör güncellemesi `firestore.rules` üzerindeki alan kısıtına bire bir uyar ve onaylanan/yanıtlanan işlemler ilgili kullanıcıya bildirim üretir.

## Kapsam Dışı
- Otomatik yapay zekâ içerik moderasyonu (NSFW tarama).

## Çıktılar
`lib/models/{content_report_model,stylist_studio_catalog}.dart`, `lib/repositories/moderation_repository.dart`, `lib/providers/moderation_provider.dart`, `lib/screens/{stylist_studio,moderator_panel}_screen.dart`, `lib/widgets/create_lookbook_sheet.dart`, `test/moderation_rules_contract_test.dart`
