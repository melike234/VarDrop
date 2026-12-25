// [KLASÖRLERİM VE BEĞENDİKLERİM EKRANI] — Özel klasörler, bavul listeleri ve beğeniler.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/discover/models/discover_models.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';
import 'package:vardrop/features/outfits/models/outfit_model.dart';
import 'package:vardrop/features/outfits/presentation/widgets/outfit_collage_preview.dart';
import 'package:vardrop/features/outfits/providers/outfit_provider.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Ekran 11 — Kaydedilenler (Keşfet Klasörleri ve Beğenilen Gönderiler).
class CollectionsScreen extends StatefulWidget {
  const CollectionsScreen({super.key});

  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _openCreateDialog(DiscoverProvider discover) async {
    final ctrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Yeni Klasör'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Örn. Ofis İlhamları, Yaz Kombinleri',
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
    final created = await discover.createCollection(
      name: ctrl.text.trim(),
      collectionType: 'lookbook',
    );
    if (!mounted || created == null) return;
    _openCollectionDetail(created);
  }

  void _openCollectionDetail(SavedCollectionModel collection) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CollectionDetailPage(collection: collection),
      ),
    );
  }

  Widget _buildCollectionGrid({
    required DiscoverProvider discover,
    required List<SavedCollectionModel> items,
  }) {
    if (items.isEmpty) {
      return AppEmptyView(
        icon: Icons.folder_open_outlined,
        title: 'Henüz klasörün yok',
        subtitle:
            'Keşfet\'te beğendiğin kombinleri veya ilham panolarını özel klasörlerde topla.',
        actionLabel: '+ Klasör Oluştur',
        onAction: () => _openCreateDialog(discover),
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
                      child: CollectionCoverCollage(
                        imageUrls: discover.previewUrlsForCollection(col.id),
                        fallbackUrl: col.coverImageUrl,
                        isPacking: false,
                        borderRadius: 16,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Material(
                        color: AppColors.background.withValues(alpha: 0.88),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => discover.deleteCollection(col.id),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 16,
                              color: AppColors.inkPrimary,
                            ),
                          ),
                        ),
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
    final folders = discover.collections;
    final currentTab = _tabController.index;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kaydedilenler'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.inkPrimary,
          unselectedLabelColor: AppColors.inkSecondary,
          indicatorColor: AppColors.inkPrimary,
          padding: EdgeInsets.zero,
          labelPadding: EdgeInsets.zero,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          tabs: [
            Tab(text: 'Klasörler (${folders.length})'),
            Tab(text: 'Beğendiklerim (${discover.likes.length})'),
          ],
        ),
      ),
      floatingActionButton: currentTab == 1
          ? null
          : FloatingActionButton(
              onPressed: () => _openCreateDialog(discover),
              backgroundColor: AppColors.inkPrimary,
              foregroundColor: AppColors.background,
              shape: const CircleBorder(),
              tooltip: 'Yeni Klasör',
              child: const Icon(Icons.add_rounded),
            ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCollectionGrid(
            discover: discover,
            items: folders,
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

/// Klasör veya Valiz kapak kartı: 2+ öğe varsa 2x2 flat-lay kolaj gösterir.
class CollectionCoverCollage extends StatelessWidget {
  const CollectionCoverCollage({
    super.key,
    required this.imageUrls,
    this.fallbackUrl,
    required this.isPacking,
    this.borderRadius = 14,
  });

  final List<String> imageUrls;
  final String? fallbackUrl;
  final bool isPacking;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final urls = imageUrls.where((u) => u.trim().isNotEmpty).take(4).toList();
    if (urls.length < 2) {
      return AppNetworkImage(
        imageUrl: urls.isNotEmpty ? urls.first : (fallbackUrl ?? ''),
        fit: BoxFit.contain,
        borderRadius: borderRadius,
        backgroundColor: AppColors.surfaceTile,
        fallbackIcon:
            isPacking ? Icons.luggage_outlined : Icons.folder_outlined,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceTile,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.borderHairline, width: 0.8),
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(5),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 4.0;
          final rows = urls.length > 2 ? 2 : 1;
          final cellW = (constraints.maxWidth - gap) / 2;
          final cellH = (constraints.maxHeight - gap * (rows - 1)) / rows;

          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: urls
                .map(
                  (url) => SizedBox(
                    width: cellW,
                    height: cellH,
                    child: AppNetworkImage(
                      imageUrl: url,
                      fit: BoxFit.contain,
                      borderRadius: 6,
                      backgroundColor: AppColors.background,
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}

/// Klasör veya Valiz içeriği — doğrudan dolaptan kıyafet veya kayıtlı kombin ekleme destekli.
class CollectionDetailPage extends StatefulWidget {
  const CollectionDetailPage({super.key, required this.collection});

  final SavedCollectionModel collection;

  @override
  State<CollectionDetailPage> createState() => _CollectionDetailPageState();
}

class _CollectionDetailPageState extends State<CollectionDetailPage> {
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

  Future<void> _openAddItemsSheet() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CollectionItemPickerSheet(collection: widget.collection),
    );
    if (added == true && mounted) {
      setState(_reload);
    }
  }

  @override
  Widget build(BuildContext context) {
    final discover = context.watch<DiscoverProvider>();
    final currentCol = discover.collections.firstWhere(
      (c) => c.id == widget.collection.id,
      orElse: () => widget.collection,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(currentCol.name)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddItemsSheet,
        backgroundColor: AppColors.inkPrimary,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text(
          'Parça / Kombin Ekle',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      body: FutureBuilder<List<SavedCollectionItemModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AppLoadingView(message: 'Liste yükleniyor...');
          }
          final items = snapshot.data ?? const [];
          if (items.isEmpty) {
            return AppEmptyView(
              icon: currentCol.isPackingList
                  ? Icons.luggage_outlined
                  : Icons.bookmarks_outlined,
              title: currentCol.isPackingList
                  ? 'Bu valiz listesi henüz boş'
                  : 'Bu klasörde henüz kayıt yok',
              subtitle:
                  'Aşağıdaki butondan dolabındaki kıyafetleri veya kayıtlı kombinlerini tek seferde seçip ekleyebilirsin.',
              actionLabel: '+ Dolabımdan Ekle',
              onAction: _openAddItemsSheet,
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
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
                            fit: BoxFit.contain,
                            borderRadius: 16,
                            backgroundColor: AppColors.surfaceTile,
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
                                collection: currentCol,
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

/// Klasör veya valiz içinden dolaptaki kıyafetleri ve kombinleri çoklu seçip ekleme penceresi.
class _CollectionItemPickerSheet extends StatefulWidget {
  const _CollectionItemPickerSheet({required this.collection});

  final SavedCollectionModel collection;

  @override
  State<_CollectionItemPickerSheet> createState() =>
      _CollectionItemPickerSheetState();
}

class _CollectionItemPickerSheetState
    extends State<_CollectionItemPickerSheet> {
  final Set<String> _pickedWardrobeIds = {};
  final Set<String> _pickedOutfitIds = {};
  bool _saving = false;

  int get _totalPicked =>
      _pickedWardrobeIds.length + _pickedOutfitIds.length;

  Future<void> _saveSelected(
    List<WardrobeItemModel> allItems,
    List<OutfitModel> allOutfits,
  ) async {
    if (_totalPicked == 0 || _saving) return;
    setState(() => _saving = true);

    final discover = context.read<DiscoverProvider>();
    var latestCol = discover.collections.firstWhere(
      (c) => c.id == widget.collection.id,
      orElse: () => widget.collection,
    );

    for (final item in allItems.where((i) => _pickedWardrobeIds.contains(i.id))) {
      await discover.saveToCollection(
        collection: latestCol,
        targetType: 'wardrobe_item',
        targetId: item.id,
        previewTitle: item.title,
        previewImageUrl: item.imageUrl,
      );
      latestCol = discover.collections.firstWhere(
        (c) => c.id == widget.collection.id,
        orElse: () => latestCol,
      );
    }

    for (final outfit in allOutfits.where((o) => _pickedOutfitIds.contains(o.id))) {
      await discover.saveToCollection(
        collection: latestCol,
        targetType: 'outfit',
        targetId: outfit.id,
        previewTitle: outfit.name,
        previewImageUrl: outfit.coverImageUrl ?? '',
      );
      latestCol = discover.collections.firstWhere(
        (c) => c.id == widget.collection.id,
        orElse: () => latestCol,
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$_totalPicked öğe "${widget.collection.name}" içine eklendi!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final outfitProv = context.watch<OutfitProvider>();
    final activeItems = wardrobe.activeItems;
    final outfits = outfitProv.outfits;
    final maxHeight = MediaQuery.of(context).size.height * 0.85;

    return DefaultTabController(
      length: 2,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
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
                            '"${widget.collection.name}" İçine Ekle',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              TabBar(
                labelColor: AppColors.inkPrimary,
                unselectedLabelColor: AppColors.inkSecondary,
                indicatorColor: AppColors.inkPrimary,
                tabs: [
                  Tab(text: 'Parçalarım (${activeItems.length})'),
                  Tab(text: 'Kombinlerim (${outfits.length})'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    activeItems.isEmpty
                        ? const AppEmptyView(
                            icon: Icons.checkroom_outlined,
                            title: 'Dolabında henüz parça yok',
                            subtitle: 'Önce Dolabım sekmesinden kıyafet ekle.',
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(14),
                            itemCount: activeItems.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: 0.76,
                            ),
                            itemBuilder: (context, index) {
                              final item = activeItems[index];
                              final sel = _pickedWardrobeIds.contains(item.id);
                              return GestureDetector(
                                onTap: () => setState(() {
                                  if (sel) {
                                    _pickedWardrobeIds.remove(item.id);
                                  } else {
                                    _pickedWardrobeIds.add(item.id);
                                  }
                                }),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceCard,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: sel
                                          ? AppColors.inkPrimary
                                          : AppColors.borderHairline,
                                      width: sel ? 2 : 1,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        child: Stack(
                                          children: [
                                            Positioned.fill(
                                              child: AppNetworkImage(
                                                imageUrl: item.imageUrl,
                                                fit: BoxFit.contain,
                                                borderRadius: 0,
                                                backgroundColor:
                                                    AppColors.surfaceTile,
                                              ),
                                            ),
                                            Positioned(
                                              top: 4,
                                              right: 4,
                                              child: Container(
                                                width: 22,
                                                height: 22,
                                                decoration: BoxDecoration(
                                                  color: sel
                                                      ? AppColors.inkPrimary
                                                      : AppColors.background
                                                          .withValues(
                                                              alpha: 0.85),
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: sel
                                                        ? AppColors.inkPrimary
                                                        : AppColors
                                                            .borderHairline,
                                                  ),
                                                ),
                                                child: Icon(
                                                  sel
                                                      ? Icons.check_rounded
                                                      : Icons.add_rounded,
                                                  size: 14,
                                                  color: sel
                                                      ? AppColors.background
                                                      : AppColors.inkPrimary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 4,
                                        ),
                                        child: Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                    outfits.isEmpty
                        ? const AppEmptyView(
                            icon: Icons.style_outlined,
                            title: 'Henüz kayıtlı kombinin yok',
                            subtitle:
                                'Kombinler sekmesinden kombin oluşturduğunda burada görünür.',
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(14),
                            itemCount: outfits.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 0.85,
                            ),
                            itemBuilder: (context, index) {
                              final outfit = outfits[index];
                              final sel = _pickedOutfitIds.contains(outfit.id);
                              final pieces = outfit.itemIds
                                  .map(wardrobe.findById)
                                  .whereType<WardrobeItemModel>()
                                  .toList();
                              return GestureDetector(
                                onTap: () => setState(() {
                                  if (sel) {
                                    _pickedOutfitIds.remove(outfit.id);
                                  } else {
                                    _pickedOutfitIds.add(outfit.id);
                                  }
                                }),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceCard,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: sel
                                          ? AppColors.inkPrimary
                                          : AppColors.borderHairline,
                                      width: sel ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        child: Stack(
                                          children: [
                                            Positioned.fill(
                                              child: OutfitCollagePreview(
                                                items: pieces,
                                                fallbackImageUrl:
                                                    outfit.coverImageUrl,
                                                borderRadius: 8,
                                                padding: 4,
                                              ),
                                            ),
                                            Positioned(
                                              top: 4,
                                              right: 4,
                                              child: Container(
                                                width: 22,
                                                height: 22,
                                                decoration: BoxDecoration(
                                                  color: sel
                                                      ? AppColors.inkPrimary
                                                      : AppColors.background
                                                          .withValues(
                                                              alpha: 0.85),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  sel
                                                      ? Icons.check_rounded
                                                      : Icons.add_rounded,
                                                  size: 14,
                                                  color: sel
                                                      ? AppColors.background
                                                      : AppColors.inkPrimary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        outfit.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$_totalPicked öğe seçildi',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(136, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: (_totalPicked == 0 || _saving)
                          ? null
                          : () => _saveSelected(activeItems, outfits),
                      child: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.background,
                              ),
                            )
                          : Text(
                              widget.collection.isPackingList
                                  ? 'Valize Ekle'
                                  : 'Klasöre Ekle',
                              style: const TextStyle(fontSize: 13),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
