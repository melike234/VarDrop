// [YÖNETİCİ VE İSTATİSTİK YÖNETİCİSİ] — İstatistik hesaplama, bildirim ve admin işlemleri.
import 'package:flutter/foundation.dart';
import 'package:vardrop/core/utils/error_mapper.dart';
import 'package:vardrop/repositories/admin_analytics_repository.dart';
import 'package:vardrop/models/analytics_summary.dart';
import 'package:vardrop/models/notification_model.dart';
import 'package:vardrop/models/style_request_model.dart';
import 'package:vardrop/models/user_model.dart';

/// Bildirim Merkezi ve Admin Paneli durum yöneticisi.
class AdminAnalyticsProvider extends ChangeNotifier {
  AdminAnalyticsProvider({
    AdminAnalyticsRepository? repository,
    bool firebaseReady = true,
  })  : _firebaseReady = firebaseReady,
        _repository =
            firebaseReady ? (repository ?? AdminAnalyticsRepository()) : null;

  final bool _firebaseReady;
  final AdminAnalyticsRepository? _repository;

  String? _activeUserId;
  bool _isLoading = false;
  bool _isAdminLoading = false;
  String? _errorMessage;

  List<NotificationModel> _notifications = const [];
  List<UserModel> _allUsers = const [];
  List<StyleRequestModel> _allStyleRequests = const [];
  AdminSystemStats _systemStats = const AdminSystemStats();

  bool get isLoading => _isLoading;
  bool get isAdminLoading => _isAdminLoading;
  String? get errorMessage => _errorMessage;
  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;
  List<UserModel> get allUsers => _allUsers;
  List<StyleRequestModel> get allStyleRequests => _allStyleRequests;
  AdminSystemStats get systemStats => _systemStats;

  void syncUser(String? userId) {
    if (_activeUserId == userId) return;
    _activeUserId = userId;
    if (userId == null) {
      _notifications = const [];
      _allUsers = const [];
      _systemStats = const AdminSystemStats();
      _errorMessage = null;
      notifyListeners();
    } else {
      loadNotifications();
    }
  }

  Future<void> loadNotifications() async {
    final uid = _activeUserId;
    if (uid == null || !_firebaseReady || _repository == null) return;

    _isLoading = true;
    notifyListeners();
    try {
      _notifications = await _repository.fetchUserNotifications(uid);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(NotificationModel item) async {
    if (item.isRead || !_firebaseReady || _repository == null) return;
    _notifications = _notifications
        .map((n) => n.id == item.id ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();

    try {
      await _repository.markNotificationRead(item.id);
    } catch (_) {
      await loadNotifications();
    }
  }

  Future<void> deleteNotification(String id) async {
    if (!_firebaseReady || _repository == null) return;
    _notifications = _notifications.where((n) => n.id != id).toList();
    notifyListeners();
    try {
      await _repository.deleteNotification(id);
    } catch (_) {
      await loadNotifications();
    }
  }

  // ---------------------------------------------------------------------------
  // Admin Paneli Aksiyonları
  // ---------------------------------------------------------------------------
  Future<void> loadAdminDashboard() async {
    if (!_firebaseReady || _repository == null) return;
    _isAdminLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.fetchAllUsers(),
        _repository.fetchSystemStats(),
        _repository.fetchAllStyleRequests(),
      ]);
      _allUsers = results[0] as List<UserModel>;
      _systemStats = results[1] as AdminSystemStats;
      _allStyleRequests = results[2] as List<StyleRequestModel>;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
    } finally {
      _isAdminLoading = false;
      notifyListeners();
    }
  }

  Future<bool> changeUserRole({
    required UserModel target,
    required String newRole,
    required String currentAdminUid,
  }) async {
    if (target.uid == currentAdminUid) {
      _errorMessage = 'Kendi yönetici rolünüzü değiştiremezsiniz.';
      notifyListeners();
      return false;
    }
    if (!_firebaseReady || _repository == null) return false;

    try {
      await _repository.updateUserRole(
        targetUid: target.uid,
        newRole: newRole,
      );
      _allUsers = _allUsers
          .map((u) => u.uid == target.uid ? u.copyWith(role: newRole) : u)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleUserActive({
    required UserModel target,
    required String currentAdminUid,
  }) async {
    if (target.uid == currentAdminUid) {
      _errorMessage = 'Kendi hesabınızı pasife alamazsınız.';
      notifyListeners();
      return false;
    }
    if (!_firebaseReady || _repository == null) return false;

    final next = !target.isActive;
    try {
      await _repository.updateUserActiveStatus(
        targetUid: target.uid,
        isActive: next,
      );
      _allUsers = _allUsers
          .map((u) => u.uid == target.uid ? u.copyWith(isActive: next) : u)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> addCategoryItem({
    required String name,
    required String slotType,
    required int sortOrder,
  }) async {
    if (!_firebaseReady || _repository == null) return false;
    try {
      await _repository.addCategory(
        name: name,
        slotType: slotType,
        sortOrder: sortOrder,
      );
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> addOccasionItem({
    required String name,
    required int sortOrder,
  }) async {
    if (!_firebaseReady || _repository == null) return false;
    try {
      await _repository.addOccasion(name: name, sortOrder: sortOrder);
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> addColorItem({
    required String name,
    required String hexCode,
    required int sortOrder,
  }) async {
    if (!_firebaseReady || _repository == null) return false;
    try {
      await _repository.addColor(
        name: name,
        hexCode: hexCode,
        sortOrder: sortOrder,
      );
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCatalogItem({
    required String collectionPath,
    required String docId,
  }) async {
    if (!_firebaseReady || _repository == null) return false;
    try {
      await _repository.deleteCatalogDoc(collectionPath, docId);
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> seedCatalogsAndDiscover({
    required String adminUid,
    required String adminName,
  }) async {
    if (!_firebaseReady || _repository == null) return false;
    _isAdminLoading = true;
    notifyListeners();
    try {
      await _repository.seedCatalogsAndSampleDiscover(adminUid, adminName);
      _systemStats = await _repository.fetchSystemStats();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return false;
    } finally {
      _isAdminLoading = false;
      notifyListeners();
    }
  }
}
