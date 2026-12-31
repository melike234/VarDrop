// AC-1.2 & AC-1.3 (1. Modül: Giriş · 2. ve 3. Kabul Kriteri · P-1.2) — Yeni kullanıcı varsayılan role: 'user' ve rol yükseltme engeli testleri.
import 'package:flutter_test/flutter_test.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/features/auth/models/user_model.dart';

void main() {
  group('UserModel', () {
    test('defaults new users to standard user role and active status', () {
      const user = UserModel(
        uid: 'u1',
        email: 'melike@vardrop.app',
        displayName: 'Melike',
      );

      expect(user.role, AppRoles.user);
      expect(user.isActive, isTrue);
      expect(user.onboardingCompleted, isFalse);
      expect(user.handle, '@melike');
    });

    test('toCreateFirestoreMap enforces role=user and isActive=true', () {
      const tampered = UserModel(
        uid: 'u2',
        email: 'test@vardrop.app',
        displayName: 'Test',
        role: AppRoles.admin,
        isActive: false,
      );

      final map = tampered.toCreateFirestoreMap();
      expect(map['role'], AppRoles.user);
      expect(map['isActive'], isTrue);
    });

    test('fromMap parses city, style tags and onboarding status', () {
      final user = UserModel.fromMap({
        'uid': 'u3',
        'email': 'selin@vardrop.app',
        'displayName': 'Selin',
        'role': AppRoles.stylist,
        'cityName': 'İzmir',
        'cityLat': 38.4237,
        'cityLon': 27.1428,
        'favoriteStyleTags': ['MİNİMALİST', 'ŞIK'],
        'onboardingCompleted': true,
        'isActive': true,
      });

      expect(user.role, AppRoles.stylist);
      expect(user.cityName, 'İzmir');
      expect(user.favoriteStyleTags, ['MİNİMALİST', 'ŞIK']);
      expect(user.onboardingCompleted, isTrue);
    });
  });
}
