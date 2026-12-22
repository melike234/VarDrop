// [AÇILIŞ (SPLASH) EKRANI] — Oturumu kontrol edip kullanıcıyı doğru ekrana yönlendirir.
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';

/// Ekran 1 — Splash ve Oturum Yönlendirme (Whering Play Store Screen 1 ilhamlı).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.inkPrimary,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'VARDROP',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        color: AppColors.brandLime,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Dolabını yeniden keşfet',
                  textAlign: TextAlign.center,
                  style: AppTheme.displaySerif(
                    fontSize: 22,
                    color: AppColors.background,
                  ),
                ),
                const SizedBox(height: 36),
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.brandLime,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
