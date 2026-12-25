// [KLASÖRE KAYDET ÇEKMECESİ] — Öğeyi mevcut veya yeni klasöre kaydetme alt penceresi.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';

/// Hem Keşfet gönderilerini hem kullanıcının kendi kıyafet/kombinlerini
/// isimlendirilebilir Klasör veya Valiz listelerine kaydeden ortak Bottom Sheet.
class SaveToCollectionSheet extends StatefulWidget {
  const SaveToCollectionSheet({
    super.key,
    required this.targetType,
    required this.targetId,
    required this.previewTitle,
    required this.previewImageUrl,
    this.currentPostSaveCount,
  });

  final String targetType; // wardrobe_item | outfit | discover_post
  final String targetId;
  final String previewTitle;
  final String previewImageUrl;
  final int? currentPostSaveCount;

  static Future<void> show(
    BuildContext context, {
    required String targetType,
    required String targetId,
    required String previewTitle,
    required String previewImageUrl,
    int? currentPostSaveCount,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SaveToCollectionSheet(
        targetType: targetType,
        targetId: targetId,
        previewTitle: previewTitle,
        previewImageUrl: previewImageUrl,
        currentPostSaveCount: currentPostSaveCount,
      ),
    );
  }

  @override
  State<SaveToCollectionSheet> createState() => _SaveToCollectionSheetState();
}

class _SaveToCollectionSheetState extends State<SaveToCollectionSheet> {
  bool _creatingNew = false;
  final _nameCtrl = TextEditingController();
  String _newType = 'lookbook';

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _createAndSave(DiscoverProvider provider) async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;

    final created = await provider.createCollection(
      name: name,
      collectionType: _newType,
    );
    if (!mounted || created == null) return;

    final ok = await provider.saveToCollection(
      collection: created,
      targetType: widget.targetType,
      targetId: widget.targetId,
      previewTitle: widget.previewTitle,
      previewImageUrl: widget.previewImageUrl,
      currentPostSaveCount: widget.currentPostSaveCount,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${created.name}" içine kaydedildi!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final discover = context.watch<DiscoverProvider>();
    final collections = discover.collections;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Klasöre veya Valize Kaydet',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _creatingNew = !_creatingNew),
                  icon: Icon(
                    _creatingNew ? Icons.close_rounded : Icons.add_rounded,
                    size: 18,
                  ),
                  label: Text(_creatingNew ? 'Vazgeç' : 'Yeni Oluştur'),
                ),
              ],
            ),
            if (_creatingNew) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  hintText: 'Örn. Ofis Kombinlerim veya Antalya Valizi',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Kombin Klasörü'),
                      selected: _newType == 'lookbook',
                      showCheckmark: false,
                      selectedColor: AppColors.inkPrimary,
                      backgroundColor: AppColors.surfaceTile,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: _newType == 'lookbook'
                            ? AppColors.background
                            : AppColors.inkPrimary,
                      ),
                      shape: const StadiumBorder(side: BorderSide.none),
                      onSelected: (_) => setState(() => _newType = 'lookbook'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Valiz / Seyahat'),
                      selected: _newType == 'packing_list',
                      showCheckmark: false,
                      selectedColor: AppColors.inkPrimary,
                      backgroundColor: AppColors.surfaceTile,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: _newType == 'packing_list'
                            ? AppColors.background
                            : AppColors.inkPrimary,
                      ),
                      shape: const StadiumBorder(side: BorderSide.none),
                      onSelected: (_) =>
                          setState(() => _newType = 'packing_list'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: discover.isSubmitting
                    ? null
                    : () => _createAndSave(discover),
                child: const Text('Oluştur ve Kaydet'),
              ),
            ] else if (collections.isEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Henüz bir klasör veya valiz listen yok. Yeni bir tane oluşturarak başlayabilirsin.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.inkSecondary,
                    ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => setState(() => _creatingNew = true),
                child: const Text('+ İlk Klasörünü / Valizini Oluştur'),
              ),
            ] else ...[
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 260),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: collections.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final col = collections[index];
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      tileColor: AppColors.surfaceTile,
                      leading: SizedBox(
                        width: 44,
                        height: 44,
                        child: AppNetworkImage(
                          imageUrl: col.coverImageUrl ?? '',
                          borderRadius: 10,
                          fallbackIcon: col.isPackingList
                              ? Icons.luggage_outlined
                              : Icons.folder_outlined,
                        ),
                      ),
                      title: Text(
                        col.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        '${col.isPackingList ? 'Valiz Listesi' : 'Klasör'} · ${col.itemCount} öğe',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.add_circle_outline_rounded),
                      onTap: () async {
                        final ok = await discover.saveToCollection(
                          collection: col,
                          targetType: widget.targetType,
                          targetId: widget.targetId,
                          previewTitle: widget.previewTitle,
                          previewImageUrl: widget.previewImageUrl,
                          currentPostSaveCount: widget.currentPostSaveCount,
                        );
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                        if (ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('"${col.name}" içine eklendi!'),
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
