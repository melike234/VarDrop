import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/whering_bottom_nav.dart';
import 'package:vardrop/features/auth/presentation/screens/account_disabled_screen.dart';
import 'package:vardrop/features/auth/presentation/screens/login_screen.dart';
import 'package:vardrop/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:vardrop/features/auth/presentation/screens/register_screen.dart';
import 'package:vardrop/features/auth/presentation/screens/splash_screen.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';

/// Merkezi GoRouter yapılandırması.
/// Oturum, pasif hesap, onboarding ve 4 rol (user/stylist/moderator/admin) korumalarını yönetir.
class AppRouter {
  AppRouter._();

  static GoRouter create(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/splash',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final location = state.matchedLocation;

        if (authProvider.isInitializing) {
          return location == '/splash' ? null : '/splash';
        }

        final isAuthRoute = location == '/login' || location == '/register';

        if (!authProvider.isAuthenticated) {
          return isAuthRoute ? null : '/login';
        }

        if (!authProvider.isActiveAccount) {
          return location == '/account-disabled' ? null : '/account-disabled';
        }

        if (authProvider.needsOnboarding) {
          return location == '/onboarding' ? null : '/onboarding';
        }

        if (location == '/splash' ||
            isAuthRoute ||
            location == '/onboarding' ||
            location == '/account-disabled') {
          return '/wardrobe';
        }

        // Rol bazlı rota koruması (04-auth-and-roles.md Bölüm 5).
        if (location.startsWith('/stylist') &&
            !authProvider.hasAnyRole([AppRoles.stylist, AppRoles.admin])) {
          return '/wardrobe';
        }
        if (location.startsWith('/moderator') &&
            !authProvider.hasAnyRole([AppRoles.moderator, AppRoles.admin])) {
          return '/wardrobe';
        }
        if (location.startsWith('/admin') &&
            !authProvider.hasAnyRole([AppRoles.admin])) {
          return '/wardrobe';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/account-disabled',
          builder: (context, state) => const AccountDisabledScreen(),
        ),
        // Whering 5 ikonlu alt navigasyon kabuğu:
        // 0: Keşfet, 1: Takvim, 2: Stil, 3: Stüdyo, 4: Dolabım.
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return Scaffold(
              body: navigationShell,
              bottomNavigationBar: WheringBottomNav(
                currentIndex: navigationShell.currentIndex,
                onTap: (index) => navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                ),
              ),
            );
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/discover',
                  builder: (context, state) => const _ModulePlaceholderScreen(
                    title: 'Keşfet',
                    icon: Icons.public_outlined,
                    subtitle:
                        'Keşfet akışı, "Parçaları Gör" ve Klasörler/Valizler Modül 4 ile eklenecek.',
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/calendar',
                  builder: (context, state) => const _ModulePlaceholderScreen(
                    title: 'Takvim',
                    icon: Icons.calendar_today_outlined,
                    subtitle:
                        'Haftalık hızlı plan şeridi ve aylık kombin takvimi Modül 3 ile eklenecek.',
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/assistant',
                  builder: (context, state) => const _ModulePlaceholderScreen(
                    title: 'Stil Asistanı',
                    icon: Icons.diamond_outlined,
                    subtitle:
                        'Renk uyumu motoru ve stil danışmanına sor ekranları Modül 5 ile eklenecek.',
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/studio',
                  builder: (context, state) => const _ModulePlaceholderScreen(
                    title: 'Dress Me Stüdyo',
                    icon: Icons.auto_awesome_outlined,
                    subtitle:
                        'Dress Me katmanlı kaydırma ve "Bugün Ne Giysem?" Modül 3 ile eklenecek.',
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/wardrobe',
                  builder: (context, state) => const _WardrobeShellHome(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/stylist',
          builder: (context, state) => const _ModulePlaceholderScreen(
            title: 'Stylist Stüdyosu',
            icon: Icons.style_outlined,
            subtitle: 'Lookbook oluşturma ve stil talepleri Modül 6 ile eklenecek.',
          ),
        ),
        GoRoute(
          path: '/moderator',
          builder: (context, state) => const _ModulePlaceholderScreen(
            title: 'Moderatör Paneli',
            icon: Icons.shield_outlined,
            subtitle: 'İçerik onay ve şikayet kuyruğu Modül 6 ile eklenecek.',
          ),
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) => const _ModulePlaceholderScreen(
            title: 'Admin Paneli',
            icon: Icons.admin_panel_settings_outlined,
            subtitle: 'Kullanıcı/rol ve katalog yönetimi Modül 7 ile eklenecek.',
          ),
        ),
      ],
    );
  }
}

/// Faz 2 sonuna kadar Dolabım sekmesinin geçici Whering profil kabuğu (Modül 2'de doldurulur).
class _WardrobeShellHome extends StatelessWidget {
  const _WardrobeShellHome();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dolabım'),
        actions: [
          IconButton(
            tooltip: 'Çıkış Yap',
            onPressed: () => auth.signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.brandLavenderSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.displayName ?? 'VarDrop Kullanıcısı',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${user?.handle ?? '@vardrop'} · ${AppRoles.labelOf(auth.role)} · ${user?.cityName ?? 'İstanbul'}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.inkPrimary,
                          ),
                    ),
                  ],
                ),
              ),
              const Expanded(
                child: AppEmptyView(
                  icon: Icons.checkroom_outlined,
                  title: 'Dolabın hazır',
                  subtitle:
                      '2 sütunlu dijital gardırop, fotoğraf yükleme ve Arşivlenenler Modül 2 ile açılacak.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModulePlaceholderScreen extends StatelessWidget {
  const _ModulePlaceholderScreen({
    required this.title,
    required this.icon,
    required this.subtitle,
  });

  final String title;
  final IconData icon;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: AppEmptyView(
        icon: icon,
        title: title,
        subtitle: subtitle,
      ),
    );
  }
}
