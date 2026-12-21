# Modül 3 — Çekirdek Tanım ve Veri Modelleri (`03-outfit-studio-and-planner/core.md`)

## 1. Modül Amacı

Bu modül, kullanıcının dolabındaki aktif parçalardan **3 temel akışla** kombin üretmesini ve planlamasını sağlar:
1. **"Bugün Ne Giysem?" (Hava Durumu + Gidilecek Yer):** Open-Meteo anlık sıcaklık/hava kodu ve gidilecek yer (*Ofis, Okul, Davet, Spor, Günlük, Akşam Yemeği*) seçimine göre dolaptan kaydırılabilir kombin önerisi üretme (`👍 / 👎` + `#C8FF00` Kaydet / Takvime Ekle).
2. ***Dress Me* Swipe Kombin Stüdyosu:** Whering tarzı 3 katmanlı (Üst/Dış Giyim, Alt, Ayakkabı) yatay kaydırma, parçayı **Sabitleme (Pin)** ve siyah **Zar (`Karıştır`)** ile yeni kombinler türetip kaydetme.
3. **Haftalık Hızlı Şerit & Aylık Kombin Takvimi:** 7 günlük hızlı şerit (`#C8FF00` seçili gün) + aylık 7 sütunlu takvim üzerinde kombin planlama, *"Giyildi İşaretle"* (`wear_logs` + `wearCount` güncelleme) ve üst barda bavul (**Valiz / Seyahat**) kısayolu.

---

## 2. Kullanılan Cloud Firestore Koleksiyonları ve Servisler

- **`outfits`:** Kullanıcının oluşturduğu veya öneriden kaydettiği kombinler (`userId`, `name`, `itemIds`, `occasionId`, `season`, `source`, `coverImageUrl`, `isFavorite`, `wearCount`, `createdAt`, `updatedAt`).
- **`outfit_schedules`:** Takvime planlanan kombinler (`userId`, `dateKey` (`YYYY-MM-DD`), `outfitId`, `outfitName`, `coverImageUrl`, `note`, `isWorn`, `createdAt`).
- **`wardrobe_items` & `wear_logs`:** Aktif kıyafetlerin okunması ve takvimde *"Giyildi İşaretle"* yapıldığında kombini ve içindeki tüm parçaların `wearCount` sayacını atomik artırma.
- **Open-Meteo API (`WeatherService`):** Kullanıcının şehir koordinatlarıyla (`cityLat`, `cityLon`) ücretsiz, API anahtarsız anlık sıcaklık (`temperature_2m`) ve hava durumu kodu (`weather_code`) okuma + 8 sn timeout sonrası manuel hava durumu seçimine düşme (*Fallback*).

---

## 3. Dart Veri Modelleri

- **`WeatherSnapshot`** (`lib/core/services/weather_service.dart`): `temperatureC`, `weatherCode`, `conditionLabel`, `recommendedSeason`, `needsOuterwear`, `isFallback`.
- **`OutfitModel`** (`lib/features/outfits/models/outfit_model.dart`): `fromFirestore`, `fromMap`, `toCreateFirestoreMap`, `copyWith`.
- **`OutfitScheduleModel`** (`lib/features/outfits/models/outfit_schedule_model.dart`): `fromFirestore`, `fromMap`, `toCreateFirestoreMap`, `copyWith`.
