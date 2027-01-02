# Modül 2 — Uygulama Promptu (`02-wardrobe-management/prompt.md`)

**Amaç:** İnteraktif Dijital Gardırop CRUD, 3/2 sütunlu `Dolabım` ekranı, Cloudinary görsel yükleme, Arşivlenenler ve Giyim Başına Maliyet (*Cost-Per-Wear*) özelliklerini geliştirmek.

**Bağlam:** `docs/00-master-prompt.md`, `docs/01-core/*` ile bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md`.

## Promptlar

### P-2.1 – Görsel Servisi, Katalog ve Gardırop Veri Modelleri
```text
`CloudinaryService` (Unsigned Upload Preset), `AppNetworkImage` (#F0F0F0 gri shimmer placeholder), `CatalogModels` (`DefaultCatalogs`) ve `WardrobeItemModel` (`costPerWear`, `isArchived`) sınıflarını oluştur.
```

### P-2.2 – Gardırop & Katalog Repository ve Provider Katmanı
```text
`CatalogRepository`, `WardrobeRepository` (atomik *"Bugün Giydim"* `wear_logs` + `wearCount`), `CatalogProvider` ve `WardrobeProvider` (arama, kategori, mevsim, ortam, favori filtreleme) sınıflarını yaz.
```

### P-2.3 – Dolabım, Ekleme/Düzenleme ve Detay Ekranları
```text
`WardrobeScreen` (`VARDROP` + canlı hava durumu + `İstatistiklerim` / `Stil` / `Takvim` tek satır üst bar, 3/2 sütun seçici, çoklu filtre, `Arşivlenenler`, keskin siyah `+` FAB), `WardrobeItemFormScreen`, `WardrobeItemDetailScreen` ve `test/wardrobe_item_model_test.dart` birim testlerini uygula.
```

## Kabul Kriterleri

- [x] **AC-2.1** `flutter analyze` 0 hata ile geçer.
- [x] **AC-2.2** `WardrobeItemModel` (Cost-Per-Wear dâhil) ve filtreleme testleri (`test/wardrobe_item_model_test.dart`) `flutter test` ile geçer.
- [x] **AC-2.3** Kıyafet ekleme, düzenleme, silme, favorileme, arşivleme ve *"Bugün Giydim"* (`wear_logs` + `wearCount`) canlı Cloud Firestore ile çalışır.
- [x] **AC-2.4** Loading / Error (Tekrar Dene) / Empty durumları ve taşmasız responsive düzen tüm 3 ekranda eksiksizdir.

## Kapsam Dışı
- Yapay zekâ tabanlı otomatik arka plan silme (AI Cutout).

## Çıktılar
`lib/services/cloudinary_service.dart`, `lib/widgets/app_network_image.dart`, `lib/models/{catalog_models,wardrobe_item_model}.dart`, `lib/repositories/{catalog,wardrobe}_repository.dart`, `lib/providers/{catalog,wardrobe}_provider.dart`, `lib/screens/wardrobe*.dart`, `lib/widgets/wardrobe*.dart`, `test/wardrobe_item_model_test.dart`
