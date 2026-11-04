import 'package:flutter/foundation.dart';

import '../api/api_exception.dart';
import '../api/models.dart';
import '../api/repositories/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Single source of truth for whether someone is signed in.
///
/// Deliberately not a global singleton: [AppServices] owns the one instance so tests can
/// build their own with a fake repository.
class AuthController extends ChangeNotifier {
  AuthController({required AuthRepository repository}) : _repository = repository;

  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  bool _busy = false;
  String? _lastError;

  AuthStatus get status => _status;
  User? get user => _user;
  bool get isBusy => _busy;
  String? get lastError => _lastError;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  /// Called once at startup. A stored refresh token plus a reachable server means the user
  /// skips the login screen.
  Future<void> restore() async {
    if (!await _repository.hasSession()) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    try {
      final user = await _repository.currentUser();
      if (user == null) {
        _status = AuthStatus.unauthenticated;
      } else {
        _user = user;
        _status = AuthStatus.authenticated;
      }
    } on ApiException {
      // Offline at startup should not destroy the session; the token is still valid and the
      // next successful call will recover. Treat as authenticated-but-unverified only when a
      // user is already known, otherwise require sign-in.
      _status = AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  Future<User> signIn({required String email, required String password}) async {
    _busy = true;
    _lastError = null;
    notifyListeners();

    try {
      final result = await _repository.login(email: email, password: password);
      _user = result.user;
      _status = AuthStatus.authenticated;
      return result.user;
    } on ApiException catch (error) {
      _lastError = error.message;
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _busy = true;
    notifyListeners();

    try {
      await _repository.logout();
    } finally {
      _user = null;
      _status = AuthStatus.unauthenticated;
      _busy = false;
      notifyListeners();
    }
  }
}
