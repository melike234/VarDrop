# Modül 7 — Uygulama Promptu (`07-admin-and-analytics/prompt.md`)

## Görev

`pdd/00-master-prompt.md`, `pdd/01-core/*` ve bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md` dokümanlarına bire bir uyarak **Modül 7 (Whering Gardırop İstatistikleri, Profil & Bildirim Merkezi ve Admin Paneli)** modülünü uygula.

## Üretilecek Dosyalar

1. `lib/features/admin_analytics/models/notification_model.dart`
2. `lib/features/admin_analytics/models/analytics_summary.dart`
3. `lib/features/admin_analytics/data/admin_analytics_repository.dart`
4. `lib/features/admin_analytics/providers/admin_analytics_provider.dart`
5. `lib/features/admin_analytics/presentation/screens/analytics_screen.dart`
6. `lib/features/admin_analytics/presentation/screens/profile_notifications_screen.dart`
7. `lib/features/admin_analytics/presentation/screens/admin_panel_screen.dart`
8. `test/analytics_summary_test.dart`

## Kabul Kriterleri

- [ ] `flutter analyze` 0 hata ile geçer.
- [ ] `WardrobeAnalyticsSummary` (kullanım oranı, toplam değer, ortalama CPW, en çok/hiç giyilmeyenler) birim testleri `flutter test` ile geçer.
- [ ] Bildirim okuma/işaretleme, profil/şehir güncelleme ve Admin rol/katalog yönetimi canlı Firestore ile çalışır.
