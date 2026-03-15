import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:feverdream_frontend/api/chatbot_api.dart';

import '../helpers/mock_http.dart';

// These tests verify HTTP response parsing logic only.
// The mock client intercepts the request — no real network or LLM call is made.
void main() {
  group('ChatbotApi.sendMessage', () {
    test('prefers "response" field over "message" when both are present', () async {
      final api = ChatbotApi(
        client: MockHttpClient(
          onSend: (_) async => jsonResponse(
            {'response': 'from_response', 'message': 'from_message'},
            200,
          ),
        ),
      );
      expect(await api.sendMessage('USER1', 'Hello'), 'from_response');
    });

    test('falls back to "message" field when "response" is absent', () async {
      final api = ChatbotApi(
        client: MockHttpClient(
          onSend: (_) async =>
              jsonResponse({'message': 'from_message'}, 200),
        ),
      );
      expect(await api.sendMessage('USER1', 'Hello'), 'from_message');
    });

    test('returns "No response" when neither field is present', () async {
      final api = ChatbotApi(
        client: MockHttpClient(onSend: (_) async => jsonResponse({}, 200)),
      );
      expect(await api.sendMessage('USER1', 'Hello'), 'No response');
    });

    test('sends user_id and message in POST body', () async {
      final api = ChatbotApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.method, 'POST');
            final body = jsonDecode(await req.finalize().bytesToString())
                as Map<String, dynamic>;
            expect(body['user_id'], 'USER1');
            expect(body['message'], 'test message');
            return jsonResponse({'response': 'ok'}, 200);
          },
        ),
      );
      await api.sendMessage('USER1', 'test message');
    });

    test('throws on error status', () async {
      final api = ChatbotApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(
          () => api.sendMessage('USER1', 'Hello'), throwsA(isA<Exception>()));
    });
  });
}
