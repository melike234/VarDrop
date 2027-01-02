// [YÖNETİCİ (ADMİN) PANELİ EKRANI] — Rol değiştirme, hesap askıya alma ve örnek veri yükleme.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/constants/firestore_paths.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/widgets/app_loading_view.dart';
import 'package:vardrop/widgets/app_network_image.dart';
import 'package:vardrop/providers/admin_analytics_provider.dart';
import 'package:vardrop/providers/auth_provider.dart';
import 'package:vardrop/providers/discover_provider.dart';
import 'package:vardrop/models/catalog_models.dart';
import 'package:vardrop/providers/catalog_provider.dart';

/// Ekran 18 — Admin Paneli (Kullanıcı & Rol Yönetimi, Katalog CRUD ve Sistem Özeti).
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _userSearchCtrl = TextEditingController();
  String _userQuery = '';

  static const List<({String hex, String name})> _colorPresets = [
    // Nötrler & Griler
    (hex: '#111111', name: 'Siyah'),
    (hex: '#343A40', name: 'Antrasit'),
    (hex: '#6C757D', name: 'Füme'),
    (hex: '#ADB5BD', name: 'Açık Gri'),
    (hex: '#F5F0E6', name: 'Krem'),
    (hex: '#FFFFFF', name: 'Beyaz'),
    // Toprak & Bej Tonları
    (hex: '#D8C3A5', name: 'Bej'),
    (hex: '#B8A99A', name: 'Vizon'),
    (hex: '#C19A6B', name: 'Camel'),
    (hex: '#B5651D', name: 'Tarçın'),
    (hex: '#8B5A2B', name: 'Taba'),
    (hex: '#5C4033', name: 'Acı Kahve'),
    // Kırmızı, Bordo & Pembe Tonları
    (hex: '#E50010', name: 'Kırmızı'),
    (hex: '#800020', name: 'Bordo'),
    (hex: '#C0392B', name: 'Kiremit'),
    (hex: '#FF6F61', name: 'Mercan'),
    (hex: '#E07A5F', name: 'Somon'),
    (hex: '#FFDAB9', name: 'Şeftali'),
    (hex: '#F4A7B9', name: 'Pudra Pembe'),
    (hex: '#D46A92', name: 'Gül Kurusu'),
    (hex: '#C71585', name: 'Fuşya'),
    // Sarı, Hardal & Turuncu
    (hex: '#E67E22', name: 'Turuncu'),
    (hex: '#D4AF37', name: 'Hardal'),
    (hex: '#E6B800', name: 'Sarı'),
    // Yeşil & Haki Tonları
    (hex: '#556B2F', name: 'Haki'),
    (hex: '#2E5A44', name: 'Orman Yeşili'),
    (hex: '#007F5F', name: 'Zümrüt'),
    (hex: '#4A7C59', name: 'Adaçayı'),
    (hex: '#98C1A8', name: 'Mint Yeşili'),
    (hex: '#1B4965', name: 'Petrol'),
    // Mavi, Lacivert & Mor Tonları
    (hex: '#1E3A5F', name: 'Lacivert'),
    (hex: '#1D4ED8', name: 'Saks Mavi'),
    (hex: '#3B6998', name: 'Denim Mavi'),
    (hex: '#7BAFD4', name: 'Bebe Mavi'),
    (hex: '#2A9D8F', name: 'Turkuaz'),
    (hex: '#4A154B', name: 'Mürdüm'),
    (hex: '#5E3A8C', name: 'Mor'),
    (hex: '#C9A0DC', name: 'Lila'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminAnalyticsProvider>().loadAdminDashboard();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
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
    if (added) {
      await catalogProv.loadCatalogs(force: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${ctrl.text.trim()}" kategorisi eklendi.')),
        );
      }
    }
  }

  Future<void> _addColorDialog(
    AdminAnalyticsProvider adminProv,
    CatalogProvider catalogProv,
  ) async {
    var selectedHex = _colorPresets.first.hex;
    final ctrl = TextEditingController(text: _colorPresets.first.name);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Yeni Renk Ekle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: ctrl,
                  decoration: const InputDecoration(
                    hintText: 'Renk adı (örn. Antrasit)',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Renk Tonu Seç (${_colorPresets.length} ton)',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _colorPresets.map((preset) {
                    final sel = selectedHex == preset.hex;
                    final color = Color(
                      int.parse(preset.hex.replaceFirst('#', '0xFF')),
                    );
                    return Tooltip(
                      message: preset.name,
                      child: GestureDetector(
                        onTap: () => setDialogState(() {
                          selectedHex = preset.hex;
                          ctrl.text = preset.name;
                        }),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: sel
                                  ? AppColors.inkPrimary
                                  : AppColors.borderHairline,
                              width: sel ? 2.5 : 1,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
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
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Ekle'),
            ),
          ],
        ),
      ),
    );

    if (ok != true || ctrl.text.trim().isEmpty || !mounted) return;
    final added = await adminProv.addColorItem(
      name: ctrl.text,
      hexCode: selectedHex,
      sortOrder: catalogProv.colors.length + 1,
    );
    if (added) {
      await catalogProv.loadCatalogs(force: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${ctrl.text.trim()}" rengi eklendi.')),
        );
      }
    }
  }

  Future<void> _addOccasionDialog(
    AdminAnalyticsProvider adminProv,
    CatalogProvider catalogProv,
  ) async {
    final ctrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Yeni Gidilecek Yer Ekle'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: 'Ortam adı (örn. Seyahat, Kahve)',
          ),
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
    );

    if (ok != true || ctrl.text.trim().isEmpty || !mounted) return;
    final added = await adminProv.addOccasionItem(
      name: ctrl.text,
      sortOrder: catalogProv.occasions.length + 1,
    );
    if (added) {
      await catalogProv.loadCatalogs(force: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${ctrl.text.trim()}" ortamı eklendi.')),
        );
      }
    }
  }

  Future<void> _confirmDeleteCatalog({
    required AdminAnalyticsProvider adminProv,
    required CatalogProvider catalogProv,
    required String collectionPath,
    required String docId,
    required String label,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Katalog Öğesini Sil'),
        content: Text('"$label" katalogdan silinsin mi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Sil',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final deleted = await adminProv.deleteCatalogItem(
      collectionPath: collectionPath,
      docId: docId,
    );
    if (deleted) {
      await catalogProv.loadCatalogs(force: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"$label" silindi.')),
        );
      }
    }
  }

  Future<void> _openExternalPanel(
    String route,
    AdminAnalyticsProvider adminProv,
  ) async {
    await context.push(route);
    if (mounted) {
      await adminProv.loadAdminDashboard();
    }
  }

  Future<void> _showStyleRequestsSheet(
    BuildContext context,
    AdminAnalyticsProvider adminProv,
  ) async {
    final requests = adminProv.allStyleRequests;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (ctx, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderHairline,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Stil Soruları (${requests.length})',
                    style: AppTheme.displaySerif(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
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
              child: requests.isEmpty
                  ? const Center(
                      child: Text('Henüz stil sorusu bulunmuyor.'),
                    )
                  : ListView.separated(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.all(16),
                      itemCount: requests.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (ctx, i) {
                        final req = requests[i];
                        final isAnswered = req.isAnswered;
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.borderHairline,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      req.userName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isAnswered
                                          ? AppColors.successSoft
                                          : AppColors.surfaceTile,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      isAnswered
                                          ? 'Yanıtlandı'
                                          : 'Yanıt Bekliyor',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: isAnswered
                                            ? AppColors.success
                                            : AppColors.inkSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                req.question,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: AppColors.inkPrimary,
                                ),
                              ),
                              if (isAnswered &&
                                  (req.answer?.isNotEmpty ?? false)) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceTile,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${req.stylistName ?? 'Stilist'}: ${req.answer!}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.inkSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDiscoverPostsSheet(BuildContext context) async {
    final discover = context.read<DiscoverProvider>();
    if (discover.posts.isEmpty) {
      await discover.loadAll();
    }
    if (!context.mounted) return;
    final posts = discover.posts;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (ctx, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderHairline,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Yayındaki Keşfet Gönderileri (${posts.length})',
                    style: AppTheme.displaySerif(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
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
              child: posts.isEmpty
                  ? const Center(
                      child: Text('Henüz yayında gönderi bulunmuyor.'),
                    )
                  : ListView.separated(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.all(16),
                      itemCount: posts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (ctx, i) {
                        final p = posts[i];
                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => showModalBottomSheet<void>(
                            context: ctx,
                            isScrollControlled: true,
                            backgroundColor: AppColors.background,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(18),
                              ),
                            ),
                            builder: (previewCtx) => SafeArea(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  12,
                                  20,
                                  24,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Center(
                                      child: Container(
                                        width: 36,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: AppColors.borderHairline,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    AspectRatio(
                                      aspectRatio: 4 / 5,
                                      child: AppNetworkImage(
                                        imageUrl: p.imageUrl,
                                        borderRadius: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      p.title,
                                      style: AppTheme.displaySerif(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${p.authorName} · ${p.likeCount} beğeni',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.inkSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (p.description.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        p.description,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          height: 1.45,
                                          color: AppColors.inkPrimary,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 16),
                                    OutlinedButton(
                                      onPressed: () =>
                                          Navigator.of(previewCtx).pop(),
                                      child: const Text('Kapat'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.borderHairline,
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 52,
                                  height: 64,
                                  child: AppNetworkImage(
                                    imageUrl: p.imageUrl,
                                    borderRadius: 8,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${p.authorName} · ${p.likeCount} beğeni',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.inkSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: AppColors.inkSecondary,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminProv = context.watch<AdminAnalyticsProvider>();
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final currentAdmin = auth.currentUser;
    final stats = adminProv.systemStats;

    return Scaffold(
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
              onSelected: (route) => _openExternalPanel(route, adminProv),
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
          bottom: TabBar(
            controller: _tabController,
            labelColor: AppColors.inkPrimary,
            unselectedLabelColor: AppColors.inkSecondary,
            indicatorColor: AppColors.inkPrimary,
            padding: EdgeInsets.zero,
            labelPadding: EdgeInsets.zero,
            labelStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            unselectedLabelStyle: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
            tabs: const [
              Tab(text: 'Sistem Özeti'),
              Tab(text: 'Kullanıcılar'),
              Tab(text: 'Kataloglar'),
            ],
          ),
        ),
        body: adminProv.isAdminLoading
            ? const AppLoadingView(message: 'Yönetim verileri yükleniyor...')
            : TabBarView(
                controller: _tabController,
                children: [
                  // 1. Sistem Özeti (Executive Dashboard)
                  RefreshIndicator(
                    color: AppColors.inkPrimary,
                    onRefresh: adminProv.loadAdminDashboard,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // Rol Dağılımı & Hesap Durumu Özet Kartı (Tıklanınca Kullanıcılar sekmesine gider)
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _tabController.animateTo(1),
                          child: Container(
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
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${adminProv.allUsers.where((u) => u.isActive).length} aktif · '
                                          '${adminProv.allUsers.where((u) => !u.isActive).length} askıda',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium,
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          size: 16,
                                          color: AppColors.inkSecondary,
                                        ),
                                      ],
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
                              onTap: () => _tabController.animateTo(1),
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
                              onTap: () => _showDiscoverPostsSheet(context),
                            ),
                            _StatCard(
                              icon: Icons.chat_bubble_outline_rounded,
                              label: 'Stil Sorusu',
                              value: '${stats.styleRequestCount}',
                              onTap: () =>
                                  _showStyleRequestsSheet(context, adminProv),
                            ),
                            _StatCard(
                              icon: Icons.report_problem_outlined,
                              label: 'Açık Şikayet',
                              value: '${stats.openReportCount}',
                              isAlert: stats.openReportCount > 0,
                              onTap: () => _openExternalPanel(
                                '/moderator?tab=1',
                                adminProv,
                              ),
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
                                        deleteIcon: const Icon(
                                          Icons.close_rounded,
                                          size: 15,
                                        ),
                                        onDeleted: () => _confirmDeleteCatalog(
                                          adminProv: adminProv,
                                          catalogProv: catalog,
                                          collectionPath:
                                              FirestorePaths.categories,
                                          docId: c.id,
                                          label: c.name,
                                        ),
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
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Renkler (${catalog.colors.length})',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _addColorDialog(adminProv, catalog),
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
                                        deleteIcon: const Icon(
                                          Icons.close_rounded,
                                          size: 15,
                                        ),
                                        onDeleted: () => _confirmDeleteCatalog(
                                          adminProv: adminProv,
                                          catalogProv: catalog,
                                          collectionPath: FirestorePaths.colors,
                                          docId: c.id,
                                          label: c.name,
                                        ),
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
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Gidilecek Yerler (${catalog.occasions.length})',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _addOccasionDialog(adminProv, catalog),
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
                                children: catalog.occasions
                                    .map(
                                      (o) => Chip(
                                        label: Text(
                                          o.name,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                        backgroundColor: AppColors.surfaceTile,
                                        side: BorderSide.none,
                                        deleteIcon: const Icon(
                                          Icons.close_rounded,
                                          size: 15,
                                        ),
                                        onDeleted: () => _confirmDeleteCatalog(
                                          adminProv: adminProv,
                                          catalogProv: catalog,
                                          collectionPath:
                                              FirestorePaths.occasions,
                                          docId: o.id,
                                          label: o.name,
                                        ),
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
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.isAlert = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isAlert;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = isAlert ? AppColors.error : AppColors.inkPrimary;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 20, color: fg),
                if (onTap != null)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: fg.withValues(alpha: 0.65),
                  ),
              ],
            ),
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
      ),
    );
  }
}
