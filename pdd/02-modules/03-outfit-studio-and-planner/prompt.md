# Modül 3 — Uygulama Promptu (`03-outfit-studio-and-planner/prompt.md`)

## Görev

`pdd/00-master-prompt.md`, `pdd/01-core/*` ve bu klasördeki `core.md`, `roles.md`, `logic.md`, `screens.md` dokümanlarına bire bir uyarak **Modül 3 ("Bugün Ne Giysem?" Hava Durumu + Gidilecek Yer, *Dress Me* Kombin Stüdyosu ve Haftalık/Aylık Kombin Takvimi)** modülünü uygula.

## Üretilecek Dosyalar

1. `lib/core/services/weather_service.dart` (Open-Meteo + 8 sn timeout + manuel fallback)
2. `lib/features/outfits/models/outfit_model.dart`
3. `lib/features/outfits/models/outfit_schedule_model.dart`
4. `lib/features/outfits/data/outfit_repository.dart`
5. `lib/features/outfits/providers/outfit_provider.dart`
6. `lib/features/outfits/presentation/screens/studio_screen.dart` (*Dress Me* + *Bugün Ne Giysem?* + *Kombinlerim* sekmeleri)
7. `lib/features/outfits/presentation/widgets/dress_me_tab.dart`
8. `lib/features/outfits/presentation/widgets/today_suggestion_tab.dart`
9. `lib/features/outfits/presentation/screens/calendar_screen.dart`
10. `lib/core/router/app_router.dart` ve `lib/main.dart` bağlantıları
11. `test/outfit_suggestion_test.dart`

## Kabul Kriterleri

- [ ] `flutter analyze` 0 hata ile geçer.
- [ ] Öneri motoru (hava durumu + gidilecek yer + renk uyumu) ve `OutfitModel` birim testleri `flutter test` ile geçer.
- [ ] Open-Meteo çevrimdışı olsa dahi kullanıcı manuel hava durumu seçip kombin önerisi alabilir.
- [ ] *Dress Me* ekranında Sabitle (Pin), Zarla Karıştır ve Kombin Kaydetme canlı Firestore `outfits` koleksiyonuyla çalışır.
- [ ] Haftalık şerit ve aylık takvimde kombin planlama (`outfit_schedules`) ve *"Giyildi İşaretle"* (`wear_logs` + `wearCount`) çalışır.
