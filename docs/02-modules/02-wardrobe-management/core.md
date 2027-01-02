# Modül 2 — Çekirdek Tanım ve Veri Modelleri (`02-wardrobe-management/core.md`)

## 1. Modül Amacı

Bu modül, kullanıcının kişisel **Dijital Gardırobunu** (CRUD) yönetmesini sağlar: kıyafet ekleme, düzenleme, silme, Cloudinary üzerinden fotoğraf yükleme, kategori/renk/mevsim/gidilecek yer filtreleme, arama, favorileme, **arşivleme (*Arşivlenenler*)**, **opsiyonel fiyat (`₺`) ile Giyim Başına Maliyet (Cost-Per-Wear)** ve *"Bugün Giydim"* giyilme geçmişi kaydı.

---

## 2. Kullanılan Cloud Firestore Koleksiyonları

- **`wardrobe_items`:** Kullanıcının tüm kıyafet parçaları (`userId`, `title`, `categoryId`, `slotType`, `colorId`, `seasons`, `occasionIds`, `brand`, `price`, `notes`, `imageUrl`, `imagePublicId`, `isFavorite`, `isArchived`, `wearCount`, `lastWornAt`, `createdAt`, `updatedAt`).
- **`wear_logs`:** *"Bugün Giydim"* aksiyonuyla oluşturulan günlük giyilme kayıtları (`userId`, `wardrobeItemIds`, `wornDate`, `createdAt`).
- **`categories`, `colors`, `occasions`:** Sistem katalogları (`CatalogProvider` tarafından canlı okunur; veritabanı boşsa varsayılan Türkçe başlangıç kataloğuyla sorunsuz çalışır).

---

## 3. Dart Veri Modelleri

- **`WardrobeItemModel`** (`lib/models/wardrobe_item_model.dart`):
  - `fromFirestore`, `fromMap`, `toFirestore`, `copyWith`
  - `double? get costPerWear`: Fiyat girilmiş ve `wearCount > 0` ise `price! / wearCount` döndürür.
- **`CategoryModel`, `ColorModel`, `OccasionModel`** (`lib/models/catalog_models.dart`).

---

## 4. Veri Katmanı ve Harici Servisler

- **`WardrobeRepository`** (`lib/repositories/wardrobe_repository.dart`): `wardrobe_items` CRUD ve `WriteBatch` ile atomik *"Bugün Giydim"* (`wearCount + 1`, `lastWornAt` + `wear_logs` ekleme).
- **`CatalogRepository`** (`lib/repositories/catalog_repository.dart`): `categories`, `colors`, `occasions` okuma ve güvenli Türkçe varsayılan katalog desteği.
- **`CloudinaryService`** (`lib/services/cloudinary_service.dart`): Unsigned Upload Preset ile `maxWidth: 720`, `imageQuality: 78` fotoğraf yükleme (`api_secret` istemcide bulunmaz; Cloudinary yapılandırılmamışsa `data:image/jpeg;base64,...` fallback destekler).
