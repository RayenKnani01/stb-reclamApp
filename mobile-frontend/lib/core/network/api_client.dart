import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Thin Dio wrapper: base URL, auth header injection, and unwrapping of the
/// backend's { success, data, message, meta } envelope.
class ApiClient {
  ApiClient({String? baseUrl, FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(),
        dio = Dio(BaseOptions(
          baseUrl: baseUrl ?? 'http://10.0.2.2:3003/api',
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        )) {
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: _accessTokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ));
  }

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';

  final Dio dio;
  final FlutterSecureStorage _storage;

  Future<void> saveTokens(String access, String refresh) async {
    await _storage.write(key: _accessTokenKey, value: access);
    await _storage.write(key: _refreshTokenKey, value: refresh);
  }

  Future<void> clearTokens() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  /// Returns the `data` field of a successful response envelope.
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final res = await dio.get(path, queryParameters: query);
    return _unwrap(res);
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final res = await dio.post(path, data: body);
    return _unwrap(res);
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    final res = await dio.patch(path, data: body);
    return _unwrap(res);
  }

  Future<dynamic> put(String path, {Object? body}) async {
    final res = await dio.put(path, data: body);
    return _unwrap(res);
  }

  Future<dynamic> delete(String path) async {
    final res = await dio.delete(path);
    return _unwrap(res);
  }

  dynamic _unwrap(Response res) {
    final data = res.data;
    if (data is Map && data['success'] == true) {
      final inner = data['data'];
      // Some endpoints return { data: null, message: '...' } — surface the
      // top-level message instead of losing it behind a bare null.
      if (inner == null && data['message'] != null) {
        return {'message': data['message']};
      }
      return inner;
    }
    return data;
  }
}
