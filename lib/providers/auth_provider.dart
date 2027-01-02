// [OTURUM YÖNETİCİSİ] — Giriş, kayıt, çıkış ve aktif kullanıcı durumunu yönetir.
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/utils/error_mapper.dart';
import 'package:vardrop/repositories/auth_repository.dart';
import 'package:vardrop/models/user_model.dart';

/// Uygulama kökünde oturum, profil ve rol durumunu yöneten Provider.
/// GoRouter `refreshListenable` olarak bu sınıfı dinler.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthRepository? repository,
    bool firebaseReady = true,
  })  : _firebaseReady = firebaseReady,
        _repository = firebaseReady ? (repository ?? AuthRepository()) : null {
    if (_firebaseReady && _repository != null) {
      _authSub = _repository.authStateChanges().listen(_onAuthStateChanged);
    } else {
      _isInitializing = false;
    }
  }

  final bool _firebaseReady;
  final AuthRepository? _repository;
  StreamSubscription<User?>? _authSub;

  bool _isInitializing = true;
  bool _isLoading = false;
  UserModel? _currentUser;
  String? _errorMessage;

  bool get firebaseReady => _firebaseReady;
  bool get isInitializing => _isInitializing;
  bool get isLoading => _isLoading;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _currentUser != null;
  bool get isActiveAccount => _currentUser?.isActive ?? false;
  bool get needsOnboarding =>
      isAuthenticated && !(_currentUser?.onboardingCompleted ?? false);
  String get role => _currentUser?.role ?? AppRoles.user;

  bool hasAnyRole(List<String> allowedRoles) {
    if (!isAuthenticated || !isActiveAccount) return false;
    return allowedRoles.contains(role);
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _currentUser = null;
      _isInitializing = false;
      notifyListeners();
      return;
    }

    try {
      final profile = await _repository!.fetchUserProfile(firebaseUser.uid);
      _currentUser = profile;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    if (!_firebaseReady || _repository == null) {
      _errorMessage =
          'Firebase yapılandırması henüz bağlanmadı (Faz 2 Adım 3).';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    try {
      _currentUser = await _repository.signIn(email: email, password: password);
      _errorMessage = null;
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    if (!_firebaseReady || _repository == null) {
      _errorMessage = 'Firebase bağlantısı hazır değil.';
      notifyListeners();
      return false;
    }
    try {
      await _repository.sendPasswordResetEmail(email);
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    if (!_firebaseReady || _repository == null) {
      _errorMessage =
          'Firebase yapılandırması henüz bağlanmadı (Faz 2 Adım 3).';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    try {
      _currentUser = await _repository.register(
        email: email,
        password: password,
        displayName: displayName,
      );
      _errorMessage = null;
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> completeOnboarding({
    required String cityName,
    required double cityLat,
    required double cityLon,
    required List<String> styleTags,
  }) async {
    final user = _currentUser;
    if (user == null || _repository == null) return false;

    _setLoading(true);
    try {
      _currentUser = await _repository.completeOnboarding(
        user: user,
        cityName: cityName,
        cityLat: cityLat,
        cityLon: cityLon,
        styleTags: styleTags,
      );
      _errorMessage = null;
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile({
    required String displayName,
    required String cityName,
    required double cityLat,
    required double cityLon,
    required List<String> styleTags,
  }) async {
    final user = _currentUser;
    if (user == null || _repository == null) return false;

    _setLoading(true);
    try {
      _currentUser = await _repository.updateProfile(
        user: user,
        displayName: displayName,
        cityName: cityName,
        cityLat: cityLat,
        cityLon: cityLon,
        styleTags: styleTags,
      );
      _errorMessage = null;
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      if (_repository != null) {
        await _repository.signOut();
      }
      _currentUser = null;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
