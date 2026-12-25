// [KLASÖRLERİM VE BEĞENDİKLERİM EKRANI] — Özel klasörler, bavul listeleri ve beğeniler.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/discover/models/discover_models.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';

/// Ekran 11 — Klasörlerim, Valiz Listelerim ve Beğendiklerim.
/// [packingOnly] true olduğunda (Takvim'deki valiz ikonundan açılınca) yalnızca Valiz Listelerini gösterir.
class CollectionsScreen extends StatefulWidget {
  const CollectionsScreen({super.key, this.packingOnly = false});

  final bool packingOnly;

  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    if (!widget.packingOnly) {
      _tabController = TabController(length: 3, vsync: this)
        ..addListener(() {
          if (mounted) setState(() {});
        });
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _openCreateDialog(
    DiscoverProvider discover, {
    required bool isPacking,
  }) async {
    final ctrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isPacking ? 'Yeni Valiz Listesi' : 'Yeni Klasör'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: isPacking
                ? 'Örn. Antalya Tatili Valizi'
                : 'Örn. Ofis Kombinlerim',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Oluştur',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (ok != true || ctrl.text.trim().isEmpty || !mounted) return;
    await discover.createCollection(
      name: ctrl.text.trim(),
      collectionType: isPacking ? 'packing_list' : 'lookbook',
    );
  }

  void _openCollectionDetail(SavedCollectionModel collection) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _CollectionDetailPage(collection: collection),
      ),
    );
  }

  Widget _buildCollectionGrid({
    required DiscoverProvider discover,
    required List<SavedCollectionModel> items,
    required bool isPacking,
  }) {
    if (items.isEmpty) {
      return AppEmptyView(
        icon: isPacking ? Icons.luggage_outlined : Icons.folder_open_outlined,
        title: isPacking ? 'Henüz valiz listen yok' : 'Henüz klasörün yok',
        subtitle: isPacking
            ? 'Seyahatlerin için götüreceğin kıyafet ve kombinleri tek valiz listesinde topla.'
            : 'Beğendiğin kombinleri ve kendi parçalarını özel klasörlerde düzenle.',
        actionLabel: isPacking ? '+ Valiz Listesi Oluştur' : '+ Klasör Oluştur',
        onAction: () => _openCreateDialog(discover, isPacking: isPacking),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, index) {
        final col = items[index];
        return GestureDetector(
          onTap: () => _openCollectionDetail(col),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AppNetworkImage(
                        imageUrl: col.coverImageUrl ?? '',
                        borderRadius: 16,
                        fallbackIcon: isPacking
                            ? Icons.luggage_outlined
                            : Icons.folder_outlined,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                        ),
                        onPressed: () => discover.deleteCollection(col.id),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                col.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${col.itemCount} kayıtlı öğe',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final discover = context.watch<DiscoverProvider>();
    final folders =
        discover.collections.where((c) => !c.isPackingList).toList();
    final packingLists =
        discover.collections.where((c) => c.isPackingList).toList();

    if (widget.packingOnly) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('Valiz Listelerim')),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _openCreateDialog(discover, isPacking: true),
          backgroundColor: AppColors.inkPrimary,
          foregroundColor: AppColors.background,
          shape: const CircleBorder(),
          tooltip: 'Yeni Valiz Listesi',
          child: const Icon(Icons.add_rounded),
        ),
        body: _buildCollectionGrid(
          discover: discover,
          items: packingLists,
          isPacking: true,
        ),
      );
    }

    final currentTab = _tabController?.index ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kaydedilenler'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.inkPrimary,
          unselectedLabelColor: AppColors.inkSecondary,
          indicatorColor: AppColors.inkPrimary,
          labelPadding: const EdgeInsets.symmetric(horizontal: 6),
          labelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          tabs: [
            Tab(text: 'Klasörler (${folders.length})'),
            Tab(text: 'Valizler (${packingLists.length})'),
            Tab(text: 'Beğeniler (${discover.likes.length})'),
          ],
        ),
      ),
      floatingActionButton: currentTab == 2
          ? null
          : FloatingActionButton(
              onPressed: () => _openCreateDialog(
                discover,
                isPacking: currentTab == 1,
              ),
              backgroundColor: AppColors.inkPrimary,
              foregroundColor: AppColors.background,
              shape: const CircleBorder(),
              tooltip: currentTab == 1 ? 'Yeni Valiz Listesi' : 'Yeni Klasör',
              child: const Icon(Icons.add_rounded),
            ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCollectionGrid(
            discover: discover,
            items: folders,
            isPacking: false,
          ),
          _buildCollectionGrid(
            discover: discover,
            items: packingLists,
            isPacking: true,
          ),
          discover.likes.isEmpty
              ? const AppEmptyView(
                  icon: Icons.favorite_border_rounded,
                  title: 'Henüz beğendiğin bir gönderi yok',
                  subtitle:
                      'Keşfet akışında beğendiğin kombinler burada tek listede toplanır.',
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
                  itemCount: discover.likes.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.82,
                  ),
                  itemBuilder: (context, index) {
                    final like = discover.likes[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SizedBox(
                            width: double.infinity,
                            child: AppNetworkImage(
                              imageUrl: like.postImageUrl,
                              borderRadius: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          like.postTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ],
      ),
    );
  }
}

class _CollectionDetailPage extends StatefulWidget {
  const _CollectionDetailPage({required this.collection});

  final SavedCollectionModel collection;

  @override
  State<_CollectionDetailPage> createState() => _CollectionDetailPageState();
}

class _CollectionDetailPageState extends State<_CollectionDetailPage> {
  late Future<List<SavedCollectionItemModel>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = context
        .read<DiscoverProvider>()
        .fetchCollectionItems(widget.collection.id);
  }

  @override
  Widget build(BuildContext context) {
    final discover = context.watch<DiscoverProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(widget.collection.name)),
      body: FutureBuilder<List<SavedCollectionItemModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoadingView(message: 'Liste yükleniyor...');
          }
          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return const AppEmptyView(
              icon: Icons.bookmarks_outlined,
              title: 'Bu klasörde henüz kayıt yok',
              subtitle:
                  'Dolabındaki parçalardan, kombinlerinden veya Keşfet akışından buraya öğe ekleyebilirsin.',
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: AppNetworkImage(
                            imageUrl: item.previewImageUrl,
                            borderRadius: 16,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  AppColors.background.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              item.targetTypeLabel,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () async {
                              await discover.removeFromCollection(
                                collection: widget.collection,
                                item: item,
                              );
                              if (!mounted) return;
                              setState(_reload);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.previewTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
