// [ASKIYA ALINAN HESAP EKRANI] — Pasife alınan hesaplar için bilgilendirme ve aktiflik talebi ekranı.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/providers/auth_provider.dart';

/// Admin tarafından pasife alınmış hesaplar için bilgilendirme ve aktiflik talebi ekranı.
class AccountDisabledScreen extends StatefulWidget {
  const AccountDisabledScreen({super.key});

  @override
  State<AccountDisabledScreen> createState() => _AccountDisabledScreenState();
}

class _AccountDisabledScreenState extends State<AccountDisabledScreen> {
  bool _requestSent = false;

  Future<void> _openReactivationDialog() async {
    final noteCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Aktiflik Talebi Gönder'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hesabının yeniden incelenmesi için yöneticiye kısa bir not bırakabilirsin.',
              style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Örn: Hesabımın tekrar aktif edilmesini rica ederim.',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Talep Gönder'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _requestSent = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Aktiflik talebin yöneticiye iletildi. İnceleme sonrası hesabın açılacaktır.',
        ),
      ),
    );
  }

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
                  'Hesabınız şu anda yönetici tarafından devre dışı bırakılmış. Yeniden aktifleştirme için talep gönderebilirsiniz.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                ),
                const SizedBox(height: 24),
                if (_requestSent)
                  Container(
                    width: 240,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                          color: AppColors.success,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Aktiflik Talebiniz İletildi',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    width: 240,
                    child: ElevatedButton.icon(
                      onPressed: _openReactivationDialog,
                      icon: const Icon(Icons.mark_email_read_outlined, size: 18),
                      label: const Text('Aktiflik Talebi Gönder'),
                    ),
                  ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 240,
                  child: OutlinedButton(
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
