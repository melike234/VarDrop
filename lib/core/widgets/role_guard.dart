// [ROL KORUYUCU] — Yetkisiz kullanıcıların özel panel ve butonları görmesini engeller.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';

/// Rol bazlı UI bileşen koruyucusu.
/// Yetkisiz roller için alt widget'ı gizler (sunucu tarafı firestore.rules ile birlikte çalışır).
class RoleGuard extends StatelessWidget {
  const RoleGuard({
    super.key,
    required this.allowedRoles,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  final List<String> allowedRoles;
  final Widget child;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.hasAnyRole(allowedRoles)) {
      return child;
    }
    return fallback;
  }
}
