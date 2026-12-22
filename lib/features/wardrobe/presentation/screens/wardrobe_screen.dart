// [DOLABIM (GARDIROP) EKRANI] — 2 sütunlu kıyafet ızgarası, arama ve filtreleme.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_error_view.dart';
import 'package:vardrop/core/widgets/app_loading_view.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';
import 'package:vardrop/features/outfits/providers/outfit_provider.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/presentation/widgets/wardrobe_filter_sheet.dart';
import 'package:vardrop/features/wardrobe/presentation/widgets/wardrobe_item_card.dart';
import 'package:vardrop/features/wardrobe/presentation/widgets/wardrobe_profile_header.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Ekran 4 — Whering Bire Bir Dijital Gardırop & Profil (`Dolabım`).
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  final _searchController = TextEditingController();
  bool _showArchived = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const WardrobeFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final catalog = context.watch<CatalogProvider>();
    final items = wardrobe.filteredActiveItems;
    final archived = wardrobe.archivedItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/wardrobe/new'),
        backgroundColor: AppColors.actionBlue,
        foregroundColor: AppColors.background,
        elevation: 2,
        shape: const CircleBorder(),
        tooltip: 'Kıyafet Ekle',
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.inkPrimary,
          onRefresh: () => wardrobe.loadItems(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: WardrobeProfileHeader(
                  itemCount: wardrobe.activeItems.length,
                  favoriteCount: wardrobe.favoriteCount,
                  outfitCount: context.watch<OutfitProvider>().outfits.length,
                  collectionCount:
                      context.watch<DiscoverProvider>().collections.length,
                ),
              ),
              SliverToBoxAdapter(
                child: _buildCategoryStrip(wardrobe, catalog.categories),
              ),
              if (archived.isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildArchivedSection(wardrobe, catalog),
                ),
              SliverToBoxAdapter(
                child: _buildSearchAndFilterBar(wardrobe),
              ),
              if (wardrobe.isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppLoadingView(message: 'Dolabın yükleniyor...'),
                )
              else if (wardrobe.errorMessage != null &&
                  wardrobe.allItems.isEmpty)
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
                          title: 'Eşleşen kıyafet bulunamadı',
                          subtitle:
                              'Seçili arama veya filtre kriterlerine uygun parça yok.',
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
                              'İlk kıyafetini ekleyerek dijital dolabını ve akıllı kombin önerilerini başlat.',
                          actionLabel: 'İlk Kıyafetini Ekle',
                          onAction: () => context.push('/wardrobe/new'),
                        ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 90),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = items[index];
                        return WardrobeItemCard(
                          item: item,
                          colorModel: catalog.colorById(item.colorId),
                          categoryName: catalog.categoryById(item.categoryId).name,
                          onTap: () => context.push('/wardrobe/${item.id}'),
                          onToggleFavorite: () => wardrobe.toggleFavorite(item),
                        );
                      },
                      childCount: items.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryStrip(
    WardrobeProvider wardrobe,
    List<CategoryModel> categories,
  ) {
    return SizedBox(
      height: 86,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
        children: [
          _CategoryCircle(
            label: 'Tümü',
            icon: Icons.grid_view_rounded,
            isSelected: wardrobe.selectedCategoryId == null,
            onTap: () => wardrobe.selectCategory(null),
          ),
          ...categories.map(
            (cat) => _CategoryCircle(
              label: cat.name,
              icon: cat.iconData,
              isSelected: wardrobe.selectedCategoryId == cat.id,
              onTap: () => wardrobe.selectCategory(
                wardrobe.selectedCategoryId == cat.id ? null : cat.id,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArchivedSection(
    WardrobeProvider wardrobe,
    CatalogProvider catalog,
  ) {
    final archived = wardrobe.archivedItems;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _showArchived = !_showArchived),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceTile,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 17,
                    color: AppColors.inkSecondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Arşivlenenler (${archived.length})',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    _showArchived
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.inkSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (_showArchived)
            Container(
              margin: const EdgeInsets.only(top: 8),
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: archived.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final item = archived[index];
                  return ActionChip(
                    avatar: const Icon(Icons.unarchive_outlined, size: 16),
                    label: Text(item.title),
                    backgroundColor: AppColors.surfaceTile,
                    onPressed: () => context.push('/wardrobe/${item.id}'),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterBar(WardrobeProvider wardrobe) {
    final hasExtraFilter = wardrobe.selectedSeason != null ||
        wardrobe.selectedOccasionId != null ||
        wardrobe.selectedColorId != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 42,
              child: TextField(
                controller: _searchController,
                onChanged: wardrobe.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Parça veya marka ara...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 19),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  suffixIcon: wardrobe.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 17),
                          onPressed: () {
                            _searchController.clear();
                            wardrobe.setSearchQuery('');
                          },
                        )
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          _SquareActionIcon(
            icon: wardrobe.favoritesOnly
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            isActive: wardrobe.favoritesOnly,
            activeColor: AppColors.like,
            tooltip: 'Sadece Favoriler',
            onTap: wardrobe.toggleFavoritesOnly,
          ),
          const SizedBox(width: 8),
          _SquareActionIcon(
            icon: Icons.tune_rounded,
            isActive: hasExtraFilter,
            tooltip: 'Filtrele',
            onTap: _openFilterSheet,
          ),
        ],
      ),
    );
  }
}

class _CategoryCircle extends StatelessWidget {
  const _CategoryCircle({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 60,
          child: Column(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.inkPrimary
                      : AppColors.surfaceTile,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.brandLime
                        : Colors.transparent,
                    width: 2.2,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isSelected
                      ? AppColors.brandLime
                      : AppColors.inkPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: AppColors.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SquareActionIcon extends StatelessWidget {
  const _SquareActionIcon({
    required this.icon,
    required this.isActive,
    required this.tooltip,
    required this.onTap,
    this.activeColor,
  });

  final IconData icon;
  final bool isActive;
  final String tooltip;
  final VoidCallback onTap;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: isActive ? AppColors.inkPrimary : AppColors.surfaceTile,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 19,
            color: isActive
                ? (activeColor ?? AppColors.brandLime)
                : AppColors.inkPrimary,
          ),
        ),
      ),
    );
  }
}
