import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStore {
  final FlutterSecureStorage _s = const FlutterSecureStorage();

  Future<void> save({required String access, String? refresh}) async {
    await _s.write(key: 'access', value: access);
    if (refresh != null && refresh.isNotEmpty) {
      await _s.write(key: 'refresh', value: refresh);
    }
  }

  Future<String?> access() => _s.read(key: 'access');
  Future<String?> refresh() => _s.read(key: 'refresh');

  Future<bool> hasAccessToken() async {
    final v = await access();
    return v != null && v.isNotEmpty;
  }

  Future<void> clear() async {
    await _s.delete(key: 'access');
    await _s.delete(key: 'refresh');
  }
}
