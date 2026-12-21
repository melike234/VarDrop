# Modül 5 — Çekirdek Tanım ve Veri Modelleri (`05-style-assistant/core.md`)

## 1. Modül Amacı

Bu modül iki temel özelliği sade, hızlı ve tamamen ücretsiz/deterministik bir yapıyla sunar:
1. **Renk Uyumu Motoru (*Color Swatches* & Dolap Eşleştirme):** Kullanıcı dolabından bir kıyafet seçtiğinde renk teorisi katalog kurallarına (`ColorModel.compatibleColorIds`) göre uyumlu renk paleti çiplerini gösterir, dolaptaki tamamlayıcı katman parçalarını listeler ve tek dokunuşla uyumlu kombin oluşturur.
2. **Stil Danışmanına Sor / Stil Taleplerim (**1 Soru + 1 Yanıt**):** Kullanıcı dolabından bir parçayı (opsiyonel) ve gideceği yeri seçerek kısa bir stil sorusu gönderir; `stylist` rolündeki danışmanların yanıtladığı taleplerini takip eder.

---

## 2. Kullanılan Cloud Firestore Koleksiyonları

- **`style_requests`:** Stil soruları ve danışman yanıtları (`userId`, `userName`, `wardrobeItemId`, `itemImageUrl`, `occasionId`, `question`, `status` (`open` | `answered`), `stylistId`, `stylistName`, `answer`, `recommendedColorIds`, `createdAt`, `answeredAt`).
- **`colors` & `wardrobe_items`:** Renk uyumu paleti ve dolap içi tamamlayıcı parça eşleştirmesi.

---

## 3. Dart Veri Modeli (`lib/features/style_assistant/models/style_request_model.dart`)

- `StyleRequestModel` (`fromFirestore`, `toCreateFirestoreMap`, `isAnswered`).
