import 'package:dio/dio.dart';
import 'api_client.dart';

class TrainsService {
  final ApiClient api;
  TrainsService(this.api);

  /// GET /api/trains -> list of trains
  Future<List<Map<String, dynamic>>> list() async {
    final res = await api.dio.get('/trains');
    final data = res.data;
    if (data is List) {
      return data.map<Map<String, dynamic>>((e) {
        if (e is Map<String, dynamic>) return e;
        return <String, dynamic>{};
      }).toList();
    }
    return <Map<String, dynamic>>[];
  }

  /// GET /api/trains/:id (falls back to filtering list() if 404)
  Future<Map<String, dynamic>?> byId(String id) async {
    try {
      final res = await api.dio.get('/trains/$id');
      if (res.data is Map<String, dynamic>) return res.data as Map<String, dynamic>;
    } on DioException catch (e) {
      if (e.response?.statusCode != 404) rethrow;
    }

    final all = await list();
    try {
      return all.firstWhere((t) => (t['_id']?.toString() ?? '') == id);
    } catch (_) {
      return null;
    }
  }
}
