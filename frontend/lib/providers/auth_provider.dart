import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../core/auth/auth_service.dart';
import '../core/storage/token_storage.dart';

enum AuthState { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final TokenStorage _storage;

  AuthState _state = AuthState.unknown;
  String? _error;
  bool _loading = false;

  AuthProvider(this._authService, this._storage) {
    _checkExistingSession();
  }

  AuthState get state   => _state;
  String?   get error   => _error;
  bool      get loading => _loading;
  bool get isAuthenticated => _state == AuthState.authenticated;

  Future<void> _checkExistingSession() async {
    final hasTokens = await _storage.hasTokens();
    _state = hasTokens ? AuthState.authenticated : AuthState.unauthenticated;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      await _authService.login(email: email, password: password);
      _state = AuthState.authenticated;
      _error = null;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = _extractError(e);
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register(String fullName, String email, String password) async {
    _setLoading(true);
    try {
      await _authService.register(fullName: fullName, email: email, password: password);
      _state = AuthState.authenticated;
      _error = null;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = _extractError(e);
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _state = AuthState.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  String _extractError(DioException e) {
    try {
      return e.response?.data['error'] as String? ?? 'Something went wrong';
    } catch (_) {
      return 'Connection error — is the server running?';
    }
  }
}
