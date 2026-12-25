// [SAYFA YÖNLENDİRME (ROUTER)] — 18 ekran arası geçişler ve rol bazlı erişim koruması.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/widgets/whering_bottom_nav.dart';
import 'package:vardrop/features/admin_analytics/presentation/screens/admin_panel_screen.dart';
import 'package:vardrop/features/admin_analytics/presentation/screens/analytics_screen.dart';
import 'package:vardrop/features/admin_analytics/presentation/screens/profile_notifications_screen.dart';
import 'package:vardrop/features/auth/presentation/screens/account_disabled_screen.dart';
import 'package:vardrop/features/auth/presentation/screens/login_screen.dart';
import 'package:vardrop/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:vardrop/features/auth/presentation/screens/register_screen.dart';
import 'package:vardrop/features/auth/presentation/screens/splash_screen.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';
import 'package:vardrop/features/discover/presentation/screens/collections_screen.dart';
import 'package:vardrop/features/discover/presentation/screens/discover_screen.dart';
import 'package:vardrop/features/moderation/presentation/screens/moderator_panel_screen.dart';
import 'package:vardrop/features/moderation/presentation/screens/stylist_studio_screen.dart';
import 'package:vardrop/features/outfits/presentation/screens/calendar_screen.dart';
import 'package:vardrop/features/outfits/presentation/screens/studio_screen.dart';
import 'package:vardrop/features/style_assistant/presentation/screens/style_assistant_screen.dart';
import 'package:vardrop/features/wardrobe/presentation/screens/wardrobe_item_detail_screen.dart';
import 'package:vardrop/features/wardrobe/presentation/screens/wardrobe_item_form_screen.dart';
import 'package:vardrop/features/wardrobe/presentation/screens/wardrobe_screen.dart';

/// Merkezi GoRouter yapılandırması (18 fonksiyonel ekran + 4 sade alt sekme + 4 rol koruması).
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
          if (authProvider.role == AppRoles.stylist) {
            return '/stylist';
          }
          if (authProvider.role == AppRoles.moderator) {
            return '/moderator';
          }
          if (authProvider.role == AppRoles.admin) {
            return '/admin';
          }
          return '/wardrobe';
        }

        // Özel roller tüketici ekranları yerine doğrudan kendi çalışma panellerinde açılır.
        final isConsumerTab = location == '/wardrobe' ||
            location == '/studio' ||
            location == '/discover' ||
            location == '/profile';
        if (isConsumerTab) {
          if (authProvider.role == AppRoles.stylist) return '/stylist';
          if (authProvider.role == AppRoles.moderator) return '/moderator';
          if (authProvider.role == AppRoles.admin) return '/admin';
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
        // 4 sade sekme: 0: Dolabım, 1: Kombinler, 2: Keşfet, 3: Profil.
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
                  path: '/wardrobe',
                  builder: (context, state) => const WardrobeScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/studio',
                  builder: (context, state) => const StudioScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/discover',
                  builder: (context, state) => const DiscoverScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  builder: (context, state) => const ProfileNotificationsScreen(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/calendar',
          builder: (context, state) => const CalendarScreen(),
        ),
        GoRoute(
          path: '/assistant',
          builder: (context, state) => const StyleAssistantScreen(),
        ),
        GoRoute(
          path: '/collections',
          builder: (context, state) => const CollectionsScreen(),
        ),
        GoRoute(
          path: '/wardrobe/new',
          builder: (context, state) => const WardrobeItemFormScreen(),
        ),
        GoRoute(
          path: '/wardrobe/:id',
          builder: (context, state) => WardrobeItemDetailScreen(
            itemId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/wardrobe/:id/edit',
          builder: (context, state) => WardrobeItemFormScreen(
            editItemId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/analytics',
          builder: (context, state) => const AnalyticsScreen(),
        ),
        GoRoute(
          path: '/stylist',
          builder: (context, state) => const StylistStudioScreen(),
        ),
        GoRoute(
          path: '/moderator',
          builder: (context, state) => const ModeratorPanelScreen(),
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AdminPanelScreen(),
        ),
      ],
    );
  }
}
