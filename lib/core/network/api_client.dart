import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../storage/secure_storage.dart';

class ApiClient {
  late final Dio _dio;
  final SecureStorage _storage;

  ApiClient(this._storage) {
    _dio = Dio(BaseOptions(
      baseUrl: dotenv.env['API_URL'] ?? '',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    _dio.interceptors.add(_TokenInterceptor(_dio, _storage));
  }

  Dio get dio => _dio;
}

class _TokenInterceptor extends Interceptor {
  final Dio _dio;
  final SecureStorage _storage;

  _TokenInterceptor(this._dio, this._storage);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final refresh = await _storage.getRefreshToken();
      if (refresh != null) {
        try {
          final res = await _dio.post('/auth/refresh', data: {'refreshToken': refresh});
          final newToken = res.data['accessToken'] as String;
          await _storage.saveTokens(access: newToken, refresh: refresh);
          err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
          final retry = await _dio.fetch(err.requestOptions);
          return handler.resolve(retry);
        } catch (_) {
          await _storage.clear();
        }
      }
    }
    handler.next(err);
  }
}
