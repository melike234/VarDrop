// [KIYAFET DETAY EKRANI] — Bugün Giydim, istatistik, klasöre kaydetme, arşiv ve silme.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/discover/presentation/widgets/save_to_collection_sheet.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Ekran 6 — Kıyafet Detay (Space Mono Giyilme Sayacı, Cost-Per-Wear, Bugün Giydim ve Arşivle).
class WardrobeItemDetailScreen extends StatelessWidget {
  const WardrobeItemDetailScreen({
    super.key,
    required this.itemId,
  });

  final String itemId;

  Future<void> _confirmDelete(
    BuildContext context,
    WardrobeItemModel item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kıyafeti Sil'),
        content: Text(
          '"${item.title}" dolabından kalıcı olarak silinecek. Emin misin?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Sil',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final ok = await context.read<WardrobeProvider>().deleteItem(item.id);
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kıyafet dolabından silindi.')),
      );
      context.pop();
    } else if (context.read<WardrobeProvider>().errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.read<WardrobeProvider>().errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final catalog = context.watch<CatalogProvider>();
    final item = wardrobe.findById(itemId);

    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kıyafet Detayı')),
        body: AppEmptyView(
          icon: Icons.search_off_rounded,
          title: 'Kıyafet bulunamadı',
          subtitle: 'Bu parça silinmiş veya artık mevcut değil.',
          actionLabel: 'Dolabıma Dön',
          onAction: () => context.go('/wardrobe'),
        ),
      );
    }

    final category = catalog.categoryById(item.categoryId);
    final color = catalog.colorById(item.colorId);
    final lastWornText = item.lastWornAt != null
        ? DateFormat('dd.MM.yyyy').format(item.lastWornAt!)
        : 'Henüz giyilmedi';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(category.name),
        actions: [
          IconButton(
            tooltip: 'Favori',
            onPressed: () => wardrobe.toggleFavorite(item),
            icon: Icon(
              item.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: item.isFavorite ? AppColors.like : AppColors.inkPrimary,
            ),
          ),
          IconButton(
            tooltip: 'Düzenle',
            onPressed: () => context.push('/wardrobe/${item.id}/edit'),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Sil',
            onPressed: () => _confirmDelete(context, item),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: AppNetworkImage(
                  imageUrl: item.imageUrl,
                  borderRadius: 22,
                ),
              ),
              const SizedBox(height: 18),
              if (item.isArchived)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandLavenderSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Bu parça şu an Arşivlenenler bölümünde gizli',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              Text(
                item.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              if (item.brand?.isNotEmpty == true) ...[
                const SizedBox(height: 4),
                Text(
                  item.brand!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _TelemetryBadge(
                    text: '${item.wearCount} kez giyildi',
                    backgroundColor: AppColors.brandLime,
                  ),
                  if (item.formattedCostPerWear != null)
                    _TelemetryBadge(
                      text: item.formattedCostPerWear!,
                      backgroundColor: AppColors.surfaceTile,
                    ),
                  if (item.price != null)
                    _TelemetryBadge(
                      text: 'Fiyat: ₺${item.price!.toStringAsFixed(0)}',
                      backgroundColor: AppColors.surfaceTile,
                    ),
                  _TelemetryBadge(
                    text: 'Son: $lastWornText',
                    backgroundColor: AppColors.surfaceTile,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 14),
              _InfoRow(
                label: 'Kategori & Katman',
                value: '${category.name} · ${SlotTypes.labelOf(item.slotType)}',
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  SizedBox(
                    width: 130,
                    child: Text(
                      'Renk',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: color.colorValue,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderHairline),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    color.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _InfoRow(
                label: 'Mevsimler',
                value: item.seasons.map(AppSeasons.labelOf).join(', '),
              ),
              const SizedBox(height: 10),
              _InfoRow(
                label: 'Gidilecek Yerler',
                value: item.occasionIds
                    .map((id) => catalog.occasionById(id)?.name ?? id)
                    .join(', '),
              ),
              if (item.notes?.isNotEmpty == true) ...[
                const SizedBox(height: 10),
                _InfoRow(label: 'Not', value: item.notes!),
              ],
              const SizedBox(height: 26),
              ElevatedButton.icon(
                onPressed: () async {
                  final ok = await wardrobe.markWornToday(item);
                  if (!context.mounted) return;
                  if (ok) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '"${item.title}" bugün giyildi olarak kaydedildi!',
                        ),
                      ),
                    );
                  } else if (wardrobe.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(wardrobe.errorMessage!)),
                    );
                  }
                },
                icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
                label: const Text('Bugün Giydim'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => SaveToCollectionSheet.show(
                  context,
                  targetType: 'wardrobe_item',
                  targetId: item.id,
                  previewTitle: item.title,
                  previewImageUrl: item.imageUrl,
                ),
                icon: const Icon(Icons.bookmark_add_outlined, size: 19),
                label: const Text('Klasöre / Valize Kaydet'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  final nextArchived = !item.isArchived;
                  final ok = await wardrobe.toggleArchive(item);
                  if (!context.mounted) return;
                  if (ok) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          nextArchived
                              ? 'Parça Arşivlenenler bölümüne taşındı.'
                              : 'Parça tekrar aktif dolabına alındı.',
                        ),
                      ),
                    );
                  } else if (wardrobe.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(wardrobe.errorMessage!)),
                    );
                  }
                },
                icon: Icon(
                  item.isArchived
                      ? Icons.unarchive_outlined
                      : Icons.inventory_2_outlined,
                  size: 19,
                ),
                label: Text(
                  item.isArchived ? 'Arşivden Çıkar' : 'Sezon Dışı Arşivle',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TelemetryBadge extends StatelessWidget {
  const _TelemetryBadge({
    required this.text,
    required this.backgroundColor,
  });

  final String text;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: AppTheme.telemetryMono(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(label, style: Theme.of(context).textTheme.labelMedium),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}
