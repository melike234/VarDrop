// [YÜKLENİYOR BİLEŞENİ] — Veri beklenirken gösterilen ortak yükleme göstergesi.
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';

/// Standart yükleniyor görünümü. Boş beyaz ekran yerine her veri ekranında kullanılır.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({
    super.key,
    this.message = 'Yükleniyor...',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2.8,
                color: AppColors.inkPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.inkSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
