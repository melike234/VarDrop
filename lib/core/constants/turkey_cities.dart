// [TÜRKİYE ŞEHİRLERİ] — Hava durumu önerisi için 81 ilin alfabetik koordinat listesi.
/// Open-Meteo hava durumu sorguları için Türkiye'nin 81 il koordinatları.
class TurkeyCity {
  const TurkeyCity({
    required this.name,
    required this.lat,
    required this.lon,
  });

  final String name;
  final double lat;
  final double lon;
}

class TurkeyCities {
  const TurkeyCities._();

  static const TurkeyCity defaultCity = TurkeyCity(
    name: 'İstanbul',
    lat: 41.0082,
    lon: 28.9784,
  );

  /// Türkiye'nin 81 ili (alfabetik sıra).
  static const List<TurkeyCity> all = [
    TurkeyCity(name: 'Adana', lat: 37.0000, lon: 35.3213),
    TurkeyCity(name: 'Adıyaman', lat: 37.7648, lon: 38.2786),
    TurkeyCity(name: 'Afyonkarahisar', lat: 38.7507, lon: 30.5567),
    TurkeyCity(name: 'Ağrı', lat: 39.7191, lon: 43.0503),
    TurkeyCity(name: 'Aksaray', lat: 38.3687, lon: 34.0370),
    TurkeyCity(name: 'Amasya', lat: 40.6499, lon: 35.8353),
    TurkeyCity(name: 'Ankara', lat: 39.9334, lon: 32.8597),
    TurkeyCity(name: 'Antalya', lat: 36.8969, lon: 30.7133),
    TurkeyCity(name: 'Ardahan', lat: 41.1105, lon: 42.7022),
    TurkeyCity(name: 'Artvin', lat: 41.1828, lon: 41.8183),
    TurkeyCity(name: 'Aydın', lat: 37.8560, lon: 27.8416),
    TurkeyCity(name: 'Balıkesir', lat: 39.6484, lon: 27.8826),
    TurkeyCity(name: 'Bartın', lat: 41.6344, lon: 32.3375),
    TurkeyCity(name: 'Batman', lat: 37.8812, lon: 41.1351),
    TurkeyCity(name: 'Bayburt', lat: 40.2552, lon: 40.2249),
    TurkeyCity(name: 'Bilecik', lat: 40.1451, lon: 29.9799),
    TurkeyCity(name: 'Bingöl', lat: 38.8854, lon: 40.4983),
    TurkeyCity(name: 'Bitlis', lat: 38.4006, lon: 42.1095),
    TurkeyCity(name: 'Bolu', lat: 40.7350, lon: 31.6061),
    TurkeyCity(name: 'Burdur', lat: 37.7203, lon: 30.2908),
    TurkeyCity(name: 'Bursa', lat: 40.1885, lon: 29.0610),
    TurkeyCity(name: 'Çanakkale', lat: 40.1553, lon: 26.4142),
    TurkeyCity(name: 'Çankırı', lat: 40.6013, lon: 33.6134),
    TurkeyCity(name: 'Çorum', lat: 40.5506, lon: 34.9556),
    TurkeyCity(name: 'Denizli', lat: 37.7765, lon: 29.0864),
    TurkeyCity(name: 'Diyarbakır', lat: 37.9144, lon: 40.2306),
    TurkeyCity(name: 'Düzce', lat: 40.8438, lon: 31.1565),
    TurkeyCity(name: 'Edirne', lat: 41.6818, lon: 26.5623),
    TurkeyCity(name: 'Elazığ', lat: 38.6810, lon: 39.2264),
    TurkeyCity(name: 'Erzincan', lat: 39.7500, lon: 39.5000),
    TurkeyCity(name: 'Erzurum', lat: 39.9043, lon: 41.2679),
    TurkeyCity(name: 'Eskişehir', lat: 39.7767, lon: 30.5206),
    TurkeyCity(name: 'Gaziantep', lat: 37.0662, lon: 37.3833),
    TurkeyCity(name: 'Giresun', lat: 40.9128, lon: 38.3895),
    TurkeyCity(name: 'Gümüşhane', lat: 40.4600, lon: 39.4814),
    TurkeyCity(name: 'Hakkari', lat: 37.5833, lon: 43.7333),
    TurkeyCity(name: 'Hatay', lat: 36.4018, lon: 36.3498),
    TurkeyCity(name: 'Iğdır', lat: 39.9167, lon: 44.0333),
    TurkeyCity(name: 'Isparta', lat: 37.7648, lon: 30.5566),
    defaultCity,
    TurkeyCity(name: 'İzmir', lat: 38.4237, lon: 27.1428),
    TurkeyCity(name: 'Kahramanmaraş', lat: 37.5858, lon: 36.9371),
    TurkeyCity(name: 'Karabük', lat: 41.2061, lon: 32.6204),
    TurkeyCity(name: 'Karaman', lat: 37.1759, lon: 33.2287),
    TurkeyCity(name: 'Kars', lat: 40.6167, lon: 43.1000),
    TurkeyCity(name: 'Kastamonu', lat: 41.3887, lon: 33.7827),
    TurkeyCity(name: 'Kayseri', lat: 38.7312, lon: 35.4787),
    TurkeyCity(name: 'Kırıkkale', lat: 39.8468, lon: 33.5153),
    TurkeyCity(name: 'Kırklareli', lat: 41.7333, lon: 27.2167),
    TurkeyCity(name: 'Kırşehir', lat: 39.1425, lon: 34.1709),
    TurkeyCity(name: 'Kilis', lat: 36.7184, lon: 37.1212),
    TurkeyCity(name: 'Kocaeli', lat: 40.8533, lon: 29.8815),
    TurkeyCity(name: 'Konya', lat: 37.8746, lon: 32.4932),
    TurkeyCity(name: 'Kütahya', lat: 39.4167, lon: 29.9833),
    TurkeyCity(name: 'Malatya', lat: 38.3552, lon: 38.3095),
    TurkeyCity(name: 'Manisa', lat: 38.6191, lon: 27.4289),
    TurkeyCity(name: 'Mardin', lat: 37.3212, lon: 40.7245),
    TurkeyCity(name: 'Mersin', lat: 36.8121, lon: 34.6415),
    TurkeyCity(name: 'Muğla', lat: 37.2153, lon: 28.3636),
    TurkeyCity(name: 'Muş', lat: 38.7432, lon: 41.5064),
    TurkeyCity(name: 'Nevşehir', lat: 38.6244, lon: 34.7239),
    TurkeyCity(name: 'Niğde', lat: 37.9667, lon: 34.6833),
    TurkeyCity(name: 'Ordu', lat: 40.9839, lon: 37.8764),
    TurkeyCity(name: 'Osmaniye', lat: 37.0742, lon: 36.2478),
    TurkeyCity(name: 'Rize', lat: 41.0201, lon: 40.5234),
    TurkeyCity(name: 'Sakarya', lat: 40.7569, lon: 30.3781),
    TurkeyCity(name: 'Samsun', lat: 41.2867, lon: 36.3300),
    TurkeyCity(name: 'Siirt', lat: 37.9333, lon: 41.9500),
    TurkeyCity(name: 'Sinop', lat: 42.0231, lon: 35.1531),
    TurkeyCity(name: 'Sivas', lat: 39.7477, lon: 37.0179),
    TurkeyCity(name: 'Şanlıurfa', lat: 37.1674, lon: 38.7955),
    TurkeyCity(name: 'Şırnak', lat: 37.5164, lon: 42.4611),
    TurkeyCity(name: 'Tekirdağ', lat: 40.9833, lon: 27.5167),
    TurkeyCity(name: 'Tokat', lat: 40.3167, lon: 36.5500),
    TurkeyCity(name: 'Trabzon', lat: 41.0027, lon: 39.7168),
    TurkeyCity(name: 'Tunceli', lat: 39.1079, lon: 39.5401),
    TurkeyCity(name: 'Uşak', lat: 38.6823, lon: 29.4082),
    TurkeyCity(name: 'Van', lat: 38.4891, lon: 43.4089),
    TurkeyCity(name: 'Yalova', lat: 40.6500, lon: 29.2667),
    TurkeyCity(name: 'Yozgat', lat: 39.8181, lon: 34.8147),
    TurkeyCity(name: 'Zonguldak', lat: 41.4564, lon: 31.7987),
  ];

  /// Türkçe karakter toleranslı arama için metni normalize eder.
  static String normalizeForSearch(String input) {
    return input
        .replaceAll('İ', 'i')
        .replaceAll('I', 'i')
        .replaceAll('ı', 'i')
        .replaceAll('Ş', 's')
        .replaceAll('ş', 's')
        .replaceAll('Ğ', 'g')
        .replaceAll('ğ', 'g')
        .replaceAll('Ü', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('Ö', 'o')
        .replaceAll('ö', 'o')
        .replaceAll('Ç', 'c')
        .replaceAll('ç', 'c')
        .toLowerCase()
        .trim();
  }

  static const List<String> onboardingStyleTags = [
    'MİNİMALİST',
    'GÜNLÜK',
    'ŞIK',
    'SPOR',
    'SOKAK MODASI',
    'KLASİK',
    'BOHEM',
    'RAHAT',
  ];
}
