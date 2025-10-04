import 'package:dio/dio.dart';
import '../models/train.dart';
import '../constants/env.dart';
import 'token_store.dart';

class TrainService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: Env.apiBase, // e.g. http://10.0.2.2:4000/api
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Content-Type': 'application/json'},
    ),
  )..interceptors.add(
      InterceptorsWrapper(onRequest: (options, handler) async {
        // Attach JWT if available
        try {
          final at = await TokenStore().access();
          if (at != null && at.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $at';
          }
        } catch (_) {}
        handler.next(options);
      }),
    );

  /// GET /trains
  static Future<List<Train>> getAll() async {
    final res = await _dio.get('/trains');
    final data = res.data;
    if (data is List) {
      return data.map((e) => Train.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return <Train>[];
  }

  /// GET /trains/:id
  static Future<Train> getById(String id) async {
    final res = await _dio.get('/trains/$id');
    return Train.fromJson(Map<String, dynamic>.from(res.data));
  }

  /// POST /trains
  static Future<Train> create(Train draft) async {
    final res = await _dio.post('/trains', data: draft.toJson());
    return Train.fromJson(Map<String, dynamic>.from(res.data));
  }

  /// PUT /trains/:id
  static Future<Train> update(String id, Train draft) async {
    final res = await _dio.put('/trains/$id', data: draft.toJson());
    return Train.fromJson(Map<String, dynamic>.from(res.data));
  }

  /// DELETE /trains/:id  (soft delete in your service)
  static Future<void> remove(String id) async {
    await _dio.delete('/trains/$id');
  }

  /// GET /trains/latest  (markers merged from positions or trains)
  static Future<List<Map<String, dynamic>>> latest() async {
    final res = await _dio.get('/trains/latest');
    final data = res.data;
    if (data is List) {
      return data.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
    }
    return <Map<String, dynamic>>[];
  }

  /// GET /trains/:id/history?limit=200
  static Future<List<Map<String, dynamic>>> history(String id, {int limit = 200}) async {
    final res = await _dio.get('/trains/$id/history', queryParameters: {'limit': '$limit'});
    final data = res.data;
    if (data is List) {
      return data.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
    }
    return <Map<String, dynamic>>[];
  }
}
