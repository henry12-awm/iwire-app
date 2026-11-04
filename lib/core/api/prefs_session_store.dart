import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'session_store.dart';

/// Default implementation backed by SharedPreferences.
///
/// NOTE: SharedPreferences is not encrypted. Before public launch, move the refresh token to
/// the iOS Keychain (for example with `flutter_secure_storage`) so it is protected by Secure
/// Enclave-backed storage and survives correctly across app reinstall policies.
class PrefsSessionStore implements SessionStore {
  static const String _accessKey = 'iwire.session.access_token';
  static const String _refreshKey = 'iwire.session.refresh_token';
  static const String _accessExpiryKey = 'iwire.session.access_expires_at';
  static const String _refreshExpiryKey = 'iwire.session.refresh_expires_at';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<String?> readAccessToken() async {
    final prefs = await _prefs;
    return prefs.getString(_accessKey);
  }

  @override
  Future<String?> readRefreshToken() async {
    final prefs = await _prefs;
    return prefs.getString(_refreshKey);
  }

  @override
  Future<void> saveTokens(TokenPair tokens) async {
    final prefs = await _prefs;
    await prefs.setString(_accessKey, tokens.accessToken);
    await prefs.setString(_refreshKey, tokens.refreshToken);

    final accessExpiry = tokens.accessTokenExpiresAt;
    if (accessExpiry != null) {
      await prefs.setString(_accessExpiryKey, accessExpiry.toIso8601String());
    }

    final refreshExpiry = tokens.refreshTokenExpiresAt;
    if (refreshExpiry != null) {
      await prefs.setString(_refreshExpiryKey, refreshExpiry.toIso8601String());
    }
  }

  @override
  Future<void> clear() async {
    final prefs = await _prefs;
    await prefs.remove(_accessKey);
    await prefs.remove(_refreshKey);
    await prefs.remove(_accessExpiryKey);
    await prefs.remove(_refreshExpiryKey);
  }
}
