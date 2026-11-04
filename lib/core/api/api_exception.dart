/// A failure from the iWire API, or from trying to reach it.
///
/// [statusCode] is 0 when the request never reached the server, which lets callers
/// distinguish "you are offline" from "the server rejected this".
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.details,
  });

  final int statusCode;
  final String code;
  final String message;
  final Object? details;

  factory ApiException.network(String message) {
    return ApiException(statusCode: 0, code: 'NETWORK_ERROR', message: message);
  }

  bool get isNetworkError => statusCode == 0;
  bool get isUnauthorized => statusCode == 401;
  bool get isNotFound => statusCode == 404;

  /// Returning the human-readable message makes this safe to show directly in a snackbar.
  @override
  String toString() => message;
}
