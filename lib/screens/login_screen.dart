// P-1.3 (1. Modül: Giriş · 3. Prompt) · [GİRİŞ EKRANI] — E-posta, şifre ve 11 hazır test hesabı seçici ile oturum açma ekranı.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/utils/validators.dart';
import 'package:vardrop/widgets/pastel_backdrop.dart';
import 'package:vardrop/providers/auth_provider.dart';

/// Ekran 2 — Sade Editoryal Giriş Ekranı + 10 Hazır Çoklu-Rol Test Hesabı Seçici.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  static const _demoPass = 'VarDrop123!';
  static const List<_DemoAccount> _demoAccounts = [
    _DemoAccount('Melike Yetmen', 'melike@vardrop.app', 'Kullanıcı', 'Sıfırdan boş dolap · Malatya'),
    _DemoAccount('Zeynep Kaya', 'user1@vardrop.app', 'Kullanıcı', '12 kıyafet, 4 kombin, takvim'),
    _DemoAccount('Melike Yönetici', 'admin@vardrop.app', 'Yönetici', 'Admin paneli & rol yönetimi'),
    _DemoAccount('Selin Stilist', 'stylist1@vardrop.app', 'Stilist', 'Lookbook & stil soruları'),
    _DemoAccount('Deniz Moderatör', 'mod1@vardrop.app', 'Moderatör', 'Onay kuyruğu & şikayetler'),
    _DemoAccount('Elif Demir', 'user2@vardrop.app', 'Kullanıcı', 'Ofis gardırobu (6 parça)'),
    _DemoAccount('Mert Yılmaz', 'user3@vardrop.app', 'Kullanıcı', 'Günlük/spor (4 parça)'),
    _DemoAccount('Defne Arslan', 'user4@vardrop.app', 'Kullanıcı', 'Yeni kullanıcı (3 parça)'),
    _DemoAccount('Emre Stilist', 'stylist2@vardrop.app', 'Stilist', '2. stilist hesabı'),
    _DemoAccount('Kerem Moderatör', 'mod2@vardrop.app', 'Moderatör', '2. moderatör hesabı'),
    _DemoAccount('Burak Aydın', 'user5@vardrop.app', 'Askıda', 'Pasif hesap kilit testi'),
  ];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();
    await auth.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  Future<void> _signInWithDemo(_DemoAccount account) async {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
    _emailController.text = account.email;
    _passwordController.text = _demoPass;
    final auth = context.read<AuthProvider>();
    auth.clearError();
    await auth.signIn(email: account.email, password: _demoPass);
  }

  void _openDemoAccountPicker() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: DraggableScrollableSheet(
            initialChildSize: 0.68,
            minChildSize: 0.45,
            maxChildSize: 0.9,
            expand: false,
            builder: (ctx, scrollController) {
              return Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderHairline,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Test Hesabı Seç',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Tek dokunuşla 4 rolden birine giriş yap (Şifre: $_demoPass)',
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      itemCount: _demoAccounts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (ctx, index) {
                        final acc = _demoAccounts[index];
                        return InkWell(
                          onTap: () => _signInWithDemo(acc),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.borderHairline,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        acc.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${acc.email} · ${acc.note}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: acc.roleLabel == 'Askıda'
                                        ? AppColors.errorSoft
                                        : AppColors.brandSandSoft,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    acc.roleLabel,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: acc.roleLabel == 'Askıda'
                                          ? AppColors.error
                                          : AppColors.inkPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _openForgotPasswordDialog() async {
    final resetCtrl = TextEditingController(
      text: _emailController.text.trim(),
    );
    final dialogFormKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Şifremi Unuttum'),
        content: Form(
          key: dialogFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Kayıtlı e-posta adresini gir; şifre sıfırlama bağlantısını hemen gönderelim.',
                style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: resetCtrl,
                keyboardType: TextInputType.emailAddress,
                autofocus: true,
                validator: Validators.email,
                decoration: const InputDecoration(
                  hintText: 'ornek@mail.com',
                  prefixIcon: Icon(Icons.mail_outline_rounded, size: 19),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () {
              if (dialogFormKey.currentState?.validate() ?? false) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: const Text('Bağlantı Gönder'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final targetEmail = resetCtrl.text.trim();
    final auth = context.read<AuthProvider>();
    final ok = await auth.sendPasswordResetEmail(targetEmail);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Şifre sıfırlama bağlantısı $targetEmail adresine gönderildi.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: PastelBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 34, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                children: [
                  Text(
                    'VARDROP',
                    style: AppTheme.displaySerif(
                      fontSize: 34,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 3.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Dijital gardırobun ve günlük kombin rehberin',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              if (auth.errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.errorSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          auth.errorMessage!,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderHairline),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Giriş Yap',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'E-posta',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.inkPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: Validators.email,
                        onChanged: (_) => auth.clearError(),
                        decoration: const InputDecoration(
                          hintText: 'ornek@mail.com',
                          prefixIcon: Icon(Icons.mail_outline_rounded, size: 19),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Şifre',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.inkPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        validator: Validators.password,
                        onChanged: (_) => auth.clearError(),
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          hintText: 'En az 6 karakter',
                          prefixIcon:
                              const Icon(Icons.lock_outline_rounded, size: 19),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: auth.isLoading
                              ? null
                              : _openForgotPasswordDialog,
                          child: const Text(
                            'Şifremi Unuttum',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: auth.isLoading ? null : _submit,
                        child: auth.isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: AppColors.surfaceCard,
                                ),
                              )
                            : const Text('Giriş Yap'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: auth.isLoading ? null : _openDemoAccountPicker,
                icon: const Icon(Icons.people_outline_rounded, size: 18),
                label: Text(
                  'Test Hesabı Seç (${_demoAccounts.length} Hazır Kullanıcı)',
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Hesabın yok mu?',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.inkSecondary,
                        ),
                  ),
                  TextButton(
                    onPressed: auth.isLoading
                        ? null
                        : () {
                            auth.clearError();
                            context.go('/register');
                          },
                    child: const Text(
                      'Kayıt Ol',
                      style: TextStyle(
                        color: AppColors.actionIndigo,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _DemoAccount {
  const _DemoAccount(this.name, this.email, this.roleLabel, this.note);

  final String name;
  final String email;
  final String roleLabel;
  final String note;
}
