// P-1.3 (1. Modül: Giriş & Altyapı · 3. Prompt) · [ANA UYGULAMA ÇATISI] — Provider durum yöneticilerini, temayı, Türkçe yerelleştirmeyi ve yönlendirmeyi bağlar.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/router/app_router.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';

/// VarDrop kök widget'ı: MaterialApp.router + Pastel Rose & Creme teması + Türkçe locale + GoRouter.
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
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [
        Locale('tr', 'TR'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router!,
    );
  }
}
