# Modül 7 — İş Mantığı ve Analitik Hesaplamalar (`07-admin-and-analytics/logic.md`)

## 1. Gardırop İstatistikleri (`WardrobeAnalyticsSummary`)

Aktif (`isArchived == false`) dolap parçaları ve `wear_logs` kayıtları üzerinden hesaplanır:
- **Kullanım Oranı (`usageRate`):** `(En az 1 kez giyilmiş parça sayısı) / (Toplam aktif parça sayısı)`.
- **Toplam Gardırop Değeri (`totalValue`):** Fiyatı (`price`) girilmiş aktif parçaların toplam `₺` tutarı.
- **Ortalama Giyim Başına Maliyet (`averageCostPerWear`):** Fiyatlı parçaların `costPerWear` ortalaması.
- **Kategori & Renk Dağılımı:** Her kategori ve renk grubundaki parça adedi (Whering halka grafiği segmentlerini besler).
- **En Çok Giyilenler (`mostWorn`):** `wearCount > 0` parçalar azalan sırayla ilk 3.
- **Hiç Giyilmeyenler (`unwornItems`):** `wearCount == 0` olan parçalar.

## 2. Admin İşlemleri

- **Rol Değiştirme:** Admin bir kullanıcının rolünü değiştirdiğinde `users/{uid}.role` güncellenir ve kullanıcıya `type: 'role_changed'` bildirimi gönderilir. *(Güvenlik koruması: Admin kendi hesabının admin yetkisini yanlışlıkla düşüremez veya kendini pasife alamaz.)*
- **Katalog & Demo Veri Yükleme:** Admin tek dokunuşla `categories`, `colors`, `occasions` kataloglarını ve onaylı örnek Lookbook gönderilerini (`discover_posts` + `discover_post_items`) canlı Firestore'a yazabilir.
