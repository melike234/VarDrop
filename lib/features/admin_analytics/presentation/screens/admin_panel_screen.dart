// [YÖNETİCİ (ADMİN) PANELİ EKRANI] — Rol değiştirme, hesap askıya alma ve örnek veri yükleme.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/features/admin_analytics/providers/admin_analytics_provider.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';

/// Ekran 18 — Admin Paneli (Kullanıcı & Rol Yönetimi, Katalog CRUD ve Sistem Özeti).
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminAnalyticsProvider>().loadAdminDashboard();
    });
  }

  Future<void> _addCategoryDialog(
    AdminAnalyticsProvider adminProv,
    CatalogProvider catalogProv,
  ) async {
    final ctrl = TextEditingController();
    var slot = SlotTypes.top;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Yeni Kategori Ekle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                decoration: const InputDecoration(hintText: 'Kategori adı'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: slot,
                items: const [
                  DropdownMenuItem(value: SlotTypes.top, child: Text('Üst')),
                  DropdownMenuItem(value: SlotTypes.bottom, child: Text('Alt')),
                  DropdownMenuItem(
                    value: SlotTypes.outerwear,
                    child: Text('Dış Giyim'),
                  ),
                  DropdownMenuItem(
                    value: SlotTypes.shoes,
                    child: Text('Ayakkabı'),
                  ),
                  DropdownMenuItem(
                    value: SlotTypes.fullbody,
                    child: Text('Tek Parça'),
                  ),
                  DropdownMenuItem(
                    value: SlotTypes.accessory,
                    child: Text('Aksesuar'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setDialogState(() => slot = v);
                },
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
              child: const Text('Ekle'),
            ),
          ],
        ),
      ),
    );

    if (ok != true || ctrl.text.trim().isEmpty || !mounted) return;
    final added = await adminProv.addCategoryItem(
      name: ctrl.text,
      slotType: slot,
      sortOrder: catalogProv.categories.length + 1,
    );
    if (added) await catalogProv.loadCatalogs(force: true);
  }

  @override
  Widget build(BuildContext context) {
    final adminProv = context.watch<AdminAnalyticsProvider>();
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final currentAdmin = auth.currentUser;
    final stats = adminProv.systemStats;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Admin Paneli'),
          actions: [
            IconButton(
              tooltip: 'Yenile',
              onPressed: adminProv.loadAdminDashboard,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
          bottom: const TabBar(
            labelColor: AppColors.inkPrimary,
            unselectedLabelColor: AppColors.inkSecondary,
            indicatorColor: AppColors.inkPrimary,
            tabs: [
              Tab(text: 'Kullanıcılar'),
              Tab(text: 'Kataloglar'),
              Tab(text: 'Sistem Özeti'),
            ],
          ),
        ),
        body: adminProv.isAdminLoading
            ? const AppLoadingView(message: 'Yönetim verileri yükleniyor...')
            : TabBarView(
                children: [
                  // 1. Kullanıcılar & Roller
                  ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: adminProv.allUsers.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final u = adminProv.allUsers[index];
                      final isSelf = u.uid == currentAdmin?.uid;

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceTile,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        u.displayName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        u.email,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: u.isActive,
                                  activeThumbColor: AppColors.inkPrimary,
                                  onChanged: isSelf
                                      ? null
                                      : (_) => adminProv.toggleUserActive(
                                            target: u,
                                            currentAdminUid:
                                                currentAdmin?.uid ?? '',
                                          ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              children: AppRoles.all.map((roleKey) {
                                final sel = u.role == roleKey;
                                return ChoiceChip(
                                  label: Text(
                                    AppRoles.labelOf(roleKey),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: sel
                                          ? AppColors.background
                                          : AppColors.inkPrimary,
                                    ),
                                  ),
                                  selected: sel,
                                  showCheckmark: false,
                                  selectedColor: AppColors.inkPrimary,
                                  backgroundColor: AppColors.background,
                                  shape: const StadiumBorder(
                                    side: BorderSide.none,
                                  ),
                                  onSelected: isSelf
                                      ? null
                                      : (_) => adminProv.changeUserRole(
                                            target: u,
                                            newRole: roleKey,
                                            currentAdminUid:
                                                currentAdmin?.uid ?? '',
                                          ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  // 2. Kataloglar & Başlangıç Veri Yükleyici
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            final discover = context.read<DiscoverProvider>();
                            final ok = await adminProv.seedCatalogsAndDiscover(
                              adminUid: currentAdmin?.uid ?? '',
                              adminName: currentAdmin?.displayName ?? 'Admin',
                            );
                            if (!context.mounted || !ok) return;
                            await catalog.loadCatalogs(force: true);
                            await discover.loadAll();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Kataloglar ve örnek Keşfet Lookbook kombinleri Firestore\'a yüklendi!',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.cloud_upload_outlined),
                          label: const Text(
                            'Katalogları & Örnek Keşfet Verisini Yükle',
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Kategoriler (${catalog.categories.length})',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            TextButton.icon(
                              onPressed: () =>
                                  _addCategoryDialog(adminProv, catalog),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('Yeni Ekle'),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: catalog.categories
                              .map(
                                (c) => Chip(
                                  label: Text(
                                    c.name,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor: AppColors.surfaceTile,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Renkler (${catalog.colors.length})',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: catalog.colors
                              .map(
                                (c) => Chip(
                                  avatar: CircleAvatar(
                                    backgroundColor: c.colorValue,
                                  ),
                                  label: Text(
                                    c.name,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor: AppColors.surfaceTile,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Gidilecek Yerler (${catalog.occasions.length})',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: catalog.occasions
                              .map(
                                (o) => Chip(
                                  label: Text(
                                    o.name,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor: AppColors.surfaceTile,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  // 3. Sistem Özeti
                  GridView.count(
                    padding: const EdgeInsets.all(16),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      _StatCard(
                        label: 'Toplam Kullanıcı',
                        value: '${stats.userCount}',
                        accent: AppColors.brandLavenderSoft,
                      ),
                      _StatCard(
                        label: 'Dolap Parçası',
                        value: '${stats.wardrobeItemCount}',
                        accent: AppColors.surfaceTile,
                      ),
                      _StatCard(
                        label: 'Kayıtlı Kombin',
                        value: '${stats.outfitCount}',
                        accent: AppColors.surfaceTile,
                      ),
                      _StatCard(
                        label: 'Keşfet Gönderisi',
                        value: '${stats.discoverPostCount}',
                        accent: AppColors.brandLime,
                      ),
                      _StatCard(
                        label: 'Stil Talebi',
                        value: '${stats.styleRequestCount}',
                        accent: AppColors.surfaceTile,
                      ),
                      _StatCard(
                        label: 'Açık Şikayet',
                        value: '${stats.openReportCount}',
                        accent: AppColors.errorSoft,
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: AppTheme.telemetryMono(
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
