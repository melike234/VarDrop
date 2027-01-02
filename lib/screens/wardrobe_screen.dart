// P-2.3 & P-2.4 (2. Modül: Dolabım · 3. ve 4. Prompt) · [DOLABIM (GARDIROP) EKRANI] — Üst bar, canlı hava durumu, çoklu filtre, 3/2 sütunlu ızgara ve katlanabilir Arşivlenenler.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/widgets/app_empty_view.dart';
import 'package:vardrop/widgets/app_error_view.dart';
import 'package:vardrop/widgets/app_loading_view.dart';
import 'package:vardrop/widgets/pastel_backdrop.dart';
import 'package:vardrop/models/catalog_models.dart';
import 'package:vardrop/providers/outfit_provider.dart';
import 'package:vardrop/services/weather_service.dart';
import 'package:vardrop/widgets/wardrobe_filter_sheet.dart';
import 'package:vardrop/widgets/wardrobe_item_card.dart';
import 'package:vardrop/providers/catalog_provider.dart';
import 'package:vardrop/providers/wardrobe_provider.dart';

/// Ekran 4 — Sade Dijital Gardırop (`Dolabım`):
/// Doğrudan arama, çoklu filtre, 3/2 sütunlu kıyafet ızgarası ve katlanabilir Arşivlenenler.
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({super.key});

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  final _searchController = TextEditingController();
  int _gridColumns = 3; // Varsayılan 3 sütun; tek tıkla 2 sütuna geçer.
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
                    onTap: () => showWeatherNoteSheet(context, weather),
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

            const Divider(height: 1),

            // İçerik Alanı — Doğrudan kıyafet ızgarası
            Expanded(
              child: _buildItemsTab(wardrobe, catalog, items),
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

/// Dolabım ve Takvim üst çubuklarından üstten kayarak açılan ortak canlı hava durumu & giyim notu penceresi.
void showWeatherNoteSheet(BuildContext context, WeatherSnapshot weather) {
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Hava Durumu',
    barrierColor: Colors.black.withValues(alpha: 0.42),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (ctx, animation, secondaryAnimation) => Align(
      alignment: Alignment.topCenter,
      child: Material(
        color: Colors.white,
        elevation: 8,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Icon(
                        weather.iconData,
                        size: 23,
                        color: AppColors.inkPrimary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${weather.temperatureC.round()}°C · ${weather.conditionLabel}',
                            style: AppTheme.displaySerif(
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${weather.cityName} · ${AppSeasons.labelOf(weather.recommendedSeason)} katmanı önerilir',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderHairline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'GÜNÜN GİYİM NOTU',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        weather.stylingNote,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: AppColors.inkPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Tamam'),
                ),
                const SizedBox(height: 10),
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
              ],
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (ctx, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -1),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}
