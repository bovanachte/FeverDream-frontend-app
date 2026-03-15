import 'dart:convert';

import 'package:http/http.dart' as http;

/// A lightweight fake [http.Client] whose behaviour is controlled by [onSend].
/// Pass an instance to any API class constructor to intercept HTTP calls in tests.
class MockHttpClient extends http.BaseClient {
  MockHttpClient({required this.onSend});

  final Future<http.StreamedResponse> Function(http.BaseRequest request) onSend;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) => onSend(request);
}

/// Builds a [http.StreamedResponse] from a plain string body and status code.
http.StreamedResponse stringResponse(
  String body,
  int statusCode, {
  Map<String, String>? headers,
}) {
  return http.StreamedResponse(
    Stream<List<int>>.value(utf8.encode(body)),
    statusCode,
    headers: headers ?? const {'content-type': 'application/json'},
  );
}

/// Convenience wrapper for JSON-encoded response bodies.
http.StreamedResponse jsonResponse(Object body, int statusCode) =>
    stringResponse(jsonEncode(body), statusCode);
