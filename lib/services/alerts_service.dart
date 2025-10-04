import 'package:dio/dio.dart';
import 'api_client.dart';

class AlertsService {
  final ApiClient _api;
  AlertsService(this._api);

  // GET /api/alerts -> List<Map<String, dynamic>>
  Future<List<Map<String, dynamic>>> list() async {
    // Use the Dio instance from ApiClient
    final Response res = await _api.dio.get('/alerts');

    final data = res.data;
    if (data is List) {
      return data
          .where((e) => e is Map)
          .map<Map<String, dynamic>>(
            (e) => e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e as Map),
          )
          .toList();
    }
    return <Map<String, dynamic>>[];
  }
}
