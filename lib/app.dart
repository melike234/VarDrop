// [ANA UYGULAMA ÇATISI] — Provider durum yöneticilerini, temayı ve yönlendirmeyi bağlar.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/router/app_router.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';

/// VarDrop kök widget'ı: MaterialApp.router + Whering teması + GoRouter bağlantısı.
class VarDropApp extends StatefulWidget {
  const VarDropApp({super.key});

  @override
  State<VarDropApp> createState() => _VarDropAppState();
}

class _VarDropAppState extends State<VarDropApp> {
  GoRouter? _router;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _router ??= AppRouter.create(context.read<AuthProvider>());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'VarDrop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router!,
    );
  }
}
