import '../api_client.dart';
import '../api_exception.dart';
import '../models.dart';
import '../session_store.dart';

class AuthRepository {
  AuthRepository({required ApiClient client, required SessionStore sessionStore})
      : _client = client,
        _session = sessionStore;

  final ApiClient _client;
  final SessionStore _session;

  Future<AuthResult> login({
    required String email,
    required String password,
    String? deviceLabel,
  }) async {
    final json = await _client.post(
      '/v1/auth/login',
      authenticated: false,
      body: {
        'email': email.trim().toLowerCase(),
        'password': password,
        if (deviceLabel != null) 'deviceLabel': deviceLabel,
      },
    );

    final result = AuthResult.fromJson(json);
    await _session.saveTokens(result.tokens);
    return result;
  }

  Future<AuthResult> register({
    required String email,
    required String password,
    required String displayName,
    String? deviceLabel,
  }) async {
    final json = await _client.post(
      '/v1/auth/register',
      authenticated: false,
      body: {
        'email': email.trim().toLowerCase(),
        'password': password,
        'displayName': displayName,
        if (deviceLabel != null) 'deviceLabel': deviceLabel,
      },
    );

    final result = AuthResult.fromJson(json);
    await _session.saveTokens(result.tokens);
    return result;
  }

  /// [idToken] comes from the native Google Sign-In SDK, not from a browser redirect.
  Future<AuthResult> signInWithGoogle({
    required String idToken,
    String? deviceLabel,
  }) async {
    final json = await _client.post(
      '/v1/auth/google',
      authenticated: false,
      body: {
        'idToken': idToken,
        if (deviceLabel != null) 'deviceLabel': deviceLabel,
      },
    );

    final result = AuthResult.fromJson(json);
    await _session.saveTokens(result.tokens);
    return result;
  }

  /// Apple only sends an email on the first authorization, so pass the captured [email] on
  /// every subsequent call.
  Future<AuthResult> signInWithApple({
    required String idToken,
    String? email,
    String? displayName,
    String? deviceLabel,
  }) async {
    final json = await _client.post(
      '/v1/auth/apple',
      authenticated: false,
      body: {
        'idToken': idToken,
        if (email != null) 'email': email,
        if (displayName != null) 'displayName': displayName,
        if (deviceLabel != null) 'deviceLabel': deviceLabel,
      },
    );

    final result = AuthResult.fromJson(json);
    await _session.saveTokens(result.tokens);
    return result;
  }

  Future<User?> currentUser() async {
    try {
      final json = await _client.get('/v1/auth/me');
      final userJson = json['user'];
      if (userJson is! Map) return null;
      return User.fromJson(Map<String, dynamic>.from(userJson));
    } on ApiException catch (error) {
      if (error.isUnauthorized) return null;
      rethrow;
    }
  }

  Future<User> updateProfile({String? displayName, String? avatarUrl}) async {
    final json = await _client.patch(
      '/v1/profile',
      body: {
        if (displayName != null) 'displayName': displayName,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
      },
    );

    return User.fromJson(json);
  }

  Future<bool> hasSession() async {
    final token = await _session.readRefreshToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    final refreshToken = await _session.readRefreshToken();

    if (refreshToken != null && refreshToken.isNotEmpty) {
      try {
        await _client.post(
          '/v1/auth/logout',
          authenticated: false,
          body: {'refreshToken': refreshToken},
        );
      } on ApiException {
        // Logging out locally is what matters; a failed server call must not trap the user.
      }
    }

    await _session.clear();
  }
}
