// [ASKIYA ALINAN HESAP EKRANI] — Pasife alınan hesaplar için bilgilendirme ekranı.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';

/// Admin tarafından pasife alınmış hesaplar için bilgilendirme ekranı.
class AccountDisabledScreen extends StatelessWidget {
  const AccountDisabledScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: const BoxDecoration(
                    color: AppColors.errorSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.block_rounded,
                    color: AppColors.error,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Hesabınız Pasif Durumda',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  'Hesabınız şu anda yönetici tarafından devre dışı bırakılmış. Destek için sistem yöneticisiyle iletişime geçebilirsiniz.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 200,
                  child: ElevatedButton(
                    onPressed: auth.isLoading ? null : () => auth.signOut(),
                    child: const Text('Çıkış Yap'),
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
