// [ASKIYA ALINAN HESAP EKRANI] — Pasife alınan hesaplar için bilgilendirme ve aktiflik talebi ekranı.
import 'dart:io';
import 'package:flutter/foundation.dart';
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
  static final Set<String> _memorySentUids = {};
  String? _loadedUid;
  bool _requestSent = false;

  Future<File> _resolveFlagFile(String uid) async {
    if (!kIsWeb && Platform.isAndroid) {
      final appFiles = Directory('/data/user/0/com.vardrop.vardrop/files');
      if (await appFiles.exists()) {
        return File('${appFiles.path}/vardrop_reactivation_$uid.flag');
      }
    }
    return File('${Directory.systemTemp.path}/vardrop_reactivation_$uid.flag');
  }

  Future<void> _loadSentState(String uid) async {
    if (_loadedUid == uid) return;
    _loadedUid = uid;

    var sent = _memorySentUids.contains(uid);
    if (!sent && !kIsWeb) {
      try {
        final file = await _resolveFlagFile(uid);
        sent = await file.exists();
        if (sent) _memorySentUids.add(uid);
      } catch (_) {}
    }
    if (mounted && sent != _requestSent) {
      setState(() => _requestSent = sent);
    }
  }

  Future<void> _sendReactivationRequest(String? uid) async {
    if (uid != null && uid.isNotEmpty) {
      _memorySentUids.add(uid);
      if (!kIsWeb) {
        try {
          final file = await _resolveFlagFile(uid);
          await file.writeAsString('sent', flush: true);
        } catch (_) {}
      }
    }
    if (!mounted) return;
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
    final uid = auth.currentUser?.uid;
    if (uid != null && uid.isNotEmpty && _loadedUid != uid) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadSentState(uid));
    }
    final isSent =
        _requestSent || (uid != null && _memorySentUids.contains(uid));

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
                if (isSent)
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
                      onPressed: () => _sendReactivationRequest(uid),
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
