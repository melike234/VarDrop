// [KIYAFET EKLE / DÜZENLE EKRANI] — Fotoğraf, kategori, renk, mevsim, fiyat ve link formu.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:vardrop/core/services/cloudinary_service.dart';
import 'package:vardrop/core/theme/app_theme.dart';
import 'package:vardrop/core/utils/validators.dart';
import 'package:vardrop/core/widgets/app_network_image.dart';
import 'package:vardrop/features/auth/providers/auth_provider.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';
import 'package:vardrop/features/wardrobe/models/wardrobe_item_model.dart';
import 'package:vardrop/features/wardrobe/providers/catalog_provider.dart';
import 'package:vardrop/features/wardrobe/providers/wardrobe_provider.dart';

/// Ekran 5 — Kıyafet Ekle / Düzenle (Fotoğraf, Kategori, Renk, Mevsim, Ortam ve Opsiyonel Fiyat ₺).
class WardrobeItemFormScreen extends StatefulWidget {
  const WardrobeItemFormScreen({
    super.key,
    this.editItemId,
  });

  final String? editItemId;

  @override
  State<WardrobeItemFormScreen> createState() => _WardrobeItemFormScreenState();
}

class _WardrobeItemFormScreenState extends State<WardrobeItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  final _notesController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _picker = ImagePicker();
  final _cloudinary = CloudinaryService();

  WardrobeItemModel? _existing;
  String _categoryId = DefaultCatalogs.categories.first.id;
  String _slotType = DefaultCatalogs.categories.first.slotType;
  String _colorId = DefaultCatalogs.colors.first.id;
  final List<String> _seasons = [AppSeasons.spring, AppSeasons.autumn];
  final List<String> _occasionIds = [DefaultCatalogs.occasions.first.id];
  String? _imagePublicId;
  String? _pickedDataUri;
  bool _isUploadingPhoto = false;

  String get _effectiveImageUrl =>
      _pickedDataUri ?? _imageUrlController.text.trim();

  bool get _isEdit => widget.editItemId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      final found =
          context.read<WardrobeProvider>().findById(widget.editItemId!);
      if (found != null) {
        _existing = found;
        _titleController.text = found.title;
        _brandController.text = found.brand ?? '';
        _priceController.text =
            found.price != null ? found.price!.toStringAsFixed(0) : '';
        _notesController.text = found.notes ?? '';
        _imageUrlController.text = found.imageUrl;
        _imagePublicId = found.imagePublicId;
        _categoryId = found.categoryId;
        _slotType = found.slotType;
        _colorId = found.colorId;
        _seasons
          ..clear()
          ..addAll(found.seasons);
        _occasionIds
          ..clear()
          ..addAll(found.occasionIds);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUpload(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 720,
        imageQuality: 78,
      );
      if (picked == null || !mounted) return;

      setState(() => _isUploadingPhoto = true);

      if (_cloudinary.isConfigured) {
        final result = await _cloudinary.uploadImage(picked);
        if (!mounted) return;
        setState(() {
          _imageUrlController.text = result.secureUrl;
          _imagePublicId = result.publicId;
        });
      } else {
        // Cloudinary yapılandırılmamışsa seçilen fotoğrafı doğrudan sıkıştırılmış data URI olarak kaydet.
        final bytes = await picked.readAsBytes();
        if (!mounted) return;
        setState(() {
          _pickedDataUri = 'data:image/jpeg;base64,${base64Encode(bytes)}';
          _imageUrlController.clear();
          _imagePublicId = null;
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fotoğraf başarıyla seçildi.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_effectiveImageUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen bir fotoğraf yükleyin veya görsel seçin.'),
        ),
      );
      return;
    }
    if (_seasons.isEmpty || _occasionIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('En az 1 mevsim ve 1 gidilecek yer seçin.'),
        ),
      );
      return;
    }

    final uid = context.read<AuthProvider>().currentUser?.uid;
    if (uid == null) return;

    final rawPrice = _priceController.text.trim().replaceAll(',', '.');
    final parsedPrice = rawPrice.isEmpty ? null : double.tryParse(rawPrice);
    final wardrobe = context.read<WardrobeProvider>();

    if (_isEdit && _existing != null) {
      final updated = _existing!.copyWith(
        title: _titleController.text.trim(),
        categoryId: _categoryId,
        slotType: _slotType,
        colorId: _colorId,
        seasons: List<String>.from(_seasons),
        occasionIds: List<String>.from(_occasionIds),
        imageUrl: _effectiveImageUrl,
        imagePublicId: _imagePublicId,
        brand: _brandController.text.trim(),
        price: parsedPrice,
        clearPrice: parsedPrice == null,
        notes: _notesController.text.trim(),
      );
      final ok = await wardrobe.updateItem(updated);
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kıyafet güncellendi.')),
        );
        context.pop();
      } else if (wardrobe.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(wardrobe.errorMessage!)),
        );
      }
    } else {
      final draft = WardrobeItemModel(
        id: '',
        userId: uid,
        title: _titleController.text.trim(),
        categoryId: _categoryId,
        slotType: _slotType,
        colorId: _colorId,
        seasons: List<String>.from(_seasons),
        occasionIds: List<String>.from(_occasionIds),
        imageUrl: _effectiveImageUrl,
        imagePublicId: _imagePublicId,
        brand: _brandController.text.trim(),
        price: parsedPrice,
        notes: _notesController.text.trim(),
      );
      final created = await wardrobe.addItem(draft);
      if (!mounted) return;
      if (created != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kıyafet dolabına eklendi.')),
        );
        context.pop();
      } else if (wardrobe.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(wardrobe.errorMessage!)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final wardrobe = context.watch<WardrobeProvider>();
    final previewUrl = _effectiveImageUrl;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEdit ? 'Kıyafeti Düzenle' : 'Yeni Kıyafet Ekle'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1.15,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: previewUrl.isEmpty
                            ? Container(
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceTile,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 36,
                                      color: AppColors.inkSecondary,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Kıyafet fotoğrafı seç veya bağlantı gir',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium,
                                    ),
                                  ],
                                ),
                              )
                            : AppNetworkImage(
                                imageUrl: previewUrl,
                                borderRadius: 20,
                              ),
                      ),
                      if (_isUploadingPhoto)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black38,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.center,
                            child: const CircularProgressIndicator(
                              color: AppColors.brandLime,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isUploadingPhoto
                            ? null
                            : () => _pickAndUpload(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined, size: 18),
                        label: const Text('Galeri'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isUploadingPhoto
                            ? null
                            : () => _pickAndUpload(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined, size: 18),
                        label: const Text('Kamera'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _imageUrlController,
                  onChanged: (_) => setState(() => _pickedDataUri = null),
                  decoration: const InputDecoration(
                    hintText: 'veya doğrudan görsel URL\'si yapıştır...',
                    prefixIcon: Icon(Icons.link_rounded, size: 19),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 32,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: DefaultCatalogs.sampleGarmentPhotos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final sample = DefaultCatalogs.sampleGarmentPhotos[index];
                      return ActionChip(
                        visualDensity: VisualDensity.compact,
                        backgroundColor: AppColors.surfaceTile,
                        side: BorderSide.none,
                        label: Text(
                          'Örnek: ${sample['label']}',
                          style: const TextStyle(fontSize: 11),
                        ),
                        onPressed: () {
                          setState(() {
                            _pickedDataUri = null;
                            _imageUrlController.text = sample['url']!;
                            if (_titleController.text.trim().isEmpty) {
                              _titleController.text = sample['label']!;
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _titleController,
                  validator: (v) =>
                      Validators.requiredText(v, fieldName: 'Kıyafet adı'),
                  decoration: const InputDecoration(
                    hintText: 'Kıyafet adı (örn. Bej Oversize Trençkot)',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _brandController,
                        decoration: const InputDecoration(
                          hintText: 'Marka (opsiyonel)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: Validators.optionalPrice,
                        decoration: const InputDecoration(
                          hintText: 'Fiyat ₺ (opsiyonel)',
                          prefixIcon: Icon(Icons.sell_outlined, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text('Kategori', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: catalog.categories.map((cat) {
                    final selected = _categoryId == cat.id;
                    return ChoiceChip(
                      label: Text(cat.name),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.inkPrimary,
                      backgroundColor: AppColors.surfaceTile,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? AppColors.background
                            : AppColors.inkPrimary,
                      ),
                      shape: const StadiumBorder(side: BorderSide.none),
                      onSelected: (_) {
                        setState(() {
                          _categoryId = cat.id;
                          _slotType = cat.slotType;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text('Renk', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: catalog.colors.map((col) {
                    final selected = _colorId == col.id;
                    return GestureDetector(
                      onTap: () => setState(() => _colorId = col.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.inkPrimary
                              : AppColors.surfaceTile,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: col.colorValue,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.borderHairline,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              col.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? AppColors.background
                                    : AppColors.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text('Mevsim', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppSeasons.all.map((s) {
                    final selected = _seasons.contains(s);
                    return FilterChip(
                      label: Text(AppSeasons.labelOf(s)),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.inkPrimary,
                      backgroundColor: AppColors.surfaceTile,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? AppColors.background
                            : AppColors.inkPrimary,
                      ),
                      shape: const StadiumBorder(side: BorderSide.none),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _seasons.add(s);
                          } else if (_seasons.length > 1) {
                            _seasons.remove(s);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text(
                  'Gidilecek Yer',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: catalog.occasions.map((occ) {
                    final selected = _occasionIds.contains(occ.id);
                    return FilterChip(
                      label: Text(occ.name),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.inkPrimary,
                      backgroundColor: AppColors.surfaceTile,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? AppColors.background
                            : AppColors.inkPrimary,
                      ),
                      shape: const StadiumBorder(side: BorderSide.none),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _occasionIds.add(occ.id);
                          } else if (_occasionIds.length > 1) {
                            _occasionIds.remove(occ.id);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Kişisel not (opsiyonel)',
                  ),
                ),
                const SizedBox(height: 26),
                ElevatedButton(
                  onPressed:
                      (wardrobe.isSubmitting || _isUploadingPhoto) ? null : _submit,
                  child: wardrobe.isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: AppColors.inkPrimary,
                          ),
                        )
                      : Text(_isEdit ? 'Değişiklikleri Kaydet' : 'Dolabıma Kaydet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
