# Modül 3 — Uygulama Promptu (`03-outfit-studio-and-planner/prompt.md`)

**Amaç:** *"Gidilecek Yere Göre / Bugün Ne Giysem?"* (Open-Meteo hava durumu + ortam + renk uyumu), *Beni Giydir (Dress Me)* katmanlı kombin stüdyosu ve haftalık/aylık kombin takvimini geliştirmek.

**Bağlam:** `docs/00-master-prompt.md`, `docs/01-core/*` ile bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md`.

## Promptlar

### P-3.1 – Open-Meteo Hava Durumu Servisi ve Kombin Modelleri
```text
`WeatherService` (Open-Meteo anlık hava durumu + 8 sn timeout + manuel hava durumu fallback), `OutfitModel` ve `OutfitScheduleModel` sınıflarını geliştir.
```

### P-3.2 – Kombin Deposu ve Akıllı Öneri / Planlama Provider'ı
```text
`OutfitRepository` ve `OutfitProvider` (soğuk/yağışlı havada otomatik dış giyim ekleme, sıcak havada çıkarma, *Dress Me* sabitleme/karıştırma, atomik *"Giyildi İşaretle"*) sınıflarını yaz.
```

### P-3.3 – Kombinler Stüdyosu ve Haftalık/Aylık Takvim Ekranları
```text
`StudioScreen` (4 çizgili sekme: `Kayıtlılar` | `Öneri` | `Beni Giydir` | `Takvim`), `SavedOutfitsTab`, `TodaySuggestionTab`, `DressMeTab`, `CalendarScreen` ve `test/outfit_suggestion_test.dart` testlerini uygula.
```

## Kabul Kriterleri

- [x] **AC-3.1** `flutter analyze` 0 hata ile geçer.
- [x] **AC-3.2** Öneri motoru (soğuk/yağışlı vs sıcak hava dış giyim mantığı) birim testleri (`test/outfit_suggestion_test.dart`) `flutter test` ile geçer.
- [x] **AC-3.3** Open-Meteo çevrimdışı olsa dahi kullanıcı manuel hava durumu seçip kombin önerisi alabilir.
- [x] **AC-3.4** *Beni Giydir (Dress Me)* ekranında Sabitle (Pin), Zarla Karıştır ve Kombin Kaydetme canlı Firestore `outfits` koleksiyonuyla çalışır.
- [x] **AC-3.5** Haftalık şerit ve aylık takvimde kombin planlama (`outfit_schedules`) ve *"Giyildi İşaretle"* (`wear_logs` + `wearCount`) çalışır.

## Kapsam Dışı
- Serbest sürükle-döndür/büyüt kolaj canvas editörü.

## Çıktılar
`lib/services/weather_service.dart`, `lib/models/outfit*.dart`, `lib/repositories/outfit_repository.dart`, `lib/providers/outfit_provider.dart`, `lib/screens/{studio,calendar}_screen.dart`, `lib/widgets/{dress_me_tab,today_suggestion_tab,saved_outfits_tab,manual_outfit_picker_sheet,outfit_collage_preview}.dart`, `test/outfit_suggestion_test.dart`
