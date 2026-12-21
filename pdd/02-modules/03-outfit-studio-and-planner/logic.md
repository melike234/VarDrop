# Modül 3 — İş Mantığı, Öneri Motoru ve Takvim Kuralları (`03-outfit-studio-and-planner/logic.md`)

## 1. "Bugün Ne Giysem?" Kural Tabanlı Akıllı Öneri Algoritması

1. **Hava Durumu -> Mevsim & Katman Haritalaması:**
   - `>= 23°C`: `summer` (Yaz), dış giyim önerilmez.
   - `15°C – 22°C`: `spring` / `autumn` (Ilık), hafif dış giyim opsiyonel.
   - `< 15°C` veya yağışlı (`weatherCode >= 51`): `autumn` / `winter` (Serin/Soğuk), dış giyim (`outerwear`) katmanı varsa otomatik eklenir.
2. **Parça Uygunluk Puanlaması (`activeItems`, `isArchived == false`):**
   - Seçilen `occasionId` eşleşmesi: `+3` puan
   - Önerilen mevsim eşleşmesi: `+2` puan
   - Renk uyumu (`CatalogProvider` üzerindeki `compatibleColorIds` ile üst-alt uyumu): `+2` puan
   - Daha az giyilmiş parçalara hafif öncelik (`wearCount == 0` -> `+1` puan) ile dolaptaki unutulan parçalar da değerlendirilir.
3. **Varyasyon Üretimi (`👎 Başka Öner`):**
   - Kullanıcı `👎` (Başka Öner) butonuna bastığında alternatif üst/alt/ayakkabı permütasyonuna geçilir.

---

## 2. *Dress Me* Sabitleme (Pin) ve Zarla Karıştırma (`Shuffle`)

- Katmanlar: **Üst / Tek Parça**, **Alt** *(elbise seçili değilse)*, **Dış Giyim** *(opsiyonel 4. katman anahtarı)* ve **Ayakkabı**.
- Her katmanın sağ üstünde **Sabitle (`isPinned`)** durumu bulunur.
- **Zar (`Karıştır`)** butonuna basıldığında yalnızca `isPinned == false` olan katmanlar rastgele yeni bir parçaya kayar; sabitlenen parçalar korunur.
- Kombin kaydedilirken en az **2 parça** bulunması zorunludur.

---

## 3. Takvim Planlama ve Atomik "Giyildi İşaretle"

- Kullanıcı bir kombini seçilen `YYYY-MM-DD` gününe planladığında `outfit_schedules` kaydı açılır.
- Planlanan kombin **"Giyildi İşaretle"** yapıldığında tek `WriteBatch` ile:
  1. `outfit_schedules/{id}.isWorn = true`
  2. `outfits/{outfitId}.wearCount` `+1`
  3. Kombindeki tüm `wardrobe_items` belgelerinde `wearCount` `+1` ve `lastWornAt` güncellenir
  4. `wear_logs` koleksiyonuna yeni giyilme kaydı eklenir.
