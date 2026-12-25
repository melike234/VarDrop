// [YÖNETİCİ (ADMİN) PANELİ EKRANI] — Rol değiştirme, hesap askıya alma ve örnek veri yükleme.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/features/admin_analytics/providers/admin_analytics_provider.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';

/// Ekran 18 — Admin Paneli (Kullanıcı & Rol Yönetimi, Katalog CRUD ve Sistem Özeti).
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final _userSearchCtrl = TextEditingController();
  String _userQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminAnalyticsProvider>().loadAdminDashboard();
    });
  }

  @override
  void dispose() {
    _userSearchCtrl.dispose();
    super.dispose();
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
          centerTitle: false,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Yönetici Paneli',
                style: AppTheme.displaySerif(
                  fontSize: 21,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                currentAdmin?.displayName ?? '',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
          actions: [
            PopupMenuButton<String>(
              tooltip: 'Diğer Paneller',
              icon: const Icon(Icons.apps_rounded, size: 20),
              onSelected: (route) => context.push(route),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: '/stylist',
                  child: Text('Stilist Stüdyosu'),
                ),
                PopupMenuItem(
                  value: '/moderator',
                  child: Text('Moderatör Paneli'),
                ),
              ],
            ),
            IconButton(
              tooltip: 'Yenile',
              onPressed: adminProv.loadAdminDashboard,
              icon: const Icon(Icons.refresh_rounded, size: 20),
            ),
            IconButton(
              tooltip: 'Çıkış Yap',
              onPressed: () => auth.signOut(),
              icon: const Icon(
                Icons.logout_rounded,
                size: 20,
                color: AppColors.error,
              ),
            ),
          ],
          bottom: const TabBar(
            labelColor: AppColors.inkPrimary,
            unselectedLabelColor: AppColors.inkSecondary,
            indicatorColor: AppColors.inkPrimary,
            padding: EdgeInsets.zero,
            labelPadding: EdgeInsets.zero,
            labelStyle: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            unselectedLabelStyle: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
            tabs: [
              Tab(text: 'Sistem Özeti'),
              Tab(text: 'Kullanıcılar'),
              Tab(text: 'Kataloglar'),
            ],
          ),
        ),
        body: adminProv.isAdminLoading
            ? const AppLoadingView(message: 'Yönetim verileri yükleniyor...')
            : TabBarView(
                children: [
                  // 1. Sistem Özeti (Executive Dashboard)
                  RefreshIndicator(
                    color: AppColors.inkPrimary,
                    onRefresh: adminProv.loadAdminDashboard,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // Rol Dağılımı & Hesap Durumu Özet Kartı
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderHairline),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Hesap & Rol Dağılımı',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${adminProv.allUsers.where((u) => u.isActive).length} aktif · '
                                    '${adminProv.allUsers.where((u) => !u.isActive).length} askıda',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: AppRoles.all.map((roleKey) {
                                  final count = adminProv.allUsers
                                      .where((u) => u.role == roleKey)
                                      .length;
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceTile,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${AppRoles.labelOf(roleKey)}: $count',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1.38,
                          children: [
                            _StatCard(
                              icon: Icons.people_outline_rounded,
                              label: 'Toplam Kullanıcı',
                              value: '${stats.userCount}',
                            ),
                            _StatCard(
                              icon: Icons.checkroom_outlined,
                              label: 'Dolap Parçası',
                              value: '${stats.wardrobeItemCount}',
                            ),
                            _StatCard(
                              icon: Icons.auto_awesome_outlined,
                              label: 'Kayıtlı Kombin',
                              value: '${stats.outfitCount}',
                            ),
                            _StatCard(
                              icon: Icons.explore_outlined,
                              label: 'Keşfet Gönderisi',
                              value: '${stats.discoverPostCount}',
                            ),
                            _StatCard(
                              icon: Icons.chat_bubble_outline_rounded,
                              label: 'Stil Sorusu',
                              value: '${stats.styleRequestCount}',
                            ),
                            _StatCard(
                              icon: Icons.report_problem_outlined,
                              label: 'Açık Şikayet',
                              value: '${stats.openReportCount}',
                              isAlert: stats.openReportCount > 0,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 2. Kullanıcılar & Roller (Aramalı)
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                        child: SizedBox(
                          height: 42,
                          child: TextField(
                            controller: _userSearchCtrl,
                            onChanged: (v) => setState(() => _userQuery = v),
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              hintText: 'Kullanıcı adı veya e-posta ara...',
                              prefixIcon:
                                  const Icon(Icons.search_rounded, size: 18),
                              suffixIcon: _userQuery.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _userSearchCtrl.clear();
                                        setState(() => _userQuery = '');
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 17,
                                      ),
                                    )
                                  : null,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final q = _userQuery.trim().toLowerCase();
                            final users = q.isEmpty
                                ? adminProv.allUsers
                                : adminProv.allUsers
                                    .where(
                                      (u) =>
                                          u.displayName
                                              .toLowerCase()
                                              .contains(q) ||
                                          u.email.toLowerCase().contains(q),
                                    )
                                    .toList();

                            return ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                8,
                                16,
                                24,
                              ),
                              itemCount: users.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final u = users[index];
                                final isSelf = u.uid == currentAdmin?.uid;

                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceCard,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.borderHairline,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        u.displayName,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 7,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: u.isActive
                                                            ? AppColors
                                                                .successSoft
                                                            : AppColors
                                                                .errorSoft,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(999),
                                                      ),
                                                      child: Text(
                                                        isSelf
                                                            ? 'Sen'
                                                            : (u.isActive
                                                                ? 'Aktif'
                                                                : 'Askıda'),
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: u.isActive
                                                              ? AppColors
                                                                  .success
                                                              : AppColors.error,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 2),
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
                                            activeThumbColor:
                                                AppColors.inkPrimary,
                                            onChanged: isSelf
                                                ? null
                                                : (_) async {
                                                    final ok = await adminProv
                                                        .toggleUserActive(
                                                      target: u,
                                                      currentAdminUid:
                                                          currentAdmin?.uid ??
                                                              '',
                                                    );
                                                    if (!context.mounted ||
                                                        !ok) {
                                                      return;
                                                    }
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          u.isActive
                                                              ? '${u.displayName} askıya alındı.'
                                                              : '${u.displayName} tekrar aktifleştirildi.',
                                                        ),
                                                      ),
                                                    );
                                                  },
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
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
                                            backgroundColor:
                                                AppColors.surfaceTile,
                                            shape: const StadiumBorder(
                                              side: BorderSide.none,
                                            ),
                                            onSelected: isSelf
                                                ? null
                                                : (_) async {
                                                    if (sel) return;
                                                    final ok = await adminProv
                                                        .changeUserRole(
                                                      target: u,
                                                      newRole: roleKey,
                                                      currentAdminUid:
                                                          currentAdmin?.uid ??
                                                              '',
                                                    );
                                                    if (!context.mounted ||
                                                        !ok) {
                                                      return;
                                                    }
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          '${u.displayName} rolü "${AppRoles.labelOf(roleKey)}" olarak güncellendi.',
                                                        ),
                                                      ),
                                                    );
                                                  },
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // 3. Kataloglar (Kategori, Renk ve Gidilecek Yer Yönetimi)
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderHairline),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Kategoriler (${catalog.categories.length})',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _addCategoryDialog(adminProv, catalog),
                                    icon:
                                        const Icon(Icons.add_rounded, size: 18),
                                    label: const Text('Yeni Ekle'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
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
                                        side: BorderSide.none,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderHairline),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                        side: BorderSide.none,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderHairline),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                        side: BorderSide.none,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.isAlert = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isAlert;

  @override
  Widget build(BuildContext context) {
    final fg = isAlert ? AppColors.error : AppColors.inkPrimary;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isAlert ? AppColors.errorSoft : AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isAlert
              ? AppColors.error.withValues(alpha: 0.35)
              : AppColors.borderHairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 20, color: fg),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTheme.telemetryMono(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isAlert ? AppColors.error : AppColors.inkSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
