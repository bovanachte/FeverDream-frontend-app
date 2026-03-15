import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:feverdream_frontend/api/child_api.dart';
import 'package:feverdream_frontend/models/child/child.dart';
import 'package:feverdream_frontend/models/child/child_request.dart';
import 'package:feverdream_frontend/models/fever/fever_profile.dart';
import 'package:feverdream_frontend/models/fever/last_week_fever.dart';

import '../helpers/mock_http.dart';

void main() {
  // ── getChild ──────────────────────────────────────────────────────────────
  group('ChildApi.getChild', () {
    test('returns Child on 200', () async {
      final api = ChildApi(
        client: MockHttpClient(
          onSend: (_) async => jsonResponse({'id': 1, 'name': 'Alice'}, 200),
        ),
      );
      final result = await api.getChild(1);
      expect(result, isA<Child>());
      expect(result.id, 1);
      expect(result.name, 'Alice');
    });

    test('throws on non-200', () async {
      final api = ChildApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(() => api.getChild(1), throwsA(isA<Exception>()));
    });

    test('GET request targets correct path', () async {
      final api = ChildApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.method, 'GET');
            expect(req.url.path, contains('/children/42'));
            return jsonResponse({'id': 42, 'name': 'Bob'}, 200);
          },
        ),
      );
      await api.getChild(42);
    });
  });

  // ── createChild ───────────────────────────────────────────────────────────
  group('ChildApi.createChild', () {
    test('returns Child on 201', () async {
      final api = ChildApi(
        client: MockHttpClient(
          onSend: (_) async => jsonResponse({'id': 5, 'name': 'Charlie'}, 201),
        ),
      );
      final result = await api.createChild(_childRequest());
      expect(result.id, 5);
      expect(result.name, 'Charlie');
    });

    test('sends correct JSON body', () async {
      final api = ChildApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.method, 'POST');
            final body = jsonDecode(await req.finalize().bytesToString())
                as Map<String, dynamic>;
            expect(body['name'], 'Charlie');
            expect(body['parent_ids'], [1]);
            return jsonResponse({'id': 5, 'name': 'Charlie'}, 201);
          },
        ),
      );
      await api.createChild(_childRequest());
    });

    test('throws on error status', () async {
      final api = ChildApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 400)),
      );
      expect(() => api.createChild(_childRequest()), throwsA(isA<Exception>()));
    });
  });

  // ── deleteChild ───────────────────────────────────────────────────────────
  group('ChildApi.deleteChild', () {
    test('completes on 204', () async {
      final api = ChildApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 204)),
      );
      await expectLater(api.deleteChild(1), completes);
    });

    test('throws on error status', () async {
      final api = ChildApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 403)),
      );
      expect(() => api.deleteChild(1), throwsA(isA<Exception>()));
    });
  });

  // ── linkExistingChild ─────────────────────────────────────────────────────
  group('ChildApi.linkExistingChild', () {
    test('returns map on 200', () async {
      final api = ChildApi(
        client: MockHttpClient(
          onSend: (_) async =>
              jsonResponse({'child_id': 42, 'linked': true}, 200),
        ),
      );
      final result = await api.linkExistingChild(parentId: 1, code: 'ABC123');
      expect(result['child_id'], 42);
      expect(result['linked'], true);
    });

    test('throws specific message on 404', () async {
      final api = ChildApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 404)),
      );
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

    test('throws on other error', () async {
      final api = ChildApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(
        () => api.linkExistingChild(parentId: 1, code: 'ERR'),
        throwsA(isA<Exception>()),
      );
    });
  });

  // ── getFeverProfile ───────────────────────────────────────────────────────
  group('ChildApi.getFeverProfile', () {
    test('returns FeverProfile on 200', () async {
      final api = ChildApi(
        client: MockHttpClient(
          onSend: (_) async => jsonResponse(_feverProfileJson(), 200),
        ),
      );
      final result = await api.getFeverProfile(1);
      expect(result, isA<FeverProfile>());
      expect(result!.childId, 1);
    });

    test('returns null on 404', () async {
      final api = ChildApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 404)),
      );
      expect(await api.getFeverProfile(1), isNull);
    });

    test('throws on error status', () async {
      final api = ChildApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(() => api.getFeverProfile(1), throwsA(isA<Exception>()));
    });
  });

  // ── refreshLastWeekFever ──────────────────────────────────────────────────
  group('ChildApi.refreshLastWeekFever', () {
    test('returns LastWeekFever on 200', () async {
      final api = ChildApi(
        client: MockHttpClient(
          onSend: (_) async => jsonResponse(_lastWeekFeverJson(), 200),
        ),
      );
      final result = await api.refreshLastWeekFever(1);
      expect(result, isA<LastWeekFever>());
      expect(result!.childId, 1);
      expect(result.feverDayCount, 2);
    });

    test('returns null on 404', () async {
      final api = ChildApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 404)),
      );
      expect(await api.refreshLastWeekFever(1), isNull);
    });

    test('throws on error status', () async {
      final api = ChildApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(() => api.refreshLastWeekFever(1), throwsA(isA<Exception>()));
    });
  });
}

// ── helpers ───────────────────────────────────────────────────────────────────

ChildRequest _childRequest() => const ChildRequest(
      name: 'Charlie',
      dateOfBirth: '2020-01-01',
      parentIds: [1],
    );

Map<String, dynamic> _feverProfileJson() => {
      'id': 1,
      'child_id': 1,
      'total_fever_episodes': 3,
      'analysis_period_days': 30,
    };

Map<String, dynamic> _lastWeekFeverJson() => {
      'id': 1,
      'child_id': 1,
      'fever_day_count': 2,
      'seizure_count': 0,
      'medication_count': 1,
      'date_created': '2026-03-01T00:00:00',
      'date_modified': '2026-03-08T00:00:00',
    };
