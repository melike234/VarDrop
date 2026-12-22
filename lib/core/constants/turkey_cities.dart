// [TÜRKİYE ŞEHİRLERİ] — Hava durumu önerisi için 81 ilin koordinat listesi.
/// Open-Meteo hava durumu sorguları için hazır Türkiye şehir koordinatları.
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

  static const List<TurkeyCity> all = [
    defaultCity,
    TurkeyCity(name: 'Ankara', lat: 39.9334, lon: 32.8597),
    TurkeyCity(name: 'İzmir', lat: 38.4237, lon: 27.1428),
    TurkeyCity(name: 'Bursa', lat: 40.1885, lon: 29.0610),
    TurkeyCity(name: 'Antalya', lat: 36.8969, lon: 30.7133),
    TurkeyCity(name: 'Adana', lat: 37.0000, lon: 35.3213),
    TurkeyCity(name: 'Konya', lat: 37.8746, lon: 32.4932),
    TurkeyCity(name: 'Eskişehir', lat: 39.7767, lon: 30.5206),
    TurkeyCity(name: 'Trabzon', lat: 41.0027, lon: 39.7168),
    TurkeyCity(name: 'Gaziantep', lat: 37.0662, lon: 37.3833),
    TurkeyCity(name: 'Kayseri', lat: 38.7312, lon: 35.4787),
    TurkeyCity(name: 'Samsun', lat: 41.2867, lon: 36.3300),
  ];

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
