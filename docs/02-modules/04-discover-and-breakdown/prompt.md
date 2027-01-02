# Modül 4 — Uygulama Promptu (`04-discover-and-breakdown/prompt.md`)

**Amaç:** Onaylı sosyal Keşfet akışı, *"Parçaları Gör"* çekmecesi, *"Dolabımda Benzeri Var mı?"* eşleştirme algoritması, `👎`/`⚠️` geri bildirimi, opsiyonel harici ürün linki ve `Beğendiklerim` galerisini geliştirmek.

**Bağlam:** `docs/00-master-prompt.md`, `docs/01-core/*` ile bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md`.

## Promptlar

### P-4.1 – Keşfet & Koleksiyon Modelleri ve Firestore Deposu
```text
`DiscoverPostModel`, `DiscoverPostItemModel`, `SavedCollectionModel` (`lookbook` | `packing_list`) ve `DiscoverRepository` (`post_likes/{uid}_{postId}`, `content_reports`, `saved_collections`, `saved_collection_items`) sınıflarını oluştur.
```

### P-4.2 – Dolap Eşleştirme Motoru ve Keşfet Provider'ı
```text
`DiscoverProvider` içinde *"Dolabımda Benzeri Var mı?"* (`exact` / `similar` / `none`) eşleştirme algoritmasını, beğeni, şikayet ve karma koleksiyon yönetimini yaz.
```

### P-4.3 – Keşfet, Beğendiklerim Galerisi ve Çekmeceler
```text
`DiscoverScreen` (`Beğendiklerim (N)` butonu, ortam filtreleri, `👎` / `⚠️` kart aksiyonları), `CollectionsScreen` (2 sütunlu `Beğendiklerim` galerisi + `Parçayı Ara`), `OutfitBreakdownSheet` ve `test/wardrobe_match_test.dart` testlerini uygula.
```

## Kabul Kriterleri

- [x] **AC-4.1** `flutter analyze` 0 hata ile geçer.
- [x] **AC-4.2** *"Dolabımda Benzeri Var mı?"* (`exact` / `similar` / `none`) eşleştirme testleri (`test/wardrobe_match_test.dart`) `flutter test` ile geçer.
- [x] **AC-4.3** Beğeni (`post_likes`), şikayet (`content_reports`), klasör/valiz oluşturma (`saved_collections`) ve karma öğe ekleme (`saved_collection_items`) canlı Firestore ile çalışır.

## Kapsam Dışı
- Uygulama içi e-ticaret sepeti veya ödeme altyapısı (yalnızca harici `url_launcher` linki).

## Çıktılar
`lib/models/discover_models.dart`, `lib/repositories/discover_repository.dart`, `lib/providers/discover_provider.dart`, `lib/screens/{discover,collections}_screen.dart`, `lib/widgets/{outfit_breakdown_sheet,save_to_collection_sheet}.dart`, `test/wardrobe_match_test.dart`
