# Modül 7 — Uygulama Promptu (`07-admin-and-analytics/prompt.md`)

**Amaç:** Gardırop İstatistikleri (*Cost-Per-Wear*, kullanım oranı, halka grafik), Profil & Bildirim Merkezi ve Admin Rol/Katalog Yönetim Panelini geliştirmek.

**Bağlam:** `docs/00-master-prompt.md`, `docs/01-core/*` ile bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md`.

## Promptlar

### P-7.1 – Bildirim, Analitik Özet Modelleri ve Admin/Analitik Deposu
```text
`NotificationModel`, `WardrobeAnalyticsSummary` (kullanım oranı, toplam dolap değeri, ortalama CPW, en çok giyilen 3 parça ve hiç giyilmeyenler), `AdminAnalyticsRepository` ve `AdminAnalyticsProvider` sınıflarını oluştur.
```

### P-7.2 – Gardırop İstatistikleri ve Profil/Bildirim Ekranları
```text
`AnalyticsScreen` (`fl_chart` halka grafik, `Space Mono` metrikler) ve `ProfileNotificationsScreen` (`PastelBackdrop` üzerinde Bildirimler + Profil/Şehir/Stil ayarları) ekranlarını geliştir.
```

### P-7.3 – Admin Paneli ve Analitik Birim Testleri
```text
`AdminPanelScreen` (kullanıcı rol/aktiflik yönetimi, katalog CRUD, tek tıkla katalog/örnek Keşfet yükleyici, canlı sistem özeti) ve `test/analytics_summary_test.dart` testlerini uygula.
```

## Kabul Kriterleri

- [x] **AC-7.1** `flutter analyze` 0 hata ile geçer.
- [x] **AC-7.2** `WardrobeAnalyticsSummary` birim testleri (`test/analytics_summary_test.dart`) `flutter test` ile geçer.
- [x] **AC-7.3** Bildirim okuma/işaretleme, profil/şehir güncelleme ve Admin rol/katalog yönetimi canlı Firestore ile çalışır.

## Kapsam Dışı
- PDF/Excel rapor dışa aktarma.

## Çıktılar
`lib/models/{analytics_summary,notification_model}.dart`, `lib/repositories/admin_analytics_repository.dart`, `lib/providers/admin_analytics_provider.dart`, `lib/screens/{analytics,profile_notifications,admin_panel}_screen.dart`, `test/analytics_summary_test.dart`
