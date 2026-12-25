// [DOLAPTAN KOMBİN SEÇİCİ] — Kullanıcının tüm dolabından serbestçe parça seçip kombin kaydetmesini veya güne planlamasını sağlar.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_empty_view.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/outfits/providers/outfit_provider.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Kullanıcının dolabından doğrudan 2+ parça seçerek kombin oluşturmasını
/// ve (isteğe bağlı) seçilen tarihe tek adımda planlamasını sağlayan ortak çekmece.
class ManualOutfitPickerSheet extends StatefulWidget {
  const ManualOutfitPickerSheet({
    super.key,
    this.scheduleDate,
  });

  /// Doluysa kaydedilen kombin doğrudan bu tarihe de planlanır.
  final DateTime? scheduleDate;

  static Future<void> show(
    BuildContext context, {
    DateTime? scheduleDate,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ManualOutfitPickerSheet(scheduleDate: scheduleDate),
    );
  }

  @override
  State<ManualOutfitPickerSheet> createState() =>
      _ManualOutfitPickerSheetState();
}

class _ManualOutfitPickerSheetState extends State<ManualOutfitPickerSheet> {
  final _nameCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  final Set<String> _selectedIds = {};
  String _query = '';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(List<WardrobeItemModel> allActive) async {
    final picked =
        allActive.where((i) => _selectedIds.contains(i.id)).toList();
    if (picked.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kombin için en az 2 parça seçmelisin.')),
      );
      return;
    }

    final outfitProv = context.read<OutfitProvider>();
    final defaultName = widget.scheduleDate != null
        ? '${DateFormat('dd MMM', 'tr_TR').format(widget.scheduleDate!)} Kombini'
        : '${picked.first.title} Kombini';
    final name = _nameCtrl.text.trim().isEmpty
        ? defaultName
        : _nameCtrl.text.trim();

    final created = await outfitProv.createOutfit(
      name: name,
      selectedItems: picked,
      source: 'manual',
    );
    if (!mounted) return;
    if (created == null) {
      if (outfitProv.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(outfitProv.errorMessage!)),
        );
      }
      return;
    }

    if (widget.scheduleDate != null) {
      await outfitProv.scheduleOutfitForDate(
        outfit: created,
        date: widget.scheduleDate!,
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.scheduleDate != null
              ? '"$name" kaydedildi ve ${DateFormat('dd.MM.yyyy').format(widget.scheduleDate!)} gününe planlandı!'
              : '"$name" kombin olarak kaydedildi!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final outfitProv = context.watch<OutfitProvider>();
    final allActive = wardrobe.activeItems;
    final filtered = _query.trim().isEmpty
        ? allActive
        : WardrobeProvider.filterItems(items: allActive, searchQuery: _query);
    final maxHeight = MediaQuery.of(context).size.height * 0.86;
    final isPlanning = widget.scheduleDate != null;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isPlanning
                                    ? '${DateFormat('dd.MM.yyyy').format(widget.scheduleDate!)} — Dolaptan Seç'
                                    : 'Dolabımdan Kombin Oluştur',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                'Kombinde olacak parçaları dokunarak seç (en az 2)',
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              if (allActive.length < 2)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: AppEmptyView(
                    icon: Icons.checkroom_outlined,
                    title: 'Dolabında en az 2 parça olmalı',
                    subtitle:
                        'Kombin oluşturmak için önce dolabına birkaç kıyafet ekle.',
                    actionLabel: 'Kıyafet Ekle',
                    onAction: () {
                      Navigator.of(context).pop();
                      context.push('/wardrobe/new');
                    },
                  ),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (v) => setState(() => _query = v),
                            style: const TextStyle(fontSize: 13),
                            decoration: const InputDecoration(
                              hintText: 'Dolapta ara...',
                              prefixIcon: Icon(Icons.search_rounded, size: 18),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: TextField(
                            controller: _nameCtrl,
                            style: const TextStyle(fontSize: 13),
                            decoration: const InputDecoration(
                              hintText: 'Kombin adı (opsiyonel)',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: filtered.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Aramaya uygun parça bulunamadı.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.inkSecondary),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                          itemCount: filtered.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 0.76,
                          ),
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            final selected = _selectedIds.contains(item.id);
                            return GestureDetector(
                              onTap: () => setState(() {
                                if (selected) {
                                  _selectedIds.remove(item.id);
                                } else {
                                  _selectedIds.add(item.id);
                                }
                              }),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceCard,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.inkPrimary
                                        : AppColors.borderHairline,
                                    width: selected ? 2.2 : 1,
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
                                              borderRadius: 0,
                                            ),
                                          ),
                                          Positioned(
                                            top: 5,
                                            right: 5,
                                            child: Container(
                                              width: 22,
                                              height: 22,
                                              decoration: BoxDecoration(
                                                color: selected
                                                    ? AppColors.inkPrimary
                                                    : AppColors.background
                                                        .withValues(alpha: 0.85),
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: selected
                                                      ? AppColors.inkPrimary
                                                      : AppColors.borderHairline,
                                                ),
                                              ),
                                              child: Icon(
                                                selected
                                                    ? Icons.check_rounded
                                                    : Icons.add_rounded,
                                                size: 14,
                                                color: selected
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
                              ),
                            );
                          },
                        ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${_selectedIds.length} parça seçildi',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (_selectedIds.isNotEmpty)
                        TextButton(
                          onPressed: () =>
                              setState(() => _selectedIds.clear()),
                          child: const Text('Temizle'),
                        ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(140, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        onPressed:
                            (outfitProv.isSubmitting || _selectedIds.length < 2)
                                ? null
                                : () => _save(allActive),
                        child: outfitProv.isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.background,
                                ),
                              )
                            : Text(
                                isPlanning
                                    ? 'Bu Güne Planla'
                                    : 'Kombini Kaydet',
                                style: const TextStyle(fontSize: 13),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
