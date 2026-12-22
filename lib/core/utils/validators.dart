// [FORM DOĞRULAYICI] — E-posta, şifre ve zorunlu alan giriş kontrolleri.
/// Form doğrulama yardımcıları (%100 Türkçe hata mesajları).
class Validators {
  const Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[\w\.\-\+]+@([\w\-]+\.)+[\w\-]{2,}$',
  );

  static String? displayName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty || trimmed.length < 2) {
      return 'Lütfen adınızı ve soyadınızı girin.';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty || !_emailRegex.hasMatch(trimmed)) {
      return 'Geçerli bir e-posta adresi girin.';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.length < 6) {
      return 'Şifre en az 6 karakter olmalıdır.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) {
      return 'Lütfen şifrenizi tekrar girin.';
    }
    if (value != original) {
      return 'Şifreler birbiriyle eşleşmiyor.';
    }
    return null;
  }

  static String? requiredText(String? value, {String fieldName = 'Bu alan'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName boş bırakılamaz.';
    }
    return null;
  }

  static String? optionalPrice(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final parsed = double.tryParse(trimmed.replaceAll(',', '.'));
    if (parsed == null || parsed < 0) {
      return 'Geçerli bir fiyat girin.';
    }
    return null;
  }
}
