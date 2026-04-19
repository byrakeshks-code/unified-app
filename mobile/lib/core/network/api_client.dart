import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../storage/local_store.dart';

/// Thin Dio wrapper that injects the Sanctum device token and provides
/// retry-friendly defaults. Controllers/repositories take this as a dep so
/// they never talk to Dio directly.
class ApiClient {
  ApiClient(this._store) : _dio = _build() {
    _dio.interceptors.add(_AuthInterceptor(_store));
    _dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: false,
      requestHeader: false,
      responseHeader: false,
      logPrint: (_) {},
    ));
  }

  final LocalStore _store;
  final Dio _dio;

  Dio get raw => _dio;

  static Dio _build() => Dio(BaseOptions(
        baseUrl: '${ApiConstants.baseUrl}${ApiConstants.prefix}',
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        responseType: ResponseType.json,
        headers: const {'Accept': 'application/json'},
      ));

  Future<Map<String, dynamic>> getJson(String path, {Map<String, dynamic>? query}) async {
    final r = await _dio.get<Map<String, dynamic>>(path, queryParameters: query);
    return r.data ?? const {};
  }

  Future<Map<String, dynamic>> postJson(String path, {Object? body}) async {
    final r = await _dio.post<Map<String, dynamic>>(path, data: body);
    return r.data ?? const {};
  }

  Future<Map<String, dynamic>> putJson(String path, {Object? body}) async {
    final r = await _dio.put<Map<String, dynamic>>(path, data: body);
    return r.data ?? const {};
  }

  Future<void> download(String url, String savePath, {ProgressCallback? onReceive}) async {
    await _dio.download(url, savePath, onReceiveProgress: onReceive, options: Options(followRedirects: true));
  }
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._store);
  final LocalStore _store;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _store.deviceToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    super.onRequest(options, handler);
  }
}
