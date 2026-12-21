# Modül 5 — İş Mantığı ve Renk Uyumu Kuralları (`05-style-assistant/logic.md`)

## 1. Kural Tabanlı Renk Uyumu Motoru

*(Mimari Not: Modül 5 için harici ücretli/anahtarlı LLM yerine `colors` koleksiyonundaki `compatibleColorIds` renk teorisi matrisi ve katman tamamlama kuralları tercih edilmiştir; böylece sıfır API gecikmesi ve %100 çevrimdışı/tutarlı sonuç üretilir.)*

1. Kullanıcı dolabından bir ana parça (`anchorItem`) seçer.
2. Ana parçanın `colorId` değerine karşılık gelen `ColorModel.compatibleColorIds` listesi uyumlu renk paleti çipleri (*Color Swatches*) olarak çıkarılır.
3. Kullanıcının aktif dolabında:
   - Farklı bir katmanda (`item.slotType != anchorItem.slotType`) olan,
   - Rengi seçili uyumlu renk çipiyle (veya tüm uyumlu renklerle) eşleşen parçalar **"Dolabından Uyumlu Tamamlayıcılar"** olarak sıralanır.
4. Kullanıcı ana parça + seçtiği tamamlayıcı parçayla tek tıkla yeni bir kombin (`outfits`) kaydedebilir.

## 2. Stil Danışmanına Sor (1 Soru + 1 Yanıt)

- Soru metni en az 10, en fazla 300 karakter olmalıdır.
- Gönderildiğinde `status: 'open'` olarak kaydedilir; danışman yanıtladığında kart üzerinde yeşil **`Yanıtlandı`** rozeti, danışman adı, yanıt metni ve önerilen renk çipleri gösterilir.
