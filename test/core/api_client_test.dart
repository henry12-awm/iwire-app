import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iwire_digital/core/api/api_client.dart';
import 'package:iwire_digital/core/api/api_exception.dart';
import 'package:iwire_digital/core/api/session_store.dart';

void main() {
  group('ApiClient', () {
    test('attaches the bearer token and strips null query params', () async {
      late http.Request captured;

      final mock = MockClient((request) async {
        captured = request;
        return http.Response(jsonEncode(<String, dynamic>{'ok': true}), 200);
      });

      final client = ApiClient(
        baseUrl: 'https://api.example.test',
        httpClient: mock,
        sessionStore: InMemorySessionStore(accessToken: 'token-123'),
      );

      await client.get('/v1/content/movies', query: <String, Object?>{
        'limit': 20,
        'cursor': null,
      });

      expect(captured.url.toString(), 'https://api.example.test/v1/content/movies?limit=20');
      expect(captured.headers['authorization'], 'Bearer token-123');
    });

    test('maps the API error envelope onto ApiException', () async {
      final mock = MockClient((request) async {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'error': <String, dynamic>{
              'code': 'NOT_FOUND',
              'message': 'No film found with id nope',
            },
          }),
          404,
        );
      });

      final client = ApiClient(baseUrl: 'https://api.example.test', httpClient: mock);

      Object? caught;
      try {
        await client.get('/v1/content/movies/nope');
      } catch (error) {
        caught = error;
      }

      expect(caught, isA<ApiException>());
      final apiError = caught! as ApiException;
      expect(apiError.statusCode, 404);
      expect(apiError.code, 'NOT_FOUND');
      expect(apiError.message, 'No film found with id nope');
      expect(apiError.isNotFound, isTrue);
    });

    test('refreshes once on a 401 and retries with the new token', () async {
      final store = InMemorySessionStore(accessToken: 'stale', refreshToken: 'refresh-1');
      var attempts = 0;

      final mock = MockClient((request) async {
        if (request.url.path == '/v1/auth/refresh') {
          expect(jsonDecode(request.body)['refreshToken'], 'refresh-1');
          return http.Response(
            jsonEncode(<String, dynamic>{
              'tokens': <String, dynamic>{
                'accessToken': 'fresh',
                'refreshToken': 'refresh-2',
              },
            }),
            200,
          );
        }

        attempts++;
        if (request.headers['authorization'] == 'Bearer fresh') {
          return http.Response(jsonEncode(<String, dynamic>{'items': <dynamic>[]}), 200);
        }

        return http.Response(
          jsonEncode(<String, dynamic>{
            'error': <String, dynamic>{'code': 'UNAUTHORIZED', 'message': 'expired'},
          }),
          401,
        );
      });

      final client = ApiClient(
        baseUrl: 'https://api.example.test',
        httpClient: mock,
        sessionStore: store,
      );

      final result = await client.get('/v1/library/favorites');

      expect(result['items'], isEmpty);
      expect(attempts, 2, reason: 'first call 401s, second call succeeds after refresh');
      expect(await store.readAccessToken(), 'fresh');
      expect(await store.readRefreshToken(), 'refresh-2');
    });

    test('clears the session when the refresh token is rejected', () async {
      final store = InMemorySessionStore(accessToken: 'stale', refreshToken: 'revoked');

      final mock = MockClient((request) async {
        if (request.url.path == '/v1/auth/refresh') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'error': <String, dynamic>{'code': 'UNAUTHORIZED', 'message': 'reuse detected'},
            }),
            401,
          );
        }

        return http.Response(
          jsonEncode(<String, dynamic>{
            'error': <String, dynamic>{'code': 'UNAUTHORIZED', 'message': 'expired'},
          }),
          401,
        );
      });

      final client = ApiClient(
        baseUrl: 'https://api.example.test',
        httpClient: mock,
        sessionStore: store,
      );

      await expectLater(
        client.get('/v1/library/favorites'),
        throwsA(isA<ApiException>().having((e) => e.isUnauthorized, 'isUnauthorized', isTrue)),
      );

      expect(await store.readAccessToken(), isNull);
      expect(await store.readRefreshToken(), isNull);
    });
  });
}
