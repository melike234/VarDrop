// [KATALOG SERVİSİ] — Kategori, renk ve ortam listelerini Firestore'dan okur.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vardrop/core/constants/firestore_paths.dart';
import 'package:vardrop/features/wardrobe/models/catalog_models.dart';

/// Sistem kataloglarını (`categories`, `colors`, `occasions`) Firestore'dan okur.
/// Koleksiyonlar boşsa `DefaultCatalogs` ile kesintisiz çalışır.
class CatalogRepository {
  CatalogRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<List<CategoryModel>> fetchCategories() async {
    final snap = await _firestore.collection(FirestorePaths.categories).get();
    final items = snap.docs
        .map(CategoryModel.fromFirestore)
        .where((c) => c.isActive)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return items.isEmpty ? DefaultCatalogs.categories : items;
  }

  Future<List<ColorModel>> fetchColors() async {
    final snap = await _firestore.collection(FirestorePaths.colors).get();
    final items = snap.docs
        .map(ColorModel.fromFirestore)
        .where((c) => c.isActive)
        .toList();
    return items.isEmpty ? DefaultCatalogs.colors : items;
  }

  Future<List<OccasionModel>> fetchOccasions() async {
    final snap = await _firestore.collection(FirestorePaths.occasions).get();
    final items = snap.docs
        .map(OccasionModel.fromFirestore)
        .where((o) => o.isActive)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return items.isEmpty ? DefaultCatalogs.occasions : items;
  }

  /// Admin Paneli (Modül 7) için varsayılan katalogları Firestore'a tek seferde yükler.
  Future<void> seedDefaultCatalogsIfEmpty() async {
    final batch = _firestore.batch();

    for (final cat in DefaultCatalogs.categories) {
      batch.set(
        _firestore.collection(FirestorePaths.categories).doc(cat.id),
        cat.toFirestore(),
        SetOptions(merge: true),
      );
    }
    for (final col in DefaultCatalogs.colors) {
      batch.set(
        _firestore.collection(FirestorePaths.colors).doc(col.id),
        col.toFirestore(),
        SetOptions(merge: true),
      );
    }
    for (final occ in DefaultCatalogs.occasions) {
      batch.set(
        _firestore.collection(FirestorePaths.occasions).doc(occ.id),
        occ.toFirestore(),
        SetOptions(merge: true),
      );
    }

    await batch.commit();
  }
}
