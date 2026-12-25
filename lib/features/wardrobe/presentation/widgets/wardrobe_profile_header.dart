// [GARDIROP PROFİL BAŞLIĞI] — Kullanıcı adı, parça sayısı, istatistik ve klasör kısayolları.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';

/// Whering Dolabım üst profil bandı, kısayollar, rol menüsü ve 4'lü metrik sekmeleri.
class WardrobeProfileHeader extends StatelessWidget {
  const WardrobeProfileHeader({
    super.key,
    required this.itemCount,
    required this.favoriteCount,
    this.outfitCount = 0,
    this.collectionCount = 0,
  });

  final int itemCount;
  final int favoriteCount;
  final int outfitCount;
  final int collectionCount;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final displayName = (user?.displayName.trim().isNotEmpty ?? false)
        ? user!.displayName.trim()
        : 'VarDrop Kullanıcısı';
    final initials = displayName
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: 108,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.brandLavenderSoft,
                    Color(0xFFF6CCD7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Align(
                alignment: Alignment.topRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _CircleHeaderIcon(
                      icon: Icons.bookmark_border_rounded,
                      tooltip: 'Klasörlerim & Valizler',
                      onTap: () => context.push('/collections'),
                    ),
                    const SizedBox(width: 8),
                    _CircleHeaderIcon(
                      icon: Icons.bar_chart_rounded,
                      tooltip: 'İstatistiklerim',
                      onTap: () => context.push('/analytics'),
                    ),
                    const SizedBox(width: 8),
                    _CircleHeaderIcon(
                      icon: Icons.notifications_none_rounded,
                      tooltip: 'Bildirimler',
                      onTap: () => context.push('/profile'),
                    ),
                    const SizedBox(width: 4),
                    _buildOverflowMenu(context, auth),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: -34,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.inkPrimary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 3.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials.isEmpty ? 'V' : initials,
                  style: const TextStyle(
                    color: AppColors.brandLime,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 40),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.inkPrimary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      AppRoles.labelOf(auth.role),
                      style: const TextStyle(
                        color: AppColors.brandLime,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '${user?.handle ?? '@vardrop'} · ${user?.cityName ?? 'İstanbul'}',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              if (user != null && user.favoriteStyleTags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: user.favoriteStyleTags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceTile,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkPrimary,
                          letterSpacing: 0.3,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.borderHairline),
            ),
          ),
          child: Row(
            children: [
              _MetricTab(count: itemCount, label: 'Parça', isActive: true),
              _MetricTab(
                count: outfitCount,
                label: 'Kombin',
                onTap: () => context.go('/studio'),
              ),
              _MetricTab(
                count: collectionCount,
                label: 'Klasör',
                onTap: () => context.push('/collections'),
              ),
              _MetricTab(count: favoriteCount, label: 'Favori'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOverflowMenu(BuildContext context, AuthProvider auth) {
    return PopupMenuButton<String>(
      tooltip: 'Menü',
      icon: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.88),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.more_vert_rounded,
          size: 18,
          color: AppColors.inkPrimary,
        ),
      ),
      onSelected: (value) {
        switch (value) {
          case 'profile':
            context.push('/profile');
          case 'analytics':
            context.push('/analytics');
          case 'stylist':
            context.push('/stylist');
          case 'moderator':
            context.push('/moderator');
          case 'admin':
            context.push('/admin');
          case 'logout':
            auth.signOut();
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'profile',
          child: Text('Profil ve Ayarlar'),
        ),
        const PopupMenuItem(
          value: 'analytics',
          child: Text('Gardırop İstatistikleri'),
        ),
        if (auth.hasAnyRole([AppRoles.stylist, AppRoles.admin]))
          const PopupMenuItem(
            value: 'stylist',
            child: Text('Stylist Stüdyosu'),
          ),
        if (auth.hasAnyRole([AppRoles.moderator, AppRoles.admin]))
          const PopupMenuItem(
            value: 'moderator',
            child: Text('Moderatör Paneli'),
          ),
        if (auth.hasAnyRole([AppRoles.admin]))
          const PopupMenuItem(
            value: 'admin',
            child: Text('Admin Paneli'),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: Text(
            'Çıkış Yap',
            style: TextStyle(color: AppColors.error),
          ),
        ),
      ],
    );
  }
}

class _CircleHeaderIcon extends StatelessWidget {
  const _CircleHeaderIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.88),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: AppColors.inkPrimary),
        ),
      ),
    );
  }
}

class _MetricTab extends StatelessWidget {
  const _MetricTab({
    required this.count,
    required this.label,
    this.isActive = false,
    this.onTap,
  });

  final int count;
  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive ? AppColors.inkPrimary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$count',
                style: AppTheme.telemetryMono(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color:
                      isActive ? AppColors.inkPrimary : AppColors.inkSecondary,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color:
                      isActive ? AppColors.inkPrimary : AppColors.inkSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
