// P-7.2 & P-7.4 (7. Modül: Profil & Analitik · 2. ve 4. Prompt) · [PROFİL VE BİLDİRİMLER EKRANI] — Hesabım, 81 il seçicili düzenleme çekmecesi ve Bildirimler.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/constants/turkey_cities.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/utils/validators.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/core/widgets/pastel_backdrop.dart';
import 'package:vardrop/core/widgets/turkey_city_picker_sheet.dart';
import 'package:vardrop/features/admin_analytics/providers/admin_analytics_provider.dart';
import 'package:vardrop/features/auth/models/user_model.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';
import 'package:vardrop/features/outfits/providers/outfit_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Ekran 17 — Editoryal Profil, Rol Panelleri ve Bildirim Merkezi (`/profile`).
class ProfileNotificationsScreen extends StatefulWidget {
  const ProfileNotificationsScreen({super.key});

  @override
  State<ProfileNotificationsScreen> createState() =>
      _ProfileNotificationsScreenState();
}

class _ProfileNotificationsScreenState
    extends State<ProfileNotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminAnalyticsProvider>().loadNotifications();
    });
  }

  Future<void> _openEditProfileSheet(UserModel user) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: user.displayName);
    var selectedCity = TurkeyCities.all.firstWhere(
      (c) => c.name == user.cityName,
      orElse: () => TurkeyCities.defaultCity,
    );
    final selectedTags = List<String>.from(user.favoriteStyleTags);

    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderHairline,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Profili Düzenle',
                        style: Theme.of(ctx).textTheme.titleMedium,
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: nameCtrl,
                    validator: Validators.displayName,
                    decoration: const InputDecoration(
                      labelText: 'Ad Soyad',
                      prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
                    ),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () async {
                      final picked = await TurkeyCityPickerSheet.show(
                        ctx,
                        selectedCity: selectedCity,
                      );
                      if (picked != null) {
                        setModalState(() => selectedCity = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Şehir (81 İl)',
                        prefixIcon: Icon(Icons.location_on_outlined, size: 19),
                        suffixIcon: Icon(Icons.search_rounded, size: 19),
                      ),
                      child: Text(
                        selectedCity.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Stil Etiketlerin (En fazla 3)',
                    style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                          color: AppColors.inkPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: TurkeyCities.onboardingStyleTags.map((tag) {
                      final sel = selectedTags.contains(tag);
                      return ChoiceChip(
                        label: Text(tag),
                        selected: sel,
                        showCheckmark: false,
                        selectedColor: AppColors.inkPrimary,
                        backgroundColor: AppColors.surfaceTile,
                        labelStyle: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: sel
                              ? AppColors.background
                              : AppColors.inkPrimary,
                        ),
                        shape: const StadiumBorder(side: BorderSide.none),
                        onSelected: (_) {
                          setModalState(() {
                            if (sel) {
                              selectedTags.remove(tag);
                            } else if (selectedTags.length < 3) {
                              selectedTags.add(tag);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton(
                    onPressed: () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final ok =
                          await context.read<AuthProvider>().updateProfile(
                                displayName: nameCtrl.text,
                                cityName: selectedCity.name,
                                cityLat: selectedCity.lat,
                                cityLon: selectedCity.lon,
                                styleTags: List<String>.from(selectedTags),
                              );
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Profilin güncellendi.'
                                : 'Güncelleme başarısız oldu.',
                          ),
                        ),
                      );
                    },
                    child: const Text('Kaydet'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminProv = context.watch<AdminAnalyticsProvider>();
    final auth = context.watch<AuthProvider>();
    final wardrobe = context.watch<WardrobeProvider>();
    final outfit = context.watch<OutfitProvider>();
    final discover = context.watch<DiscoverProvider>();
    final user = auth.currentUser;

    final displayName = (user?.displayName.trim().isNotEmpty ?? false)
        ? user!.displayName.trim()
        : 'Üye';
    final initial = displayName[0].toUpperCase();
    final hasRolePanels = auth.hasAnyRole([
      AppRoles.stylist,
      AppRoles.moderator,
      AppRoles.admin,
    ]);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          centerTitle: false,
          title: Text(
            'Profil',
            style: AppTheme.displaySerif(
              fontSize: 23,
              fontWeight: FontWeight.w500,
            ),
          ),
          bottom: TabBar(
            labelColor: AppColors.inkPrimary,
            unselectedLabelColor: AppColors.inkSecondary,
            indicatorColor: AppColors.brandForest,
            indicatorWeight: 2,
            dividerColor: AppColors.borderHairline,
            labelStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            tabs: [
              const Tab(text: 'Hesabım'),
              Tab(text: 'Bildirimler (${adminProv.unreadCount})'),
            ],
          ),
        ),
        body: PastelBackdrop(
          child: TabBarView(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
                children: [
                  // Editoryal Profil Başlığı
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.inkPrimary,
                        child: Text(
                          initial,
                          style: AppTheme.displaySerif(
                            fontSize: 22,
                            color: AppColors.background,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.displaySerif(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user?.email ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceTile,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.borderHairline),
                        ),
                        child: Text(
                          AppRoles.labelOf(auth.role),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (user != null && user.favoriteStyleTags.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: user.favoriteStyleTags
                          .map(
                            (tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceTile,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '#$tag',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.inkSecondary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 18),
                  // 3'lü Sade Özet Şeridi
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    child: Row(
                      children: [
                        _MetricCell(
                          value: '${wardrobe.activeItems.length}',
                          label: 'Parça',
                        ),
                        Container(
                          width: 1,
                          height: 28,
                          color: AppColors.borderHairline,
                        ),
                        _MetricCell(
                          value: '${outfit.outfits.length}',
                          label: 'Kombin',
                        ),
                        Container(
                          width: 1,
                          height: 28,
                          color: AppColors.borderHairline,
                        ),
                        _MetricCell(
                          value: '${discover.likes.length}',
                          label: 'Beğeni',
                        ),
                      ],
                    ),
                  ),
                  if (hasRolePanels) ...[
                    const SizedBox(height: 22),
                    const _SectionLabel('YÖNETİM PANELLERİ'),
                    const SizedBox(height: 8),
                    _MenuCard(
                      children: [
                        if (auth.hasAnyRole([AppRoles.stylist, AppRoles.admin]))
                          _ProfileMenuRow(
                            icon: Icons.auto_awesome_outlined,
                            title: 'Stilist Stüdyosu',
                            subtitle: 'Kombin paylaş ve stil sorusu yanıtla',
                            onTap: () => context.push('/stylist'),
                          ),
                        if (auth.hasAnyRole([
                          AppRoles.moderator,
                          AppRoles.admin,
                        ]))
                          _ProfileMenuRow(
                            icon: Icons.shield_outlined,
                            title: 'Moderatör Paneli',
                            subtitle: 'Onay kuyruğu ve şikayet inceleme',
                            onTap: () => context.push('/moderator'),
                          ),
                        if (auth.role == AppRoles.admin)
                          _ProfileMenuRow(
                            icon: Icons.admin_panel_settings_outlined,
                            title: 'Yönetici Paneli',
                            subtitle: 'Kullanıcılar, roller ve katalog yönetimi',
                            onTap: () => context.push('/admin'),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 22),
                  const _SectionLabel('HESAP'),
                  const SizedBox(height: 8),
                  _MenuCard(
                    children: [
                      if (user != null)
                        _ProfileMenuRow(
                          icon: Icons.edit_outlined,
                          title: 'Profili Düzenle',
                          subtitle: 'Ad soyad, stil etiketleri ve yedek şehir',
                          onTap: () => _openEditProfileSheet(user),
                        ),
                      _ProfileMenuRow(
                        icon: Icons.logout_rounded,
                        title: 'Çıkış Yap',
                        isDestructive: true,
                        onTap: () => auth.signOut(),
                      ),
                    ],
                  ),
                ],
              ),
              adminProv.isLoading
                  ? const AppLoadingView(message: 'Bildirimler yükleniyor...')
                  : adminProv.notifications.isEmpty
                      ? const AppEmptyView(
                          icon: Icons.notifications_none_rounded,
                          title: 'Henüz bildirim yok',
                          subtitle:
                              'Stil talebi yanıtları, kombin onayları ve hesap güncellemeleri burada görünür.',
                        )
                      : RefreshIndicator(
                          color: AppColors.inkPrimary,
                          onRefresh: adminProv.loadNotifications,
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: adminProv.notifications.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final n = adminProv.notifications[index];
                              return ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: const BorderSide(
                                    color: AppColors.borderHairline,
                                  ),
                                ),
                                tileColor: n.isRead
                                    ? AppColors.surfaceCard
                                    : AppColors.surfaceTile,
                                leading: Icon(
                                  n.isRead
                                      ? Icons.notifications_none_rounded
                                      : Icons.notifications_active_outlined,
                                  color: AppColors.inkPrimary,
                                ),
                                title: Text(
                                  n.title,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: n.isRead
                                        ? FontWeight.w600
                                        : FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(n.body),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () =>
                                      adminProv.deleteNotification(n.id),
                                ),
                                onTap: () => adminProv.markAsRead(n),
                              );
                            },
                          ),
                        ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1.0,
          fontWeight: FontWeight.w700,
          color: AppColors.inkSecondary,
        ),
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppTheme.telemetryMono(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderHairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 52),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.error : AppColors.inkPrimary;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Icon(icon, size: 20, color: color),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: Theme.of(context).textTheme.labelMedium,
            )
          : null,
      trailing: isDestructive
          ? null
          : const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.inkSecondary,
            ),
      onTap: onTap,
    );
  }
}
