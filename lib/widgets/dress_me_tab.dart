// [BENİ GİYDİR SEKMESİ] — Parça sabitleme (Pin) ve zarla rastgele kombin oluşturma.
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/widgets/app_empty_view.dart';
import 'package:vardrop/widgets/app_network_image.dart';
import 'package:vardrop/providers/outfit_provider.dart';
import 'package:vardrop/models/catalog_models.dart';
import 'package:vardrop/models/wardrobe_item_model.dart';
import 'package:vardrop/providers/catalog_provider.dart';
import 'package:vardrop/providers/wardrobe_provider.dart';

/// Ekran 8 — Dress Me (Beni Giydir) katmanlı kombin stüdyosu.
class DressMeTab extends StatefulWidget {
  const DressMeTab({super.key});

  @override
  State<DressMeTab> createState() => _DressMeTabState();
}

class _DressMeTabState extends State<DressMeTab> {
  final _random = Random();
  bool _includeOuterwear = false;

  final Map<String, int> _slotIndices = {
    SlotTypes.outerwear: 0,
    SlotTypes.top: 0,
    SlotTypes.bottom: 0,
    SlotTypes.shoes: 0,
  };

  final Set<String> _pinnedSlots = {};

  final Map<String, PageController> _controllers = {
    SlotTypes.outerwear: PageController(),
    SlotTypes.top: PageController(),
    SlotTypes.bottom: PageController(),
    SlotTypes.shoes: PageController(),
  };

