import 'package:dio/dio.dart';
import '../storage/token_storage.dart';
import 'api_constants.dart';

class ApiClient {
  late final Dio _dio;
  final TokenStorage _storage;

  ApiClient(this._storage) {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(_AuthInterceptor(_dio, _storage));
  }

  Dio get dio => _dio;
}

// ── Interceptor: attaches Bearer token + handles 401 auto-refresh ──
class _AuthInterceptor extends Interceptor {
  final Dio _dio;
  final TokenStorage _storage;
  bool _isRefreshing = false;

  _AuthInterceptor(this._dio, this._storage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth header for public endpoints
    final path = options.path;
    final isPublic = path.contains('/auth/login') ||
        path.contains('/auth/register') ||
        path.contains('/auth/refresh') ||
        path.contains('/vets') && options.method == 'GET';

    if (!isPublic) {
      final token = await _storage.getAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Auto-refresh on 401
    if (err.response?.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;
      try {
        final refreshToken = await _storage.getRefreshToken();
        if (refreshToken == null) {
          await _storage.clearTokens();
          handler.next(err);
          return;
        }

        // Request new access token
        final refreshDio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
        final res = await refreshDio.post(ApiConstants.refresh, data: {
          'refreshToken': refreshToken,
        });

        final newAccess  = res.data['data']['accessToken']  as String;
        final newRefresh = res.data['data']['refreshToken'] as String;
        await _storage.saveTokens(
          accessToken: newAccess,
          refreshToken: newRefresh,
        );

        // Retry the original request with new token
        final retryOpts = err.requestOptions;
        retryOpts.headers['Authorization'] = 'Bearer $newAccess';
        final retryRes = await _dio.fetch(retryOpts);
        handler.resolve(retryRes);
      } catch (_) {
        await _storage.clearTokens();
        handler.next(err);
      } finally {
        _isRefreshing = false;
      }
    } else {
      handler.next(err);
    }
  }
}
