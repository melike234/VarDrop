// P-2.3 / P-0.2 · [DOLABIM (GARDIROP) EKRANI] — Pastel Rose & Creme üst bar, hava durumu, 3 sekme ve 3/2 sütunlu ızgara.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_error_view.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/core/widgets/pastel_backdrop.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';
import 'package:vardrop/features/outfits/presentation/widgets/saved_outfits_tab.dart';
import 'package:vardrop/features/outfits/providers/outfit_provider.dart';
import 'package:vardrop/features/wardrobe/presentation/widgets/wardrobe_filter_sheet.dart';
import 'package:vardrop/features/wardrobe/presentation/widgets/wardrobe_item_card.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Ekran 4 — Indyx Sade Dijital Gardırop (`Dolabım`):
/// Üstte `VARDROP` + küçük hava durumu simgesi + `Parçalar | Kombinler | Klasörler`.
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  final _searchController = TextEditingController();
  int _selectedSegment = 0; // 0: Parçalar, 1: Kombinler, 2: Klasörler
  int _gridColumns = 3; // Indyx varsayılan 3 sütun; tek tıkla 2 sütuna geçer.
  bool _showArchived = false; // Sezon dışı arşivlenen parçaları aç/kapat.

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const WardrobeFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final outfit = context.watch<OutfitProvider>();
    final discover = context.watch<DiscoverProvider>();
    final catalog = context.watch<CatalogProvider>();

    final items = wardrobe.filteredActiveItems;
    final weather = outfit.weather;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/wardrobe/new'),
        backgroundColor: AppColors.inkPrimary,
        foregroundColor: AppColors.surfaceCard,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
        tooltip: 'Kıyafet Ekle',
        child: const Icon(Icons.add_rounded, size: 26),
      ),
      body: PastelBackdrop(
        child: SafeArea(
          child: Column(
          children: [
            // Üst Bar: VARDROP + küçük sade hava durumu simgesi + 3 ince yuvarlak ikon
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 14, 10),
              child: Row(
                children: [
                  Text(
                    'VARDROP',
                    style: AppTheme.displaySerif(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => context.go('/studio'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            weather.iconData,
                            size: 14,
                            color: AppColors.brandForest,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${weather.temperatureC.round()}°',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  _HeaderCircleButton(
                    icon: Icons.bar_chart_rounded,
                    tooltip: 'İstatistiklerim',
                    onTap: () => context.push('/analytics'),
                  ),
                  const SizedBox(width: 6),
                  Tooltip(
                    message: 'Stil Asistanı',
                    child: InkWell(
                      onTap: () => context.push('/assistant'),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.borderHairline),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_fix_high_outlined,
                              size: 16,
                              color: AppColors.inkPrimary,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Stil',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _HeaderCircleButton(
                    icon: Icons.calendar_today_outlined,
                    tooltip: 'Takvim',
                    onTap: () => context.push('/calendar'),
                  ),
                ],
              ),
            ),

            // Indyx 3'lü Üst Sekme Çubuğu: Parçalar | Kombinler | Klasörler
            Container(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.borderHairline),
                  bottom: BorderSide(color: AppColors.borderHairline),
                ),
              ),
              child: Row(
                children: [
                  _SegmentTab(
                    title: 'PARÇALAR',
                    count: wardrobe.activeItems.length,
                    selected: _selectedSegment == 0,
                    onTap: () => setState(() => _selectedSegment = 0),
                  ),
                  Container(
                    width: 1,
                    height: 44,
                    color: AppColors.borderHairline,
                  ),
                  _SegmentTab(
                    title: 'KOMBİNLER',
                    count: outfit.outfits.length,
                    selected: _selectedSegment == 1,
                    onTap: () => setState(() => _selectedSegment = 1),
                  ),
                  Container(
                    width: 1,
                    height: 44,
                    color: AppColors.borderHairline,
                  ),
                  _SegmentTab(
                    title: 'KLASÖRLER',
                    count: discover.collections.length,
                    selected: _selectedSegment == 2,
                    onTap: () => setState(() => _selectedSegment = 2),
                  ),
                ],
              ),
            ),

            // İçerik Alanı
            Expanded(
              child: _selectedSegment == 0
                  ? _buildItemsTab(wardrobe, catalog, items)
                  : _selectedSegment == 1
                      ? SavedOutfitsTab(
                          onSwitchToDressMe: () => context.go('/studio'),
                        )
                      : _buildCollectionsPreviewTab(discover),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildItemsTab(
    WardrobeProvider wardrobe,
    CatalogProvider catalog,
    List<dynamic> items,
  ) {
    return RefreshIndicator(
      color: AppColors.brandForest,
      onRefresh: () => wardrobe.loadItems(),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: TextField(
                        controller: _searchController,
                        onChanged: wardrobe.setSearchQuery,
                        style: const TextStyle(fontSize: 13.5),
                        decoration: InputDecoration(
                          hintText: 'Marka, kategori veya parça ara...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 19,
                            color: AppColors.inkSecondary,
                          ),
                          suffixIcon: wardrobe.searchQuery.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    wardrobe.setSearchQuery('');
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
                  const SizedBox(width: 8),
                  _SquareIconButton(
                    icon: _gridColumns == 3
                        ? Icons.grid_view_outlined
                        : Icons.apps_rounded,
                    tooltip: _gridColumns == 3 ? '2 sütuna geç' : '3 sütuna geç',
                    onTap: () => setState(
                      () => _gridColumns = _gridColumns == 3 ? 2 : 3,
                    ),
                  ),
                  const SizedBox(width: 6),
                  _SquareIconButton(
                    icon: Icons.tune_rounded,
                    tooltip: 'Filtrele',
                    isActive: wardrobe.hasActiveFilters,
                    onTap: _openFilterSheet,
                  ),
                ],
              ),
            ),
          ),
          if (wardrobe.isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: AppLoadingView(message: 'Dolabın yükleniyor...'),
            )
          else if (wardrobe.errorMessage != null && wardrobe.allItems.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: AppErrorView(
                message: wardrobe.errorMessage!,
                onRetry: wardrobe.loadItems,
              ),
            )
          else if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: wardrobe.hasActiveFilters
                  ? AppEmptyView(
                      icon: Icons.filter_alt_off_outlined,
                      title: 'Eşleşen parça bulunamadı',
                      subtitle: 'Arama veya filtre seçimlerini temizleyebilirsin.',
                      actionLabel: 'Filtreleri Temizle',
                      onAction: () {
                        _searchController.clear();
                        wardrobe.resetFilters();
                      },
                    )
                  : AppEmptyView(
                      icon: Icons.checkroom_outlined,
                      title: 'Dolabın henüz boş',
                      subtitle:
                          'Sağ alttaki + butonundan ilk parçanı ekleyerek başla.',
                      actionLabel: 'İlk Parçanı Ekle',
                      onAction: () => context.push('/wardrobe/new'),
                    ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                12,
                2,
                12,
                wardrobe.archivedItems.isEmpty ? 88 : 16,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _gridColumns,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: _gridColumns == 3 ? 0.76 : 0.78,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = wardrobe.filteredActiveItems[index];
                    return WardrobeItemCard(
                      item: item,
                      colorModel: catalog.colorById(item.colorId),
                      categoryName: catalog.categoryById(item.categoryId).name,
                      compact: _gridColumns == 3,
                      onTap: () => context.push('/wardrobe/${item.id}'),
                      onToggleFavorite: () => wardrobe.toggleFavorite(item),
                    );
                  },
                  childCount: wardrobe.filteredActiveItems.length,
                ),
              ),
            ),
          if (!wardrobe.isLoading && wardrobe.archivedItems.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  14,
                  8,
                  14,
                  _showArchived ? 8 : 88,
                ),
                child: InkWell(
                  onTap: () => setState(() => _showArchived = !_showArchived),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 18,
                          color: AppColors.inkSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Arşivlenenler (${wardrobe.archivedItems.length})',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.inkPrimary,
                            ),
                          ),
                        ),
                        Icon(
                          _showArchived
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          size: 20,
                          color: AppColors.inkSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_showArchived)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _gridColumns,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: _gridColumns == 3 ? 0.76 : 0.78,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = wardrobe.archivedItems[index];
                      return Opacity(
                        opacity: 0.72,
                        child: WardrobeItemCard(
                          item: item,
                          colorModel: catalog.colorById(item.colorId),
                          categoryName:
                              catalog.categoryById(item.categoryId).name,
                          compact: _gridColumns == 3,
                          onTap: () => context.push('/wardrobe/${item.id}'),
                          onToggleFavorite: () => wardrobe.toggleFavorite(item),
                        ),
                      );
                    },
                    childCount: wardrobe.archivedItems.length,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildCollectionsPreviewTab(DiscoverProvider discover) {
    final collections = discover.collections;
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
      children: [
        OutlinedButton.icon(
          onPressed: () => context.push('/collections'),
          icon: const Icon(Icons.bookmarks_outlined, size: 18),
          label: const Text('Tüm Klasörlerim, Bavul Listeleri & Beğendiklerim'),
        ),
        const SizedBox(height: 14),
        if (collections.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: AppEmptyView(
              icon: Icons.folder_open_outlined,
              title: 'Henüz klasör yok',
              subtitle:
                  'Beğendiğin kombinleri veya kıyafetlerini klasörlerde toplayabilirsin.',
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: collections.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.9,
            ),
            itemBuilder: (context, index) {
              final col = collections[index];
              return GestureDetector(
                onTap: () => context.push('/collections'),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderHairline),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: AppNetworkImage(
                          imageUrl: col.coverImageUrl ?? '',
                          borderRadius: 0,
                          fallbackIcon: col.isPackingList
                              ? Icons.luggage_outlined
                              : Icons.folder_outlined,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              col.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${col.itemCount} öğe · ${col.isPackingList ? 'Bavul' : 'Klasör'}',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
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
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.borderHairline),
          ),
          child: Icon(icon, size: 18, color: AppColors.inkPrimary),
        ),
      ),
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isActive = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: isActive ? AppColors.brandForest : AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive ? AppColors.brandForest : AppColors.borderHairline,
            ),
          ),
          child: Icon(
            icon,
            size: 19,
            color: isActive ? AppColors.surfaceCard : AppColors.inkPrimary,
          ),
        ),
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.title,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 44,
          color: selected ? AppColors.brandSandSoft : AppColors.background,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.6,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? AppColors.inkPrimary
                      : AppColors.inkSecondary,
                ),
              ),
              Text(
                '($count)',
                style: TextStyle(
                  fontSize: 10.5,
                  color: selected
                      ? AppColors.inkPrimary
                      : AppColors.inkSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
