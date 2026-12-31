// AC-1.2 & AC-1.5 (1. Modül: Giriş · 2. ve 5. Kabul Kriteri · P-1.1) — Form doğrulama (Validators) birim testleri.
import 'package:flutter_test/flutter_test.dart';
import 'package:vardrop/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('displayName rejects empty or single-character input', () {
      expect(Validators.displayName(''), isNotNull);
      expect(Validators.displayName('A'), isNotNull);
      expect(Validators.displayName('Melike Yılmaz'), isNull);
    });

    test('email validates standard email format', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('gecersiz-mail'), isNotNull);
      expect(Validators.email('melike@example.com'), isNull);
    });

    test('password requires at least 6 characters', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('confirmPassword checks exact match', () {
      expect(Validators.confirmPassword('123456', '654321'), isNotNull);
      expect(Validators.confirmPassword('123456', '123456'), isNull);
    });

    test('optionalPrice allows empty and positive numbers, rejects negatives', () {
      expect(Validators.optionalPrice(''), isNull);
      expect(Validators.optionalPrice('499,90'), isNull);
      expect(Validators.optionalPrice('-50'), isNotNull);
      expect(Validators.optionalPrice('abc'), isNotNull);
    });
  });
}
