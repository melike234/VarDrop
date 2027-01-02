// [MODERASYON YÖNETİCİSİ] — Stilist ve moderatör panellerinin durum yönetimi.
import 'package:flutter/foundation.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/utils/error_mapper.dart';
import 'package:vardrop/models/discover_models.dart';
import 'package:vardrop/repositories/moderation_repository.dart';
import 'package:vardrop/models/content_report_model.dart';
import 'package:vardrop/models/style_request_model.dart';

/// Stylist Stüdyosu ve Moderatör Paneli durum yöneticisi.
class ModerationProvider extends ChangeNotifier {
  ModerationProvider({
    ModerationRepository? repository,
    bool firebaseReady = true,
  })  : _firebaseReady = firebaseReady,
        _repository =
            firebaseReady ? (repository ?? ModerationRepository()) : null;

  final bool _firebaseReady;
  final ModerationRepository? _repository;

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<DiscoverPostModel> _myLookbooks = const [];
  List<StyleRequestModel> _openStyleRequests = const [];
  List<DiscoverPostModel> _pendingPosts = const [];
  List<ContentReportModel> _openReports = const [];
  Map<String, DiscoverPostModel> _reportedPosts = const {};

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<DiscoverPostModel> get myLookbooks => _myLookbooks;
  List<StyleRequestModel> get openStyleRequests => _openStyleRequests;
  List<DiscoverPostModel> get pendingPosts => _pendingPosts;
  List<ContentReportModel> get openReports => _openReports;
  DiscoverPostModel? postForReport(String postId) => _reportedPosts[postId];

  /// `firestore.rules` kontratı: Stylist her zaman `pending` oluşturur; Admin doğrudan `approved` yayınlayabilir.
  static String initialPostStatusForRole(String role) =>
      role == AppRoles.admin ? 'approved' : 'pending';

  Future<void> loadStylistDashboard(String authorId) async {
    if (!_firebaseReady || _repository == null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.fetchAuthorPosts(authorId),
        _repository.fetchOpenStyleRequests(),
      ]);
      _myLookbooks = results[0] as List<DiscoverPostModel>;
      _openStyleRequests = results[1] as List<StyleRequestModel>;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> publishLookbook({
    required String authorId,
    required String authorName,
    required String authorRole,
    required String title,
    required String description,
    required String imageUrl,
    required String occasionId,
    required String season,
    required List<DiscoverPostItemModel> pieces,
  }) async {
    if (!_firebaseReady || _repository == null || pieces.isEmpty) return false;

    _isSubmitting = true;
    notifyListeners();
    try {
      final draft = DiscoverPostModel(
        id: '',
        authorId: authorId,
        authorName: authorName,
        authorRole: authorRole == AppRoles.admin ? 'admin' : 'stylist',
        title: title,
        description: description,
        imageUrl: imageUrl,
        occasionId: occasionId,
        season: season,
        status: initialPostStatusForRole(authorRole),
      );
      final created = await _repository.createLookbookWithPieces(
        postDraft: draft,
        pieces: pieces,
      );
      _myLookbooks = [created, ..._myLookbooks];
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> deleteMyLookbook(String postId, String authorId) async {
    if (!_firebaseReady || _repository == null) return false;
    try {
      await _repository.deleteLookbook(postId, authorId);
      _myLookbooks = _myLookbooks.where((p) => p.id != postId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> answerRequest({
    required StyleRequestModel request,
    required String stylistId,
    required String stylistName,
    required String answer,
    required List<String> recommendedColorIds,
    List<StyleAttachment> recommendedItems = const [],
  }) async {
    if (!_firebaseReady || _repository == null) return false;
    _isSubmitting = true;
    notifyListeners();
    try {
      await _repository.answerStyleRequest(
        request: request,
        stylistId: stylistId,
        stylistName: stylistName,
        answer: answer,
        recommendedColorIds: recommendedColorIds,
        recommendedItems: recommendedItems,
      );
      _openStyleRequests =
          _openStyleRequests.where((r) => r.id != request.id).toList();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> loadModerationQueues() async {
    if (!_firebaseReady || _repository == null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.fetchPendingPosts(),
        _repository.fetchOpenReports(),
      ]);
      _pendingPosts = results[0] as List<DiscoverPostModel>;
      _openReports = results[1] as List<ContentReportModel>;
      _reportedPosts = await _repository.fetchPostsByIds(
        _openReports.map((r) => r.postId),
      );
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> reviewPendingPost({
    required DiscoverPostModel post,
    required String newStatus,
    String? note,
  }) async {
    if (!_firebaseReady || _repository == null) return false;
    try {
      await _repository.moderatePostStatus(
        post: post,
        newStatus: newStatus,
        moderationNote: note,
      );
      _pendingPosts = _pendingPosts.where((p) => p.id != post.id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> handleReport({
    required ContentReportModel report,
    required String reviewerUid,
    required bool hidePost,
  }) async {
    if (!_firebaseReady || _repository == null) return false;
    try {
      await _repository.resolveReport(
        report: report,
        reviewerUid: reviewerUid,
        hidePost: hidePost,
      );
      _openReports = _openReports.where((r) => r.id != report.id).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = ErrorMapper.toTurkishMessage(e);
      notifyListeners();
      return false;
    }
  }
}
