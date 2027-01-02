// [HAVA DURUMU SERVİSİ] — Open-Meteo üzerinden canlı sıcaklık ve yağış bilgisi çeker.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:vardrop/core/constants/app_config.dart';
import 'package:vardrop/models/catalog_models.dart';

/// Anlık hava durumu özeti ve kombin katman/mevsim önerisi.
class WeatherSnapshot {
  const WeatherSnapshot({
    required this.cityName,
    required this.temperatureC,
    required this.weatherCode,
    this.isFallback = false,
    this.presetKey,
  });

  final String cityName;
  final double temperatureC;
  final int weatherCode;
  final bool isFallback;
  final String? presetKey;

  bool get isRainyOrSnowy => weatherCode >= 51;

  bool get needsOuterwear => temperatureC < 17 || isRainyOrSnowy;

  String get recommendedSeason {
    if (temperatureC >= 23) return AppSeasons.summer;
    if (temperatureC >= 16) return AppSeasons.spring;
    if (temperatureC >= 10) return AppSeasons.autumn;
    return AppSeasons.winter;
  }

  String get conditionLabel {
    if (weatherCode == 0) return 'Açık & Güneşli';
    if (weatherCode <= 3) return 'Parçalı Bulutlu';
    if (weatherCode <= 48) return 'Puslu / Sisli';
    if (weatherCode <= 67) return 'Yağmurlu';
    if (weatherCode <= 77) return 'Karlı';
    if (weatherCode <= 82) return 'Sağanak Yağışlı';
    return 'Fırtınalı';
  }

  IconData get iconData {
    if (weatherCode == 0) return Icons.wb_sunny_outlined;
    if (weatherCode <= 3) return Icons.wb_cloudy_outlined;
    if (weatherCode <= 48) return Icons.cloud_outlined;
    if (weatherCode <= 67 || (weatherCode >= 80 && weatherCode <= 82)) {
      return Icons.umbrella_outlined;
    }
    if (weatherCode <= 77) return Icons.ac_unit_rounded;
    return Icons.thunderstorm_outlined;
  }

  String get badgeText => '${temperatureC.round()}°C | $cityName';

  /// Hava durumu ve sıcaklığa göre günlük Türkçe giyim notu.
  String get stylingNote {
    if (weatherCode >= 68 && weatherCode <= 77) {
      return 'Bugün kar yağışlı ve soğuk; kalın bir kaban, sıcak tutacak triko ve kaymaz tabanlı bot tercih etmeyi unutma.';
    }
    if (weatherCode >= 83) {
      return 'Bugün fırtınalı ve rüzgarlı; rüzgar geçirmeyen bir dış giyim ve kapalı bir ayakkabı seçmen iyi olur.';
    }
    if (isRainyOrSnowy) {
      return 'Bugün yağış görünüyor; su geçirmez bir trençkot veya ceket ve kapalı ayakkabı tercih etmeyi unutma.';
    }
    if (temperatureC < 10) {
      return 'Bugün hava oldukça soğuk; kalın bir kaban veya mont ile katmanlı giyinmeyi unutma.';
    }
    if (temperatureC < 17) {
      return 'Bugün hava serin ve bulutlu; üzerine en azından bir ceket veya hırka almayı unutma.';
    }
    if (temperatureC < 23) {
      return 'Bugün hava ılık ve dengeli; tek kat rahat giyinebilir, akşam serinliği için ince bir ceket alabilirsin.';
    }
    return 'Bugün hava oldukça sıcak; ince, nefes alan kumaşlar ve açık tonlar tercih etmen çok rahat ettirir.';
  }
}

/// Manuel hava durumu seçenekleri (ağ kesintisinde veya başka bir gün planlarken kullanılır).
class WeatherPreset {
  const WeatherPreset({
    required this.key,
    required this.label,
    required this.temperatureC,
    required this.weatherCode,
  });

  final String key;
  final String label;
  final double temperatureC;
  final int weatherCode;

