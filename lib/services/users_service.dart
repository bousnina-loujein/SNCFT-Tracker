// lib/services/users_service.dart
import 'package:dio/dio.dart';
import '../constants/env.dart';
import 'api_client.dart';
import 'token_store.dart';

class UsersService {
  final ApiClient _api;

  UsersService() : _api = ApiClient(TokenStore());

  /// GET /users/me  -> returns the current user (without password)
  Future<Map<String, dynamic>> me() async {
    final res = await _api.get<Map<String, dynamic>>('/users/me');
    // Dio's .data is already returned in ApiClient.get<T>()
    return res;
  }

  /// Update the current user.
  ///
  /// This method:
  /// 1) fetches /users/me to know the user's _id
  /// 2) PUT /users/:id with only the provided fields
  ///
  /// Any parameter left as null will NOT be sent (so it won't be changed).
  Future<Map<String, dynamic>> updateMe({
    String? username,
    String? email,
    String? password, // <-- added
  }) async {
    // 1) who am I?
    final meData = await me();
    final String id = (meData['_id'] ?? '').toString();
    if (id.isEmpty) {
      throw DioException(
        requestOptions: RequestOptions(path: '${Env.apiBase}/users/me'),
        error: 'Current user id not found',
        type: DioExceptionType.unknown,
      );
    }

    // 2) build minimal payload
    final Map<String, dynamic> payload = {};
    if (username != null) payload['username'] = username;
    if (email != null) payload['email'] = email;
    if (password != null) payload['password'] = password;

    // Nothing to update?
    if (payload.isEmpty) {
      return meData;
    }

    // 3) PUT /users/:id
    final res = await _api.put<Map<String, dynamic>>('/users/$id', payload);
    return res;
  }
}