  void _stepSlot(String slot, int delta, int length) {
    if (length <= 1) return;
    final current = (_slotIndices[slot] ?? 0).clamp(0, length - 1);
    final next = (current + delta + length) % length;
    _slotIndices[slot] = next;
    final ctrl = _controllers[slot];
    if (ctrl != null && ctrl.hasClients) {
      ctrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, List<WardrobeItemModel>> _groupSlots(
    List<WardrobeItemModel> active,
  ) {
    return {
      SlotTypes.outerwear:
          active.where((i) => i.slotType == SlotTypes.outerwear).toList(),
      SlotTypes.top: active
          .where(
            (i) =>
                i.slotType == SlotTypes.top ||
                i.slotType == SlotTypes.fullbody,
          )
          .toList(),
      SlotTypes.bottom:
          active.where((i) => i.slotType == SlotTypes.bottom).toList(),
      SlotTypes.shoes:
          active.where((i) => i.slotType == SlotTypes.shoes).toList(),
    };
  }

  void _shuffle(Map<String, List<WardrobeItemModel>> groups) {
    for (final entry in groups.entries) {
      final slot = entry.key;
      final list = entry.value;
      if ( slot == SlotTypes.outerwear && !_includeOuterwear) continue;
      if (_pinnedSlots.contains(slot) || list.length <= 1) continue;

      final current = (_slotIndices[slot] ?? 0).clamp(0, list.length - 1);
      var next = _random.nextInt(list.length);
      if (next == current) {
        next = (current + 1) % list.length;
      }
      _slotIndices[slot] = next;
      final ctrl = _controllers[slot];
      if (ctrl != null && ctrl.hasClients) {
        ctrl.animateToPage(
          next,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    }
    setState(() {});
  }

  List<WardrobeItemModel> _selectedPieces(
    Map<String, List<WardrobeItemModel>> groups,
  ) {
    final result = <WardrobeItemModel>[];
    final orderedSlots = [
      if (_includeOuterwear) SlotTypes.outerwear,
      SlotTypes.top,
      SlotTypes.bottom,
      SlotTypes.shoes,
    ];

    for (final slot in orderedSlots) {
      final list = groups[slot] ?? const [];
      if (list.isEmpty) continue;
      final idx = (_slotIndices[slot] ?? 0).clamp(0, list.length - 1);
      result.add(list[idx]);
    }
    return result;
  }

  Future<void> _openSaveSheet(List<WardrobeItemModel> pieces) async {
    if (pieces.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kombin kaydetmek için en az 2 katmanda parça olmalı.'),
        ),
      );
      return;
    }

    final nameCtrl = TextEditingController(text: 'Dress Me Kombinim');
    final catalog = context.read<CatalogProvider>();
    String? occasionId = catalog.occasions.first.id;
    var scheduleToday = false;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Kombini Kaydet',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(hintText: 'Kombin adı'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: catalog.occasions.map((occ) {
                  final sel = occasionId == occ.id;
                  return ChoiceChip(
                    label: Text(occ.name),
                    selected: sel,
                    showCheckmark: false,
                    selectedColor: AppColors.inkPrimary,
                    backgroundColor: AppColors.surfaceTile,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: sel ? AppColors.background : AppColors.inkPrimary,
                    ),
                    shape: const StadiumBorder(side: BorderSide.none),
                    onSelected: (_) =>
                        setModalState(() => occasionId = occ.id),
                  );
                }).toList(),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Bugünün takvimine de ekle',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                activeThumbColor: AppColors.inkPrimary,
                value: scheduleToday,
                onChanged: (val) => setModalState(() => scheduleToday = val),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true || !mounted) return;
    final outfitProv = context.read<OutfitProvider>();
    final created = await outfitProv.createOutfit(
      name: nameCtrl.text,
      selectedItems: pieces,
      occasionId: occasionId,
      source: 'swipe',
    );
    if (!mounted || created == null) return;
    if (scheduleToday) {
      await outfitProv.scheduleOutfitForDate(
        outfit: created,
        date: DateTime.now(),
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          scheduleToday
              ? 'Kombin kaydedildi ve bugünün takvimine eklendi!'
              : 'Kombin başarıyla kaydedildi!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wardrobe = context.watch<WardrobeProvider>();
    final active = wardrobe.activeItems;

    if (active.length < 2) {
      return AppEmptyView(
        icon: Icons.auto_awesome_outlined,
        title: 'Dress Me için en az 2 kıyafet gerekli',
        subtitle:
            'Üst, alt ve ayakkabılarını dolabına eklediğinde katmanları kaydırıp zarla karıştırabilirsin.',
        actionLabel: 'Kıyafet Ekle',
        onAction: () => context.push('/wardrobe/new'),
      );
    }

    final groups = _groupSlots(active);
    final pieces = _selectedPieces(groups);
    final visibleSlots = [
      if (_includeOuterwear && groups[SlotTypes.outerwear]!.isNotEmpty)
        SlotTypes.outerwear,
      if (groups[SlotTypes.top]!.isNotEmpty) SlotTypes.top,
      if (groups[SlotTypes.bottom]!.isNotEmpty) SlotTypes.bottom,
      if (groups[SlotTypes.shoes]!.isNotEmpty) SlotTypes.shoes,
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  if (groups[SlotTypes.outerwear]!.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Dolabında henüz dış giyim parçası yok.'),
                      ),
                    );
                    return;
                  }
                  setState(() => _includeOuterwear = !_includeOuterwear);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.inkPrimary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.tune_rounded,
                        size: 16,
                        color: AppColors.background,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _includeOuterwear ? 'Dış Giyim: Açık' : 'Dış Giyim Ekle',
                        style: const TextStyle(
                          color: AppColors.background,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 36,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(94, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  onPressed: () => _openSaveSheet(pieces),
                  child: const Text('Kaydet', style: TextStyle(fontSize: 13)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            itemCount: visibleSlots.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, rowIdx) {
              final slot = visibleSlots[rowIdx];
              final items = groups[slot]!;
              final pinned = _pinnedSlots.contains(slot);
              final canStep = items.length > 1;

              return SizedBox(
                key: ValueKey(slot),
                height: 144,
                child: Row(
                  children: [
                    IconButton(
                      onPressed:
                          canStep ? () => _stepSlot(slot, -1, items.length) : null,
                      icon: Icon(
                        Icons.chevron_left_rounded,
                        size: 24,
                        color: canStep
                            ? AppColors.inkPrimary
                            : AppColors.borderHairline,
                      ),
                    ),
                    Expanded(
                      child: PageView.builder(
                        key: PageStorageKey<String>('dress_me_$slot'),
                        controller: _controllers[slot],
                        itemCount: items.length,
                        onPageChanged: (idx) {
                          if (_slotIndices[slot] != idx) {
                            setState(() => _slotIndices[slot] = idx);
                          }
                        },
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: AppColors.surfaceTile,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: pinned
                                    ? AppColors.inkPrimary
                                    : AppColors.borderHairline,
                                width: pinned ? 1.6 : 1,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      8,
                                      12,
                                      28,
                                    ),
                                    child: AppNetworkImage(
                                      imageUrl: item.imageUrl,
                                      fit: BoxFit.contain,
                                      borderRadius: 8,
                                      backgroundColor: AppColors.surfaceTile,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 6,
                                  left: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.background
                                          .withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      SlotTypes.labelOf(slot),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.inkSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 6,
                                  left: 10,
                                  right: 10,
                                  child: Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.inkPrimary,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: Material(
                                    color: pinned
                                        ? AppColors.inkPrimary
                                        : AppColors.background
                                            .withValues(alpha: 0.92),
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: () {
                                        setState(() {
                                          if (pinned) {
                                            _pinnedSlots.remove(slot);
                                          } else {
                                            _pinnedSlots.add(slot);
                                          }
                                        });
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(6),
                                        child: Icon(
                                          pinned
                                              ? Icons.push_pin_rounded
                                              : Icons.push_pin_outlined,
                                          size: 15,
                                          color: pinned
                                              ? AppColors.background
                                              : AppColors.inkPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    IconButton(
                      onPressed:
                          canStep ? () => _stepSlot(slot, 1, items.length) : null,
                      icon: Icon(
                        Icons.chevron_right_rounded,
                        size: 24,
                        color: canStep
                            ? AppColors.inkPrimary
                            : AppColors.borderHairline,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        // Alt kontrol çubuğu + Siyah Zar (Karıştır) butonu
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceTile,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${visibleSlots.length} katman · ${_pinnedSlots.length} sabit',
                  style: AppTheme.telemetryMono(
                    fontSize: 11.5,
                    color: AppColors.inkSecondary,
                  ),
                ),
                const SizedBox(width: 14),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _shuffle(groups),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.inkPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.casino_outlined,
                          size: 18,
                          color: AppColors.brandLime,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Karıştır',
                          style: TextStyle(
                            color: AppColors.background,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
