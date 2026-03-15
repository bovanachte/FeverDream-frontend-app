import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:feverdream_frontend/api/event_api.dart';
import 'package:feverdream_frontend/models/child/child_event.dart';

import '../helpers/mock_http.dart';

void main() {
  // ── getEvents ─────────────────────────────────────────────────────────────
  group('EventApi.getEvents', () {
    test('returns list of ChildEvent on 200', () async {
      final api = EventApi(
        client: MockHttpClient(
          onSend: (_) async => jsonResponse([_eventJson(), _eventJson(id: 2)], 200),
        ),
      );
      final result = await api.getEvents(1);
      expect(result, isA<List<ChildEvent>>());
      expect(result.length, 2);
      expect(result.first.childId, 1);
    });

    test('returns empty list when response is empty array', () async {
      final api = EventApi(
        client: MockHttpClient(onSend: (_) async => jsonResponse([], 200)),
      );
      expect(await api.getEvents(1), isEmpty);
    });

    test('GET targets correct path', () async {
      final api = EventApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.method, 'GET');
            expect(req.url.path, contains('/events/child/7'));
            return jsonResponse([], 200);
          },
        ),
      );
      await api.getEvents(7);
    });

    test('throws on error status', () async {
      final api = EventApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(() => api.getEvents(1), throwsA(isA<Exception>()));
    });
  });

  // ── createEvent ───────────────────────────────────────────────────────────
  group('EventApi.createEvent', () {
    test('completes on 201', () async {
      final api = EventApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 201)),
      );
      await expectLater(api.createEvent(_event()), completes);
    });

    test('sends correct JSON body', () async {
      final api = EventApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.method, 'POST');
            final body = jsonDecode(await req.finalize().bytesToString())
                as Map<String, dynamic>;
            expect(body['child_id'], 1);
            expect(body['type'], 'fever');
            return stringResponse('', 201);
          },
        ),
      );
      await api.createEvent(_event());
    });

    test('throws on error status', () async {
      final api = EventApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(() => api.createEvent(_event()), throwsA(isA<Exception>()));
    });
  });
}

// ── helpers ───────────────────────────────────────────────────────────────────

Map<String, dynamic> _eventJson({int id = 1}) => {
      'id': id,
      'child_id': 1,
      'type': 'fever',
      'occurred_at': '2026-03-01T10:00:00',
    };

ChildEvent _event() => ChildEvent(
      childId: 1,
      type: 'fever',
      occurredAt: DateTime(2026, 3, 1, 10),
    );
