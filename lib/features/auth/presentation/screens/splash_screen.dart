// [AÇILIŞ (SPLASH) EKRANI] — Oturumu kontrol edip kullanıcıyı doğru ekrana yönlendirir.
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';

/// Ekran 1 — Sade Editoryal Splash ve Oturum Yönlendirme (Indyx krem zemin).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'VARDROP',
                  style: AppTheme.displaySerif(
                    fontSize: 38,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 3.2,
                    color: AppColors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 48,
                  height: 1,
                  color: AppColors.brandSand,
                ),
                const SizedBox(height: 12),
                Text(
                  'Dijital gardırobun, sade ve düzenli',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                ),
                const SizedBox(height: 36),
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.brandForest,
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
