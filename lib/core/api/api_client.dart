import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_exception.dart';
import 'models.dart';
import 'session_store.dart';

typedef JsonMap = Map<String, dynamic>;

/// Thin HTTP layer over the iWire API.
///
/// Responsibilities kept deliberately narrow: build the URL, attach the bearer token, decode
/// the response envelope, and refresh once on a 401 before giving up.
class ApiClient {
  ApiClient({
    String? baseUrl,
    http.Client? httpClient,
    SessionStore? sessionStore,
    Duration? timeout,
  })  : _baseUrl = baseUrl ?? ApiConfig.baseUrl,
        _http = httpClient ?? http.Client(),
        _session = sessionStore,
        _timeout = timeout ?? ApiConfig.requestTimeout;

  final String _baseUrl;
  final http.Client _http;
  final SessionStore? _session;
  final Duration _timeout;

  Future<bool>? _refreshInFlight;

  String get baseUrl => _baseUrl;

  Future<JsonMap> get(String path, {Map<String, Object?>? query, bool authenticated = true}) {
    return _send('GET', path, query: query, authenticated: authenticated);
  }

  Future<JsonMap> post(String path, {Object? body, bool authenticated = true}) {
    return _send('POST', path, body: body, authenticated: authenticated);
  }

  Future<JsonMap> put(String path, {Object? body, bool authenticated = true}) {
    return _send('PUT', path, body: body, authenticated: authenticated);
  }

  Future<JsonMap> patch(String path, {Object? body, bool authenticated = true}) {
    return _send('PATCH', path, body: body, authenticated: authenticated);
  }

  Future<JsonMap> delete(String path, {Object? body, bool authenticated = true}) {
    return _send('DELETE', path, body: body, authenticated: authenticated);
  }

  Future<JsonMap> _send(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
    required bool authenticated,
    bool isRetry = false,
  }) async {
    final uri = _buildUri(path, query);
    final headers = <String, String>{'accept': 'application/json'};

    if (body != null) {
      headers['content-type'] = 'application/json';
    }

    if (authenticated) {
      final token = await _session?.readAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['authorization'] = 'Bearer $token';
      }
    }

    http.Response response;
    try {
      response = await _dispatch(method, uri, headers, body).timeout(_timeout);
    } on TimeoutException {
      throw ApiException.network('The server took too long to respond.');
    } on SocketException {
      throw ApiException.network('Cannot reach the iWire server. Check your connection.');
    } on http.ClientException {
      throw ApiException.network('Cannot reach the iWire server. Check your connection.');
    }

    if (response.statusCode == 401 && authenticated && !isRetry) {
      final refreshed = await _refreshAccessToken();
      if (refreshed) {
        return _send(
          method,
          path,
          query: query,
          body: body,
          authenticated: authenticated,
          isRetry: true,
        );
      }
    }

    return _decode(response);
  }

  Future<http.Response> _dispatch(
    String method,
    Uri uri,
    Map<String, String> headers,
    Object? body,
  ) {
    final encoded = body == null ? null : jsonEncode(body);

    switch (method) {
      case 'GET':
        return _http.get(uri, headers: headers);
      case 'POST':
        return _http.post(uri, headers: headers, body: encoded);
      case 'PUT':
        return _http.put(uri, headers: headers, body: encoded);
      case 'PATCH':
        return _http.patch(uri, headers: headers, body: encoded);
      case 'DELETE':
        return _http.delete(uri, headers: headers, body: encoded);
      default:
        throw ArgumentError('Unsupported HTTP method $method');
    }
  }

  /// Concurrent 401s share a single refresh so a screen that fires five requests at once does
  /// not rotate the refresh token five times and trip the backend's reuse detector.
  Future<bool> _refreshAccessToken() {
    return _refreshInFlight ??= _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  Future<bool> _performRefresh() async {
    final store = _session;
    if (store == null) return false;

    final refreshToken = await store.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;

    try {
      final response = await _http
          .post(
            _buildUri('/v1/auth/refresh', null),
            headers: const {
              'accept': 'application/json',
              'content-type': 'application/json',
            },
            body: jsonEncode({'refreshToken': refreshToken}),
          )
          .timeout(_timeout);

      if (response.statusCode != 200) {
        await store.clear();
        return false;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! JsonMap) return false;

      final tokensJson = decoded['tokens'];
      if (tokensJson is! Map) return false;

      await store.saveTokens(TokenPair.fromJson(Map<String, dynamic>.from(tokensJson)));
      return true;
    } catch (_) {
      return false;
    }
  }

  JsonMap _decode(http.Response response) {
    JsonMap? json;

    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is JsonMap) json = decoded;
      } catch (_) {
        // Non-JSON body: fall through to the generic error below.
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json ?? <String, dynamic>{};
    }

    final error = json?['error'];
    if (error is Map) {
      throw ApiException(
        statusCode: response.statusCode,
        code: error['code'] as String? ?? 'UNKNOWN',
        message: error['message'] as String? ?? 'Request failed.',
        details: error['details'],
      );
    }

    throw ApiException(
      statusCode: response.statusCode,
      code: 'HTTP_${response.statusCode}',
      message: 'Request failed with status ${response.statusCode}.',
    );
  }

  Uri _buildUri(String path, Map<String, Object?>? query) {
    final base = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;

    final normalizedPath = path.startsWith('/') ? path : '/$path';

    final params = <String, String>{};
    query?.forEach((key, value) {
      if (value != null) params[key] = value.toString();
    });

    return Uri.parse('$base$normalizedPath').replace(
      queryParameters: params.isEmpty ? null : params,
    );
  }

  void close() => _http.close();
}
