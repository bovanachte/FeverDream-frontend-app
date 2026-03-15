// test/config/api_child_test.dart
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:feverdream_frontend/api/child_api.dart';
import 'package:feverdream_frontend/api/parent_api.dart';
import 'package:feverdream_frontend/models/parent/parent_profile.dart';

// Eenvoudige fake/mock http.Client die we zelf sturen via onSend
class MockHttpClient extends http.BaseClient {
  MockHttpClient({required this.onSend});

  final Future<http.StreamedResponse> Function(http.BaseRequest request) onSend;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return onSend(request);
  }
}

// Helper om makkelijk een Response van een string te maken
http.StreamedResponse _stringResponse(
  String body,
  int statusCode, {
  Map<String, String>? headers,
}) {
  final bytes = utf8.encode(body);
  return http.StreamedResponse(
    Stream<List<int>>.value(bytes),
    statusCode,
    headers: headers ?? const <String, String>{},
  );
}

void main() {
  group('ParentApi.getProfile', () {
    test('geeft ParentProfile terug bij status 200', () async {
      final client = MockHttpClient(
        onSend: (request) async {
          expect(request.method, 'GET');
          expect(request.url.path, contains('/parents/profile/USER123'));

          final body = jsonEncode({
            'id': 1,
            'user_id': 'USER123',
            // voeg hier extra velden toe die ParentProfile.fromJson nodig heeft
          });

          return _stringResponse(
            body,
            200,
            headers: {'Content-Type': 'application/json'},
          );
        },
      );

      final api = ParentApi(client: client);

      final result = await api.getProfile('USER123');

      expect(result, isA<ParentProfile>());
      expect(result!.id, 1);
      expect(result.userId, 'USER123');
    });

    test('geeft null terug bij status 404', () async {
      final client = MockHttpClient(
        onSend: (request) async {
          expect(request.method, 'GET');
          expect(request.url.path, contains('/parents/profile/UNKNOWN'));

          return _stringResponse('', 404);
        },
      );

      final api = ParentApi(client: client);

      final result = await api.getProfile('UNKNOWN');

      expect(result, isNull);
    });

    test('gooit Exception bij andere statuscodes', () async {
      final client = MockHttpClient(
        onSend: (request) async {
          expect(request.method, 'GET');
          expect(request.url.path, contains('/parents/profile/USER123'));

          return _stringResponse('Server error', 500);
        },
      );

      final api = ParentApi(client: client);

      expect(
        () => api.getProfile('USER123'),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('ChildApi.linkExistingChild', () {
    test('geeft JSON map terug bij status 200', () async {
      final client = MockHttpClient(
        onSend: (request) async {
          expect(request.method, 'POST');
          expect(request.url.path, contains('/children/link'));

          final body = await request.finalize().bytesToString();
          final decoded = jsonDecode(body) as Map<String, dynamic>;

          expect(decoded['parent_id'], 1);
          expect(decoded['code'], 'ABC123');

          final responseJson = jsonEncode({
            'child_id': 42,
            'linked': true,
          });

          return _stringResponse(
            responseJson,
            200,
            headers: {'Content-Type': 'application/json'},
          );
        },
      );

      final api = ChildApi(client: client);

      final result = await api.linkExistingChild(
        parentId: 1,
        code: 'ABC123',
      );

      expect(result, isA<Map<String, dynamic>>());
      expect(result['child_id'], 42);
      expect(result['linked'], true);
    });

    test('gooit Exception "No child found for this code" bij status 404',
        () async {
      final client = MockHttpClient(
        onSend: (request) async {
          expect(request.method, 'POST');
          expect(request.url.path, contains('/children/link'));

          return _stringResponse('', 404);
        },
      );

      final api = ChildApi(client: client);

      expect(
        () => api.linkExistingChild(parentId: 1, code: 'UNKNOWN'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('No child found for this code'),
          ),
        ),
      );
    });

    test('gooit Exception bij andere statuscodes', () async {
      final client = MockHttpClient(
        onSend: (request) async {
          expect(request.method, 'POST');
          expect(request.url.path, contains('/children/link'));

          return _stringResponse('Server error', 500);
        },
      );

      final api = ChildApi(client: client);

      expect(
        () => api.linkExistingChild(parentId: 1, code: 'ERR'),
        throwsA(isA<Exception>()),
      );
    });
  });
}
