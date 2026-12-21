# Modül 5 — Ekranlar ve Whering Tasarım Düzeni (`05-style-assistant/screens.md`)

Alt menüdeki 3. sekme olan **Stil (`/assistant`)** ekranı, üstte 2 çizgili Whering sekmesinden oluşur:

## 1. Ekran 12 — Renk Uyumu ve Dolap Eşleştirici (Sekme 1)

- **Ana Parça Seçici:** Yatay kayan `#F5F5F5` dolap parçaları şeridi.
- **Uyumlu Renk Paleti (*Color Swatches*):** Seçilen parçanın rengiyle uyumlu dairesel renk çipleri (`Tümü` + uyumlu renk daireleri ve Türkçe renk adları).
- **Dolabından Tamamlayıcı Parçalar:** Seçilen renge ve tamamlayıcı katmana uyan dolap parçaları 2 sütunlu `#F5F5F5` kartlarda listelenir; karta dokunarak **`#C8FF00` "Bu İkiliyi Kombin Kaydet"** aksiyonu tetiklenir.

## 2. Ekran 13 — Stil Danışmanına Sor & Taleplerim (Sekme 2)

- Üstte **`#C8FF00` "+ Stil Danışmanına Sor"** butonu (Bottom Sheet form: opsiyonel dolap parçası seçimi, gidilecek yer seçimi ve kısa soru alanı).
- Altta kullanıcının kendi stil talepleri listesi:
  - `open` -> Lavanta **`Yanıt Bekliyor`** rozeti ve silme ikonu.
  - `answered` -> Yeşil **`Yanıtlandı`** rozeti, danışman adı, yanıt kutusu ve önerilen renk daireleri.
