// [YENİ LOOKBOOK FORMU] — Parçalı ve ürün linkli Keşfet kombini oluşturma penceresi.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';
import 'package:vardrop/features/discover/models/discover_models.dart';
import 'package:vardrop/features/discover/providers/discover_provider.dart';
import 'package:vardrop/features/moderation/providers/moderation_provider.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';

/// Stylist & Admin için "Parçaları Gör" kırılımlı Lookbook oluşturma formu.
class CreateLookbookSheet extends StatefulWidget {
  const CreateLookbookSheet({super.key});

  @override
  State<CreateLookbookSheet> createState() => _CreateLookbookSheetState();
}

class _CreateLookbookSheetState extends State<CreateLookbookSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _imageCtrl = TextEditingController(
    text: DefaultCatalogs.sampleGarmentPhotos.first['url']!,
  );
  final _picker = ImagePicker();
  String? _pickedDataUri;

  String get _effectiveImageUrl => _pickedDataUri ?? _imageCtrl.text.trim();

  Future<void> _pickFromGallery() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 720,
      imageQuality: 78,
    );
    if (picked == null || !mounted) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() {
      _pickedDataUri = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    });
  }

  String _occasionId = DefaultCatalogs.occasions[1].id;
  final List<DiscoverPostItemModel> _pieces = [];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _addPieceDialog(CatalogProvider catalog) async {
    final nameCtrl = TextEditingController();
    final brandCtrl = TextEditingController();
    final linkCtrl = TextEditingController();
    var category = catalog.categories.first;
    var color = catalog.colors.first;

    final added = await showDialog<DiscoverPostItemModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Kombine Parça Ekle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Parça adı (örn. Bej Trençkot)',
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<CategoryModel>(
                  initialValue: category,
                  items: catalog.categories
                      .map(
                        (c) => DropdownMenuItem(value: c, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => category = v);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<ColorModel>(
                  initialValue: color,
                  items: catalog.colors
                      .map(
                        (c) => DropdownMenuItem(value: c, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => color = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: brandCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Marka / Kod (opsiyonel, örn. Mango 8035)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: linkCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Ürün linki https://... (opsiyonel)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Vazgeç'),
            ),
            TextButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                Navigator.of(ctx).pop(
                  DiscoverPostItemModel(
                    id: '',
                    postId: '',
                    authorId: '',
                    title: nameCtrl.text.trim(),
                    categoryId: category.id,
                    slotType: category.slotType,
                    colorId: color.id,
                    brand: brandCtrl.text.trim(),
                    productUrl: linkCtrl.text.trim(),
                  ),
                );
              },
              child: const Text(
                'Ekle',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );

    if (added != null && mounted) {
      setState(() => _pieces.add(added));
    }
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty ||
        _effectiveImageUrl.isEmpty ||
        _pieces.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Başlık, görsel ve en az 1 alt parça zorunludur.'),
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    final mod = context.read<ModerationProvider>();
    final ok = await mod.publishLookbook(
          authorId: user.uid,
          authorName: user.displayName,
          authorRole: auth.role,
          title: _titleCtrl.text,
          description: _descCtrl.text,
          imageUrl: _effectiveImageUrl,
          occasionId: _occasionId,
          season: AppSeasons.autumn,
          pieces: _pieces,
        );
    if (!mounted) return;
    if (!ok) {
      if (mod.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mod.errorMessage!)),
        );
      }
      return;
    }
    await context.read<DiscoverProvider>().loadAll();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          auth.role == 'admin'
              ? 'Kombin doğrudan Keşfet\'te yayınlandı!'
              : 'Kombin moderatör onayına gönderildi!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final mod = context.watch<ModerationProvider>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Yeni Kombin Paylaş',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                hintText: 'Kombin başlığı (örn. Sonbahar Ofis Şıklığı)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                hintText: 'Kısa stil notu',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  width: 68,
                  height: 68,
                  child: AppNetworkImage(
                    imageUrl: _effectiveImageUrl,
                    fit: BoxFit.contain,
                    borderRadius: 12,
                    backgroundColor: AppColors.surfaceTile,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickFromGallery,
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: const Text('Galeriden Fotoğraf Seç'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _imageCtrl,
              onChanged: (_) => setState(() => _pickedDataUri = null),
              decoration: const InputDecoration(
                hintText: 'veya görsel URL\'si',
                prefixIcon: Icon(Icons.link_rounded, size: 18),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _occasionId,
              items: catalog.occasions
                  .map(
                    (o) => DropdownMenuItem(value: o.id, child: Text(o.name)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _occasionId = v);
              },
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '"Parçaları Gör" Listesi (${_pieces.length})',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _addPieceDialog(catalog),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Parça Ekle'),
                ),
              ],
            ),
            ..._pieces.asMap().entries.map((entry) {
              final p = entry.value;
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(p.title),
                subtitle: Text(
                  p.hasProductLink ? 'Ürün linki eklendi ↗' : (p.brand ?? ''),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => setState(() => _pieces.removeAt(entry.key)),
                ),
              );
            }),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: mod.isSubmitting ? null : _submit,
              child: const Text('Kombini Gönder'),
            ),
          ],
        ),
      ),
    );
  }
}
