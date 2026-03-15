import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:feverdream_frontend/api/parent_api.dart';
import 'package:feverdream_frontend/models/child/child.dart';
import 'package:feverdream_frontend/models/parent/parent_profile.dart';
import 'package:feverdream_frontend/models/parent/parent_profile_request.dart';

import '../helpers/mock_http.dart';

void main() {
  // ── getProfile ────────────────────────────────────────────────────────────
  group('ParentApi.getProfile', () {
    test('returns ParentProfile on 200', () async {
      final api = ParentApi(
        client: MockHttpClient(
          onSend: (_) async => jsonResponse(_profileJson('USER1'), 200),
        ),
      );
      final result = await api.getProfile('USER1');
      expect(result, isA<ParentProfile>());
      expect(result!.userId, 'USER1');
      expect(result.name, 'Jane');
    });

    test('returns null on 404', () async {
      final api = ParentApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 404)),
      );
      expect(await api.getProfile('UNKNOWN'), isNull);
    });

    test('throws on error status', () async {
      final api = ParentApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(() => api.getProfile('USER1'), throwsA(isA<Exception>()));
    });
  });

  // ── createProfile ─────────────────────────────────────────────────────────
  group('ParentApi.createProfile', () {
    test('completes on 201', () async {
      final api = ParentApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 201)),
      );
      await expectLater(api.createProfile(_profileRequest()), completes);
    });

    test('sends correct JSON body', () async {
      final api = ParentApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.method, 'POST');
            final body = jsonDecode(await req.finalize().bytesToString())
                as Map<String, dynamic>;
            expect(body['name'], 'Jane');
            expect(body['user_email'], 'jane@example.com');
            return stringResponse('', 201);
          },
        ),
      );
      await api.createProfile(_profileRequest());
    });

    test('throws with backend detail message on error', () async {
      final api = ParentApi(
        client: MockHttpClient(
          onSend: (_) async =>
              jsonResponse({'detail': 'Already exists'}, 409),
        ),
      );
      expect(
        () => api.createProfile(_profileRequest()),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Already exists'),
          ),
        ),
      );
    });
  });

  // ── getChildren ───────────────────────────────────────────────────────────
  group('ParentApi.getChildren', () {
    test('returns list of Child on 200', () async {
      final api = ParentApi(
        client: MockHttpClient(
          onSend: (_) async => jsonResponse(
            [
              {'id': 1, 'name': 'Alice'},
              {'id': 2, 'name': 'Bob'},
            ],
            200,
          ),
        ),
      );
      final result = await api.getChildren(1);
      expect(result, isA<List<Child>>());
      expect(result.length, 2);
      expect(result.first.name, 'Alice');
    });

    test('returns empty list when response is empty array', () async {
      final api = ParentApi(
        client: MockHttpClient(onSend: (_) async => jsonResponse([], 200)),
      );
      expect(await api.getChildren(1), isEmpty);
    });

    test('throws on error status', () async {
      final api = ParentApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(() => api.getChildren(1), throwsA(isA<Exception>()));
    });
  });

  // ── updateFcmToken ────────────────────────────────────────────────────────
  group('ParentApi.updateFcmToken', () {
    test('completes on 200', () async {
      final api = ParentApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 200)),
      );
      await expectLater(api.updateFcmToken('USER1', 'token_abc'), completes);
    });

    test('sends token in body via PUT', () async {
      final api = ParentApi(
        client: MockHttpClient(
          onSend: (req) async {
            expect(req.method, 'PUT');
            final body = jsonDecode(await req.finalize().bytesToString())
                as Map<String, dynamic>;
            expect(body['fcm_token'], 'token_abc');
            return stringResponse('', 200);
          },
        ),
      );
      await api.updateFcmToken('USER1', 'token_abc');
    });

    test('throws on error status', () async {
      final api = ParentApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 500)),
      );
      expect(
          () => api.updateFcmToken('USER1', 'token'), throwsA(isA<Exception>()));
    });
  });

  // ── delete ────────────────────────────────────────────────────────────────
  group('ParentApi.delete', () {
    test('completes on 204', () async {
      final api = ParentApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 204)),
      );
      await expectLater(api.delete(1), completes);
    });

    test('throws on error status', () async {
      final api = ParentApi(
        client: MockHttpClient(onSend: (_) async => stringResponse('', 403)),
      );
      expect(() => api.delete(1), throwsA(isA<Exception>()));
    });
  });
}

// ── helpers ───────────────────────────────────────────────────────────────────

Map<String, dynamic> _profileJson(String userId) => {
      'id': 1,
      'user_id': userId,
      'user_email': 'jane@example.com',
      'name': 'Jane',
      'preferred_language': 'English',
      'temperature_unit': '°C',
      'summary_emails': true,
      'push_notifications': true,
      'email_notifications': true,
      'quiet_hours': '22:00 - 07:00',
    };

ParentProfileRequest _profileRequest() => const ParentProfileRequest(
      userId: 'USER1',
      userEmail: 'jane@example.com',
      name: 'Jane',
      preferredLanguage: 'English',
      temperatureUnit: '°C',
      summaryEmails: true,
      pushNotifications: true,
      emailNotifications: true,
      quietHours: '22:00 - 07:00',
    );
