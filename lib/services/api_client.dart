import 'package:dio/dio.dart';
import '../constants/env.dart';
import 'token_store.dart';

class ApiClient {
  final Dio dio;
  final TokenStore tokens;

  ApiClient(this.tokens)
      : dio = Dio(
          BaseOptions(
            baseUrl: Env.apiBase, // e.g. http://10.0.2.2:4000/api
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 20),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    // Attach Bearer automatically
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final at = await tokens.access();
          if (at != null && at.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $at';
          }
          handler.next(options);
        },
      ),
    );

    if (Env.debug) {
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestBody: true,
          responseBody: true,
        ),
      );
    }
  }

  // ---------- generic request + convenience methods ----------

  Future<T> _request<T>(
    String method,
    String path, {
    Map<String, dynamic>? query,
    dynamic data,
  }) async {
    final res = await dio.request(
      path,
      data: data,
      queryParameters: query,
      options: Options(method: method),
    );
    return res.data as T;
  }

  Future<T> get<T>(String path, {Map<String, dynamic>? query}) {
    return _request<T>('GET', path, query: query);
  }

  Future<T> post<T>(String path, dynamic body) {
    return _request<T>('POST', path, data: body);
  }

  Future<T> put<T>(String path, dynamic body) {
    return _request<T>('PUT', path, data: body);
  }

  Future<T> delete<T>(String path, {dynamic body}) {
    return _request<T>('DELETE', path, data: body);
  }
}
