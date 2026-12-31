// AC-6.2 (6. Modül: Moderasyon · 2. Kabul Kriteri · P-6.1) — Stylist/Admin gönderi başlangıç durumu RBAC kontrat testleri.
import 'package:flutter_test/flutter_test.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/features/moderation/providers/moderation_provider.dart';

void main() {
  group('ModerationProvider RBAC Contract', () {
    test('stylist submissions start as pending while admin submissions can publish approved', () {
      expect(
        ModerationProvider.initialPostStatusForRole(AppRoles.stylist),
        'pending',
      );
      expect(
        ModerationProvider.initialPostStatusForRole(AppRoles.user),
        'pending',
      );
      expect(
        ModerationProvider.initialPostStatusForRole(AppRoles.admin),
        'approved',
      );
    });
  });
}
