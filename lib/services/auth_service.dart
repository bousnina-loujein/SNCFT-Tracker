import 'package:dio/dio.dart';
import 'api_client.dart';
import 'token_store.dart';

class AuthService {
  final ApiClient api;
  final TokenStore tokens;
  AuthService(this.api, this.tokens);

  /// Flexible login:
  /// - tries common endpoints: /auth/login, /auth/signin, /users/login, /login
  /// - tries bodies with: email, usernameOrEmail, username
  /// Saves tokens automatically if present.
  Future<Map<String, dynamic>> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    final paths = <String>[
      '/auth/login',
      '/auth/signin',
      '/users/login',
      '/login',
    ];

    final bodies = <Map<String, dynamic>>[
      // many backends validate "email"
      {'email': usernameOrEmail, 'password': password},
      // some accept usernameOrEmail
      {'usernameOrEmail': usernameOrEmail, 'password': password},
      // some accept username
      {'username': usernameOrEmail, 'password': password},
    ];

    DioException? lastNon404;

    for (final p in paths) {
      for (final b in bodies) {
        try {
          final res = await api.dio.post(p, data: b);
          final code = res.statusCode ?? 500;
          if (code >= 200 && code < 300) {
            final data =
                (res.data is Map<String, dynamic>) ? res.data as Map<String, dynamic> : <String, dynamic>{};

            // tokens in common places
            final access = (data['accessToken'] ??
                    data['token'] ??
                    data['access_token'] ??
                    (res.headers.value('authorization')?.replaceFirst('Bearer ', '')))
                ?.toString();
            final refresh = (data['refreshToken'] ?? data['refresh_token'])?.toString();

            if (access != null && access.isNotEmpty) {
              await tokens.save(access: access, refresh: refresh);
            }

            final user = (data['user'] ?? {}) as Map<String, dynamic>;
            return user;
          }
        } on DioException catch (e) {
          // If 404 for this path, try next; otherwise remember and break out.
          if (e.response?.statusCode == 404) {
            continue;
          }
          lastNon404 = e;
          break;
        }
      }
      if (lastNon404 != null) break;
    }

    if (lastNon404 != null) throw lastNon404;

    throw Exception(
      'No login endpoint accepted the request. Tried paths: '
      '${paths.join(', ')} with bodies [email|usernameOrEmail|username]. '
      'Check your server docs (http://localhost:4000/docs) and use the exact path/fields.',
    );
  }

  /// Sign up (register). Tries common endpoints so you don't need to change backend code.
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String username,
  }) async {
    final candidates = <Map<String, dynamic>>[
      {
        'path': '/auth/register',
        'body': {
          'email': email,
          'password': password,
          'username': username,
          'name': username,
          'fullName': username,
          'role': 'user',
        },
      },
      {
        'path': '/auth/signup',
        'body': {
          'email': email,
          'password': password,
          'username': username,
          'name': username,
          'fullName': username,
          'role': 'user',
        },
      },
      {
        'path': '/users/register',
        'body': {
          'email': email,
          'password': password,
          'username': username,
          'role': 'user',
        },
      },
      {
        // this one succeeded in your logs (201)
        'path': '/users',
        'body': {
          'email': email,
          'password': password,
          'username': username,
          'role': 'user',
        },
      },
      {
        'path': '/auth/local/signup',
        'body': {
          'email': email,
          'password': password,
          'username': username,
        },
      },
    ];

    DioException? lastNon404;

    for (final c in candidates) {
      try {
        final res = await api.dio.post(c['path'] as String, data: c['body']);
        final code = res.statusCode ?? 500;
        if (code >= 200 && code < 300) {
          final data = (res.data is Map<String, dynamic>)
              ? res.data as Map<String, dynamic>
              : <String, dynamic>{};
          return data;
        }
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) {
          continue;
        }
        lastNon404 = e;
        break;
      }
    }

    if (lastNon404 != null) throw lastNon404;

    throw Exception(
      'No register endpoint found. Tried: '
      '${candidates.map((c) => c["path"]).join(", ")}.',
    );
  }

  Future<Map<String, dynamic>> me() async {
    final res = await api.dio.get('/users/me');
    return (res.data as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await api.dio.post('/auth/logout');
    } catch (_) {}
    await tokens.clear();
  }
}
