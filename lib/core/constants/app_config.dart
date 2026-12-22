// [UYGULAMA AYARLARI] — Cloudinary fotoğraf yükleme ve Open-Meteo API sabitleri.
/// VarDrop harici servis sabitleri.
/// Cloudinary için yalnızca Unsigned Upload Preset kullanılır; api_secret istemcide tutulmaz.
class AppConfig {
  const AppConfig._();

  static const String appName = 'VarDrop';

  // Faz 3 Modül 2'de Cloudinary ücretsiz hesaptan alınan değerlerle güncellenir.
  static const String cloudinaryCloudName = 'YOUR_CLOUDINARY_CLOUD_NAME';
  static const String cloudinaryUploadPreset = 'YOUR_UNSIGNED_UPLOAD_PRESET';

  static String get cloudinaryUploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudinaryCloudName/image/upload';

  static const String openMeteoBaseUrl =
      'https://api.open-meteo.com/v1/forecast';
  static const Duration networkTimeout = Duration(seconds: 8);
}