  static const List<WeatherPreset> all = [
    WeatherPreset(
      key: 'hot',
      label: 'Sıcak (26°C)',
      temperatureC: 26,
      weatherCode: 0,
    ),
    WeatherPreset(
      key: 'mild',
      label: 'Ilık (19°C)',
      temperatureC: 19,
      weatherCode: 2,
    ),
    WeatherPreset(
      key: 'cool',
      label: 'Serin (13°C)',
      temperatureC: 13,
      weatherCode: 3,
    ),
    WeatherPreset(
      key: 'rainy',
      label: 'Yağmurlu (12°C)',
      temperatureC: 12,
      weatherCode: 61,
    ),
    WeatherPreset(
      key: 'cold',
      label: 'Soğuk (6°C)',
      temperatureC: 6,
      weatherCode: 3,
    ),
  ];
}

/// Otomatik konum algılama sonucu.
class DetectedLocation {
  const DetectedLocation({
    required this.cityName,
    required this.latitude,
    required this.longitude,
  });

  final String cityName;
  final double latitude;
  final double longitude;
}

/// Ücretsiz, API anahtarsız otomatik konum + Open-Meteo hava durumu servisi.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// IP tabanlı ücretsiz konum servisi (GeoJS) ile şehir ve koordinat algılar.
  Future<DetectedLocation?> detectCurrentLocation() async {
    try {
      final uri = Uri.parse('https://get.geojs.io/v1/ip/geo.json');
      final response =
          await _client.get(uri).timeout(AppConfig.networkTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = utf8.decode(response.bodyBytes);
        final data = jsonDecode(decoded) as Map<String, dynamic>;
        final lat = double.tryParse('${data['latitude'] ?? ''}');
        final lon = double.tryParse('${data['longitude'] ?? ''}');
        final rawCity = (data['city'] as String?)?.trim() ?? '';
        final rawRegion = (data['region'] as String?)
                ?.replaceAll(' Province', '')
                .trim() ??
            '';
        final cityName = rawCity.isNotEmpty ? rawCity : rawRegion;

        if (lat != null && lon != null && cityName.isNotEmpty) {
          return DetectedLocation(
            cityName: cityName,
            latitude: lat,
            longitude: lon,
          );
        }
      }
    } catch (_) {
      // Ağ hatasında profildeki kayıtlı şehre düşülür.
    }
    return null;
  }

  /// Önce konumu otomatik algılar (başarısızsa yedek şehri kullanır), ardından canlı hava durumunu çeker.
  Future<WeatherSnapshot> fetchAutoWeather({
    required String fallbackCityName,
    required double fallbackLatitude,
    required double fallbackLongitude,
  }) async {
    final detected = await detectCurrentLocation();
    return fetchCurrentWeather(
      cityName: detected?.cityName ?? fallbackCityName,
      latitude: detected?.latitude ?? fallbackLatitude,
      longitude: detected?.longitude ?? fallbackLongitude,
    );
  }

  Future<WeatherSnapshot> fetchCurrentWeather({
    required String cityName,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final uri = Uri.parse(
        '${AppConfig.openMeteoBaseUrl}'
        '?latitude=$latitude&longitude=$longitude'
        '&current=temperature_2m,weather_code',
      );
      final response =
          await _client.get(uri).timeout(AppConfig.networkTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final current = data['current'] as Map<String, dynamic>?;
        if (current != null) {
          final temp = (current['temperature_2m'] as num?)?.toDouble() ?? 18.0;
          final code = (current['weather_code'] as num?)?.toInt() ?? 2;
          return WeatherSnapshot(
            cityName: cityName,
            temperatureC: temp,
            weatherCode: code,
          );
        }
      }
    } catch (_) {
      // Ağ hatasında ekranı kilitlemek yerine varsayılan ılık hava durumuna düşer.
    }

    return WeatherSnapshot(
      cityName: cityName,
      temperatureC: 18,
      weatherCode: 2,
      isFallback: true,
      presetKey: 'mild',
    );
  }
}
