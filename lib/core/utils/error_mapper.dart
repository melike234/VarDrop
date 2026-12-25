// [HATA ÇEVİRİCİ] — Teknik Firebase ve ağ hatalarını anlaşılır Türkçe mesajlara çevirir.
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase ve ağ hatalarını kullanıcı dostu Türkçe mesajlara çevirir.
class ErrorMapper {
  const ErrorMapper._();

  static String toTurkishMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'E-posta veya şifre hatalı. Lütfen kontrol edip tekrar deneyin.';
        case 'email-already-in-use':
          return 'Bu e-posta adresiyle kayıtlı bir hesap zaten var.';
        case 'weak-password':
          return 'Şifre çok zayıf. En az 6 karakterli daha güçlü bir şifre seçin.';
        case 'invalid-email':
          return 'E-posta formatı geçersiz.';
        case 'user-disabled':
          return 'Bu hesap devre dışı bırakılmış.';
        case 'network-request-failed':
          return 'İnternet bağlantısı kurulamadı. Bağlantınızı kontrol edin.';
        case 'too-many-requests':
          return 'Çok fazla deneme yaptınız. Lütfen biraz bekleyip tekrar deneyin.';
        default:
          final msg = error.message ?? '';
          if (msg.contains('CertPathValidatorException') ||
              msg.contains('Trust anchor')) {
            return 'Güvenli bağlantı (SSL) doğrulanamadı. Bilgisayardaki antivirüs HTTPS taramasını (örn. Avast Web Kalkanı) kapatıp tekrar deneyin.';
          }
          return 'Giriş işlemi sırasında bir hata oluştu (${error.code}).';
      }
    }

    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Bu işlem için yetkiniz bulunmuyor.';
        case 'unavailable':
          return 'Sunucuya şu an ulaşılamıyor. İnternet bağlantınızı kontrol edin.';
        case 'not-found':
          return 'Aranan kayıt bulunamadı.';
        default:
          return 'Veri işlemi sırasında bir hata oluştu. Lütfen tekrar deneyin.';
      }
    }

    return 'Beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.';
  }
}
