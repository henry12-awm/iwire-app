import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  final String fullName;
  final String displayName;
  final String email;
  final String avatarUrl;
  final Set<int> favoriteTrackIndices;
  final bool isLoggedIn;

  const UserProfile({
    required this.fullName,
    required this.displayName,
    required this.email,
    required this.avatarUrl,
    required this.favoriteTrackIndices,
    this.isLoggedIn = false,
  });

  UserProfile copyWith({
    String? fullName,
    String? displayName,
    String? email,
    String? avatarUrl,
    Set<int>? favoriteTrackIndices,
    bool? isLoggedIn,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      favoriteTrackIndices: favoriteTrackIndices ?? this.favoriteTrackIndices,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    );
  }
}

class UserProfileService extends ChangeNotifier {
  static final UserProfileService _instance = UserProfileService._internal();
  static UserProfileService get instance => _instance;

  UserProfileService._internal();

  static const String _keyIsLoggedIn = 'user_is_logged_in';
  static const String _keyFullName = 'user_full_name';
  static const String _keyDisplayName = 'user_display_name';
  static const String _keyEmail = 'user_email';
  static const String _keyAvatarUrl = 'user_avatar_url';
  static const String _keyFavoriteTracks = 'user_favorite_tracks';

  UserProfile _profile = const UserProfile(
    fullName: 'iWire Digital',
    displayName: 'iWire',
    email: 'iwiredigital@gmail.com',
    avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&auto=format&fit=crop&q=80',
    favoriteTrackIndices: {0, 2, 4},
    isLoggedIn: false,
  );

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  UserProfile get profile => _profile;
  String get fullName => _profile.fullName;
  String get displayName => _profile.displayName;
  String get email => _profile.email;
  String get avatarUrl => _profile.avatarUrl;
  Set<int> get favoriteTrackIndices => _profile.favoriteTrackIndices;
  bool get isLoggedIn => _profile.isLoggedIn;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
      final fullName = prefs.getString(_keyFullName) ?? 'iWire Digital';
      final displayName = prefs.getString(_keyDisplayName) ?? 'iWire';
      final email = prefs.getString(_keyEmail) ?? 'iwiredigital@gmail.com';
      final avatarUrl = prefs.getString(_keyAvatarUrl) ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150&auto=format&fit=crop&q=80';
      final favStrings = prefs.getStringList(_keyFavoriteTracks) ?? ['0', '2', '4'];
      final favoriteTrackIndices = favStrings.map((e) => int.tryParse(e) ?? 0).toSet();

      _profile = UserProfile(
        fullName: fullName,
        displayName: displayName,
        email: email,
        avatarUrl: avatarUrl,
        favoriteTrackIndices: favoriteTrackIndices,
        isLoggedIn: isLoggedIn,
      );
      _isInitialized = true;
      notifyListeners();
    } catch (_) {
      _isInitialized = true;
    }
  }

  bool isFavorite(int trackIndex) => _profile.favoriteTrackIndices.contains(trackIndex);

  Future<void> updateProfile({
    String? fullName,
    String? displayName,
    String? email,
    String? avatarUrl,
  }) async {
    String finalDisplayName = displayName ?? _profile.displayName;
    if (fullName != null && (displayName == null || displayName.trim().isEmpty)) {
      final parts = fullName.trim().split(' ');
      if (parts.isNotEmpty && parts.first.isNotEmpty) {
        finalDisplayName = parts.first;
      }
    }

    _profile = _profile.copyWith(
      fullName: fullName?.trim().isNotEmpty == true ? fullName!.trim() : _profile.fullName,
      displayName: finalDisplayName.trim().isNotEmpty ? finalDisplayName.trim() : _profile.displayName,
      email: email?.trim().isNotEmpty == true ? email!.trim() : _profile.email,
      avatarUrl: avatarUrl ?? _profile.avatarUrl,
    );
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyFullName, _profile.fullName);
      await prefs.setString(_keyDisplayName, _profile.displayName);
      await prefs.setString(_keyEmail, _profile.email);
      await prefs.setString(_keyAvatarUrl, _profile.avatarUrl);
    } catch (_) {}
  }

  Future<void> toggleFavorite(int trackIndex) async {
    final updatedFavorites = Set<int>.from(_profile.favoriteTrackIndices);
    if (updatedFavorites.contains(trackIndex)) {
      updatedFavorites.remove(trackIndex);
    } else {
      updatedFavorites.add(trackIndex);
    }
    _profile = _profile.copyWith(favoriteTrackIndices: updatedFavorites);
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _keyFavoriteTracks,
        updatedFavorites.map((e) => e.toString()).toList(),
      );
    } catch (_) {}
  }

  Future<void> logout() async {
    _profile = _profile.copyWith(isLoggedIn: false);
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, false);
    } catch (_) {}
  }

  Future<void> login({String? email, String? name}) async {
    final cleanEmail = email?.trim() ?? _profile.email;
    final cleanName = name?.trim() ?? _profile.fullName;
    final cleanDisplayName = cleanName.isNotEmpty ? cleanName.split(' ').first : _profile.displayName;

    _profile = _profile.copyWith(
      isLoggedIn: true,
      email: cleanEmail,
      fullName: cleanName,
      displayName: cleanDisplayName,
    );
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyEmail, cleanEmail);
      await prefs.setString(_keyFullName, cleanName);
      await prefs.setString(_keyDisplayName, cleanDisplayName);
    } catch (_) {}
  }
}
