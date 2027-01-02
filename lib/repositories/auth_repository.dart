// [GİRİŞ VERİTABANI SERVİSİ] — Firebase Auth ve users koleksiyonu işlemleri.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/constants/firestore_paths.dart';
import 'package:vardrop/models/user_model.dart';

/// Firebase Auth ve `users/{uid}` Firestore CRUD işlemlerini yöneten veri katmanı.
class AuthRepository {
  AuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersCol =>
      _firestore.collection(FirestorePaths.users);

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentFirebaseUser => _auth.currentUser;

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<UserModel?> fetchUserProfile(String uid) async {
    final doc = await _usersCol.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    final existing = await fetchUserProfile(user.uid);
    if (existing != null) return existing;

    // Eski/eksik profil varsa güvenli varsayılanla oluşturur.
    final fallback = UserModel(
      uid: user.uid,
      email: user.email ?? email.trim(),
      displayName: user.displayName ?? email.split('@').first,
      role: AppRoles.user,
      isActive: true,
      onboardingCompleted: false,
    );
    await _usersCol.doc(user.uid).set(fallback.toCreateFirestoreMap());
    return fallback;
  }

  Future<UserModel> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    final cleanName = displayName.trim();
    await user.updateDisplayName(cleanName);

    final model = UserModel(
      uid: user.uid,
      email: email.trim(),
      displayName: cleanName,
      role: AppRoles.user,
      isActive: true,
      onboardingCompleted: false,
    );
    await _usersCol.doc(user.uid).set(model.toCreateFirestoreMap());
    return model;
  }

  Future<UserModel> completeOnboarding({
    required UserModel user,
    required String cityName,
    required double cityLat,
    required double cityLon,
    required List<String> styleTags,
  }) async {
    await _usersCol.doc(user.uid).update({
      'cityName': cityName,
      'cityLat': cityLat,
      'cityLon': cityLon,
      'favoriteStyleTags': styleTags,
      'onboardingCompleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return user.copyWith(
      cityName: cityName,
      cityLat: cityLat,
      cityLon: cityLon,
      favoriteStyleTags: styleTags,
      onboardingCompleted: true,
      updatedAt: DateTime.now(),
    );
  }

  /// Kullanıcının kendi profilini günceller (`role` ve `isActive` alanlarına dokunmaz).
  Future<UserModel> updateProfile({
    required UserModel user,
    required String displayName,
    required String cityName,
    required double cityLat,
    required double cityLon,
    required List<String> styleTags,
  }) async {
    final cleanName = displayName.trim();
    await _usersCol.doc(user.uid).update({
      'displayName': cleanName,
      'cityName': cityName,
      'cityLat': cityLat,
      'cityLon': cityLon,
      'favoriteStyleTags': styleTags,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return user.copyWith(
      displayName: cleanName,
      cityName: cityName,
      cityLat: cityLat,
      cityLon: cityLon,
      favoriteStyleTags: styleTags,
      updatedAt: DateTime.now(),
    );
  }

  Future<void> signOut() => _auth.signOut();
}
