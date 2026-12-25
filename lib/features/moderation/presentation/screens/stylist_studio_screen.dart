// [STİLİST STÜDYOSU EKRANI] — Stil danışmanına özel çalışma alanı: Stil Soruları (görsel parça önerili), Stüdyo Kataloğu ve Paylaşımlarım.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';
import 'package:vardrop/features/moderation/models/stylist_studio_catalog.dart';
import 'package:vardrop/features/moderation/presentation/widgets/create_lookbook_sheet.dart';
import 'package:vardrop/features/moderation/providers/moderation_provider.dart';
import 'package:vardrop/features/style_assistant/models/style_request_model.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';

/// Ekran 14 — Stilist Stüdyosu (`stylist` için doğrudan ana çalışma alanı, `admin` için erişilebilir panel).
class StylistStudioScreen extends StatefulWidget {
  const StylistStudioScreen({super.key});

  @override
  State<StylistStudioScreen> createState() => _StylistStudioScreenState();
}

class _StylistStudioScreenState extends State<StylistStudioScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _selectedCatalogCategory = StylistStudioCatalog.categories.first;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this)
      ..addListener(() {
        if (mounted) setState(() {});
      });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().currentUser?.uid;
      if (uid != null) {
        context.read<ModerationProvider>().loadStylistDashboard(uid);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openCreateLookbook() {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const CreateLookbookSheet(),
    );
  }

  Future<void> _openAnswerSheet(StyleRequestModel req) async {
    final answerCtrl = TextEditingController();
    final catalog = context.read<CatalogProvider>();
    final selectedColors = <String>[];
    final selectedRecommendations = <StyleAttachment>[];
    var activeCat = StylistStudioCatalog.categories.first;
    final userAttached = req.effectiveAttachedItems;

    bool isRecommended(String imageUrl) =>
        selectedRecommendations.any((e) => e.imageUrl == imageUrl);

    void toggleRecommendation(StyleAttachment item) {
      if (isRecommended(item.imageUrl)) {
        selectedRecommendations.removeWhere((e) => e.imageUrl == item.imageUrl);
      } else if (selectedRecommendations.length < 6) {
        selectedRecommendations.add(item);
      }
    }

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final catItems = StylistStudioCatalog.byCategory(activeCat);
          final maxHeight = MediaQuery.of(ctx).size.height * 0.88;

          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(ctx).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 12, 6),
                      child: Column(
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
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${req.userName} İçin Stil Önerisi',
                                  style: Theme.of(ctx).textTheme.titleMedium,
                                ),
                              ),
                              IconButton(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                icon: const Icon(Icons.close_rounded, size: 20),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Kullanıcının sorusu
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceTile,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                req.question,
                                style: const TextStyle(fontSize: 13.5),
                              ),
                            ),
                            // Kullanıcının eklediği parçalar (varsa stilist içinden seçebilir!)
                            if (userAttached.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Text(
                                'Kullanıcının Gönderdiği Parçalar (Önermek için dokun)',
                                style: Theme.of(ctx)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: AppColors.inkPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 96,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: userAttached.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 8),
                                  itemBuilder: (ctx, i) {
                                    final item = userAttached[i];
                                    final sel = isRecommended(item.imageUrl);
                                    return _SelectableGarmentThumb(
                                      title: item.title,
                                      imageUrl: item.imageUrl,
                                      selected: sel,
                                      onTap: () => setModalState(
                                        () => toggleRecommendation(item),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                            // Kategorize Stüdyo Kataloğu seçici
                            const SizedBox(height: 16),
                            Text(
                              'Stüdyo Gardırobundan Parça Öner',
                              style: Theme.of(ctx)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: AppColors.inkPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 34,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount:
                                    StylistStudioCatalog.categories.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 6),
                                itemBuilder: (ctx, idx) {
                                  final cat =
                                      StylistStudioCatalog.categories[idx];
                                  final active = activeCat == cat;
                                  return ChoiceChip(
                                    label: Text(cat),
                                    selected: active,
                                    showCheckmark: false,
                                    selectedColor: AppColors.inkPrimary,
                                    backgroundColor: AppColors.surfaceTile,
                                    labelStyle: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: active
                                          ? AppColors.background
                                          : AppColors.inkPrimary,
                                    ),
                                    shape: const StadiumBorder(
                                      side: BorderSide.none,
                                    ),
                                    onSelected: (_) =>
                                        setModalState(() => activeCat = cat),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 102,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: catItems.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (ctx, i) {
                                  final item = catItems[i];
                                  final att = StyleAttachment(
                                    title: item.title,
                                    imageUrl: item.imageUrl,
                                  );
                                  final sel = isRecommended(item.imageUrl);
                                  return _SelectableGarmentThumb(
                                    title: item.title,
                                    imageUrl: item.imageUrl,
                                    selected: sel,
                                    onTap: () => setModalState(
                                      () => toggleRecommendation(att),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: answerCtrl,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                hintText:
                                    'Kombin ve stil tavsiyeni buraya yaz...',
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: catalog.colors.take(8).map((c) {
                                final sel = selectedColors.contains(c.id);
                                return FilterChip(
                                  label: Text(
                                    c.name,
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
                                  backgroundColor: AppColors.surfaceTile,
                                  shape: const StadiumBorder(
                                    side: BorderSide.none,
                                  ),
                                  onSelected: (v) {
                                    setModalState(() {
                                      if (v) {
                                        selectedColors.add(c.id);
                                      } else {
                                        selectedColors.remove(c.id);
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                      child: ElevatedButton(
                        onPressed: () {
                          if (answerCtrl.text.trim().isEmpty &&
                              selectedRecommendations.isEmpty) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Lütfen bir öneri notu yazın veya parça seçin.',
                                ),
                              ),
                            );
                            return;
                          }
                          if (answerCtrl.text.trim().isEmpty) {
                            answerCtrl.text =
                                'Seçtiğim parçalarla harika bir uyum yakalayabilirsin!';
                          }
                          Navigator.of(ctx).pop(true);
                        },
                        child: Text(
                          selectedRecommendations.isEmpty
                              ? 'Yanıtı Gönder'
                              : 'Öneriyi Gönder (${selectedRecommendations.length} parça)',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    if (confirmed != true || !mounted) return;
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final ok = await context.read<ModerationProvider>().answerRequest(
          request: req,
          stylistId: user.uid,
          stylistName: user.displayName,
          answer: answerCtrl.text,
          recommendedColorIds: selectedColors,
          recommendedItems: selectedRecommendations,
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '${req.userName} için stil önerin gönderildi!'
              : 'Yanıt gönderilemedi.',
        ),
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'approved':
        return 'Yayında ✓';
      case 'pending':
        return 'Onay Bekliyor';
      case 'rejected':
        return 'Reddedildi';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mod = context.watch<ModerationProvider>();
    final auth = context.watch<AuthProvider>();
    final uid = auth.currentUser?.uid ?? '';
    final isStandaloneStylist = auth.role == AppRoles.stylist;
    final catalogItems =
        StylistStudioCatalog.byCategory(_selectedCatalogCategory);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stilist Stüdyosu',
              style: AppTheme.displaySerif(
                fontSize: 21,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isStandaloneStylist)
              Text(
                auth.currentUser?.displayName ?? '',
                style: Theme.of(context).textTheme.labelMedium,
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: () => mod.loadStylistDashboard(uid),
            icon: const Icon(Icons.refresh_rounded, size: 20),
          ),
          if (isStandaloneStylist)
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
          labelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          tabs: [
            Tab(text: 'Sorular (${mod.openStyleRequests.length})'),
            const Tab(text: 'Gardırop'),
            Tab(text: 'Paylaşımlar (${mod.myLookbooks.length})'),
          ],
        ),
      ),
      floatingActionButton: _tabController.index == 2
          ? FloatingActionButton.extended(
              onPressed: _openCreateLookbook,
              backgroundColor: AppColors.inkPrimary,
              foregroundColor: AppColors.background,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Yeni Kombin',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      body: mod.isLoading
          ? const AppLoadingView(message: 'Stilist verileri yükleniyor...')
          : TabBarView(
              controller: _tabController,
              children: [
                // 1. Sekme: Danışan Stil Soruları (Ana İş)
                mod.openStyleRequests.isEmpty
                    ? const AppEmptyView(
                        icon: Icons.inbox_outlined,
                        title: 'Bekleyen stil sorusu yok',
                        subtitle:
                            'Kullanıcıların kıyafet ekleyip gönderdiği stil soruları burada listelenir.',
                      )
                    : RefreshIndicator(
                        color: AppColors.inkPrimary,
                        onRefresh: () => mod.loadStylistDashboard(uid),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
                          itemCount: mod.openStyleRequests.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final req = mod.openStyleRequests[index];
                            final attached = req.effectiveAttachedItems;
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceCard,
                                borderRadius: BorderRadius.circular(14),
                                border:
                                    Border.all(color: AppColors.borderHairline),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 15,
                                        backgroundColor: AppColors.inkPrimary,
                                        child: Text(
                                          req.userName.isNotEmpty
                                              ? req.userName[0].toUpperCase()
                                              : 'Ü',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.background,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          req.userName,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    req.question,
                                    style: const TextStyle(fontSize: 13.5),
                                  ),
                                  if (attached.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      height: 74,
                                      child: ListView.separated(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: attached.length,
                                        separatorBuilder: (_, _) =>
                                            const SizedBox(width: 8),
                                        itemBuilder: (ctx, i) => SizedBox(
                                          width: 64,
                                          child: AppNetworkImage(
                                            imageUrl: attached[i].imageUrl,
                                            fit: BoxFit.contain,
                                            borderRadius: 10,
                                            backgroundColor:
                                                AppColors.surfaceTile,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    height: 38,
                                    child: ElevatedButton.icon(
                                      onPressed: () => _openAnswerSheet(req),
                                      icon: const Icon(
                                        Icons.auto_fix_high_outlined,
                                        size: 16,
                                      ),
                                      label: const Text(
                                        'Parça Öner & Yanıtla',
                                        style: TextStyle(fontSize: 12.5),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                // 2. Sekme: Kategorize Stüdyo Gardırobu
                Column(
                  children: [
                    SizedBox(
                      height: 48,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        itemCount: StylistStudioCatalog.categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 6),
                        itemBuilder: (context, index) {
                          final cat = StylistStudioCatalog.categories[index];
                          final active = _selectedCatalogCategory == cat;
                          return ChoiceChip(
                            label: Text(cat),
                            selected: active,
                            showCheckmark: false,
                            selectedColor: AppColors.inkPrimary,
                            backgroundColor: AppColors.surfaceTile,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: active
                                  ? AppColors.background
                                  : AppColors.inkPrimary,
                            ),
                            shape: const StadiumBorder(side: BorderSide.none),
                            onSelected: (_) =>
                                setState(() => _selectedCatalogCategory = cat),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                        itemCount: catalogItems.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 0.74,
                        ),
                        itemBuilder: (context, index) {
                          final item = catalogItems[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: AppColors.borderHairline),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: AppNetworkImage(
                                    imageUrl: item.imageUrl,
                                    fit: BoxFit.contain,
                                    borderRadius: 0,
                                    backgroundColor: AppColors.surfaceTile,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 5,
                                  ),
                                  child: Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                // 3. Sekme: Keşfet Paylaşımlarım
                mod.myLookbooks.isEmpty
                    ? AppEmptyView(
                        icon: Icons.style_outlined,
                        title: 'Henüz kombin paylaşmadın',
                        subtitle:
                            'Keşfet akışı için onaylı kombin paylaşımlarını buradan gönderebilirsin.',
                        actionLabel: '+ Yeni Kombin',
                        onAction: _openCreateLookbook,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 84),
                        itemCount: mod.myLookbooks.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final post = mod.myLookbooks[index];
                          final isApproved = post.status == 'approved';
                          final isRejected = post.status == 'rejected';
                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            tileColor: AppColors.surfaceTile,
                            leading: SizedBox(
                              width: 52,
                              height: 52,
                              child: AppNetworkImage(
                                imageUrl: post.imageUrl,
                                fit: BoxFit.contain,
                                borderRadius: 10,
                                backgroundColor: AppColors.background,
                              ),
                            ),
                            title: Text(
                              post.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isApproved
                                      ? AppColors.successSoft
                                      : isRejected
                                          ? AppColors.error
                                              .withValues(alpha: 0.12)
                                          : AppColors.background,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  _statusLabel(post.status),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isApproved
                                        ? AppColors.success
                                        : isRejected
                                            ? AppColors.error
                                            : AppColors.inkPrimary,
                                  ),
                                ),
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () =>
                                  mod.deleteMyLookbook(post.id, uid),
                            ),
                          );
                        },
                      ),
              ],
            ),
    );
  }
}

class _SelectableGarmentThumb extends StatelessWidget {
  const _SelectableGarmentThumb({
    required this.title,
    required this.imageUrl,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String imageUrl;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 78,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.inkPrimary : AppColors.borderHairline,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AppNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.contain,
                      borderRadius: 6,
                      backgroundColor: AppColors.surfaceTile,
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          color: AppColors.inkPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 12,
                          color: AppColors.background,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
