import '../../models/models.dart';
import '../api/api_client.dart';
import '../api/api_constants.dart';
import '../storage/token_storage.dart';

class AuthService {
  final ApiClient _client;
  final TokenStorage _storage;

  AuthService(this._client, this._storage);

  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  }) async {
    final res = await _client.dio.post(ApiConstants.register, data: {
      'fullName': fullName,
      'email':    email,
      'password': password,
      if (phone != null) 'phone': phone,
    });
    final user = AuthUser.fromJson(res.data['data']);
    await _storage.saveTokens(
      accessToken:  user.accessToken,
      refreshToken: user.refreshToken,
    );
    return user;
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final res = await _client.dio.post(ApiConstants.login, data: {
      'email':    email,
      'password': password,
    });
    final user = AuthUser.fromJson(res.data['data']);
    await _storage.saveTokens(
      accessToken:  user.accessToken,
      refreshToken: user.refreshToken,
    );
    return user;
  }

  Future<void> logout() async {
    try {
      await _client.dio.post(ApiConstants.logout);
    } catch (_) {
      // Best effort — always clear local tokens
    } finally {
      await _storage.clearTokens();
    }
  }

  // OAuth2: returns the authorize URL — Flutter opens it in a browser/webview
  String oauth2AuthorizeUrl(String provider) =>
      '${ApiConstants.baseUrl}${ApiConstants.oauth2Authorize}/$provider';

  // Called after OAuth2 deep-link callback returns tokens
  Future<void> saveOAuth2Tokens({
    required String accessToken,
    required String refreshToken,
  }) => _storage.saveTokens(
    accessToken:  accessToken,
    refreshToken: refreshToken,
  );
}
