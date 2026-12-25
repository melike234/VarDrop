// P-7.2 / P-0.2 · [PROFİL VE BİLDİRİMLER EKRANI] — Profil düzenleme, rol kısayolları ve bildirimler.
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
import 'package:vardrop/features/admin_analytics/providers/admin_analytics_provider.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';

/// Ekran 17 — Profil, Şehir Ayarları ve Bildirim Merkezi (`/profile`).
class ProfileNotificationsScreen extends StatefulWidget {
  const ProfileNotificationsScreen({super.key});

  @override
  State<ProfileNotificationsScreen> createState() =>
      _ProfileNotificationsScreenState();
}

class _ProfileNotificationsScreenState
    extends State<ProfileNotificationsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  TurkeyCity _city = TurkeyCities.defaultCity;
  final List<String> _tags = [];

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      _nameCtrl.text = user.displayName;
      _city = TurkeyCities.all.firstWhere(
        (c) => c.name == user.cityName,
        orElse: () => TurkeyCities.defaultCity,
      );
      _tags.addAll(user.favoriteStyleTags);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminAnalyticsProvider>().loadNotifications();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<AuthProvider>().updateProfile(
          displayName: _nameCtrl.text,
          cityName: _city.name,
          cityLat: _city.lat,
          cityLon: _city.lon,
          styleTags: List<String>.from(_tags),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Profil ve şehir ayarların güncellendi!' : 'Güncelleme başarısız.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminProv = context.watch<AdminAnalyticsProvider>();
    final auth = context.watch<AuthProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Profil & Bildirimler'),
          bottom: TabBar(
            labelColor: AppColors.inkPrimary,
            unselectedLabelColor: AppColors.inkSecondary,
            indicatorColor: AppColors.brandForest,
            tabs: [
              const Tab(text: 'Profil & Ayarlar'),
              Tab(text: 'Bildirimler (${adminProv.unreadCount})'),
            ],
          ),
        ),
        body: PastelBackdrop(
          child: TabBarView(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceTile,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_user_outlined, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'E-posta: ${auth.currentUser?.email ?? ''}\nRol: ${AppRoles.labelOf(auth.role)}',
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (auth.hasAnyRole([
                      AppRoles.stylist,
                      AppRoles.moderator,
                      AppRoles.admin,
                    ])) ...[
                      const SizedBox(height: 14),
                      if (auth.hasAnyRole([AppRoles.stylist, AppRoles.admin]))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ElevatedButton.icon(
                            onPressed: () => context.push('/stylist'),
                            icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                            label: const Text('Stilist Stüdyosu'),
                          ),
                        ),
                      if (auth.hasAnyRole([AppRoles.moderator, AppRoles.admin]))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ElevatedButton.icon(
                            onPressed: () => context.push('/moderator'),
                            icon: const Icon(Icons.shield_outlined, size: 18),
                            label: const Text('Moderatör Paneli'),
                          ),
                        ),
                      if (auth.role == AppRoles.admin)
                        ElevatedButton.icon(
                          onPressed: () => context.push('/admin'),
                          icon: const Icon(
                            Icons.admin_panel_settings_outlined,
                            size: 18,
                          ),
                          label: const Text('Yönetici Paneli'),
                        ),
                    ],
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameCtrl,
                      validator: Validators.displayName,
                      decoration: const InputDecoration(hintText: 'Ad Soyad'),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<TurkeyCity>(
                      initialValue: _city,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.location_on_outlined, size: 19),
                        helperText:
                            'Hava durumu konumundan otomatik algılanır; bu şehir çevrimdışı yedek olarak saklanır.',
                        helperMaxLines: 2,
                      ),
                      items: TurkeyCities.all
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _city = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Stil Etiketlerin (En fazla 3)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: TurkeyCities.onboardingStyleTags.map((tag) {
                        final sel = _tags.contains(tag);
                        return ChoiceChip(
                          label: Text(tag),
                          selected: sel,
                          showCheckmark: false,
                          selectedColor: AppColors.inkPrimary,
                          backgroundColor: AppColors.surfaceTile,
                          labelStyle: TextStyle(
                            fontSize: 11.5,
                            color: sel
                                ? AppColors.background
                                : AppColors.inkPrimary,
                          ),
                          shape: const StadiumBorder(side: BorderSide.none),
                          onSelected: (_) {
                            setState(() {
                              if (sel) {
                                _tags.remove(tag);
                              } else if (_tags.length < 3) {
                                _tags.add(tag);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: auth.isLoading ? null : _saveProfile,
                      child: const Text('Profili Güncelle'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => auth.signOut(),
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.error,
                      ),
                      label: const Text(
                        'Çıkış Yap',
                        style: TextStyle(color: AppColors.error),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            adminProv.isLoading
                ? const AppLoadingView(message: 'Bildirimler yükleniyor...')
                : adminProv.notifications.isEmpty
                    ? const AppEmptyView(
                        icon: Icons.notifications_none_rounded,
                        title: 'Henüz bildirim yok',
                        subtitle:
                            'Stil talebi yanıtları, Lookbook onayları ve hesap güncellemeleri burada görünür.',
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
                                borderRadius: BorderRadius.circular(16),
                              ),
                              tileColor: n.isRead
                                  ? AppColors.surfaceTile
                                  : AppColors.brandLavenderSoft,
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
                                      : FontWeight.w800,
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
