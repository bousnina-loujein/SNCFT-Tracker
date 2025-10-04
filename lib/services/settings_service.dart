import 'package:dio/dio.dart';
import '../services/api_client.dart';
import '../services/token_store.dart';

class SettingsService {
  final ApiClient _api = ApiClient(TokenStore());

  // ---- Internal helper that allows 404 without throwing
  Future<Response<dynamic>> _getAllow404(String path) {
    return _api.dio.get(
      path,
      options: Options(validateStatus: (_) => true), // <- don't throw on 404
    );
  }

  // ---- Internal helper for PUT (accept 200/201/204)
  Future<Response<dynamic>> _putOk(String path, Map<String, dynamic> body) {
    return _api.dio.put(
      path,
      data: body,
      options: Options(
          validateStatus: (code) => (code ?? 0) >= 200 && (code ?? 0) < 300),
    );
  }

  // internal parser for booleans from "true"/"false"/1/0/bool
  bool _toBool(dynamic v, {required bool fallback}) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.trim().toLowerCase();
      if (s == 'true' || s == '1' || s == 'yes' || s == 'on') return true;
      if (s == 'false' || s == '0' || s == 'no' || s == 'off') return false;
    }
    return fallback;
  }

  // GET /settings/:key → { key, value }, or fallback if not found
  Future<T> getValue<T>(String key, {required T fallback}) async {
    final res = await _getAllow404('/settings/$key');

    if (res.statusCode == 200 && res.data is Map && res.data['value'] != null) {
      final raw = res.data['value'];
      if (T == bool) {
        return _toBool(raw, fallback: fallback as bool) as T;
      }
      return raw as T;
    }

    // 404 (or any unexpected) → use fallback silently
    return fallback;
  }

  // PUT /settings/:key  body: { value: <any> }
  Future<void> setValue<T>(String key, T value) async {
    // for booleans send as string to match your backend
    final send = value is bool ? value.toString() : value;
    await _putOk('/settings/$key', {'value': send});
  }

  // Convenience for booleans
  Future<bool> getBool(String key, {bool fallback = false}) =>
      getValue<bool>(key, fallback: fallback);

  Future<void> setBool(String key, bool value) => setValue<bool>(key, value);
}
