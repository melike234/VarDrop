// [KULLANICI MODELİ] — Kullanıcının profil, rol, şehir ve aktiflik bilgilerini tutar.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:vardrop/core/constants/app_roles.dart';
import 'package:vardrop/core/constants/turkey_cities.dart';

/// `users/{uid}` koleksiyonunu temsil eden immutable kullanıcı modeli.
class UserModel {
  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.role = AppRoles.user,
    this.cityName = 'İstanbul',
    this.cityLat = 41.0082,
    this.cityLon = 28.9784,
    this.favoriteStyleTags = const [],
    this.onboardingCompleted = false,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String role;
  final String cityName;
  final double cityLat;
  final double cityLon;
  final List<String> favoriteStyleTags;
  final bool onboardingCompleted;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get handle {
    final prefix = email.split('@').first.toLowerCase();
    final cleaned = prefix.replaceAll(RegExp(r'[^a-z0-9._]'), '');
    return '@${cleaned.isEmpty ? 'vardrop' : cleaned}';
  }

  factory UserModel.fromMap(Map<String, dynamic> data, {String? fallbackUid}) {
    final defaultCity = TurkeyCities.defaultCity;
    return UserModel(
      uid: (data['uid'] as String?) ?? fallbackUid ?? '',
      email: (data['email'] as String?) ?? '',
      displayName: (data['displayName'] as String?) ?? '',
      photoUrl: data['photoUrl'] as String?,
      role: (data['role'] as String?) ?? AppRoles.user,
      cityName: (data['cityName'] as String?) ?? defaultCity.name,
      cityLat: (data['cityLat'] as num?)?.toDouble() ?? defaultCity.lat,
      cityLon: (data['cityLon'] as num?)?.toDouble() ?? defaultCity.lon,
      favoriteStyleTags: (data['favoriteStyleTags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      onboardingCompleted: (data['onboardingCompleted'] as bool?) ?? false,
      isActive: (data['isActive'] as bool?) ?? true,
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return UserModel.fromMap(data, fallbackUid: doc.id);
  }

  Map<String, dynamic> toCreateFirestoreMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      // Güvenlik kuralı gereği kayıt anında rol her zaman 'user' ve aktif başlar.
      'role': AppRoles.user,
      'cityName': cityName,
      'cityLat': cityLat,
      'cityLon': cityLon,
      'favoriteStyleTags': favoriteStyleTags,
      'onboardingCompleted': onboardingCompleted,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  UserModel copyWith({
    String? displayName,
    String? photoUrl,
    String? role,
    String? cityName,
    double? cityLat,
    double? cityLon,
    List<String>? favoriteStyleTags,
    bool? onboardingCompleted,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      cityName: cityName ?? this.cityName,
      cityLat: cityLat ?? this.cityLat,
      cityLon: cityLon ?? this.cityLon,
      favoriteStyleTags: favoriteStyleTags ?? this.favoriteStyleTags,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
