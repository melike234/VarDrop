// [FOTOĞRAF YÜKLEME SERVİSİ] — Kıyafet ve kombin fotoğraflarını Cloudinary'ye yükler.
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:vardrop/core/constants/app_config.dart';

/// Cloudinary Unsigned Upload sonucu.
class CloudinaryUploadResult {
  const CloudinaryUploadResult({
    required this.secureUrl,
    required this.publicId,
  });

  final String secureUrl;
  final String publicId;
}

/// Kartsız ücretsiz Cloudinary fotoğraf yükleme servisi.
/// `XFile.readAsBytes()` kullandığı için Android, iOS ve Web (Chrome) üzerinde ortak çalışır.
class CloudinaryService {
  CloudinaryService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  bool get isConfigured =>
      AppConfig.cloudinaryCloudName != 'YOUR_CLOUDINARY_CLOUD_NAME' &&
      AppConfig.cloudinaryUploadPreset != 'YOUR_UNSIGNED_UPLOAD_PRESET' &&
      AppConfig.cloudinaryCloudName.trim().isNotEmpty &&
      AppConfig.cloudinaryUploadPreset.trim().isNotEmpty;

  Future<CloudinaryUploadResult> uploadImage(XFile file) async {
    if (!isConfigured) {
      throw const CloudinaryNotConfiguredException();
    }

    final bytes = await file.readAsBytes();
    final uri = Uri.parse(AppConfig.cloudinaryUploadUrl);
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
      ..fields['folder'] = 'vardrop'
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: file.name.isEmpty ? 'wardrobe_item.jpg' : file.name,
        ),
      );

    final streamed = await _client
        .send(request)
        .timeout(const Duration(seconds: 25));
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Fotoğraf yüklenemedi (HTTP ${response.statusCode}). Lütfen tekrar deneyin.',
      );
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final secureUrl = body['secure_url'] as String?;
    final publicId = body['public_id'] as String?;
    if (secureUrl == null || secureUrl.isEmpty) {
      throw Exception('Sunucudan geçerli görsel adresi alınamadı.');
    }

    return CloudinaryUploadResult(
      secureUrl: secureUrl,
      publicId: publicId ?? '',
    );
  }
}

class CloudinaryNotConfiguredException implements Exception {
  const CloudinaryNotConfiguredException();

  @override
  String toString() =>
      'Cloudinary ayarları (cloudName / uploadPreset) henüz girilmedi. Görsel URL\'si veya hazır örnek görsel seçebilirsiniz.';
}
