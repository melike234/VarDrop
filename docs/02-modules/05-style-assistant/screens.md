# Modül 5 — Ekranlar ve Tasarım Düzeni (`05-style-assistant/screens.md`)

**Stil Asistanı (`/assistant`)** ekranı, üstte 2 çizgili editoryal sekmeden oluşur:

## 1. Ekran 12 — Renk Uyumu ve Dolap Eşleştirici (Sekme 1)

- **Ana Parça Seçici:** Yatay kayan `#F4F4F4` dolap parçaları şeridi.
- **Uyumlu Renk Paleti (*Color Swatches*):** Seçilen parçanın rengiyle uyumlu dairesel renk çipleri (`Tümü` + uyumlu renk daireleri ve Türkçe renk adları).
- **Dolabından Tamamlayıcı Parçalar:** Seçilen renge ve tamamlayıcı katmana uyan dolap parçaları 2 sütunlu `#F4F4F4` kartlarda listelenir; karta dokunarak **`#111111` "Bu İkiliyi Kombin Kaydet"** aksiyonu tetiklenir.

## 2. Ekran 13 — Stil Danışmanına Sor & Taleplerim (Sekme 2)

- Üstte **`#111111` "+ Stil Danışmanına Sor"** butonu (Bottom Sheet form: opsiyonel dolap parçası seçimi, gidilecek yer seçimi ve kısa soru alanı).
- Altta kullanıcının kendi stil talepleri listesi:
  - `open` -> Sade beyaz **`Yanıt Bekliyor`** rozeti ve silme ikonu.
  - `answered` -> Yeşil **`Yanıtlandı`** rozeti, danışman adı, yanıt kutusu ve önerilen renk daireleri.
