import 'api_client.dart';

class PositionsService {
  final ApiClient api;
  PositionsService(this.api);

  /// GET /api/latest -> always an array (backend normalizes it)
  Future<List<Map<String, dynamic>>> latest() async {
    final res = await api.dio.get('/latest');
    final data = res.data;
    if (data is List) {
      return data.cast<Map<String, dynamic>>();
    }
    if (data is Map<String, dynamic>) {
      return [data];
    }
    return <Map<String, dynamic>>[];
  }
}